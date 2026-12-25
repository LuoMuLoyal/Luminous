import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/composition/composition.dart';
import 'package:luminous/features/safety/presentation/providers/tips.dart';
import 'package:luminous/features/safety/presentation/widgets/graph/drug_set_sections.dart';
import 'package:luminous/features/safety/presentation/widgets/graph/selector_sections.dart';
import 'package:luminous/features/safety/presentation/widgets/tip.dart';

/// One reviewed medication safety tip.
const medicineSafetyTipId = ComponentId('safety.tip_card');

const medicineMedicationOverviewId = ComponentId('dose.medication_overview');
const medicineMechanismPathsId = ComponentId('dose.mechanism_paths');
const medicineSharedTargetsId = ComponentId('dose.shared_targets');
const medicineCascadePathsId = ComponentId('dose.cascade_paths');
const medicineEnzymeDuelsId = ComponentId('dose.enzyme_duels');
const medicineDrugActionsId = ComponentId('dose.drug_actions');
const medicineTransportRoutesId = ComponentId('dose.transport_routes');
const medicineSubstitutesId = ComponentId('dose.substitutes');
const medicineShortestRoutesId = ComponentId('dose.shortest_routes');
const medicineTargetDrugsId = ComponentId('dose.target_drugs');

void registerSafetyComponents(
  ComponentRegistry registry, {
  bool registerSafetyTip = true,
  bool registerMedicineGraph = true,
}) {
  if (registerSafetyTip) {
    registry.registerDescriptor(const _SafetyTipComponent());
  }
  if (registerMedicineGraph) {
    registry.registerDescriptor(const _MedicationOverviewComponent());
    registry.registerDescriptor(const _MechanismPathsComponent());
    registry.registerDescriptor(const _SharedTargetsComponent());
    registry.registerDescriptor(const _CascadePathsComponent());
    registry.registerDescriptor(const _EnzymeDuelsComponent());
    registry.registerDescriptor(const _DrugActionsComponent());
    registry.registerDescriptor(const _TransportRoutesComponent());
    registry.registerDescriptor(const _SubstitutesComponent());
    registry.registerDescriptor(const _ShortestRoutesComponent());
    registry.registerDescriptor(const _TargetDrugsComponent());
  }
}

/// One reviewed safety tip.
///
/// The tip is content, not chrome: it renders as a single block of text. While
/// the tips are loading, while they fail to load, and when the backend has none
/// left, the component answers `null` — the host then drops the card together
/// with its spacing, so the surface shows a normal page rather than an empty
/// card. Nothing here fakes a placeholder: an unreachable endpoint is an
/// operational problem, and the page-level state machine owns that.
class _SafetyTipComponent extends ComponentDescriptor<NoComponentConfig> {
  const _SafetyTipComponent();

  @override
  ComponentId get id => medicineSafetyTipId;

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => const {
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
  ) {
    final tips = ref.watch(medicineSafetyTipListProvider).value;
    if (tips == null || tips.isEmpty) return null;
    return SafetyTipCard(tip: tips.first);
  }
}

// ── 关系图组件 ────────────────────────────────────────────────
//
// 这些组件**不**因数据未就绪而返回 null：关系图区块消失会被读成「没有相互作用」，
// 是这组组件最不能出的错。它们自己渲染加载/降级态（见 `graph_card.dart`）。

/// 关系图组件的基础：支持 compact / regular / wide 三档。
///
/// 关系图是这页最需要跨列的内容（通路、靶点清单一行放不下），所以三档都声明支持。
///
/// 配置类型仍是 [NoComponentConfig]：列表/图变体是**组件偏好**（KV，按组件 id），
/// 不是布局配置——它不该参与 `SurfaceLayout` 的版本与同步语义。
abstract class _GraphComponent extends ComponentDescriptor<NoComponentConfig> {
  const _GraphComponent();

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => const {
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };
}

class _MedicationOverviewComponent extends _GraphComponent {
  const _MedicationOverviewComponent();

  @override
  ComponentId get id => medicineMedicationOverviewId;

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) {
    return MedicationOverviewSection(compact: _isCompact(context));
  }
}

class _MechanismPathsComponent extends _GraphComponent {
  const _MechanismPathsComponent();

  @override
  ComponentId get id => medicineMechanismPathsId;

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) {
    return MechanismPathsSection(
      componentId: render.id.value,
      compact: _isCompact(context),
    );
  }
}

class _SharedTargetsComponent extends _GraphComponent {
  const _SharedTargetsComponent();

  @override
  ComponentId get id => medicineSharedTargetsId;

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) {
    return const SharedTargetsSection();
  }
}

class _CascadePathsComponent extends _GraphComponent {
  const _CascadePathsComponent();

  @override
  ComponentId get id => medicineCascadePathsId;

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) {
    return CascadePathsSection(componentId: render.id.value);
  }
}

class _EnzymeDuelsComponent extends _GraphComponent {
  const _EnzymeDuelsComponent();

  @override
  ComponentId get id => medicineEnzymeDuelsId;

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) {
    return const EnzymeDuelsSection();
  }
}

class _DrugActionsComponent extends _GraphComponent {
  const _DrugActionsComponent();

  @override
  ComponentId get id => medicineDrugActionsId;

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) {
    return const DrugActionsSection();
  }
}

class _TransportRoutesComponent extends _GraphComponent {
  const _TransportRoutesComponent();

  @override
  ComponentId get id => medicineTransportRoutesId;

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) {
    return const TransportRoutesSection();
  }
}

class _SubstitutesComponent extends _GraphComponent {
  const _SubstitutesComponent();

  @override
  ComponentId get id => medicineSubstitutesId;

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) {
    return const SubstitutesSection();
  }
}

class _ShortestRoutesComponent extends _GraphComponent {
  const _ShortestRoutesComponent();

  @override
  ComponentId get id => medicineShortestRoutesId;

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) {
    return const ShortestRoutesSection();
  }
}

class _TargetDrugsComponent extends _GraphComponent {
  const _TargetDrugsComponent();

  @override
  ComponentId get id => medicineTargetDrugsId;

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) {
    return const TargetDrugsSection();
  }
}

/// 组件在渲染时是否处于窄屏单列。
///
/// 尺寸档由宿主的网格决定（`compact` 在 3 列布局里也占 1 列），而组件需要知道
/// 「我现在只有一列宽」来决定要不要省掉次要信息。用视口宽度判断与网格的档位
/// 语义一致：单列 ⇔ 手机。
bool _isCompact(BuildContext context) {
  return MediaQuery.sizeOf(context).width < 600;
}
