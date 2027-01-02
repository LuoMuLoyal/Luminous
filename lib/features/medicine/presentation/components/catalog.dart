import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/composition/composition.dart';
import 'package:luminous/features/medicine/presentation/providers/surface.dart';
import 'package:luminous/features/medicine/presentation/widgets/sections/drug_box.dart';
import 'package:luminous/features/medicine/presentation/widgets/sections/quick_operation.dart';
import 'package:luminous/features/medicine/presentation/widgets/sections/records.dart';
import 'package:luminous/features/medicine/presentation/widgets/sections/safety_engine.dart';
import 'package:luminous/shared/domain/composition/ids.dart';

/// `medicine` 表面的组件。
///
/// 每个组件直接渲染一个区块；id 是 `<domain>.<view>`，**不含 tab 名**——
/// 同一个组件要能挂到别的表面上（例如把 `dose.safety_engine` 放到 today）。
///
/// `build` 返回 `null` 表示「现在没什么可显示」，宿主会连同间距一起移除；
/// 这也取代了手写页面里那些 `SizedBox.shrink()` 占位。
const medicineDrugBoxId = ComponentId('drug_box.inventory');
const medicineRecordsId = ComponentId('dose.records');
const medicineSafetyEngineId = ComponentId('dose.safety_engine');
const medicineQuickOperationId = ComponentId('quick_action.medicine');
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

/// 表面定义：`medicine` 可挂哪些组件、默认顺序是什么。
///
/// ## 关系图组件为什么全部不进默认布局
///
/// 十个关系图组件进目录、**不进**默认布局，理由有三条：
///
/// 1. **依赖是一条额外链**。它们要先拿到用药组合（health_context 快照）才能问
///    知识库。默认挂上去等于让每次打开用药页都多一次快照依赖，而药箱 / 今日计划 /
///    风险检查这三张主干卡片本身已经在了——补充信息不该拖住主干。
/// 2. **五个需要入参**。替代候选要指定「避开哪个酶」、最短路径要指定起止药、
///    靶点用药要指定基因。默认挂上去只会渲染一排「请选择…」的空态。
/// 3. **「用药安全工作台」是用户编排出的一页**，不是开发者预设的一页。计划 §0
///    第 4 条要的正是「用户可自建工作台」；把十张知识库卡片硬塞进默认布局，
///    等于替用户做了他正想自己做的决定。
///
/// 因此默认布局与改造前**完全一致**（药箱 → 今日计划 → 安全引擎 → 快捷操作），
/// 老用户升级后看到的页面不变，想要的人从「＋ 添加组件」里自己挂。
const medicineSurfaceDefinition = SurfaceDefinition(
  surface: SurfaceId.medicine,
  owned: [
    medicineDrugBoxId,
    medicineRecordsId,
    medicineSafetyEngineId,
    medicineQuickOperationId,
    medicineSafetyTipId,
    medicineMedicationOverviewId,
    medicineMechanismPathsId,
    medicineSharedTargetsId,
    medicineCascadePathsId,
    medicineEnzymeDuelsId,
    medicineDrugActionsId,
    medicineTransportRoutesId,
    medicineSubstitutesId,
    medicineShortestRoutesId,
    medicineTargetDrugsId,
    // 健康扩展组件：仅进目录，默认布局保持原主干四卡。
    drugBlisterStripId,
    drugStockCardId,
    doseTaperTimelineId,
    doseHistoryCalendarId,
  ],
  defaultLayout: SurfaceLayout(
    placements: [
      ComponentPlacement(id: medicineDrugBoxId, size: ComponentSize.compact),
      // Desktop renders two columns and `regular` spans both, so the medicine
      // records list and the safety engine only sit side by side when compact.
      ComponentPlacement(id: medicineRecordsId, size: ComponentSize.compact),
      ComponentPlacement(
        id: medicineSafetyEngineId,
        size: ComponentSize.compact,
      ),
      ComponentPlacement(
        id: medicineQuickOperationId,
        size: ComponentSize.compact,
      ),
    ],
  ),
);

/// Registers every `medicine` component into [registry].
///
/// [registerCore] corresponds to the builtin plugin `luminous.medicine-core`.
void registerMedicineComponents(
  ComponentRegistry registry, {
  bool registerCore = true,
}) {
  if (!registerCore) return;
  registry.registerDescriptor(const _DrugBoxComponent());
  registry.registerDescriptor(const _RecordsComponent());
  registry.registerDescriptor(const _SafetyEngineComponent());
  registry.registerDescriptor(const _QuickOperationComponent());
}

class _DrugBoxComponent extends ComponentDescriptor<NoComponentConfig> {
  const _DrugBoxComponent();

  @override
  ComponentId get id => medicineDrugBoxId;

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => {
    // 默认布局要 `compact`；不覆写会落到基类的 `{regular}`，桌面下占满整行。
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
    // 数据未就绪（首帧加载或加载失败）时不占位：页面级状态机负责骨架与错误态。
    // 区块在这里因 error 而消失会被误读成「没有药品」。
    if (ref.watch(medicineSurfaceStateProvider).dataOrNull == null) {
      return null;
    }
    return const DrugBoxSection();
  }
}

class _RecordsComponent extends ComponentDescriptor<NoComponentConfig> {
  const _RecordsComponent();

  @override
  ComponentId get id => medicineRecordsId;

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => {
    // 默认布局按双列写下 `compact`。不覆写会落到基类的 `{regular}`，
    // 而 `regular` 在双列网格里跨满两列——卡片于是一直占满整行。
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
    if (ref.watch(medicineSurfaceStateProvider).dataOrNull == null) {
      return null;
    }
    return const MedicineRecordsSection();
  }
}

class _SafetyEngineComponent extends ComponentDescriptor<NoComponentConfig> {
  const _SafetyEngineComponent();

  @override
  ComponentId get id => medicineSafetyEngineId;

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => {
    // 默认布局按双列写下 `compact`。不覆写会落到基类的 `{regular}`，
    // 而 `regular` 在双列网格里跨满两列——卡片于是一直占满整行。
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
    if (ref.watch(medicineSurfaceStateProvider).dataOrNull == null) {
      return null;
    }
    return const SafetyEngineSection();
  }
}

class _QuickOperationComponent extends ComponentDescriptor<NoComponentConfig> {
  const _QuickOperationComponent();

  @override
  ComponentId get id => medicineQuickOperationId;

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => {
    // 默认布局按双列写下 `compact`。不覆写会落到基类的 `{regular}`，
    // 而 `regular` 在双列网格里跨满两列——卡片于是一直占满整行。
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
    // 快捷操作只是入口，不依赖工作区数据，加载中/失败时仍然可用。
    return const QuickOperationSection();
  }
}
