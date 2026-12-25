import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/composition/composition.dart';
import 'package:luminous/features/meds/presentation/widgets/sections/blister_section.dart';
import 'package:luminous/features/meds/presentation/widgets/sections/history_section.dart';
import 'package:luminous/features/meds/presentation/widgets/sections/medicine_card_section.dart';
import 'package:luminous/features/meds/presentation/widgets/sections/taper_section.dart';
import 'package:luminous/shared/domain/composition/ids.dart';

/// 把 meds 的每个组件注册进 [registry]。
///
/// [registerMedsKit] 对应官方内置导入组件包 `luminous.meds-kit`。
/// 为 false 时跳过对应描述符，布局里仍引用它们的条目会按未知 id 降级跳过。
void registerMedsComponents(
  ComponentRegistry registry, {
  bool registerMedsKit = true,
}) {
  if (!registerMedsKit) return;
  registry.registerDescriptor(const _BlisterStripComponent());
  registry.registerDescriptor(const _MedicineCardComponent());
  registry.registerDescriptor(const _TaperTimelineComponent());
  registry.registerDescriptor(const _DoseHistoryCalendarComponent());
}

class _BlisterStripComponent extends ComponentDescriptor<NoComponentConfig> {
  const _BlisterStripComponent();

  @override
  ComponentId get id => drugBlisterStripId;

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => {
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) => const BlisterStripSection();
}

class _MedicineCardComponent extends ComponentDescriptor<NoComponentConfig> {
  const _MedicineCardComponent();

  @override
  ComponentId get id => drugStockCardId;

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => {
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) => const MedicineCardSection();
}

class _TaperTimelineComponent extends ComponentDescriptor<NoComponentConfig> {
  const _TaperTimelineComponent();

  @override
  ComponentId get id => doseTaperTimelineId;

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => {
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) => const TaperTimelineSection();
}

class _DoseHistoryCalendarComponent
    extends ComponentDescriptor<NoComponentConfig> {
  const _DoseHistoryCalendarComponent();

  @override
  ComponentId get id => doseHistoryCalendarId;

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => {
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) => const DoseHistoryCalendarSection();
}
