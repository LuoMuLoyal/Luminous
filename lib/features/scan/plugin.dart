import 'dart:async';

import 'package:luminous/core/plugins/context.dart';
import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart'
    show OfficialPluginIds;
import 'package:luminous/features/scan/data/datasources/paddle_ocr_provider.dart';
import 'package:luminous/features/scan/presentation/providers/entry.dart';
import 'package:luminous/features/scan/presentation/providers/ocr.dart';

/// Builtin host plugin module for the on-device OCR capability.
class OcrHostPlugin extends HostPluginModule {
  const OcrHostPlugin();

  @override
  String get id => OfficialPluginIds.ocr;

  @override
  List<String> get dependsOn => const [OfficialPluginIds.medicineCore];

  @override
  void activate(PluginContext context) {
    final service = PaddleOcrService();
    context
      ..provide(ocrServiceToken, service)
      ..addDisposer(() {
        unawaited(service.dispose());
      })
      ..registerActionHandler('scan.ocr', (context, arguments) async {
        await showMedicineBoxScanSheet(context);
      });
  }
}

const ocrHostPlugin = OcrHostPlugin();
