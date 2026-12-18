import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/review/domain/entities/dashboard.dart';
import 'package:luminous/features/review/presentation/providers/data_access.dart';
import 'package:luminous/features/review/presentation/widgets/sections/period/patterns.dart';
import 'package:luminous/features/review/presentation/widgets/sections/preview/multi_trend.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:luminous/shared/domain/failure.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/kv_test_store.dart';
import '../../helpers/mocks/report.dart';
import '../../helpers/test_forui_app.dart';

void main() {
  setUp(() {
    KvTestStore.install();
  });

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    List<Override> overrides = const [],
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: TestForuiApp(
          showToaster: true,
          home: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('pattern section expands evidence and submits feedback', (
    tester,
  ) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));
    final repository = _RecordingFeedbackRepository();
    const pattern = ReviewPatternCard(
      id: 'hydration_trend',
      kind: ReviewInsightKind.hydration,
      iconName: 'droplets',
      color: SemanticColor.info,
      title: '饮水正在回升',
      status: ReviewStatus.good,
      body: '工作日下午补水更稳定。',
      sparkline: [1, 2, 3],
      evidence: [
        ReviewEvidenceRef(
          kind: ReviewDataKind.water,
          date: '2026-08-02',
          recordId: null,
        ),
        ReviewEvidenceRef(
          kind: ReviewDataKind.meal,
          date: '2026-08-03',
          recordId: 'rec-meal-1',
        ),
      ],
      feedback: null,
    );

    await pump(
      tester,
      ReviewPatternsSection(patterns: const [pattern], l10n: l10n),
      overrides: [
        reviewDashboardRepositoryProvider.overrideWithValue(repository),
      ],
    );

    expect(find.text('健康模式分析'), findsOneWidget);
    expect(find.text('饮水正在回升'), findsOneWidget);
    expect(find.textContaining('饮水 · 8月2日'), findsNothing);

    await tester.tap(
      find.byKey(const Key('review-evidence-toggle-hydration_trend')),
    );
    await tester.pump();
    expect(find.text('饮水 · 8月2日 · 来自用药计划'), findsOneWidget);
    expect(find.text('餐食 · 8月3日 · 来自记录'), findsOneWidget);

    await tester.tap(
      find.byKey(
        const Key('review-feedback-pattern-hydration_trend-notApplicable'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(repository.targetType, ReviewInsightTargetType.pattern);
    expect(repository.targetId, 'hydration_trend');
    expect(repository.feedback, ReviewInsightFeedback.notApplicable);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('multi trend renders expanded mood dimension with gaps', (
    tester,
  ) async {
    await pump(
      tester,
      const ReviewMultiTrendSection(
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
    );

    expect(find.byKey(const Key('review-multi-trend-section')), findsOneWidget);
    expect(find.text('情绪 4.2/5'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _RecordingFeedbackRepository extends MockReviewDashboardRepository {
  _RecordingFeedbackRepository();

  ReviewInsightTargetType? targetType;
  String? targetId;
  ReviewInsightFeedback? feedback;

  @override
  TaskEither<LucentFailure, ReviewInsightFeedback> submitInsightFeedback({
    required ReviewInsightTargetType targetType,
    required String targetId,
    required ReviewInsightFeedback feedback,
  }) {
    this.targetType = targetType;
    this.targetId = targetId;
    this.feedback = feedback;
    return TaskEither.right(feedback);
  }
}
