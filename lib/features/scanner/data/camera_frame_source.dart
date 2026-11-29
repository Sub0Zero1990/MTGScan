import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import 'input_image_converter.dart';

/// Fotocamera che produce frame già pronti per ML Kit.
///
/// Interfaccia sottile per tenere il plugin `camera` fuori dalla logica di
/// [MlKitCardRecognizer] (testata con una sorgente finta).
abstract interface class CameraFrameSource {
  /// Apre la fotocamera posteriore (idempotente).
  Future<void> open();

  /// Avvia lo stream dei frame.
  Future<void> startStream(void Function(InputImage frame) onFrame);

  Future<void> stopStream();

  Future<void> setTorch({required bool enabled});

  /// Rilascia la fotocamera (app in background, uscita dallo scanner).
  Future<void> close();

  Widget buildPreview(BuildContext context);
}

/// Sorgente reale basata sul plugin `camera`.
///
/// **Da verificare sul dispositivo** (non eseguibile nel container di
/// sviluppo): formato NV21 dallo stream CameraX, rotazione dei frame in
/// verticale, torcia, ripresa dopo il background.
class PluginCameraFrameSource implements CameraFrameSource {
  PluginCameraFrameSource({
    this.resolution = ResolutionPreset.high,
    Future<List<CameraDescription>> Function()? cameras,
  }) : _cameras = cameras ?? availableCameras;

  final ResolutionPreset resolution;
  final Future<List<CameraDescription>> Function() _cameras;

  final ValueNotifier<CameraController?> _controller = ValueNotifier(null);
  Future<void>? _opening;

  bool get _isAndroid => defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<void> open() =>
      _opening ??= _open().whenComplete(() => _opening = null);

  Future<void> _open() async {
    if (_controller.value?.value.isInitialized ?? false) return;
    final cameras = await _cameras();
    if (cameras.isEmpty) {
      throw CameraException('noCamera', 'Nessuna fotocamera disponibile');
    }
    final description = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );
    final controller = CameraController(
      description,
      resolution,
      enableAudio: false,
      imageFormatGroup: _isAndroid
          ? ImageFormatGroup.nv21
          : ImageFormatGroup.bgra8888,
    );
    try {
      await controller.initialize();
      await controller.setFlashMode(FlashMode.off);
    } on Object {
      await controller.dispose();
      rethrow;
    }
    _controller.value = controller;
  }

  @override
  Future<void> startStream(void Function(InputImage frame) onFrame) async {
    final controller = _controller.value;
    if (controller == null || controller.value.isStreamingImages) return;
    final description = controller.description;
    await controller.startImageStream((image) {
      final input = inputImageFromFrame(
        RawCameraFrame.fromCameraImage(image),
        isAndroid: _isAndroid,
        sensorOrientation: description.sensorOrientation,
        lensDirection: description.lensDirection,
        deviceOrientation: controller.value.deviceOrientation,
      );
      if (input != null) onFrame(input);
    });
  }

  @override
  Future<void> stopStream() async {
    final controller = _controller.value;
    if (controller != null && controller.value.isStreamingImages) {
      await controller.stopImageStream();
    }
  }

  @override
  Future<void> setTorch({required bool enabled}) async {
    final controller = _controller.value;
    if (controller == null || !controller.value.isInitialized) return;
    await controller.setFlashMode(enabled ? FlashMode.torch : FlashMode.off);
  }

  @override
  Future<void> close() async {
    await _opening;
    final controller = _controller.value;
    _controller.value = null;
    if (controller == null) return;
    if (controller.value.isStreamingImages) {
      await controller.stopImageStream();
    }
    await controller.dispose();
  }

  @override
  Widget buildPreview(BuildContext context) =>
      ValueListenableBuilder<CameraController?>(
        valueListenable: _controller,
        builder: (context, controller, _) {
          if (controller == null || !controller.value.isInitialized) {
            return const ColoredBox(color: AppColors.background);
          }
          // CameraPreview usa le proporzioni del sensore: lo si ritaglia per
          // riempire lo schermo.
          final size = controller.value.previewSize;
          return ClipRect(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                // previewSize è in orientamento sensore (orizzontale).
                width: size?.height ?? 1,
                height: size?.width ?? 1,
                child: CameraPreview(controller),
              ),
            ),
          );
        },
      );
}
