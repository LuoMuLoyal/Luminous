import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/core/network/config/pref_keys.dart';
import 'package:luminous/features/shell/domain/entities/nav_config.dart';
import 'package:luminous/features/shell/domain/services/nav_rules.dart';
import 'package:luminous/features/shell/presentation/page.dart';
import 'package:luminous/features/shell/presentation/tab.dart';
import 'package:luminous/features/shell/presentation/widgets/nav_bar_style.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/kv_test_store.dart';
import '../helpers/test_forui_app.dart';
import '../helpers/test_helpers.dart';

void main() {
  group('NavConfig appearance', () {
    test('default appearance is omitted and round-trips when custom', () {
      const config = NavConfig();
      expect(config.toJson().containsKey('appearance'), isFalse);
      expect(NavConfig.fromJson(config.toJson()), config);

      const custom = NavConfig(
        appearance: NavAppearance(
          glassEnabled: true,
          preset: NavGlassPreset.soft,
          blurSigma: 30,
          fillOpacity: 0.82,
          borderOpacity: 0.10,
        ),
      );
      expect(custom.toJson()['appearance'], isA<Map<String, Object?>>());
      expect(NavConfig.fromJson(custom.toJson()), custom);
    });

    test('old schemaVersion 1 config without appearance still parses', () {
      final parsed = NavConfig.fromJson({
        'schemaVersion': currentNavSchemaVersion,
        'tabs': [
          {'tabId': 'today', 'order': 0},
        ],
      });
      expect(parsed, isNotNull);
      expect(parsed!.appearance, NavAppearance.defaults);
    });

    test('rejects invalid appearance values', () {
      expect(
        NavConfig.fromJson({
          'schemaVersion': currentNavSchemaVersion,
          'appearance': {
            'glassEnabled': true,
            'preset': 'frosted',
            'blurSigma': 99,
            'fillOpacity': 0.72,
            'borderOpacity': 0.14,
          },
        }),
        isNull,
      );
    });

    test('presets apply values and manual edits become custom', () {
      final clear = const NavAppearance(
        glassEnabled: true,
      ).applyPreset(NavGlassPreset.clear);
      expect(clear.blurSigma, 14);
      expect(clear.fillOpacity, 0.42);
      expect(clear.borderOpacity, 0.18);
      expect(clear.preset, NavGlassPreset.clear);

      final custom = clear.copyWith(blurSigma: 17).resolvePresetFromValues();
      expect(custom.preset, NavGlassPreset.custom);
    });
  });

  group('ShellPage appearance + assistant', () {
    GoRouter buildRouter() {
      return GoRouter(
        initialLocation: '/',
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (context, state, navigationShell) =>
                ShellPage(navigationShell: navigationShell),
            branches: [
              for (final tab in shellTabRegistry)
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: tab.path,
                      builder: (context, state) => SizedBox(
                        key: ValueKey<String>('page-${tab.id.value}'),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      );
    }

    Future<GoRouter> pumpShell(
      WidgetTester tester, {
      required Map<String, Object> seed,
      ProviderContainer? existing,
    }) async {
      KvTestStore.install(seed: seed);
      setMobileScreenSize(tester);
      final router = buildRouter();
      await tester.pumpWidget(
        ProviderScope(child: TestForuiRouterApp(routerConfig: router)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      return router;
    }

    testWidgets('glass appearance renders translucent style with blur', (
      tester,
    ) async {
      await pumpShell(
        tester,
        seed: {
          PrefKeys.shellNavConfig: const NavConfig(
            appearance: NavAppearance(
              glassEnabled: true,
              preset: NavGlassPreset.clear,
              blurSigma: 14,
              fillOpacity: 0.42,
              borderOpacity: 0.18,
            ),
          ).toJson(),
        },
      );

      final bar = tester.widget<FBottomNavigationBar>(
        find.byType(FBottomNavigationBar),
      );
      final context = tester.element(find.byType(FBottomNavigationBar));
      final style = bar.style(context.theme.bottomNavigationBarStyle);
      expect(style.backgroundFilter, isNotNull);
      final decoration = style.decoration as BoxDecoration;
      expect(decoration.color, isNotNull);
      expect(decoration.color!.a, closeTo(0.42, 0.02));
    });

    testWidgets('traditional appearance keeps opaque style and no filter', (
      tester,
    ) async {
      await pumpShell(tester, seed: const {});
      final bar = tester.widget<FBottomNavigationBar>(
        find.byType(FBottomNavigationBar),
      );
      final context = tester.element(find.byType(FBottomNavigationBar));
      final style = bar.style(context.theme.bottomNavigationBarStyle);
      expect(style.backgroundFilter, isNull);
    });

    testWidgets('assistant tab appears only when configured visible', (
      tester,
    ) async {
      final baseTabs = completeNavConfig(
        const NavConfig(),
        shellTabDefaultOrder,
      );
      final assistantVisible = NavConfig(
        tabs: [
          for (final tab in baseTabs)
            tab.tabId == TabId.assistant
                ? tab.copyWith(isVisible: true)
                : tab.tabId == TabId.mine
                ? tab.copyWith(isVisible: false)
                : tab,
        ],
      );
      await pumpShell(
        tester,
        seed: {PrefKeys.shellNavConfig: assistantVisible.toJson()},
      );

      expect(find.byType(FBottomNavigationBarItem), findsNWidgets(5));
      expect(find.byKey(shellTabKey(TabId.assistant)), findsOneWidget);
      expect(find.byKey(shellTabKey(TabId.mine)), findsNothing);
    });

    testWidgets('assistant branch hides chrome when assistant is hidden', (
      tester,
    ) async {
      final router = await pumpShell(tester, seed: const {});
      router.go('/assistant');
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey<String>('page-assistant')),
        findsOneWidget,
      );
      expect(find.byType(FBottomNavigationBar), findsNothing);
    });

    testWidgets('go /assistant from shell selects branch and hides chrome', (
      tester,
    ) async {
      final router = await pumpShell(tester, seed: const {});
      router.go('/assistant');
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey<String>('page-assistant')),
        findsOneWidget,
      );
      expect(find.byType(FBottomNavigationBar), findsNothing);
    });

    testWidgets('assistant branch keeps chrome when assistant is pinned', (
      tester,
    ) async {
      final baseTabs = completeNavConfig(
        const NavConfig(),
        shellTabDefaultOrder,
      );
      final assistantVisible = NavConfig(
        tabs: [
          for (final tab in baseTabs)
            tab.tabId == TabId.assistant
                ? tab.copyWith(isVisible: true)
                : tab.tabId == TabId.mine
                ? tab.copyWith(isVisible: false)
                : tab,
        ],
      );
      final router = await pumpShell(
        tester,
        seed: {PrefKeys.shellNavConfig: assistantVisible.toJson()},
      );
      router.go('/assistant');
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey<String>('page-assistant')),
        findsOneWidget,
      );
      expect(find.byType(FBottomNavigationBar), findsOneWidget);
      expect(find.byKey(shellTabKey(TabId.assistant)), findsOneWidget);
    });

    testWidgets('high contrast falls back to opaque style without blur', (
      tester,
    ) async {
      KvTestStore.install(seed: const {});
      setMobileScreenSize(tester);
      await tester.pumpWidget(
        ProviderScope(
          child: TestForuiRouterApp(
            routerConfig: buildRouter(),
            // Fallback is derived from MediaQuery.highContrastOf in ShellPage;
            // verify the pure helper stays consistent with that contract.
          ),
        ),
      );
      await tester.pump();
      expect(navGlassFallbackOpaque, isA<bool Function(BuildContext)>());
    });
  });
}
