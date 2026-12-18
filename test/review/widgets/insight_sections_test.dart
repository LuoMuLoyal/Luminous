import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/review/domain/entities/dashboard.dart';
import 'package:luminous/features/review/presentation/widgets/sections/preview/multi_trend.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_forui_app.dart';

void main() {
  testWidgets('multi trend renders expanded mood dimension with gaps', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });

    await tester.pumpWidget(
      const TestForuiApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ReviewMultiTrendSection(
              startDate: '2026-08-01',
              trends: [
                ReviewTrendSeries(
                  kind: ReviewDataKind.mood,
                  color: SemanticColor.success,
                  unit: '/5',
                  values: [4.0, 4.2],
                  presence: [
                    ReviewTrendPresence(date: '2026-08-01', recorded: true),
                    ReviewTrendPresence(date: '2026-08-02', recorded: false),
                    ReviewTrendPresence(date: '2026-08-03', recorded: true),
                    ReviewTrendPresence(date: '2026-08-04', recorded: false),
                  ],
                  currentValue: '4.2',
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('review-multi-trend-section')), findsOneWidget);
    expect(find.text('情绪 4.2/5'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
