import 'dart:ui' show Size;

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show DeviceOrientation;
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Un piano di un frame della fotocamera, senza dipendere da `CameraImage`
/// (così la conversione è testabile senza plugin).
class RawPlane {
  const RawPlane({
    required this.bytes,
    required this.bytesPerRow,
    this.bytesPerPixel,
  });

  factory RawPlane.fromPlane(Plane p) => RawPlane(
    bytes: p.bytes,
    bytesPerRow: p.bytesPerRow,
    bytesPerPixel: p.bytesPerPixel,
  );

  final Uint8List bytes;
  final int bytesPerRow;

  /// Distanza in byte tra due pixel consecutivi della riga (pixel stride).
  final int? bytesPerPixel;
}

/// Frame grezzo della fotocamera.
class RawCameraFrame {
  const RawCameraFrame({
    required this.width,
    required this.height,
    required this.formatGroup,
    required this.rawFormat,
    required this.planes,
  });

  factory RawCameraFrame.fromCameraImage(CameraImage image) => RawCameraFrame(
    width: image.width,
    height: image.height,
    formatGroup: image.format.group,
    rawFormat: image.format.raw,
    planes: [for (final p in image.planes) RawPlane.fromPlane(p)],
  );

  final int width;
  final int height;
  final ImageFormatGroup formatGroup;

  /// Formato nativo (`int` su Android e iOS).
  final Object? rawFormat;
  final List<RawPlane> planes;
}

/// Gradi di rotazione da comunicare a ML Kit per avere il testo dritto.
///
/// - iOS: l'orientamento del sensore (ML Kit usa i metadati del buffer).
/// - Android: compensazione tra orientamento del sensore e del dispositivo,
///   come nell'esempio ufficiale di `google_mlkit_commons`.
InputImageRotation? rotationForFrame({
  required bool isAndroid,
  required int sensorOrientation,
  required CameraLensDirection lensDirection,
  required DeviceOrientation deviceOrientation,
}) {
  if (!isAndroid) {
    return InputImageRotationValue.fromRawValue(sensorOrientation);
  }
  final compensation = switch (deviceOrientation) {
    DeviceOrientation.portraitUp => 0,
    DeviceOrientation.landscapeLeft => 90,
    DeviceOrientation.portraitDown => 180,
    DeviceOrientation.landscapeRight => 270,
  };
  final degrees = lensDirection == CameraLensDirection.front
      ? (sensorOrientation + compensation) % 360
      : (sensorOrientation - compensation + 360) % 360;
  return InputImageRotationValue.fromRawValue(degrees);
}

/// Formato NV21 di Android (`ImageFormat.NV21`).
const int kAndroidNv21 = 17;

/// `ImageFormat.YUV_420_888` di Android.
const int kAndroidYuv420888 = 35;

/// `kCVPixelFormatType_32BGRA` di iOS.
const int kIosBgra8888 = 1111970369;

/// Converte un frame in [InputImage] per ML Kit. Formati supportati:
///
/// - Android **NV21** (un piano; è quello che chiede lo scanner);
/// - Android **YUV_420_888** a tre piani (convertito in NV21 con
///   [yuv420ToNv21], rispettando row/pixel stride);
/// - iOS **BGRA8888** (un piano).
///
/// `null` per formati non supportati o rotazione non valida (il frame
/// viene saltato).
InputImage? inputImageFromFrame(
  RawCameraFrame frame, {
  required bool isAndroid,
  required int sensorOrientation,
  required CameraLensDirection lensDirection,
  required DeviceOrientation deviceOrientation,
}) {
  final rotation = rotationForFrame(
    isAndroid: isAndroid,
    sensorOrientation: sensorOrientation,
    lensDirection: lensDirection,
    deviceOrientation: deviceOrientation,
  );
  if (rotation == null || frame.planes.isEmpty) return null;
  final size = Size(frame.width.toDouble(), frame.height.toDouble());

  if (isAndroid) {
    final isNv21 =
        frame.formatGroup == ImageFormatGroup.nv21 ||
        frame.rawFormat == kAndroidNv21;
    if (isNv21 && frame.planes.length == 1) {
      return InputImage.fromBytes(
        bytes: frame.planes.first.bytes,
        metadata: InputImageMetadata(
          size: size,
          rotation: rotation,
          format: InputImageFormat.nv21,
          bytesPerRow: frame.planes.first.bytesPerRow,
        ),
      );
    }
    final isYuv =
        frame.formatGroup == ImageFormatGroup.yuv420 ||
        frame.rawFormat == kAndroidYuv420888;
    if (isYuv && frame.planes.length == 3) {
      return InputImage.fromBytes(
        bytes: yuv420ToNv21(frame),
        metadata: InputImageMetadata(
          size: size,
          rotation: rotation,
          format: InputImageFormat.nv21,
          bytesPerRow: frame.width,
        ),
      );
    }
    return null;
  }

  final isBgra =
      frame.formatGroup == ImageFormatGroup.bgra8888 ||
      frame.rawFormat == kIosBgra8888;
  if (isBgra && frame.planes.length == 1) {
    return InputImage.fromBytes(
      bytes: frame.planes.first.bytes,
      metadata: InputImageMetadata(
        size: size,
        rotation: rotation,
        format: InputImageFormat.bgra8888,
        bytesPerRow: frame.planes.first.bytesPerRow,
      ),
    );
  }
  return null;
}

/// YUV_420_888 (tre piani con stride qualsiasi) → NV21 compatto:
/// `width × height` byte di luminanza seguiti dalle coppie V,U
/// interlacciate a mezza risoluzione.
@visibleForTesting
Uint8List yuv420ToNv21(RawCameraFrame frame) {
  final width = frame.width;
  final height = frame.height;
  final y = frame.planes[0];
  final u = frame.planes[1];
  final v = frame.planes[2];
  final chromaWidth = width ~/ 2;
  final chromaHeight = height ~/ 2;
  final out = Uint8List(width * height + 2 * chromaWidth * chromaHeight);

  var o = 0;
  for (var row = 0; row < height; row++) {
    final start = row * y.bytesPerRow;
    out.setRange(o, o + width, y.bytes, start);
    o += width;
  }
  final uStride = u.bytesPerPixel ?? 1;
  final vStride = v.bytesPerPixel ?? 1;
  for (var row = 0; row < chromaHeight; row++) {
    for (var col = 0; col < chromaWidth; col++) {
      out[o++] = v.bytes[row * v.bytesPerRow + col * vStride];
      out[o++] = u.bytes[row * u.bytesPerRow + col * uStride];
    }
  }
  return out;
}

/// Lo stesso frame con la rotazione dei metadati aumentata di [degrees]
/// (multiplo di 90): ML Kit legge così il testo di una carta di traverso o
/// capovolta. Nessuna copia dei byte. Le immagini senza metadati (file)
/// restano come sono. Su iOS il plugin ricava la rotazione dal buffer e la
/// ignora: lì vale solo la lettura dritta.
InputImage withExtraRotation(InputImage image, int degrees) {
  final metadata = image.metadata;
  final bytes = image.bytes;
  if (degrees % 360 == 0 || metadata == null || bytes == null) return image;
  final rotation = InputImageRotationValue.fromRawValue(
    (metadata.rotation.rawValue + degrees) % 360,
  );
  if (rotation == null) return image;
  return InputImage.fromBytes(
    bytes: bytes,
    metadata: InputImageMetadata(
      size: metadata.size,
      rotation: rotation,
      format: metadata.format,
      bytesPerRow: metadata.bytesPerRow,
    ),
  );
}
