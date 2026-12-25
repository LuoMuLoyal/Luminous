---
id: luminous-feature-medicine
type: module-design
title: 药箱与服药计划 medicine
parent: luminous-architecture
status: active
owner: frontend
---

# lib/features/medicine — 药箱与服药计划

第三个 tab（`Routes.medicine`，`/medicine`），承担药箱工作台、药品详情与不良反应说明。

## 职责与边界

- 管：`MedicineWorkspace` 聚合读模型；药品详情与不良反应；药箱表面组件（药箱、今日计划、安全引擎卡、快捷操作）。
- 不管：风险检查、安全提示与药理关系图在 `safety`；提醒 CRUD 与本地通知在 `reminder`；打卡日志与确认页在 `dose`；药箱「当前用药」数据本体与写入在 health_context；加药闭环在 `search/presentation/widgets/shared/add_to_box.dart`；药品搜索/扫码页在 search/scan。

## 对外契约

- 路由：tab `Routes.medicine`；`presentation/routes.dart` 定义 `MedicineDetailRoute`（`/medicine/detail/:source/:id`）。搜索页 `/medicine/search` 由 search 注册。风险检查、提醒、打卡确认路由分别由 safety、reminder、dose 注册，路径仍挂在 `/medicine/...`。
- 导出：`domain/entities/workspace.dart`、`presentation/providers/workspace.dart`、`presentation/routes.dart`。
- 被依赖：today（看板聚合）、record（quick entry）、search（加药）、app/router。

## 不变量

- **不良反应区块是「说明书声称」，不是发生率**。数据源是 OnSIDES（第三个知识源，
  key 是 RxNorm 成分 CUI + MedDRA 术语，与 DrugBank 详情无关）。
  - `labelCount` = 有多少份说明书这样声称，`confidence` = 抽取模型对「这条读数正确」
    的把握，两者都**不是**患者发生该反应的概率。
  - 原始分数（`pred1`，未归一化对数几率 3.26–6.07）**不离开 mapper**：`data/mappers/
    adverse_reaction.dart` 把它分档成 `ReactionConfidence`，任何 widget 都拿不到数字，
    因此不可能被误渲染成概率。
  - 分档阈值来自全量 670 万行分布的四分位（p25 = 4.58、p50 = 5.36），不是凑整数字。
  - **`null` 分数是 `unscored`，不是 `low`**：源数据在某些行不给分数，把它说成
    「证据有限」是凭空造判断。这类行不渲染徽标。
- **「没有桥」是 404，映射成 `Right(null)` 而不是 `Left`**：DrugBank 只有 8.2% 的条目带
  RxCUI，`GET /medicines/drugs/:id/reactions` 对多数药返回 404 是常态。渲染成错误态会
  给一个「重试也没用」的条件配一个重试按钮。只有真正的传输失败才是 `Left`。
- repository 边界：可恢复失败一律 `TaskEither` Left（`LucentErrorMapper`），合法空集为
  Right；provider 层 Left 投影为 `AsyncValue.error`（ADR-0005）。
- 药箱单一事实源：列表派生自 health_context `currentMedicines(isCurrent)`，medicine 不
  本地存药箱；次级输入失败降级为空，不整体失败（`lucent_workspace.dart` 头注释）。
- 依从率 (`hero.metricAdherence`) 以 Lucent `GET /api/v1/user/dose/stats?date=...` 的
  已到期槽位统计为准；工作区装配注入 `DoseLogRepository` 与 `ReminderRepository`。
- **Take/Skip 只对已排程槽位显示**：`plan.items` 覆盖全部 current 药品，无提醒药的
  `slots` 为空、`todayStatus` 由缺省 dose log 派生为 `pending`——`pending` 不等于
  「有待服用剂次」。`_TodayPlanRow` 的按钮门控是 `canMark && slots.isNotEmpty`。
- 安全引擎卡读 `safety` 的 `medicineRiskCheckRecordsProvider`，告警由
  `medicineAlertsFromRiskCheck` 从风险记录派生；workspace 不再内嵌 `riskCheckRecords`。
- 药品详情不走生成客户端的 `MedicinesApi.getDetail`：OpenAPI 的 `detail` 是 `cnProduct` /
  `drugbank` 的 `oneOf`，生成器额外产出的 `MedicineDetailResponseDetail` 包装类把两个
  分支的全部字段都标成 required，任何真实响应都会抛 `CheckedFromJsonException`。
  `data/datasources/medicine_detail_remote.dart` 因此直用同一 Dio 取原始 JSON，按 `kind`
  分派到对应分支类再重建包装类给 mapper。
- 测试锚点：`test/medicine/workspace_repository_test.dart`、`detail_page_test.dart`、
  `page_test.dart`。
- 详情页分区顺序即阅读频次：`pages/detail_sections.dart` 的 `Tier` 是唯一排序真源
  （primary→safety→clinical→pharmacokinetics→reference），**只有 `Tier.primary` 默认展开**。
- 折叠分区的正文仍在 widget 树内（Forui `FAccordion` 用 `FCollapsible` 裁剪，不是移除）；
  判定「是否展开」要断言 `FCollapsible.value`，不能断言文案不存在。
- **切换折叠项时不要 `setState` 重建整个 accordion**：Forui 的 `InheritedAccordionData`
  把整个 expanded 集合作为通知依据，重建会让每个 item 重跑 `didChangeDependencies`，
  命中 `case _` 分支把 `AnimationController.value` 重置回 `initiallyExpanded`。
- 序列正文**默认不加载**：详情响应只带 `sequenceSummary` 计数，正文走
  `GET /medicines/:id/sequences`。
- 分子性质（结构描述符）随详情下发：`data/mappers/medicine_detail.dart` 的 `_toDouble`
  是唯一收敛点；类药性规则在源里是 **0/1 旗标**，渲染层翻成「符合/不符合」。

## 依赖禁区

- 跨 feature 只依赖 domain 接口/实体或其他 feature 的 `presentation/providers/`，不 import 其他 feature 的 data / 普通 presentation。
- 不直接写药箱数据（currentMedicines 写入走 `HealthContextRepository` 接口）。

## 陷阱与决策

- `MedicineWorkspace.hero` 供今日计划区消费依从率等指标；告警由安全引擎卡从 safety 风险记录派生，勿再往 workspace 塞独立 alerts 列表。
- 失败/结果类型约定见 ../../docs/reference/adr/0005-result-type-and-error-handling.md
