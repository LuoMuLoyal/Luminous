import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:lucent_api/lucent_api.dart';
import 'package:luminous/features/settings/presentation/pages/storage/data_export.dart';
import 'package:luminous/features/settings/presentation/providers/data_export.dart';
import 'package:luminous/features/settings/presentation/providers/raw_data_export.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/kv_test_store.dart';
import '../helpers/test_forui_app.dart';

class _StubExportController extends DataExportController {
  @override
  Future<ExportRequestData?> build() async => null;
}

class _FakeExporter implements RawHealthDataExporter {
  final subjects = <String>[];
  Completer<void>? gate;
  Object? error;

  @override
  Future<void> exportAndShare({required String subject}) async {
    subjects.add(subject);
    if (error != null) throw error!;
    if (gate != null) await gate!.future;
  }
}

void main() {
  setUp(KvTestStore.install);

  test('formatRawExportStamp is filename-safe', () {
    expect(
      formatRawExportStamp(DateTime(2026, 12, 18, 9, 5, 7)),
      '20261218-090507',
    );
  });

  testWidgets('renders raw health data card with privacy note', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dataExportControllerProvider.overrideWith(_StubExportController.new),
        ],
        child: const TestForuiApp(home: DataExportPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('raw-health-data-export-card')),
      findsOneWidget,
    );
    expect(find.text('原始健康数据'), findsOneWidget);
    expect(find.text('导出为 JSON'), findsOneWidget);
    expect(find.textContaining('敏感健康信息'), findsOneWidget);
  });

  testWidgets('exports is disabled while running and shares subject', (
    tester,
  ) async {
    final exporter = _FakeExporter()..gate = Completer<void>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dataExportControllerProvider.overrideWith(_StubExportController.new),
          rawHealthDataExporterProvider.overrideWithValue(exporter),
        ],
        child: const TestForuiApp(home: DataExportPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('raw-data-export-button')));
    await tester.pump();

    expect(exporter.subjects, ['Luminous 健康数据导出']);
    expect(find.text('正在生成…'), findsOneWidget);
    expect(
      tester
          .widget<FButton>(find.byKey(const Key('raw-data-export-button')))
          .onPress,
      isNull,
    );

    exporter.gate!.complete();
    await tester.pumpAndSettle();

    expect(find.text('导出为 JSON'), findsOneWidget);
  });

  testWidgets('shows failure toast when exporter throws', (tester) async {
    final exporter = _FakeExporter()..error = Exception('disk full');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dataExportControllerProvider.overrideWith(_StubExportController.new),
          rawHealthDataExporterProvider.overrideWithValue(exporter),
        ],
        child: const TestForuiApp(home: DataExportPage(), showToaster: true),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('raw-data-export-button')));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('生成导出文件失败，请重试'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });
}
