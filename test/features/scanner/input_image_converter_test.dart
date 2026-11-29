import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:camera/camera.dart';
import 'package:flutter/services.dart' show DeviceOrientation;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:mtg_scanner/features/scanner/data/input_image_converter.dart';
import 'package:mtg_scanner/features/scanner/data/mlkit_text_reader.dart';

RawPlane _plane(List<int> bytes, int bytesPerRow, [int? pixelStride]) =>
    RawPlane(
      bytes: Uint8List.fromList(bytes),
      bytesPerRow: bytesPerRow,
      bytesPerPixel: pixelStride,
    );

void main() {
  group('rotationForFrame', () {
    test('Android, fotocamera posteriore, telefono in verticale', () {
      expect(
        rotationForFrame(
          isAndroid: true,
          sensorOrientation: 90,
          lensDirection: CameraLensDirection.back,
          deviceOrientation: DeviceOrientation.portraitUp,
        ),
        InputImageRotation.rotation90deg,
      );
    });

    test('Android, posteriore, orizzontale a sinistra', () {
      expect(
        rotationForFrame(
          isAndroid: true,
          sensorOrientation: 90,
          lensDirection: CameraLensDirection.back,
          deviceOrientation: DeviceOrientation.landscapeLeft,
        ),
        InputImageRotation.rotation0deg,
      );
    });

    test('Android, frontale: la compensazione si somma', () {
      expect(
        rotationForFrame(
          isAndroid: true,
          sensorOrientation: 270,
          lensDirection: CameraLensDirection.front,
          deviceOrientation: DeviceOrientation.landscapeLeft,
        ),
        InputImageRotation.rotation0deg,
      );
    });

    test('iOS: orientamento del sensore', () {
      expect(
        rotationForFrame(
          isAndroid: false,
          sensorOrientation: 90,
          lensDirection: CameraLensDirection.back,
          deviceOrientation: DeviceOrientation.portraitUp,
        ),
        InputImageRotation.rotation90deg,
      );
    });
  });

  group('inputImageFromFrame', () {
    InputImage? convert(RawCameraFrame f, {bool android = true}) =>
        inputImageFromFrame(
          f,
          isAndroid: android,
          sensorOrientation: 90,
          lensDirection: CameraLensDirection.back,
          deviceOrientation: DeviceOrientation.portraitUp,
        );

    test('Android NV21 a un piano', () {
      final bytes = List<int>.generate(6, (i) => i);
      final image = convert(
        RawCameraFrame(
          width: 2,
          height: 2,
          formatGroup: ImageFormatGroup.nv21,
          rawFormat: kAndroidNv21,
          planes: [_plane(bytes, 2, 1)],
        ),
      )!;
      expect(image.type, InputImageType.bytes);
      expect(image.bytes, bytes);
      expect(image.metadata!.format, InputImageFormat.nv21);
      expect(image.metadata!.rotation, InputImageRotation.rotation90deg);
      expect(image.metadata!.size.width, 2);
    });

    test('Android YUV_420_888 a tre piani → NV21', () {
      final image = convert(
        RawCameraFrame(
          width: 2,
          height: 2,
          formatGroup: ImageFormatGroup.yuv420,
          rawFormat: kAndroidYuv420888,
          planes: [
            _plane([1, 2, 3, 4], 2, 1),
            _plane([10], 1, 1),
            _plane([20], 1, 1),
          ],
        ),
      )!;
      expect(image.metadata!.format, InputImageFormat.nv21);
      expect(image.bytes, [1, 2, 3, 4, 20, 10]);
    });

    test('iOS BGRA8888', () {
      final image = convert(
        RawCameraFrame(
          width: 1,
          height: 1,
          formatGroup: ImageFormatGroup.bgra8888,
          rawFormat: kIosBgra8888,
          planes: [
            _plane([1, 2, 3, 4], 4),
          ],
        ),
        android: false,
      )!;
      expect(image.metadata!.format, InputImageFormat.bgra8888);
      expect(image.metadata!.bytesPerRow, 4);
    });

    test('formati non supportati → null', () {
      expect(
        convert(
          RawCameraFrame(
            width: 1,
            height: 1,
            formatGroup: ImageFormatGroup.jpeg,
            rawFormat: 256,
            planes: [
              _plane([1], 1),
            ],
          ),
        ),
        isNull,
      );
      // BGRA su Android non è accettato da ML Kit.
      expect(
        convert(
          RawCameraFrame(
            width: 1,
            height: 1,
            formatGroup: ImageFormatGroup.bgra8888,
            rawFormat: kIosBgra8888,
            planes: [
              _plane([1, 2, 3, 4], 4),
            ],
          ),
        ),
        isNull,
      );
    });
  });

  test('yuv420ToNv21 rispetta row stride e pixel stride', () {
    // 4×2: righe Y con padding (stride 6), croma 2×1 con pixel stride 2
    // (piani U/V interlacciati come su molti telefoni).
    final frame = RawCameraFrame(
      width: 4,
      height: 2,
      formatGroup: ImageFormatGroup.yuv420,
      rawFormat: kAndroidYuv420888,
      planes: [
        _plane([1, 2, 3, 4, 0, 0, 5, 6, 7, 8, 0, 0], 6, 1),
        _plane([11, 21, 12, 22], 4, 2),
        _plane([21, 12, 22, 0], 4, 2),
      ],
    );
    expect(yuv420ToNv21(frame), [1, 2, 3, 4, 5, 6, 7, 8, 21, 11, 22, 12]);
  });

  test('ocrFrameFromRecognizedText conserva testo e posizione delle righe', () {
    TextLine line(String text, double top) => TextLine(
      text: text,
      elements: const [],
      boundingBox: Rect.fromLTWH(10, top, 100, 20),
      recognizedLanguages: const [],
      cornerPoints: const [],
      confidence: null,
      angle: null,
    );
    final text = RecognizedText(
      text: '',
      blocks: [
        TextBlock(
          text: '',
          lines: [line('WOT • EN', 600), line('023/271 R', 580)],
          boundingBox: Rect.zero,
          recognizedLanguages: const [],
          cornerPoints: const [],
        ),
        TextBlock(
          text: '',
          lines: [line('Rhystic Study', 20)],
          boundingBox: Rect.zero,
          recognizedLanguages: const [],
          cornerPoints: const [],
        ),
      ],
    );
    final frame = ocrFrameFromRecognizedText(text);
    expect(frame.orderedTexts(), ['Rhystic Study', '023/271 R', 'WOT • EN']);
    expect(frame.lines.first.top, 600);
  });
}
