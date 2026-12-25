import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/composition/composition.dart';
import 'package:luminous/features/cycle/presentation/widgets/sections/calendar_section.dart';
import 'package:luminous/features/cycle/presentation/widgets/sections/flow_picker_section.dart';
import 'package:luminous/features/cycle/presentation/widgets/sections/phase_cards_section.dart';
import 'package:luminous/features/cycle/presentation/widgets/sections/symptom_chips_section.dart';
import 'package:luminous/shared/domain/composition/ids.dart';

/// 把 cycle 的每个组件注册进 [registry]。
///
/// [registerCycleKit] 对应官方内置导入组件包 `luminous.cycle-kit`。
/// 为 false 时跳过对应描述符，布局里仍引用它们的条目会按未知 id 降级跳过。
void registerCycleComponents(
  ComponentRegistry registry, {
  bool registerCycleKit = true,
}) {
  if (!registerCycleKit) return;
  registry.registerDescriptor(const _CycleCalendarComponent());
  registry.registerDescriptor(const _CycleSymptomChipsComponent());
  registry.registerDescriptor(const _CycleFlowPickerComponent());
  registry.registerDescriptor(const _CyclePhaseCardsComponent());
}

class _CycleCalendarComponent extends ComponentDescriptor<NoComponentConfig> {
  const _CycleCalendarComponent();

  @override
  ComponentId get id => cycleCalendarId;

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
  ) => const CycleCalendarSection();
}

class _CycleSymptomChipsComponent
    extends ComponentDescriptor<NoComponentConfig> {
  const _CycleSymptomChipsComponent();

  @override
  ComponentId get id => cycleSymptomChipsId;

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
  ) => const CycleSymptomChipsSection();
}

class _CycleFlowPickerComponent extends ComponentDescriptor<NoComponentConfig> {
  const _CycleFlowPickerComponent();

  @override
  ComponentId get id => cycleFlowPickerId;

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
  ) => const CycleFlowPickerSection();
}

class _CyclePhaseCardsComponent extends ComponentDescriptor<NoComponentConfig> {
  const _CyclePhaseCardsComponent();

  @override
  ComponentId get id => cyclePhaseCardsId;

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
  ) => const CyclePhaseCardsSection();
}
