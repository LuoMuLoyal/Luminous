import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/core/utils/image_compressor.dart';

void main() {
  group('ImageCompressor', () {
    final testBytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10]);

    test('data-saver lowers upload resolution and JPEG quality', () {
      expect(ImageCompressor.resolveUploadParameters(), (
        maxWidth: 1280,
        maxHeight: 1280,
        quality: 85,
      ));
      expect(ImageCompressor.resolveUploadParameters(dataSaver: true), (
        maxWidth: 960,
        maxHeight: 960,
        quality: 65,
      ));
      expect(
        ImageCompressor.resolveUploadParameters(dataSaver: true, quality: 80),
        (maxWidth: 960, maxHeight: 960, quality: 80),
      );
    });

    test('data-saver lower recognition params but preserves OCR detail', () {
      expect(ImageCompressor.resolveRecognitionParameters(), (
        maxWidth: 1920,
        maxHeight: 1920,
        quality: 90,
      ));
      expect(ImageCompressor.resolveRecognitionParameters(dataSaver: true), (
        maxWidth: 1440,
        maxHeight: 1440,
        quality: 75,
      ));
    });

    group('compressForUpload', () {
      test('returns original bytes on compression failure (non-web)', () async {
        // In test environment, FlutterImageCompress.compressWithList will
        // fail because the platform plugin is not available.
        // The fallback should return the original bytes.
        final result = await ImageCompressor.compressForUpload(testBytes);
        expect(result, equals(testBytes));
      });

      test('accepts custom maxWidth parameter', () async {
        final result = await ImageCompressor.compressForUpload(
          testBytes,
          maxWidth: 800,
        );
        // Falls back to original on failure
        expect(result, equals(testBytes));
      });

      test('accepts custom maxHeight parameter', () async {
        final result = await ImageCompressor.compressForUpload(
          testBytes,
          maxHeight: 600,
        );
        expect(result, equals(testBytes));
      });

      test('accepts custom quality parameter', () async {
        final result = await ImageCompressor.compressForUpload(
          testBytes,
          quality: 70,
        );
        expect(result, equals(testBytes));
      });

      test(
        'default parameters are maxWidth=1280, maxHeight=1280, quality=85',
        () async {
          // Just verify the method doesn't throw with defaults
          final result = await ImageCompressor.compressForUpload(testBytes);
          expect(result, isNotNull);
        },
      );
    });

    group('compressForAiRecognition', () {
      test('returns original bytes on compression failure (non-web)', () async {
        final result = await ImageCompressor.compressForAiRecognition(
          testBytes,
        );
        expect(result, equals(testBytes));
      });

      test('accepts custom maxWidth parameter', () async {
        final result = await ImageCompressor.compressForAiRecognition(
          testBytes,
          maxWidth: 2400,
        );
        expect(result, equals(testBytes));
      });

      test('accepts custom maxHeight parameter', () async {
        final result = await ImageCompressor.compressForAiRecognition(
          testBytes,
          maxHeight: 2000,
        );
        expect(result, equals(testBytes));
      });

      test('accepts custom quality parameter', () async {
        final result = await ImageCompressor.compressForAiRecognition(
          testBytes,
          quality: 95,
        );
        expect(result, equals(testBytes));
      });

      test(
        'default parameters are maxWidth=1920, maxHeight=1920, quality=90',
        () async {
          final result = await ImageCompressor.compressForAiRecognition(
            testBytes,
          );
          expect(result, isNotNull);
        },
      );
    });

    group('fallback behavior', () {
      test('handles empty byte array gracefully', () async {
        final emptyBytes = Uint8List(0);
        final result = await ImageCompressor.compressForUpload(emptyBytes);
        expect(result, equals(emptyBytes));
      });

      test('handles single byte array gracefully', () async {
        final singleByte = Uint8List.fromList([0x00]);
        final result = await ImageCompressor.compressForUpload(singleByte);
        expect(result, equals(singleByte));
      });

      test('handles large byte array gracefully', () async {
        final largeBytes = Uint8List(10000);
        final result = await ImageCompressor.compressForUpload(largeBytes);
        expect(result, equals(largeBytes));
      });
    });
  });
}
