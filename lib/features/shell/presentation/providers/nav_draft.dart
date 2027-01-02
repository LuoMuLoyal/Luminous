import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/features/shell/domain/entities/nav_config.dart';
import 'package:luminous/features/shell/domain/services/nav_rules.dart';
import 'package:luminous/features/shell/presentation/providers/active_tabs.dart';
import 'package:luminous/features/shell/presentation/providers/nav_config.dart';
import 'package:luminous/features/shell/presentation/tab.dart';

/// 编排页的**草稿**：编辑 → 校验 → 提交 / 丢弃。
///
/// 与已保存配置分开的理由和组件编排页一致：「取消」要能一键回到进来时的状态，
/// 而每次改动立即写 KV 会让取消变成「再写一次」——两次写之间进程被杀，用户就
/// 回不到原样了。草稿只活在内存里，退出即丢。
///
/// 校验是**逐次生效**的：非法编辑被拒绝并返回 `NavRuleViolation`，草稿保持原样。
/// 这样用户拖出第 6 个可见 tab 时立刻看到提示，而不是在点「完成」时才发现，
/// 那时他已经不记得是哪一步坏的。
class NavDraftController extends Notifier<NavConfig?> {
  /// null = 草稿未开始（页面还没进，或者已经提交/丢弃）。
  @override
  NavConfig? build() => null;

  /// 进入编排页：以当前已保存配置为起点。
  ///
  /// 起始值用 `completeNavConfig` 补全过的配置——直接拿 `NavConfig` 会让
  /// 「配置里只存了 3 项」的用户一进来就看到 3 行，点完成才补回来，中间那几行
  /// 凭空出现显得像 bug。
  void begin() {
    final saved = ref.read(navConfigProvider);
    final definitions = ref.read(activeTabRegistryProvider);
    final completed = completeNavConfig(
      saved,
      [for (final tab in definitions) tab.id],
      defaultHidden: {
        for (final tab in definitions)
          if (!tab.defaultVisible) tab.id,
      },
    );
    state = saved.copyWith(tabs: completed);
  }

  /// 丢弃草稿。
  void discard() => state = null;

  /// 提交草稿；被拒绝时返回原因，草稿与已保存配置都不变。
  NavResolution commit() {
    final draft = state;
    if (draft == null) {
      return NavResolution.accept(ref.read(navConfigProvider));
    }
    final resolution = ref.read(navConfigProvider.notifier).commit(draft);
    if (resolution.isAccepted) state = null;
    return resolution;
  }

  /// 恢复默认并结束草稿（只重置草稿，保存由页面统一提交）。
  Future<void> restoreDefaults() async {
    final definitions = ref.read(activeTabRegistryProvider);
    state = const NavConfig().copyWith(
      tabs: completeNavConfig(
        const NavConfig(),
        [for (final tab in definitions) tab.id],
        defaultHidden: {
          for (final tab in definitions)
            if (!tab.defaultVisible) tab.id,
        },
      ),
    );
  }

  /// 把 [tabId] 在当前分区内移动 [delta] 位（负数上移）。
  ///
  /// 越界移动是**无操作**而不是拒绝：用户在第一项上点「上移」不该看到错误提示，
  /// 那是按钮可用性该处理的事。
  NavResolution move(TabId tabId, int delta) {
    final tabs = state?.tabs;
    if (tabs == null) {
      return NavResolution.accept(ref.read(navConfigProvider));
    }
    final source = tabs.where((t) => t.tabId == tabId).firstOrNull;
    if (source == null) return NavResolution.accept(state!);
    final section = tabs.where((t) => t.isVisible == source.isVisible).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    final from = section.indexWhere((t) => t.tabId == tabId);
    final to = from + delta;
    if (from < 0 || to < 0 || to >= section.length) {
      return NavResolution.accept(state!);
    }
    return moveTab(tabId, toVisible: source.isVisible, toIndex: to);
  }

  /// 移动一个 tab 到显示区/隐藏区的 [toIndex]。
  ///
  /// 移入已满 5 个的显示区时，原可见区末尾 tab 自动移入隐藏区顶部。
  NavResolution moveTab(
    TabId tabId, {
    required bool toVisible,
    required int toIndex,
  }) {
    final current = state;
    if (current == null || current.tabs == null) {
      return NavResolution.accept(ref.read(navConfigProvider));
    }
    final tabs = current.tabs!;
    final source = tabs.where((t) => t.tabId == tabId).firstOrNull;
    if (source == null) return NavResolution.accept(current);

    final visible = tabs.where((t) => t.isVisible).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    final hidden = tabs.where((t) => !t.isVisible).toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    if (source.isVisible) {
      visible.removeWhere((t) => t.tabId == tabId);
    } else {
      hidden.removeWhere((t) => t.tabId == tabId);
    }

    if (toVisible) {
      // Full display section: evict the original bottom-most visible tab.
      if (visible.length >= maxVisibleTabs && visible.isNotEmpty) {
        final displaced = visible.removeLast();
        hidden.insert(0, displaced.copyWith(isVisible: false));
      }
      final index = toIndex.clamp(0, visible.length);
      visible.insert(index, source.copyWith(isVisible: true));
    } else {
      final index = toIndex.clamp(0, hidden.length);
      hidden.insert(index, source.copyWith(isVisible: false));
    }

    final reordered = [...visible, ...hidden];
    return _applyWithAppearance(current, [
      for (var i = 0; i < reordered.length; i++)
        TabPlacement(
          tabId: reordered[i].tabId,
          order: i,
          customLabel: reordered[i].customLabel,
          iconName: reordered[i].iconName,
          isVisible: reordered[i].isVisible,
        ),
    ]);
  }

  /// 更新外观；越界参数由 [NavAppearance.isValid] 拒绝并保持草稿不变。
  NavResolution setAppearance(NavAppearance appearance) {
    final current = state;
    if (current == null) {
      return NavResolution.accept(ref.read(navConfigProvider));
    }
    if (!appearance.isValid) {
      return NavResolution.reject(current, NavRuleViolation.invalidAppearance);
    }
    final next = current.copyWith(appearance: appearance);
    return _applyWithAppearance(current, current.tabs, next);
  }

  /// 设置自定义名称；`null` 表示回到 ARB 默认文案。
  NavResolution rename(TabId tabId, String? label) {
    final validation = validateTabLabel(label);
    if (!validation.isAccepted) {
      return NavResolution.reject(
        state ?? const NavConfig(),
        NavRuleViolation.invalidLabel,
      );
    }
    return _update(
      tabId,
      (tab) => validation.value == null
          ? tab.copyWith(clearCustomLabel: true)
          : tab.copyWith(customLabel: validation.value),
    );
  }

  /// 设置图标；`null` 表示回到注册表默认图标。
  NavResolution setIcon(TabId tabId, String? iconName) {
    if (iconName != null && !isKnownTabIcon(iconName)) {
      return NavResolution.reject(
        state ?? const NavConfig(),
        NavRuleViolation.unknownIcon,
      );
    }
    return _update(
      tabId,
      (tab) => iconName == null
          ? tab.copyWith(clearIconName: true)
          : tab.copyWith(iconName: iconName),
    );
  }

  /// 切换可见性。
  NavResolution setVisible(TabId tabId, bool isVisible) {
    final tabs = state?.tabs;
    if (tabs == null) {
      return NavResolution.accept(ref.read(navConfigProvider));
    }
    final next = [
      for (final tab in tabs)
        tab.tabId == tabId ? tab.copyWith(isVisible: isVisible) : tab,
    ];
    return _apply(next);
  }

  NavResolution _update(
    TabId tabId,
    TabPlacement Function(TabPlacement tab) update,
  ) {
    final tabs = state?.tabs;
    if (tabs == null) {
      return NavResolution.accept(ref.read(navConfigProvider));
    }
    return _apply([
      for (final tab in tabs) tab.tabId == tabId ? update(tab) : tab,
    ]);
  }

  /// 校验并落进草稿；被拒绝时草稿不变。
  NavResolution _apply(List<TabPlacement> tabs) {
    final current = state;
    if (current == null) {
      return NavResolution.accept(ref.read(navConfigProvider));
    }
    return _applyWithAppearance(current, tabs, current);
  }

  NavResolution _applyWithAppearance(
    NavConfig previous,
    List<TabPlacement>? tabs, [
    NavConfig? appearanceSource,
  ]) {
    final source = appearanceSource ?? previous;
    // order 必须在校验前归一：用户连续上移会把 order 撑成 0,-1,-2 之类，
    // 而规则只关心「可见几个、首页在不在」，不该被顺序数值卡住。
    final normalized = tabs == null
        ? null
        : [
            for (var i = 0; i < tabs.length; i++)
              TabPlacement(
                tabId: tabs[i].tabId,
                order: i,
                customLabel: tabs[i].customLabel,
                iconName: tabs[i].iconName,
                isVisible: tabs[i].isVisible,
              ),
          ];
    final candidate = NavConfig(
      tabs: normalized,
      appearance: source.appearance,
    );
    final resolution = validateNavConfig(
      candidate,
      knownTabIds: {
        for (final tab in ref.read(activeTabRegistryProvider)) tab.id,
      },
      isKnownIcon: isKnownTabIcon,
    );
    if (resolution.isAccepted) {
      state = candidate;
    } else {
      final fallback = NavResolution.reject(
        state ?? ref.read(navConfigProvider),
        resolution.rejection!,
      );
      return fallback;
    }
    return resolution;
  }
}

final navDraftProvider = NotifierProvider<NavDraftController, NavConfig?>(
  NavDraftController.new,
);

/// 草稿解析成的可渲染行；草稿未开始（null）时回退到已保存配置。
final navDraftRowsProvider = Provider<List<ResolvedTab>>((ref) {
  final draft = ref.watch(navDraftProvider);
  if (draft == null) return ref.watch(resolvedNavProvider);
  final definitions = ref.watch(activeTabRegistryProvider);
  return resolveTabs(
    completeNavConfig(
      draft,
      [for (final tab in definitions) tab.id],
      defaultHidden: {
        for (final tab in definitions)
          if (!tab.defaultVisible) tab.id,
      },
    ),
    definitions: definitions,
    styles: ref.watch(activeTabStylesProvider),
  );
});
