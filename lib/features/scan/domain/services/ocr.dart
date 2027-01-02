import 'package:luminous/features/scan/domain/entities/scan_result.dart';

/// Capability seam for on-device medicine box OCR.
///
/// The `luminous.ocr` plugin provides an implementation as a typed service on
/// the plugin runtime; scanning resolves it through that token instead of
/// constructing the native engine directly.
abstract interface class OcrService {
  Future<bool> hasModels();

  Future<void> downloadModels();

  Future<void> ensureInitialized();

  Future<List<OcrTextBlock>> recognize(String imagePath);
}
