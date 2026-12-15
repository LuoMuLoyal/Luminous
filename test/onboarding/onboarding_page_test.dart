import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/app/composition/onboarding/onboarding_sync.dart';
import 'package:luminous/app/router.dart';
import 'package:luminous/core/network/config/pref_keys.dart';
import 'package:luminous/features/onboarding/data/repositories/local_onboarding.dart';
import 'package:luminous/features/onboarding/domain/repositories/onboarding.dart';
import 'package:luminous/features/onboarding/presentation/pages/onboarding.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/kv_test_store.dart';
import '../helpers/test_forui_app.dart';

class _TrackingOnboardingRepository implements OnboardingRepository {
  bool completed = false;
  int marked = 0;

  @override
  bool get isCompleted => completed;

  @override
  Future<void> markCompleted() async {
    marked++;
    completed = true;
  }
}

GoRouter _router() => GoRouter(
  initialLocation: Routes.onboarding,
  routes: [
    GoRoute(path: Routes.onboarding, builder: (_, _) => const OnboardingPage()),
    GoRoute(path: Routes.home, builder: (_, _) => const Text('home')),
  ],
);

void main() {
  test(
    'LocalOnboardingRepository reads and writes the completion flag',
    () async {
      final store = KvTestStore.install();
      addTearDown(KvTestStore.reset);
      final repo = LocalOnboardingRepository(store);

      expect(repo.isCompleted, isFalse);
      await repo.markCompleted();
      expect(repo.isCompleted, isTrue);
      expect(
        store.get<bool>(PrefKeys.onboardingCompleted, fallback: false),
        isTrue,
      );
    },
  );

  testWidgets('first launch starts at /onboarding', (tester) async {
    KvTestStore.install();
    addTearDown(KvTestStore.reset);
    final container = ProviderContainer(
      overrides: [
        onboardingRepositoryProvider.overrideWithValue(
          _TrackingOnboardingRepository(),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestForuiRouterApp(
          routerConfig: container.read(appRouterProvider),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      container.read(appRouterProvider).state.matchedLocation,
      Routes.onboarding,
    );
    expect(find.text('欢迎使用 Luminous'), findsOneWidget);
  });

  testWidgets('OnboardingPage shows the first page and can skip', (
    tester,
  ) async {
    KvTestStore.install();
    addTearDown(KvTestStore.reset);
    final repo = _TrackingOnboardingRepository();
    var synced = 0;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(repo),
          onboardingBackendSyncProvider.overrideWithValue(() async {
            synced++;
          }),
        ],
        child: TestForuiRouterApp(routerConfig: _router()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('欢迎使用 Luminous'), findsOneWidget);
    expect(find.text('跳过'), findsOneWidget);
    expect(find.text('下一步'), findsOneWidget);

    await tester.tap(find.text('跳过'));
    await tester.pumpAndSettle();

    expect(repo.isCompleted, isTrue);
    expect(repo.marked, 1);
    expect(synced, 1);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('OnboardingPage completes after the last page', (tester) async {
    KvTestStore.install();
    addTearDown(KvTestStore.reset);
    final repo = _TrackingOnboardingRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(repo),
          onboardingBackendSyncProvider.overrideWithValue(() async {}),
        ],
        child: TestForuiRouterApp(routerConfig: _router()),
      ),
    );
    await tester.pumpAndSettle();

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('下一步'));
      await tester.pumpAndSettle();
    }

    expect(find.text('开始使用'), findsOneWidget);
    await tester.tap(find.text('开始使用'));
    await tester.pumpAndSettle();

    expect(repo.marked, 1);
    expect(find.text('home'), findsOneWidget);
  });
}
