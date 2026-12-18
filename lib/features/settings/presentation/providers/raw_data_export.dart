import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/network/contract/response_body.dart';
import 'package:luminous/core/providers/network/network_client.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Shares a complete raw health-data export as a JSON file.
///
/// The API call and local file/share details stay behind this interface so the
/// export page can be exercised in widget tests without platform channels.
abstract class RawHealthDataExporter {
  Future<void> exportAndShare({required String subject});
}

class LucentRawHealthDataExporter implements RawHealthDataExporter {
  const LucentRawHealthDataExporter(this._ref);

  final Ref _ref;

  @override
  Future<void> exportAndShare({required String subject}) async {
    final api = _ref.read(lucentClientProvider).dataPortability;
    final response = await api.exportUserData();
    final data = requireData(response.data, operation: 'exportUserData');
    final json = const JsonEncoder.withIndent('  ').convert(data.toJson());

    final stamp = formatRawExportStamp(DateTime.now());
    final fileName = 'luminous-health-data-$stamp.json';
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(json, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, name: fileName, mimeType: 'application/json')],
        subject: subject,
      ),
    );
  }
}

final rawHealthDataExporterProvider = Provider<RawHealthDataExporter>(
  (ref) => LucentRawHealthDataExporter(ref),
);

class RawDataExportInFlightNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setInFlight(bool value) => state = value;
}

final rawDataExportInFlightProvider =
    NotifierProvider<RawDataExportInFlightNotifier, bool>(
      RawDataExportInFlightNotifier.new,
    );

/// Stable, filename-safe timestamp for the shared JSON artifact.
String formatRawExportStamp(DateTime value) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${value.year}${two(value.month)}${two(value.day)}-'
      '${two(value.hour)}${two(value.minute)}${two(value.second)}';
}
