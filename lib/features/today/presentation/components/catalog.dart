import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/composition/composition.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/core/widgets/auth/required_dialog.dart';
import 'package:luminous/core/widgets/common/feedback/page_state.dart';
import 'package:luminous/features/today/presentation/providers/suggestion.dart';
import 'package:luminous/features/today/presentation/providers/surface.dart';
import 'package:luminous/features/today/presentation/widgets/sections/observation.dart';
import 'package:luminous/features/today/presentation/widgets/sections/quick_actions.dart';
import 'package:luminous/features/today/presentation/widgets/sections/suggestion.dart';
import 'package:luminous/features/today/presentation/widgets/sections/summary.dart';
import 'package:luminous/features/today/presentation/widgets/shared/view_models.dart';
import 'package:luminous/features/today/presentation/widgets/views/health_event_section.dart';
import 'package:luminous/shared/domain/composition/ids.dart';
import 'package:material_ui/material_ui.dart';

/// Components of the `today` surface.
///
/// Each one is an adapter around an existing section widget: the section keeps
/// its implementation, the adapter owns the id, the visibility decision and the
/// "nothing to show right now" answer. Ids are `<domain>.<view>` and never
/// mention `today` — the same component must be mountable on another surface
/// later (`summary.metrics` on the review surface, for instance).
///
/// `build` returning `null` means "skip me and my spacing"; this is what removes
/// the `SizedBox.shrink()` placeholders the hand-written page needed.
const todayPreviewBannerId = authPreviewBannerId;
const todayGreetingId = ComponentId('daily.greeting');
const todayPrimarySuggestionId = ComponentId('suggestion.primary');
const todaySecondarySuggestionsId = ComponentId('suggestion.secondary');
const todaySummaryId = ComponentId('summary.metrics');
const todayHealthEventId = ComponentId('health_event.active');
const todayObservationId = ComponentId('observation.metrics');
const todayQuickActionsId = ComponentId('quick_action.strip');

/// Surface definition: what `today` may host and what it shows by default.
///
/// The default layout is the pre-composition section order, so P0 is a pure
/// refactor — a user who never edits anything sees the same page.
const todaySurfaceDefinition = SurfaceDefinition(
  surface: SurfaceId.today,
  owned: [
    todayPreviewBannerId,
    todayGreetingId,
    todayPrimarySuggestionId,
    todaySecondarySuggestionsId,
    todaySummaryId,
    todayHealthEventId,
    todayObservationId,
    todayQuickActionsId,
    // 健康扩展组件：用药库存可从今日页按需挂载，不改变默认布局。
    drugBlisterStripId,
    drugStockCardId,
  ],
  defaultLayout: SurfaceLayout(
    placements: [
      ComponentPlacement(id: todayPreviewBannerId, size: ComponentSize.compact),
      // Desktop lays the surface out in two columns, and `regular` spans both
      // of them — so only `compact` cards actually sit side by side. Every card
      // except the banner (a full-width notice) and the quick-actions strip
      // (a full-width button row) is compact so the surface pairs them up.
      ComponentPlacement(id: todayGreetingId, size: ComponentSize.compact),
      ComponentPlacement(
        id: todayPrimarySuggestionId,
        size: ComponentSize.compact,
      ),
      ComponentPlacement(
        id: todaySecondarySuggestionsId,
        size: ComponentSize.compact,
      ),
      ComponentPlacement(id: todaySummaryId, size: ComponentSize.compact),
      ComponentPlacement(id: todayHealthEventId, size: ComponentSize.compact),
      ComponentPlacement(id: todayObservationId, size: ComponentSize.compact),
      ComponentPlacement(id: todayQuickActionsId, size: ComponentSize.compact),
    ],
  ),
);

/// Registers every `today` component into [registry].
///
/// [registerCore] corresponds to the builtin plugin `luminous.today-core`.
void registerTodayComponents(
  ComponentRegistry registry, {
  bool registerCore = true,
}) {
  if (!registerCore) return;
  registry.registerDescriptor(const _PreviewBannerComponent());
  registry.registerDescriptor(const _GreetingComponent());
  registry.registerDescriptor(const _PrimarySuggestionComponent());
  registry.registerDescriptor(const _SecondarySuggestionsComponent());
  registry.registerDescriptor(const _SummaryComponent());
  registry.registerDescriptor(const _HealthEventComponent());
  registry.registerDescriptor(const _ObservationComponent());
  registry.registerDescriptor(const _QuickActionsComponent());
}

class _PreviewBannerComponent extends ComponentDescriptor<NoComponentConfig> {
  const _PreviewBannerComponent();

  @override
  ComponentId get id => todayPreviewBannerId;

  @override
  Set<ComponentSize> get supportedSizes => {
    // 预览横幅是最长的一条文案，但它同样只在半列里渲染：桌面双列的规则是
    // 「除整行结构性区域外，所有卡片等宽」。放开尺寸而不是锁死 `wide`，
    // 否则默认布局索求 `compact` 时会被 `_spanOf` 回退成满宽。
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) {
    if (!ref.watch(todaySurfacePreviewProvider)) return null;
    final l10n = context.l10n;
    return SignInHintBanner(
      message: l10n.todayPreviewBannerMessage,
      onSignIn: () => requestSignIn(context),
    );
  }
}

class _GreetingComponent extends ComponentDescriptor<NoComponentConfig> {
  const _GreetingComponent();

  @override
  ComponentId get id => todayGreetingId;

  @override
  Set<ComponentSize> get supportedSizes => {
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) {
    final l10n = context.l10n;
    final dashboard = ref.watch(todaySurfaceDashboardProvider).dataOrNull;
    // 无数据时（首帧加载或加载失败）问候语没有可用的时间段信息，
    // 交给页面级的骨架/降级视图，组件自身不出内容。
    if (dashboard == null) return null;
    return Text(
      greetingSubtitle(l10n, dashboard),
      style: context.theme.typography.body.sm.copyWith(
        color: SemanticColor.neutral.solid(context),
      ),
    );
  }
}

class _PrimarySuggestionComponent
    extends ComponentDescriptor<NoComponentConfig> {
  const _PrimarySuggestionComponent();

  @override
  ComponentId get id => todayPrimarySuggestionId;

  @override
  Set<ComponentSize> get supportedSizes => {
    // `compact` 是 daily 默认布局索要的尺寸，也是这张卡在桌面上与
    // `summary.metrics` 并排的前提。缺了它不会「保持原样」——`_spanOf` 会
    // 回退到组件支持的**最小**尺寸，于是这张卡静默取 `regular`，
    // 在双列网格里跨满两列、占掉整行。
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) {
    return const TodayPrimarySuggestionSection();
  }
}

class _SecondarySuggestionsComponent
    extends ComponentDescriptor<NoComponentConfig> {
  const _SecondarySuggestionsComponent();

  @override
  ComponentId get id => todaySecondarySuggestionsId;

  @override
  Set<ComponentSize> get supportedSizes => {
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) {
    // 这里判断的只是「这张卡是否值得占位」，不是「有没有数据」：
    //   data  → 真没有次要建议才移除该组件；
    //   loading / error → 保留占位，因为卡片内部已经自带骨架与错误态
    //   （SecondarySuggestionErrorState）。若在这里因 error 返回 null，
    //   用户会看不到失败提示，失败就被伪装成「本次没有次要建议」。
    final hasCards = ref
        .watch(todaySuggestionProvider)
        .when(
          data: TodaySecondarySuggestionsSection.hasCards,
          loading: () => true,
          error: (_, _) => true,
        );
    if (!hasCards) return null;
    return const TodaySecondarySuggestionsSection(
      key: Key('today-secondary-suggestions-card'),
    );
  }
}

class _SummaryComponent extends ComponentDescriptor<NoComponentConfig> {
  const _SummaryComponent();

  @override
  ComponentId get id => todaySummaryId;

  @override
  Set<ComponentSize> get supportedSizes => {
    // 与 `suggestion.primary` 同一个问题：默认布局要 `compact`，
    // 缺它会回退成 `regular`（双列下跨满整行）。
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) {
    return const TodaySummarySection();
  }
}

class _HealthEventComponent extends ComponentDescriptor<NoComponentConfig> {
  const _HealthEventComponent();

  @override
  ComponentId get id => todayHealthEventId;

  @override
  Set<ComponentSize> get supportedSizes => {
    // 同 `suggestion.primary`：默认布局要 `compact`，缺则回退 `regular` 占满整行。
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) {
    // Preview mode has no protected data, so the card would only render its
    // empty state; skipping it also removes its spacing.
    if (ref.watch(todaySurfacePreviewProvider)) return null;
    return const HealthEventSection();
  }
}

class _ObservationComponent extends ComponentDescriptor<NoComponentConfig> {
  const _ObservationComponent();

  @override
  ComponentId get id => todayObservationId;

  @override
  Set<ComponentSize> get supportedSizes => {
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) {
    return const TodayObservationSection();
  }
}

class _QuickActionsComponent extends ComponentDescriptor<NoComponentConfig> {
  const _QuickActionsComponent();

  @override
  ComponentId get id => todayQuickActionsId;

  @override
  Set<ComponentSize> get supportedSizes => {
    // 快捷操作是一列按钮，半列宽度下仍能完整排布（内部是纵向 `Column`），
    // 不需要独占整行。
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) {
    return const TodayQuickActionsSection();
  }
}
