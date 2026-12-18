import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/review/domain/entities/dashboard.dart';
import 'package:luminous/features/review/presentation/providers/data_access.dart';
import 'package:luminous/features/review/presentation/widgets/sections/overview/noteworthy.dart';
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

  late AppLocalizations l10n;

  setUp(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('zh'));
  });

  Future<void> pumpNoteworthy(
    WidgetTester tester, {
    required List<ReviewFinding> findings,
    String startDate = '2026-08-01',
    String endDate = '2026-08-07',
    ReviewDashboardRange? range,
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
          home: Scaffold(
            body: SingleChildScrollView(
              child: ReviewNoteworthySection(
                findings: findings,
                l10n: l10n,
                startDate: startDate,
                endDate: endDate,
                range: range,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  ReviewFinding finding({
    ReviewInsightKind kind = ReviewInsightKind.sleep,
    String title = '咖啡因影响睡眠',
    String body = '下午摄入咖啡后睡眠时长下降',
  }) {
    return ReviewFinding(
      id: 'hydration_low',
      kind: kind,
      iconName: 'telescope',
      color: SemanticColor.warning,
      title: title,
      body: body,
      evidence: const [],
      feedback: null,
    );
  }

  testWidgets('no findings shows the abstain placeholder', (tester) async {
    await pumpNoteworthy(tester, findings: const []);

    expect(find.text('值得注意'), findsNothing);
    expect(find.text('无值得注意的变化'), findsOneWidget);
  });

  testWidgets('renders finding cards with title, body and window', (
    tester,
  ) async {
    await pumpNoteworthy(tester, findings: [finding()]);

    expect(find.text('值得注意'), findsOneWidget);
    expect(find.text('咖啡因影响睡眠'), findsOneWidget);
    expect(find.text('下午摄入咖啡后睡眠时长下降'), findsOneWidget);
    // The window is localized rather than echoing the server's ISO strings.
    expect(find.text('8月1日 → 8月7日'), findsOneWidget);
    expect(find.text('无值得注意的变化'), findsNothing);
  });

  testWidgets('prefixes the window with the selected range label', (
    tester,
  ) async {
    await pumpNoteworthy(
      tester,
      findings: [finding()],
      range: ReviewDashboardRange.last7Days,
    );

    // The semantic label saves the user from converting start/end dates.
    expect(find.text('近 7 天 · 8月1日 → 8月7日'), findsOneWidget);
  });

  testWidgets('omits the range label for a custom window', (tester) async {
    await pumpNoteworthy(
      tester,
      findings: [finding()],
      range: ReviewDashboardRange.custom,
    );

    expect(find.text('8月1日 → 8月7日'), findsOneWidget);
  });

  testWidgets('reads an ISO window bound as a date literal, not an instant', (
    tester,
  ) async {
    // 服务端约定为当地日期字面量;若按 instant 解析,UTC 之后的时区会把
    // 8月17日渲染成 8月16日(或反之),卡片日期与数据窗口对不上。
    await pumpNoteworthy(
      tester,
      findings: [finding()],
      startDate: '2026-08-17T00:00:00.000Z',
      endDate: '2026-08-23T00:00:00.000Z',
    );

    expect(find.text('8月17日 → 8月23日'), findsOneWidget);
  });

  testWidgets('echoes an unparseable window bound instead of dropping it', (
    tester,
  ) async {
    await pumpNoteworthy(
      tester,
      findings: [finding()],
      startDate: '----.--.--',
      endDate: 'not-a-date',
    );

    expect(find.text('----.--.-- → not-a-date'), findsOneWidget);
  });

  testWidgets('limits to two cards and aggregates title/body for mixed set', (
    tester,
  ) async {
    await pumpNoteworthy(
      tester,
      findings: [
        finding(title: '咖啡因影响睡眠', body: '下午咖啡后睡眠时长下降'),
        finding(
          kind: ReviewInsightKind.hydration,
          title: '饮水提升',
          body: '最近饮水记录趋于稳定',
        ),
        finding(
          kind: ReviewInsightKind.medication,
          title: '用药稳定',
          body: '连续按时用药',
        ),
      ],
    );

    // 只展示前两张。
    expect(find.text('咖啡因影响睡眠'), findsOneWidget);
    expect(find.text('饮水提升'), findsOneWidget);
    expect(find.text('用药稳定'), findsNothing);
  });

  testWidgets('expands evidence and submits useful feedback', (tester) async {
    final repository = _RecordingFeedbackRepository();
    final withEvidence = finding().copyWith(
      evidence: const [
        ReviewEvidenceRef(
          kind: ReviewDataKind.water,
          date: '2026-08-02',
          recordId: 'rec-water-1',
        ),
      ],
    );

    await pumpNoteworthy(
      tester,
      findings: [withEvidence],
      overrides: [
        reviewDashboardRepositoryProvider.overrideWithValue(repository),
      ],
    );

    expect(find.textContaining('来自记录'), findsNothing);
    await tester.tap(
      find.byKey(const Key('review-evidence-toggle-hydration_low')),
    );
    await tester.pump();
    expect(find.text('饮水 · 8月2日 · 来自记录'), findsOneWidget);

    await tester.tap(find.text('收起依据'));
    await tester.pump();
    expect(find.text('饮水 · 8月2日 · 来自记录'), findsNothing);

    await tester.tap(
      find.byKey(const Key('review-feedback-finding-hydration_low-useful')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(repository.targetType, ReviewInsightTargetType.finding);
    expect(repository.targetId, 'hydration_low');
    expect(repository.feedback, ReviewInsightFeedback.useful);
    await tester.pump(const Duration(seconds: 2));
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
