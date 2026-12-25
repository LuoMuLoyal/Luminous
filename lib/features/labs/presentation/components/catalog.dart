import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/composition/composition.dart';
import 'package:luminous/features/labs/presentation/widgets/sections/biomarker_section.dart';
import 'package:luminous/features/labs/presentation/widgets/sections/comparison_section.dart';
import 'package:luminous/features/labs/presentation/widgets/sections/document_row_section.dart';
import 'package:luminous/features/labs/presentation/widgets/sections/result_rows_section.dart';
import 'package:luminous/features/labs/presentation/widgets/sections/timeline_section.dart';
import 'package:luminous/features/labs/presentation/widgets/sections/trend_section.dart';
import 'package:luminous/features/labs/presentation/widgets/sections/vital_trend_section.dart';
import 'package:luminous/shared/domain/composition/ids.dart';

/// 把 labs 的每个组件注册进 [registry]。
///
/// [registerLabsKit] 对应官方内置导入组件包 `luminous.labs-kit`。
/// 为 false 时跳过对应描述符，布局里仍引用它们的条目会按未知 id 降级跳过。
void registerLabsComponents(
  ComponentRegistry registry, {
  bool registerLabsKit = true,
}) {
  if (!registerLabsKit) return;
  registry.registerDescriptor(const _LabTrendComponent());
  registry.registerDescriptor(const _LabResultRowsComponent());
  registry.registerDescriptor(const _LabDocumentRowComponent());
  registry.registerDescriptor(const _LabTimelineComponent());
  registry.registerDescriptor(const _LabBiomarkerComponent());
  registry.registerDescriptor(const _LabComparisonComponent());
  registry.registerDescriptor(const _LabVitalTrendComponent());
}

class _LabTrendComponent extends ComponentDescriptor<NoComponentConfig> {
  const _LabTrendComponent();

  @override
  ComponentId get id => labTrendBandId;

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
  ) => const LabTrendSection();
}

class _LabResultRowsComponent extends ComponentDescriptor<NoComponentConfig> {
  const _LabResultRowsComponent();

  @override
  ComponentId get id => labResultRowsId;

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
  ) => const LabResultRowsSection();
}

class _LabDocumentRowComponent extends ComponentDescriptor<NoComponentConfig> {
  const _LabDocumentRowComponent();

  @override
  ComponentId get id => labDocumentRowId;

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
  ) => const LabDocumentRowSection();
}

class _LabTimelineComponent extends ComponentDescriptor<NoComponentConfig> {
  const _LabTimelineComponent();

  @override
  ComponentId get id => timelineDocumentsId;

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
  ) => const LabTimelineSection();
}

class _LabBiomarkerComponent extends ComponentDescriptor<NoComponentConfig> {
  const _LabBiomarkerComponent();

  @override
  ComponentId get id => labBiomarkerCardId;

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
  ) => const LabBiomarkerSection();
}

class _LabComparisonComponent extends ComponentDescriptor<NoComponentConfig> {
  const _LabComparisonComponent();

  @override
  ComponentId get id => labComparisonTableId;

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
  ) => const LabComparisonSection();
}

class _LabVitalTrendComponent extends ComponentDescriptor<NoComponentConfig> {
  const _LabVitalTrendComponent();

  @override
  ComponentId get id => vitalsTrendChartId;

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
  ) => const LabVitalTrendSection();
}
