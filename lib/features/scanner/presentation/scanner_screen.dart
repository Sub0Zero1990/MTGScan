import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/di/providers.dart';
import '../../../core/domain/domain.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../application/camera_card_recognizer.dart';
import '../application/camera_permission.dart';
import '../application/scan_session.dart';
import '../l10n/generated/scanner_l10n.dart';
import 'widgets/camera_permission_view.dart';
import 'widgets/recognizer_warning.dart';
import 'widgets/scanner_panels.dart';
import 'widgets/viewfinder.dart';

/// Scanner a tutto schermo (mockup pp. 2–3): anteprima con la guida ai
/// bordi (le carte si riconoscono ovunque, anche più d'una), flash,
/// modalità Singola / Raffica / Lotto, pannello dei risultati e avviso se
/// il riconoscimento del testo non funziona.
///
/// La fotocamera vera (e il permesso) entrano in gioco solo se il
/// recognizer è un [CameraCardRecognizer]; con il recognizer finto (test,
/// demo) l'anteprima è il segnaposto del mockup.
class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key, this.initialMode = ScanMode.single});

  final ScanMode initialMode;

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

enum _CameraState { starting, ready, blocked }

class _ScannerScreenState extends ConsumerState<ScannerScreen>
    with WidgetsBindingObserver {
  late final CardRecognizer _recognizer;
  late final ScanSession _session;
  StreamSubscription<RecognizedCard>? _subscription;
  StreamSubscription<RecognizerHealth>? _healthSubscription;
  RecognizerHealth _health = RecognizerHealth.ok;
  bool _retrying = false;

  _CameraState _camera = _CameraState.starting;
  CameraBlockReason? _blockReason;
  bool _torch = false;
  bool _busy = false;

  /// Fotocamera fermata perché sopra c'è un'altra schermata.
  bool _navigating = false;

  /// Fotocamera fermata perché l'app è in background.
  bool _backgrounded = false;
  bool _requestingPermission = false;
  CardPrint? _lastSeen;

  bool get _usesCamera => _recognizer is CameraCardRecognizer;

  @override
  void initState() {
    super.initState();
    _recognizer = ref.read(cardRecognizerProvider);
    _session = ScanSession(
      inventory: ref.read(inventoryRepositoryProvider),
      prices: ref.read(priceServiceProvider),
      settings: ref.read(settingsStoreProvider),
      mode: widget.initialMode,
    );
    _subscription = _recognizer.recognitions.listen(_onRecognized);
    _health = _recognizer.health;
    _healthSubscription = _recognizer.healthChanges.listen((h) {
      if (mounted) setState(() => _health = h);
    });
    WidgetsBinding.instance.addObserver(this);
    unawaited(_startCamera());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_subscription?.cancel());
    unawaited(_healthSubscription?.cancel());
    unawaited(_recognizer.stop());
    _session.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused || AppLifecycleState.hidden:
        if (!_backgrounded && !_requestingPermission) {
          _backgrounded = true;
          unawaited(_recognizer.stop());
        }
      case AppLifecycleState.resumed:
        if (_backgrounded) {
          _backgrounded = false;
          // Rilegge anche il permesso (ritorno dalle impostazioni).
          if (!_navigating) unawaited(_startCamera());
        }
      case AppLifecycleState.inactive || AppLifecycleState.detached:
        break;
    }
  }

  void _onRecognized(RecognizedCard card) {
    if (card.best != null) _lastSeen = card.best;
    unawaited(_session.onRecognized(card));
  }

  // ------------------------------------------------------------ Fotocamera

  Future<void> _startCamera() async {
    if (_usesCamera) {
      final status = await ref.read(cameraPermissionProvider).status();
      if (!mounted) return;
      if (status != CameraPermissionStatus.granted) {
        _block(switch (status) {
          CameraPermissionStatus.permanentlyDenied =>
            CameraBlockReason.permanentlyDenied,
          CameraPermissionStatus.restricted => CameraBlockReason.restricted,
          _ => CameraBlockReason.needsPermission,
        });
        return;
      }
    }
    await _startRecognizer();
  }

  Future<void> _startRecognizer() async {
    try {
      await _recognizer.start();
      if (_torch) await _recognizer.setTorch(enabled: true);
      if (!mounted) return;
      setState(() {
        _camera = _CameraState.ready;
        _blockReason = null;
      });
    } on Object {
      _block(CameraBlockReason.error);
    }
  }

  void _block(CameraBlockReason reason) {
    if (!mounted) return;
    setState(() {
      _camera = _CameraState.blocked;
      _blockReason = reason;
    });
  }

  Future<void> _requestPermission() async {
    _requestingPermission = true;
    try {
      final status = await ref.read(cameraPermissionProvider).request();
      if (!mounted) return;
      if (status == CameraPermissionStatus.granted) {
        await _startRecognizer();
      } else {
        // `denied` (Android, primo rifiuto) si può richiedere di nuovo: il
        // sistema mostra ancora la finestra; solo `permanentlyDenied` porta
        // alle impostazioni.
        _block(switch (status) {
          CameraPermissionStatus.restricted => CameraBlockReason.restricted,
          CameraPermissionStatus.permanentlyDenied =>
            CameraBlockReason.permanentlyDenied,
          _ => CameraBlockReason.needsPermission,
        });
      }
    } finally {
      _requestingPermission = false;
    }
  }

  /// "Riprova" dell'avviso: riavvia il recognizer (fotocamera e OCR).
  Future<void> _retryRecognizer() async {
    if (_retrying) return;
    setState(() => _retrying = true);
    try {
      await _recognizer.stop();
      if (mounted) await _startCamera();
    } finally {
      if (mounted) setState(() => _retrying = false);
    }
  }

  Future<void> _openSettings() async {
    await ref.read(cameraPermissionProvider).openSettings();
  }

  Future<void> _toggleTorch() async {
    final enabled = !_torch;
    setState(() => _torch = enabled);
    await _recognizer.setTorch(enabled: enabled);
  }

  /// Apre una schermata sopra lo scanner con la fotocamera ferma (niente
  /// scansioni "alla cieca" mentre l'utente è altrove).
  Future<T?> _pushPaused<T>(String location) async {
    _navigating = true;
    await _recognizer.stop();
    if (!mounted) return null;
    final result = await context.push<T>(location);
    _navigating = false;
    if (mounted && !_backgrounded) await _startCamera();
    return result;
  }

  void _showError() {
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(context.l10n.errorGeneric)));
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  // ----------------------------------------------------------------- Azioni

  Future<void> _confirmSingle() async {
    setState(() => _busy = true);
    try {
      await _session.confirmPending();
    } on Object {
      _showError();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _fixSingle() async {
    setState(() => _busy = true);
    int? id;
    try {
      id = await _session.fixPending();
    } on Object {
      _showError();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (id == null || !mounted) return;
    await _pushPaused<Object?>(AppRoutes.confirm(itemIds: [id]));
  }

  /// Singola con più carte: tutte `pendingConfirm` → Conferma carta
  /// "1 di N".
  Future<void> _reviewGroup() async {
    setState(() => _busy = true);
    List<int> ids = const [];
    try {
      ids = await _session.reviewPendingGroup();
    } on Object {
      _showError();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (ids.isEmpty || !mounted) return;
    await _pushPaused<Object?>(AppRoutes.confirm(itemIds: ids));
  }

  Future<void> _reviewQueue() async {
    final ids = _session.queueItemIds;
    if (ids.isEmpty) return;
    await _pushPaused<Object?>(AppRoutes.confirm(itemIds: ids));
    await _session.refreshQueue();
  }

  // ------------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    // Tiene vivo il recognizer (provider autoDispose) finché lo scanner è
    // aperto.
    ref.watch(cardRecognizerProvider);
    final l10n = ScannerL10n.of(context);
    final recognizer = _recognizer;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          if (recognizer is CameraCardRecognizer &&
              _camera == _CameraState.ready)
            Positioned.fill(child: recognizer.buildPreview(context)),
          ListenableBuilder(
            listenable: _session,
            builder: (context, _) => Column(
              children: [
                Expanded(
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      children: [
                        _topBar(l10n),
                        Expanded(child: _viewfinderArea(l10n)),
                        const SizedBox(height: AppSpacing.m),
                        _statusLabel(l10n),
                        const SizedBox(height: AppSpacing.xl),
                        _modeSelector(l10n),
                        const SizedBox(height: AppSpacing.l),
                      ],
                    ),
                  ),
                ),
                _bottomPanel(l10n),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _topBar(ScannerL10n l10n) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.l,
      AppSpacing.l,
      AppSpacing.l,
      0,
    ),
    child: Row(
      children: [
        ScannerRoundButton(
          key: const ValueKey('scan-close'),
          icon: Icons.close,
          tooltip: l10n.scannerClose,
          onPressed: _close,
        ),
        Expanded(
          child: Text(
            // Didascalia del mockup: solo con l'anteprima finta.
            _usesCamera ? '' : l10n.scannerCameraPreview,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(fontSize: 14),
          ),
        ),
        ScannerRoundButton(
          key: const ValueKey('scan-torch'),
          icon: _torch ? Icons.flash_on : Icons.flash_on_outlined,
          tooltip: _torch ? l10n.scannerTorchOff : l10n.scannerTorchOn,
          active: _torch,
          onPressed: _camera == _CameraState.blocked
              ? null
              : () => unawaited(_toggleTorch()),
        ),
      ],
    ),
  );

  Widget _viewfinderArea(ScannerL10n l10n) {
    final reason = _blockReason;
    if (_camera == _CameraState.blocked && reason != null) {
      return CameraPermissionView(
        reason: reason,
        onRequest: () => unawaited(_requestPermission()),
        onOpenSettings: () => unawaited(_openSettings()),
        onRetry: () => unawaited(_startCamera()),
      );
    }
    final shown = _session.pending?.cardPrint ?? _lastSeen;
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: Viewfinder(
            child: _usesCamera
                ? null
                : FramedCardPlaceholder(
                    label: l10n.scannerCardFramed,
                    colors: shown?.colors ?? const [],
                  ),
          ),
        ),
        if (!_health.isOk && _camera == _CameraState.ready)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
            child: RecognizerWarning(
              health: _health,
              retrying: _retrying,
              onRetry: () => unawaited(_retryRecognizer()),
            ),
          ),
      ],
    );
  }

  Widget _statusLabel(ScannerL10n l10n) {
    final s = _session;
    final (text, highlighted) = switch (s.mode) {
      _ when s.lastUnrecognized => (l10n.scannerNotRecognized, false),
      ScanMode.single when s.pendingGroup.length > 1 => (
        l10n.scannerCardsRecognized(s.pendingGroup.length),
        true,
      ),
      ScanMode.single when s.pending != null => (
        l10n.scannerCardRecognized,
        true,
      ),
      ScanMode.single when s.lastAdded != null => (
        l10n.scannerAdded(s.lastAdded!.oracleName),
        true,
      ),
      ScanMode.single ||
      ScanMode.burst ||
      ScanMode.lot => (l10n.scannerAimCards, false),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
      child: ScannerStatusLabel(text: text, highlighted: highlighted),
    );
  }

  Widget _modeSelector(ScannerL10n l10n) => SizedBox(
    width: 268,
    child: AppSegmentedControl<ScanMode>(
      key: const ValueKey('scan-mode'),
      height: 54,
      pill: true,
      segments: [
        AppSegment(value: ScanMode.single, label: l10n.scannerModeSingle),
        AppSegment(value: ScanMode.burst, label: l10n.scannerModeBurst),
        AppSegment(value: ScanMode.lot, label: l10n.scannerModeLot),
      ],
      selected: _session.mode,
      onChanged: _session.setMode,
    ),
  );

  Widget _bottomPanel(ScannerL10n l10n) {
    final s = _session;
    switch (s.mode) {
      case ScanMode.single:
        final pending = s.pending;
        if (pending == null) {
          return SizedBox(height: MediaQuery.paddingOf(context).bottom);
        }
        if (s.pendingGroup.length > 1) {
          return ScanGroupSheet(
            results: s.pendingGroup,
            total: s.pendingTotal,
            busy: _busy,
            onDismiss: s.dismissPending,
            onReview: () => unawaited(_reviewGroup()),
          );
        }
        return ScanResultSheet(
          result: pending,
          busy: _busy,
          onFix: () => unawaited(_fixSingle()),
          onConfirm: () => unawaited(_confirmSingle()),
        );
      case ScanMode.burst:
        final ids = s.queueItemIds;
        return ScanListPanel(
          key: const ValueKey('scan-queue'),
          title: l10n.scannerQueue,
          summary: l10n.scannerQueueSummary(
            s.queue.length,
            s.queueTotal.format(),
          ),
          rows: rowsOfEntries(s.queue),
          emptyText: l10n.scannerQueueEmpty,
          action: PrimaryButton(
            key: const ValueKey('scan-review'),
            label: l10n.scannerReviewCards(s.queue.length),
            onPressed: ids.isEmpty ? null : () => unawaited(_reviewQueue()),
          ),
        );
      case ScanMode.lot:
        return ScanListPanel(
          key: const ValueKey('scan-lot'),
          title: l10n.scannerLotCounter(s.lot.length),
          summary: l10n.scannerLotTotal(s.lotTotal.format()),
          rows: rowsOfEntries(s.lot),
          emptyText: l10n.scannerLotEmpty,
        );
    }
  }
}
