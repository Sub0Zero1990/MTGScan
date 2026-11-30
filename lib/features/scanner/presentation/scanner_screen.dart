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

/// Scanner a tutto schermo (mockup pp. 2–3), una sola modalità: anteprima
/// con la guida ai bordi (le carte si riconoscono ovunque, anche più
/// d'una), flash, opzioni rapide (Conferma on/off, Da vendere / Lotto
/// bulk), messaggio breve con Annulla dopo ogni carta, pannello delle carte
/// da confermare o aggiunte e avviso se il riconoscimento del testo non
/// funziona.
///
/// La fotocamera vera (e il permesso) entrano in gioco solo se il
/// recognizer è un [CameraCardRecognizer]; con il recognizer finto (test,
/// demo) l'anteprima è il segnaposto del mockup.
class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  /// Durata del messaggio breve dopo un'aggiunta.
  static const feedbackDuration = Duration(seconds: 4);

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

  /// Fotocamera fermata perché sopra c'è un'altra schermata.
  bool _navigating = false;

  /// Fotocamera fermata perché l'app è in background.
  bool _backgrounded = false;
  bool _requestingPermission = false;
  CardPrint? _lastSeen;
  Timer? _feedbackTimer;
  int? _timedFeedback;

  bool get _usesCamera => _recognizer is CameraCardRecognizer;

  @override
  void initState() {
    super.initState();
    _recognizer = ref.read(cardRecognizerProvider);
    _session = ScanSession(
      inventory: ref.read(inventoryRepositoryProvider),
      prices: ref.read(priceServiceProvider),
      settings: ref.read(settingsStoreProvider),
    )..addListener(_onSessionChanged);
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
    _feedbackTimer?.cancel();
    _session
      ..removeListener(_onSessionChanged)
      ..dispose();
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

  /// Il messaggio breve di ogni nuova carta sparisce dopo
  /// [ScannerScreen.feedbackDuration].
  void _onSessionChanged() {
    final feedback = _session.feedback;
    if (feedback?.id == _timedFeedback) return;
    _timedFeedback = feedback?.id;
    _feedbackTimer?.cancel();
    if (feedback == null) return;
    _feedbackTimer = Timer(ScannerScreen.feedbackDuration, () {
      _session.dismissFeedback(feedback);
    });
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

  /// Coda delle carte da confermare → Conferma carta "1 di N".
  Future<void> _reviewQueue() => _review(_session.queueItemIds);

  /// Una carta della coda → Conferma carta solo per quella.
  Future<void> _reviewOne(int index) {
    final queue = _session.queue;
    if (index < 0 || index >= queue.length) return Future.value();
    return _review([queue[index].itemId]);
  }

  Future<void> _review(List<int> ids) async {
    if (ids.isEmpty) return;
    await _pushPaused<Object?>(AppRoutes.confirm(itemIds: ids));
    await _session.refreshQueue();
  }

  Future<void> _undo(ScannedEntry entry) async {
    try {
      await _session.undo(entry);
    } on Object {
      _showError();
    }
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
                        const SizedBox(height: AppSpacing.l),
                        _quickOptions(),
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
    final shown = _lastSeen;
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
    final feedback = s.feedback;
    final Widget child;
    if (feedback != null) {
      final name = feedback.cardPrint.oracleName;
      child = ScanFeedbackBar(
        text: switch (feedback.status) {
          ItemStatus.pendingConfirm => l10n.scannerAddedToConfirm(name),
          ItemStatus.bulk => l10n.scannerAddedToBulk(name),
          _ => l10n.scannerAddedToSell(name),
        },
        onUndo: () => unawaited(_undo(feedback)),
      );
    } else {
      child = ScannerStatusLabel(
        text: s.lastUnrecognized
            ? l10n.scannerNotRecognized
            : l10n.scannerAimCards,
      );
    }
    return SizedBox(
      height: 40,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
        child: Center(child: child),
      ),
    );
  }

  Widget _quickOptions() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
    child: ScannerQuickOptions(
      options: _session.options,
      onConfirmChanged: (confirm) =>
          unawaited(_session.setConfirmCards(confirm: confirm)),
      onDestinationChanged: (d) => unawaited(_session.setDestination(d)),
    ),
  );

  /// Con carte da confermare la coda (anche se la conferma è stata appena
  /// spenta: restano da rivedere), altrimenti le carte aggiunte.
  Widget _bottomPanel(ScannerL10n l10n) {
    final s = _session;
    if (s.queue.isNotEmpty) {
      return ScanListPanel(
        key: const ValueKey('scan-queue'),
        title: l10n.scannerToConfirm(s.queue.length),
        summary: l10n.scannerTotal(s.queueTotal.format()),
        rows: rowsOfEntries(s.queue),
        onRowTap: (i) => unawaited(_reviewOne(i)),
        action: PrimaryButton(
          key: const ValueKey('scan-review'),
          label: l10n.scannerReviewCards(s.queue.length),
          onPressed: () => unawaited(_reviewQueue()),
        ),
      );
    }
    if (s.added.isNotEmpty) {
      return ScanListPanel(
        key: const ValueKey('scan-added'),
        title: l10n.scannerAddedCount(s.added.length),
        summary: l10n.scannerTotal(s.addedTotal.format()),
        rows: rowsOfEntries(s.added),
      );
    }
    return SizedBox(height: MediaQuery.paddingOf(context).bottom);
  }
}
