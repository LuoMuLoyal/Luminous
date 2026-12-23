import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/app/auth_session_adapter.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/providers/channel.dart';
import 'package:luminous/core/widgets/common/state_views.dart';
import 'package:luminous/features/auth/domain/entities/session.dart';
import 'package:luminous/features/record/domain/entities/dashboard.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/domain/entities/trend_aggregate.dart';
import 'package:luminous/features/record/presentation/providers/dashboard.dart';
import 'package:luminous/features/record/presentation/providers/mini_trend.dart';
import 'package:luminous/features/record/presentation/widgets/sections/detail/timeline_section.dart';
import 'package:luminous/features/record/presentation/widgets/sections/mini_trend/panel.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:luminous/shared/domain/failure.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../helpers/test_forui_app.dart';

void main() {
  testWidgets(
    'default collapsed summary expands to chart without bridging gaps',
    (tester) async {
      final l10n = await AppLocalizations.delegate.load(const Locale('zh'));
      await _pumpPanel(tester, report: _reportWithData());

      expect(find.byKey(const Key('mini-trend-card')), findsOneWidget);
      expect(find.byKey(const Key('mini-trend-toggle')), findsOneWidget);
      expect(find.byKey(const Key('mini-trend-kind-water')), findsNothing);
      expect(find.byType(LineChart), findsNothing);
      expect(
        find.textContaining(l10n.recordMiniTrendCoverage(4, 7)),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('mini-trend-toggle')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('mini-trend-kind-water')), findsOneWidget);
      expect(find.byKey(const Key('mini-trend-kind-symptom')), findsOneWidget);
      final chart = tester.widget<LineChart>(find.byType(LineChart));
      expect(chart.data.lineBarsData, hasLength(2));

      await tester.tap(find.byKey(const Key('mini-trend-kind-symptom')));
      await tester.pumpAndSettle();
      expect(find.byType(LineChart), findsNothing);
      expect(
        find.textContaining(l10n.recordMiniTrendInsufficientHint(1)),
        findsOneWidget,
      );
    },
  );

  testWidgets('period switch keeps content visible and updates period state', (
    tester,
  ) async {
    await _pumpPanel(tester, report: _reportWithData());
    await tester.tap(find.byKey(const Key('mini-trend-toggle')));
    await tester.pumpAndSettle();
    expect(find.byType(LineChart), findsOneWidget);

    await tester.tap(find.byKey(const Key('mini-trend-period-month')));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(MiniTrendPanel)),
    );
    expect(container.read(recordTrendPeriodProvider), RecordTrendPeriod.month);
    expect(find.byType(LineChart), findsOneWidget);
    expect(find.byType(InlineSkeletonBlock), findsNothing);
  });

  testWidgets('view all records selects the category filter', (tester) async {
    await _pumpPanel(tester, report: _reportWithData());
    await tester.tap(find.byKey(const Key('mini-trend-toggle')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('mini-trend-view-all')));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(MiniTrendPanel)),
    );
    expect(container.read(selectedRecordFilterProvider), RecordEntryType.water);
  });

  testWidgets('all-insufficient report shows guidance and log action', (
    tester,
  ) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));
    await _pumpPanel(
      tester,
      report: _reportWithData(
        waterValues: const [null, null, null, null, null, null, null],
        symptomValues: const [null, null, null, null, null, null, 1],
      ),
    );

    expect(find.byKey(const Key('mini-trend-log')), findsOneWidget);
    expect(find.byKey(const Key('mini-trend-toggle')), findsNothing);
    expect(
      find.textContaining(l10n.recordMiniTrendInsufficientHint(1)),
      findsWidgets,
    );
    expect(find.byType(LineChart), findsNothing);
  });

  testWidgets('error state offers retry that reloads provider', (tester) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));
    var attempts = 0;
    await _pumpPanel(
      tester,
      builder: (ref) {
        attempts += 1;
        throw LucentFailureException(
          LucentFailure.network(
            message: 'offline',
            networkErrorCode: NetworkErrorCode.connectionError,
          ),
        );
      },
    );

    expect(find.byKey(const Key('mini-trend-retry')), findsOneWidget);
    expect(find.text(l10n.recordMiniTrendLoadError), findsOneWidget);
    final first = attempts;
    await tester.tap(find.byKey(const Key('mini-trend-retry')));
    await tester.pumpAndSettle();
    expect(attempts, greaterThan(first));
  });

  testWidgets('expanded chart fits narrow screen at large text scale', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 720);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });
    await _pumpPanel(tester, report: _reportWithData(), textScale: 1.3);

    await tester.tap(find.byKey(const Key('mini-trend-toggle')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(LineChart), findsOneWidget);
    expect(find.byKey(const Key('mini-trend-period-week')), findsOneWidget);
    expect(find.text('1000'), findsOneWidget);

    final card = tester.getRect(find.byKey(const Key('mini-trend-card')));
    final symptom = tester.getRect(
      find.byKey(const Key('mini-trend-kind-symptom')),
    );
    expect(symptom.left, closeTo(card.left + Spacing.xl, 0.5));
    expect(symptom.right, lessThanOrEqualTo(card.right));
    expect(symptom.width, greaterThan(80));

    final mean = tester.getRect(find.textContaining('日均'));
    expect(mean.right, closeTo(card.right - Spacing.xl, 0.5));
    final title = tester.getRect(find.textContaining('·'));
    final topTick = tester.getRect(find.text('1000'));
    expect(topTick.top, greaterThanOrEqualTo(title.bottom));
  });

  testWidgets('signed-out preview hides the card without requesting trends', (
    tester,
  ) async {
    var attempts = 0;
    await _pumpPanel(
      tester,
      signedIn: false,
      builder: (ref) {
        attempts += 1;
        return Future.value(_reportWithData());
      },
    );

    expect(find.byKey(const Key('mini-trend-card')), findsNothing);
    expect(attempts, 0);
  });
}

Future<void> _pumpPanel(
  WidgetTester tester, {
  RecordTrendReport? report,
  Future<RecordTrendReport> Function(Ref ref)? builder,
  bool signedIn = true,
  double textScale = 1.0,
}) async {
  final override = builder ?? (Ref ref) async => report ?? _reportWithData();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authSessionProvider.overrideWith(
          signedIn
              ? _SignedInAuthSessionNotifier.new
              : _SignedOutAuthSessionNotifier.new,
        ),
        miniTrendProvider.overrideWith(override),
      ],
      child: TestForuiApp(
        textScale: textScale,
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(Spacing.md),
            child: Column(
              children: [
                const MiniTrendPanel(),
                KeyedSubtree(
                  key: recordTimelineScrollAnchor,
                  child: const SizedBox(height: 400),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

RecordTrendReport _reportWithData({
  List<double?> waterValues = const [250, 500, null, null, 600, 100, null],
  List<double?> symptomValues = const [null, null, null, null, null, null, 1],
}) {
  final start = DateTime(2026, 7, 1);
  final water = _aggregate(DailyRecordKind.water, start, waterValues);
  final symptom = _aggregate(DailyRecordKind.symptom, start, symptomValues);
  return RecordTrendReport(
    period: RecordTrendPeriod.week,
    windowStart: start,
    windowEnd: DateTime(2026, 7, 7),
    previousWindowStart: DateTime(2026, 6, 24),
    previousWindowEnd: DateTime(2026, 6, 30),
    aggregates: [symptom, water],
  );
}

RecordTrendAggregate _aggregate(
  DailyRecordKind kind,
  DateTime start,
  List<double?> values,
) {
  final points = <RecordDailyPoint>[
    for (var index = 0; index < values.length; index++)
      RecordDailyPoint(
        date: DateTime(start.year, start.month, start.day + index),
        recorded: values[index] != null,
        value: values[index],
      ),
  ];
  final valued = values.whereType<double>().toList(growable: false);
  final mean = valued.isEmpty
      ? null
      : valued.reduce((a, b) => a + b) / valued.length;
  return RecordTrendAggregate(
    kind: kind,
    points: points,
    recordedDays: points.where((point) => point.recorded).length,
    mean: mean,
    previousMean: mean,
    delta: kind == DailyRecordKind.water ? 50 : null,
  );
}

class _SignedInAuthSessionNotifier extends AuthSessionNotifier {
  @override
  AuthSessionState build() => AuthSessionState(
    isAuthenticated: true,
    isLoading: false,
    user: AuthUser(
      id: 'user-1',
      email: 'user@example.com',
      nickname: 'Lumi',
      avatar: null,
      emailVerifiedAt: DateTime.parse('2026-01-01T00:00:00Z'),
      createdAt: DateTime.parse('2026-01-01T00:00:00Z'),
      updatedAt: DateTime.parse('2026-01-02T00:00:00Z'),
    ),
  );
}

class _SignedOutAuthSessionNotifier extends AuthSessionNotifier {
  @override
  AuthSessionState build() => const AuthSessionState();
}
