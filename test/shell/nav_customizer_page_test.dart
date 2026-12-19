import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/shell/domain/entities/nav_config.dart';
import 'package:luminous/features/shell/presentation/pages/nav_customizer.dart';
import 'package:luminous/features/shell/presentation/providers/nav_config.dart';
import 'package:luminous/features/shell/presentation/providers/nav_draft.dart';
import 'package:luminous/features/shell/presentation/tab.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/kv_test_store.dart';
import '../helpers/test_forui_app.dart';
import '../helpers/test_helpers.dart';

/// 编排页的交互契约：两段列表、行内编辑、保存/取消/恢复默认与外观区。
void main() {
  setUp(() {
    KvTestStore.install();
  });

  GoRouter buildRouter() {
    return GoRouter(
      initialLocation: '/customize/nav',
      routes: [
        GoRoute(
          path: '/customize/nav',
          builder: (context, state) => const NavCustomizerPage(),
        ),
        GoRoute(
          path: '/',
          builder: (context, state) => const SizedBox(key: Key('home-route')),
        ),
      ],
    );
  }

  Future<void> pumpPage(WidgetTester tester) async {
    setMobileScreenSize(tester);
    await tester.pumpWidget(
      ProviderScope(child: TestForuiRouterApp(routerConfig: buildRouter())),
    );
    await tester.pumpAndSettle();
  }

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(NavCustomizerPage)));

  Finder rowFor(String tabId) => find.byKey(ValueKey<String>('nav-row-$tabId'));

  testWidgets('renders visible and hidden sections with all tabs', (
    tester,
  ) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));
    await pumpPage(tester);

    expect(find.text(l10n.shellNavVisibleSection), findsOneWidget);
    expect(find.text(l10n.shellNavHiddenSection), findsOneWidget);
    expect(find.byKey(const Key('nav-drag-lists')), findsOneWidget);
    expect(find.byIcon(SemanticIcons.actionDragHandle), findsNWidgets(6));

    for (final tab in shellTabRegistry) {
      expect(rowFor(tab.id.value), findsOneWidget);
    }
    // 五个常规 tab 在显示区，assistant 默认在隐藏区。
    final todayY = tester.getTopLeft(rowFor('today')).dy;
    final mineY = tester.getTopLeft(rowFor('mine')).dy;
    final assistantY = tester.getTopLeft(rowFor('assistant')).dy;
    expect(todayY, lessThan(mineY));
    expect(mineY, lessThan(assistantY));
  });

  testWidgets(
    'visiting fills draft with default five visible + hidden assistant',
    (tester) async {
      await pumpPage(tester);
      final container = containerOf(tester);
      expect(container.read(navDraftProvider)!.tabs, hasLength(6));
      expect(
        container.read(navDraftRowsProvider).where((r) => r.isVisible).length,
        5,
      );
      expect(
        container
            .read(navDraftRowsProvider)
            .firstWhere((r) => r.id == TabId.assistant)
            .isVisible,
        isFalse,
      );
    },
  );

  testWidgets(
    'shows title, edited description and disabled save before edits',
    (tester) async {
      final l10n = await AppLocalizations.delegate.load(const Locale('zh'));
      await pumpPage(tester);

      expect(find.text(l10n.shellNavCustomizeTitle), findsWidgets);
      expect(find.text(l10n.shellNavCustomizeDescription), findsOneWidget);
      final save = tester.widget<FButton>(
        find.byKey(const Key('nav-customizer-save')),
      );
      expect(save.onPress, isNull);
    },
  );

  testWidgets('tapping name edits inline and save persists', (tester) async {
    await pumpPage(tester);
    final container = containerOf(tester);

    await tester.tap(find.byKey(const ValueKey<String>('nav-name-today')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('nav-name-field-today')),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const ValueKey<String>('nav-name-field-today')),
      '总结',
    );
    await tester.tap(find.byKey(const ValueKey<String>('nav-name-save-today')));
    await tester.pumpAndSettle();

    final draftToday = container
        .read(navDraftProvider)!
        .tabs!
        .firstWhere((t) => t.tabId == TabId.today);
    expect(draftToday.customLabel, '总结');
    expect(container.read(navConfigProvider).isDefault, isTrue);

    await tester.tap(find.byKey(const Key('nav-customizer-save')));
    await tester.pumpAndSettle();

    expect(
      container
          .read(navConfigProvider)
          .tabs!
          .firstWhere((t) => t.tabId == TabId.today)
          .customLabel,
      '总结',
    );
    expect(container.read(navDraftProvider), isNull);
    expect(find.byKey(const Key('home-route')), findsOneWidget);
  });

  testWidgets('rejects too-long name inline and keeps editing', (tester) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));
    await pumpPage(tester);

    await tester.tap(find.byKey(const ValueKey<String>('nav-name-today')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('nav-name-field-today')),
      'a' * 40,
    );
    await tester.tap(find.byKey(const ValueKey<String>('nav-name-save-today')));
    await tester.pumpAndSettle();

    expect(find.text(l10n.shellNavErrorTooLong(12)), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('nav-name-field-today')),
      findsOneWidget,
    );
  });

  testWidgets('clearing name resets to default label', (tester) async {
    await pumpPage(tester);
    final container = containerOf(tester);
    final notifier = container.read(navDraftProvider.notifier);
    notifier.rename(TabId.today, '自定义');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('nav-name-today')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('nav-name-field-today')),
      '   ',
    );
    await tester.pump();
    // Commit via FTextField onEditingComplete (test keyboard action).
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    final today = container
        .read(navDraftProvider)!
        .tabs!
        .firstWhere((t) => t.tabId == TabId.today);
    expect(today.customLabel, isNull);
  });

  testWidgets('tapping icon opens existing app icon picker', (tester) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));
    await pumpPage(tester);

    await tester.tap(find.byKey(const ValueKey<String>('nav-icon-today')));
    await tester.pumpAndSettle();

    expect(find.text(l10n.iconPickerSearchHint), findsOneWidget);
  });

  testWidgets('cancel with unsaved changes asks before discarding', (
    tester,
  ) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));
    await pumpPage(tester);
    final container = containerOf(tester);

    await tester.tap(find.byKey(const ValueKey<String>('nav-name-today')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('nav-name-field-today')),
      '总结',
    );
    await tester.tap(find.byKey(const ValueKey<String>('nav-name-save-today')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('nav-customizer-cancel')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.shellNavDiscardTitle), findsOneWidget);

    await tester.tap(find.text(l10n.shellNavContinueEditing));
    await tester.pumpAndSettle();
    expect(find.byType(NavCustomizerPage), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav-customizer-cancel')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.shellNavDiscardConfirm));
    await tester.pumpAndSettle();

    expect(container.read(navConfigProvider).isDefault, isTrue);
    expect(container.read(navDraftProvider), isNull);
    expect(find.byKey(const Key('home-route')), findsOneWidget);
  });

  testWidgets('dragging assistant from hidden to visible shows Today hint', (
    tester,
  ) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));
    await pumpPage(tester);
    final container = containerOf(tester);
    final assistantRect = tester.getRect(rowFor('assistant'));
    final handleCenter = Offset(
      assistantRect.right - 24,
      assistantRect.center.dy,
    );
    final todayRect = tester.getRect(rowFor('today'));

    final gesture = await tester.startGesture(handleCenter);
    await tester.pump(const Duration(milliseconds: 50));
    await gesture.moveTo(Offset(handleCenter.dx, todayRect.bottom - 4));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.up();
    await tester.pumpAndSettle();

    final draft = container.read(navDraftProvider)!;
    final assistant = draft.tabs!.firstWhere((t) => t.tabId == TabId.assistant);
    expect(assistant.isVisible, isTrue);
    expect(draft.tabs!.where((t) => t.isVisible).length, 5);
    expect(find.byKey(const Key('nav-assistant-hint')), findsOneWidget);
    expect(find.text(l10n.shellNavAssistantTodayHint), findsOneWidget);
  });

  testWidgets('assistant moved to visible shows Today shortcut hint', (
    tester,
  ) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));
    await pumpPage(tester);
    final container = containerOf(tester);

    final resolution = container
        .read(navDraftProvider.notifier)
        .moveTab(TabId.assistant, toVisible: true, toIndex: 1);
    expect(resolution.isAccepted, isTrue);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('nav-assistant-hint')), findsOneWidget);
    expect(find.text(l10n.shellNavAssistantTodayHint), findsOneWidget);
  });

  testWidgets('restore defaults only resets draft and requires Save', (
    tester,
  ) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));
    await pumpPage(tester);
    final container = containerOf(tester);
    container.read(navDraftProvider.notifier).rename(TabId.today, '总结');
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text(l10n.shellNavRestoreDefaults));
    await tester.tap(find.text(l10n.shellNavRestoreDefaults));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.shellNavResetConfirmAction).last);
    await tester.pumpAndSettle();

    expect(container.read(navConfigProvider).isDefault, isTrue);
    final today = container
        .read(navDraftProvider)!
        .tabs!
        .firstWhere((t) => t.tabId == TabId.today);
    expect(today.customLabel, isNull);
    expect(container.read(navDraftProvider), isNotNull);
  });

  testWidgets('dragging the handle reorders visible tabs', (tester) async {
    await pumpPage(tester);
    final container = containerOf(tester);
    final mineRect = tester.getRect(rowFor('mine'));
    // The drag handle is the overlay at the trailing edge of the row.
    final handleCenter = Offset(mineRect.right - 24, mineRect.center.dy);
    final todayRect = tester.getRect(rowFor('today'));

    final gesture = await tester.startGesture(handleCenter);
    await tester.pump(const Duration(milliseconds: 50));
    await gesture.moveTo(Offset(handleCenter.dx, todayRect.top + 4));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.up();
    await tester.pumpAndSettle();

    final visible =
        container
            .read(navDraftProvider)!
            .tabs!
            .where((t) => t.isVisible)
            .toList()
          ..sort((a, b) => a.order.compareTo(b.order));
    expect(visible.first.tabId, TabId.mine);
  });

  testWidgets('glass switch reveals presets and advanced sliders', (
    tester,
  ) async {
    await pumpPage(tester);
    final container = containerOf(tester);
    expect(find.byKey(const Key('nav-glass-preset-frosted')), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('nav-glass-switch')));
    await tester.tap(find.byKey(const Key('nav-glass-switch')));
    await tester.pumpAndSettle();

    expect(container.read(navDraftProvider)!.appearance.glassEnabled, isTrue);
    expect(find.byKey(const Key('nav-glass-preset-frosted')), findsOneWidget);
    expect(find.byKey(const Key('nav-glass-blur')), findsOneWidget);
    expect(find.byKey(const Key('nav-glass-fill')), findsOneWidget);
    expect(find.byKey(const Key('nav-glass-border')), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('nav-glass-preset-clear')),
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('nav-glass-preset-clear')),
    );
    await tester.pumpAndSettle();

    final appearance = container.read(navDraftProvider)!.appearance;
    expect(appearance.preset, NavGlassPreset.clear);
    expect(appearance.blurSigma, 14);
    expect(appearance.fillOpacity, 0.42);
    expect(appearance.borderOpacity, 0.18);
  });
}
