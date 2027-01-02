import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:luminous/core/logger/log_level.dart';
import 'package:luminous/core/plugins/runtime.dart';

/// Typed capability token for the image compression service.
const PluginServiceToken<ImageCompressionService> imageCompressionToken =
    PluginServiceToken<ImageCompressionService>('media.image_compression');

/// Image compression capability consumed by upload flows.
abstract interface class ImageCompressionService {
  Future<Uint8List> compressForUpload(
    Uint8List bytes, {
    int? maxWidth,
    int? maxHeight,
    int? quality,
  });

  Future<Uint8List> compressForAiRecognition(
    Uint8List bytes, {
    int? maxWidth,
    int? maxHeight,
    int? quality,
  });
}

/// Builtin implementation backed by [ImageCompressor].
class HostImageCompressionService implements ImageCompressionService {
  const HostImageCompressionService({required this.dataSaverEnabled});

  final bool Function() dataSaverEnabled;

  @override
  Future<Uint8List> compressForUpload(
    Uint8List bytes, {
    int? maxWidth,
    int? maxHeight,
    int? quality,
  }) {
    return ImageCompressor.compressForUpload(
      bytes,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      quality: quality,
      dataSaver: dataSaverEnabled(),
    );
  }

  @override
  Future<Uint8List> compressForAiRecognition(
    Uint8List bytes, {
    int? maxWidth,
    int? maxHeight,
    int? quality,
  }) {
    return ImageCompressor.compressForAiRecognition(
      bytes,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      quality: quality,
      dataSaver: dataSaverEnabled(),
    );
  }
}

/// Image compression utility for upload scenarios.
///
/// Reduces image dimensions and quality before network upload to save
/// bandwidth and storage. All outputs are JPEG regardless of input format.
class ImageCompressor {
  const ImageCompressor._();

  /// Compresses image bytes for daily-record attachment uploads.
  ///
  /// - Resizes to max 1280 px on the longest side (maintains aspect ratio).
  /// - JPEG quality 85 %.
  /// - Falls back to original bytes on any failure (including Web, where
  ///   the platform plugin may be unavailable).
  static Future<Uint8List> compressForUpload(
    Uint8List bytes, {
    int? maxWidth,
    int? maxHeight,
    int? quality,
    bool dataSaver = false,
  }) async {
    final resolved = resolveUploadParameters(
      dataSaver: dataSaver,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      quality: quality,
    );
    return _compress(
      bytes,
      maxWidth: resolved.maxWidth,
      maxHeight: resolved.maxHeight,
      quality: resolved.quality,
    );
  }

  /// Resolves the upload profile from the user's image-quality preference,
  /// with explicit caller arguments always winning.
  static ({int maxWidth, int maxHeight, int quality}) resolveUploadParameters({
    bool dataSaver = false,
    int? maxWidth,
    int? maxHeight,
    int? quality,
  }) {
    return (
      maxWidth: maxWidth ?? (dataSaver ? 960 : 1280),
      maxHeight: maxHeight ?? (dataSaver ? 960 : 1280),
      quality: quality ?? (dataSaver ? 65 : 85),
    );
  }

  /// Compresses image bytes for AI medicine-recognition uploads.
  ///
  /// Higher resolution than [compressForUpload] to preserve text/detail
  /// for cloud AI models.
  /// - Resizes to max 1920 px on the longest side.
  /// - JPEG quality 90 %.
  static Future<Uint8List> compressForAiRecognition(
    Uint8List bytes, {
    int? maxWidth,
    int? maxHeight,
    int? quality,
    bool dataSaver = false,
  }) async {
    final resolved = resolveRecognitionParameters(
      dataSaver: dataSaver,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      quality: quality,
    );
    return _compress(
      bytes,
      maxWidth: resolved.maxWidth,
      maxHeight: resolved.maxHeight,
      quality: resolved.quality,
    );
  }

  /// Resolves the AI-recognition profile from the image-quality preference.
  /// Data-saver keeps more resolution than normal uploads because OCR/AI still
  /// needs readable text, but trims the bytes compared with the standard path.
  static ({int maxWidth, int maxHeight, int quality})
  resolveRecognitionParameters({
    bool dataSaver = false,
    int? maxWidth,
    int? maxHeight,
    int? quality,
  }) {
    return (
      maxWidth: maxWidth ?? (dataSaver ? 1440 : 1920),
      maxHeight: maxHeight ?? (dataSaver ? 1440 : 1920),
      quality: quality ?? (dataSaver ? 75 : 90),
    );
  }

  static Future<Uint8List> _compress(
    Uint8List bytes, {
    required int maxWidth,
    required int maxHeight,
    required int quality,
  }) async {
    if (kIsWeb) {
      // flutter_image_compress has no stable web backend; return original.
      appTalker.debug('Image compression skipped on Web (no plugin backend)');
      return bytes;
    }

    try {
      final result = await FlutterImageCompress.compressWithList(
        bytes,
        minWidth: maxWidth,
        minHeight: maxHeight,
        quality: quality,
        format: CompressFormat.jpeg,
      );
      return result;
    } catch (e, st) {
      // Compression failed — upload original bytes rather than blocking the user.
      appTalker.warning('Image compression failed, using original: $e', e, st);
      return bytes;
    }
  }
}
