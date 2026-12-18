import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/review/domain/entities/dashboard.dart';
import 'package:luminous/features/review/presentation/widgets/sections/preview/trend.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/kv_test_store.dart';
import '../../helpers/test_forui_app.dart';

void main() {
  setUp(() {
    KvTestStore.install();
  });

  late AppLocalizations l10n;

  setUp(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('zh'));
  });

  Future<void> pumpTrend(
    WidgetTester tester, {
    required List<ReviewTrendSeries> trends,
    ReviewDataKind? selectedKind,
    ValueChanged<ReviewDataKind>? onKindChanged,
    bool showRangePill = false,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });

    await tester.pumpWidget(
      TestForuiApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ReviewTrendSection(
              trends: trends,
              selectedQuery: const ReviewDashboardQuery(
                range: ReviewDashboardRange.last7Days,
              ),
              onQueryChanged: (_) {},
              l10n: l10n,
              startDate: '2026-08-01',
              showRangePill: showRangePill,
              selectedKind: selectedKind,
              onKindChanged: onKindChanged,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  ReviewTrendSeries series({
    ReviewDataKind kind = ReviewDataKind.water,
    List<double> values = const [1.0, 1.1, 1.2, 1.0],
    String currentValue = '1.2',
    ReviewObservedMetric? observed,
    List<ReviewTrendPresence> presence = const [],
  }) {
    return ReviewTrendSeries(
      kind: kind,
      color: SemanticColor.primary,
      unit: 'L',
      values: values,
      presence: presence,
      currentValue: currentValue,
      observedMetric: observed,
    );
  }

  const observed = ReviewObservedMetric(
    value: 1.2,
    state: ReviewObservedMetricState.observed,
    coverage: ReviewObservedMetricCoverage.sufficient,
    sources: [ReviewObservedMetricSource.manual],
    observedCount: 4,
    expectedCount: 7,
    windowStart: '2026-08-01',
    windowEnd: '2026-08-07',
  );

  testWidgets('renders footer coverage, window and gap note', (tester) async {
    await pumpTrend(tester, trends: [series(observed: observed)]);

    expect(find.text('健康趋势'), findsOneWidget);
    expect(find.text('已记录 4/7 天'), findsOneWidget);
    // 窗口边界按 locale 格式化后再进入文案（契约原文是 ISO 串）。
    expect(find.text('8月1日 → 8月7日'), findsOneWidget);
    expect(find.text('未记录的天不计入走势'), findsOneWidget);
    // 折线图值。
    expect(find.text('1.2L'), findsOneWidget);
  });

  testWidgets('range pill is hidden when showRangePill is false', (
    tester,
  ) async {
    await pumpTrend(
      tester,
      trends: [series(observed: observed)],
      showRangePill: false,
    );

    // 主路径不渲染「7/30 天」范围 pill。
    expect(find.textContaining('/30'), findsNothing);
  });

  testWidgets('controlled dimension follows external selectedKind', (
    tester,
  ) async {
    // 两个维度 tab，外部选中 sleep 时显示 sleep 当前值。
    final trends = [
      series(kind: ReviewDataKind.water, currentValue: '1.2'),
      series(
        kind: ReviewDataKind.sleep,
        currentValue: '6.5',
        values: const [7.0, 6.5, 6.5],
        observed: observed,
      ),
    ];

    // 首次以外部选中 sleep 渲染。
    await tester.pumpWidget(
      TestForuiApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ReviewTrendSection(
              trends: trends,
              selectedQuery: const ReviewDashboardQuery(
                range: ReviewDashboardRange.last7Days,
              ),
              onQueryChanged: (_) {},
              l10n: l10n,
              startDate: '2026-08-01',
              showRangePill: false,
              selectedKind: ReviewDataKind.sleep,
              onKindChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    // 外部选中 sleep → 显示睡眠当前值 + 睡眠覆盖脚注。
    expect(find.text('6.5L'), findsOneWidget);
    expect(find.text('已记录 4/7 天'), findsOneWidget);

    // 切换 tab 仍可看到 water 维度。
    await tester.tap(find.text('饮水'));
    await tester.pumpAndSettle();
  });

  testWidgets('observed all-zero series renders chart, not empty state', (
    tester,
  ) async {
    const zeroObserved = ReviewObservedMetric(
      value: 0,
      state: ReviewObservedMetricState.observed,
      coverage: ReviewObservedMetricCoverage.sufficient,
      sources: [ReviewObservedMetricSource.manual],
      observedCount: 3,
      expectedCount: 3,
      windowStart: '2026-08-01',
      windowEnd: '2026-08-03',
    );

    await pumpTrend(
      tester,
      trends: [
        series(
          values: const [0, 0, 0],
          currentValue: '0',
          observed: zeroObserved,
        ),
      ],
    );

    // Unknown days are omitted by the backend, while an explicitly recorded
    // zero stays in `values`; only an empty list is "no data".
    expect(find.text(l10n.reviewTrendEmptyTitle), findsNothing);
    expect(find.text('0L'), findsOneWidget);
    expect(find.text(l10n.reviewTrendCoverage(3, 3)), findsOneWidget);
  });

  testWidgets(
    'all-unknown observedMetric with empty values shows empty state',
    (tester) async {
      const unknownObserved = ReviewObservedMetric(
        value: null,
        state: ReviewObservedMetricState.unknown,
        coverage: ReviewObservedMetricCoverage.none,
        sources: [],
        observedCount: 0,
        expectedCount: 7,
        windowStart: '2026-08-01',
        windowEnd: '2026-08-07',
      );

      await pumpTrend(
        tester,
        trends: [
          series(
            values: const [],
            currentValue: '--',
            observed: unknownObserved,
          ),
        ],
      );

      expect(find.text(l10n.reviewTrendEmptyTitle), findsOneWidget);
      expect(find.text(l10n.reviewTrendCoverage(0, 7)), findsNothing);
    },
  );

  testWidgets('legacy uncontrolled still renders first dimension', (
    tester,
  ) async {
    await pumpTrend(tester, trends: [series(observed: observed)]);

    expect(find.text('1.2L'), findsOneWidget);
    expect(find.text('健康趋势'), findsOneWidget);
  });

  testWidgets('presence strip locates recorded and missing days', (
    tester,
  ) async {
    final week = [
      for (var day = 1; day <= 7; day++)
        ReviewTrendPresence(
          date: '2026-08-0$day',
          recorded: day == 1 || day == 3 || day == 6,
        ),
    ];

    await pumpTrend(
      tester,
      trends: [
        series(
          values: const [1.0, 1.2, 1.1],
          presence: week,
          observed: const ReviewObservedMetric(
            value: 1.1,
            state: ReviewObservedMetricState.observed,
            coverage: ReviewObservedMetricCoverage.partial,
            sources: [ReviewObservedMetricSource.manual],
            observedCount: 3,
            expectedCount: 7,
            windowStart: '2026-08-01',
            windowEnd: '2026-08-07',
          ),
        ),
      ],
    );

    for (var index = 0; index < week.length; index++) {
      final suffix = week[index].recorded ? 'recorded' : 'missing';
      expect(
        find.byKey(Key('review-trend-presence-$index-$suffix')),
        findsOneWidget,
      );
    }
    expect(find.text('有记录'), findsOneWidget);
    expect(find.text('未记录'), findsOneWidget);
    expect(find.text('已记录 3/7 天'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
