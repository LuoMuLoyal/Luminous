import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/plugins/presentation/providers/runtime.dart';
import 'package:luminous/features/scan/domain/services/ocr.dart';

/// Service token provided by the `luminous.ocr` plugin.
const PluginServiceToken<OcrService> ocrServiceToken =
    PluginServiceToken<OcrService>('scan.ocr');

/// Resolves the active OCR capability provider from the plugin runtime.
///
/// Missing provider is a programming error only when the OCR action/handler
/// gate is bypassed; the scan flow checks the action contribution first.
final ocrServiceProvider = Provider<OcrService>((ref) {
  final service = pluginServiceOrNull(ref, ocrServiceToken);
  if (service == null) {
    throw StateError('No active plugin provides the OCR capability');
  }
  return service;
});
