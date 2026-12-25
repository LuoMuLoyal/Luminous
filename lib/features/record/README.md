---
id: luminous-feature-record
type: module-design
title: 记录 record
parent: luminous-architecture
status: active
owner: frontend
---

# lib/features/record — 记录 tab(日常记录)

五 tab 中的第二个 tab（`Routes.record` = `/record`），承担以稀疏事件记录（ADR-0007）为语义的日常记录录入与时间线：快速录入、自然语言候选录入、记录详情与编辑、按类型过滤的看板。数据契约由 today 与 health_data 复用。

## 职责与边界

- 管:`DailyRecord` 读写 + 离线同步、record tab 看板与时间线、全部快速录入 flow 与本地偏好、NLP 录入流、
  记录图片附件上传。
- 不管:服药记录本身(medicine 的 DoseLog;`RecordEntryType.medication` 经
  `domain/entities/type_mapping.dart` 映射为 null,medication 永不落 daily record)、健康档案
  (health_context)、报告分析(review)、化验报告与化验组件(labs)、周期事件与周期组件(cycle)、餐单计划与计划摘要(plan)。

## 对外契约

- 路由:`Routes.record`(tab 分支)+ `presentation/routes.dart` 的 5 个 TypedGoRoute(RecordCreateRoute /
  RecordDetailRoute / RecordEditRoute / RecordQuickEntrySettingsRoute / RecordQuickEntryReorderRoute),
  经 `record_routes.$appRoutes` 注册进 lib/app/router.dart。
- 导出(相对本目录):
  - `domain/entities/record.dart` — `DailyRecordKind` / `DailyRecordItem`
  - `domain/entities/trend_aggregate.dart` — 内嵌迷你趋势的周期、逐日点与窗口聚合报告
  - `domain/repositories/daily.dart`(`DailyRecordRepository` / `DailyRecordTrendRepository`)、
    `domain/repositories/record.dart`(`RecordRepository`);服务端趋势读取实现见
    `data/repositories/lucent_trend.dart`
  - `data/providers/record_access.dart` — `dailyRecordRepositoryProvider` /
    `dailyRecordListForDateProvider`
  - `application/usecases/water_quick_entry.dart`(`WaterQuickEntryFlow`)、
    `application/usecases/quick_entry_undo.dart`(`QuickEntryUndoService`)、
    `data/datasources/quick_entry_preferences.dart`(`quickEntryPreferencesProvider`)
- 被依赖:today(看板摘要;一键饮水复用 water flow 与 undo 服务)、health_data(健康数据同步映射 daily
  record)、lib/app/router.dart。

## 不变量

- 稀疏记录语义(ADR-0007):只存用户主动记录的事件,不做隐式补录。
- repository 边界:可恢复失败 = `TaskEither` Left;timeline/summary 等次要输入失败降级为空(产品行为,仅记
  appTalker),协议违例继续抛出(test/record/data/repositories/lucent_repository_test.dart)。
- 快速录入 UX:单击 = 记录 + 可撤销(`QuickEntryUndoService`),长按 = 该类型设置;成功后 emit
  `DataChangeTopic.dailyRecords` 驱动跨页刷新(test/record/quick_entry/)。症状走专用底部 sheet(单击即存、
  多选批量亦可撤销),情绪与备注仍走 `RecordFastEntryDialog`。
- 餐食快录:单击 = 先开相机(取消则不写入)、长按 = 无照片手动录入,两条路径都进同一个确认弹窗(入口
  `handleMealQuickAction(source:)`);标题/数值/备注/照片全空时确认按钮置灰,`MealQuickEntryFlow.saveDraft`
  在领域侧同样拒绝空 draft——空餐食记录永不落库
  (test/record/application/usecases/quick_entry_meal_test.dart、test/record/presentation/widgets/dialogs/meal_confirmation_test.dart)。
- 症状:payload `symptom`(目录码) + `severity`(`mild`/`moderate`/`severe`/`unknown`)是**数据真相**;
  记录级 `title`/`value` 只是展示文案(时间线/详情渲染用),规则与统计不得解析它们。`unknown` 表示用户判断
  不了,服务端跳过该条而不是记最小严重度。
- 情绪:payload `moodLevel`(1–5) / `moodLabel`(`great`/`good`/`okay`/`bad`/`terrible`)是**数据真相**;
  快捷录入与手动创建/编辑复用同一套五档选项(`recordFastEntryChoicesFor(mood)`,
  手动表单选择器 `MoodStructuredFields` 位于 `widgets/forms/form_fields.dart`),编辑已有结构化情绪回显档位。
  手动页 `title` 仅作可选展示且不参与评分;无结构化 payload 的旧纯标题记录视为未知,读路径不按标题猜分。
- 睡眠:一次性录入(类型/就寝/起床/质量/备注 → 一条记录,时长算出),归属日 = **起床日**并在界面写出,
  小睡为显式类型、必须同日且 ≤3 小时,夜间睡眠 ≤16 小时;payload 键位唯一出处
  `domain/services/sleep_entry.dart`(断言见 test/record/domain/services/sleep_entry_test.dart、
  test/record/sleep_quick_entry_sheet_test.dart)。
- `RecordEntryType` ↔ `DailyRecordKind` 映射唯一出处:`domain/entities/type_mapping.dart`
  (test/record/type_mapping_test.dart)。
- 记录类型图标/强调色只取 `SemanticIcons` / `SemanticColor` token(`domain/entities/dashboard.dart` 的
  `defaultQuickActions`)。
- 首屏纵向间距只算一次:`FHeader` 自身带 10dp 底部内边距,页面 `contentVerticalPadding`
  的 `top` 因此只留一档小间距(`Spacing.xs`)。两处同时按「内容上边距」计算会让标题
  与日期条之间叠出 30dp 以上的空白,标题看起来悬在半空——断言见
  `test/record/presentation/pages/page_spacing_test.dart`。
- 餐食分析(契约 v2,一次多模态分析直出):列表条目取 `mealHeadline`(最重要的一条结论)+ 粗化到百位的热量区间
  (`mealCalorieMin|Max`,文案在视图层本地化),**不再有估算/已确认角标**(状态只有
  `analyzing | analyzed | analysis_failed`);详情页完整结论走 `GET /api/v1/user/meal/:recordId`,
  详情 payload 只带 `{ dishes }`。
  **客户端唯一可编辑的餐食字段是菜名**(写入仍提交 `payload.mealAnalysis.dishes`,整份标记 `source: 'user'`,改菜名不重算
  结论与区间),没有人工确认这一步;失败态的「重新分析」走 `POST /api/v1/user/meal/:recordId/analyze`。
- 日期 wire 契约:本地时区 `yyyy-MM-dd`(`data/providers/record_access.dart`)。

## 依赖禁区

- data→data、presentation→presentation(providers)禁止;settings 只经 `UserSettingsRepository` domain
  接口消费(`data/providers/water_target.dart`)。
- health_context 消费限于 snapshot provider/entity 与 `unit_conversion.dart`;不 import 其他 feature 的
  presentation providers。

## 陷阱与决策

- `LucentRecordRepository` 把 timeline/summary 失败降级为空是有意产品行为,勿改成 Left。
- create 走乐观写入 + pending-sync 队列(`daily_record` replay handler 注册于
  `data/providers/record_access.dart`,实现在 `data/sync/daily_record_sync.dart`)。
  入队前从 `DioException.requestOptions` 捕获 data source 已构造好的完整 HTTP 请求
  (method / path / body,body 含附件元数据),重放时经同一 Dio 原样发送;create/update
  用生成的响应 DTO 解析后回写本地缓存,delete 仅在远端 204 后删本地行。请求缺失
  method/path 或写请求缺 body、无法 JSON 序列化时拒绝入队,保留原始网络失败;重放
  失败不触碰本地缓存。
- 记录创建页在已登录且健康档案缺核心字段时展示补全提示卡,点击直达对应字段表单或
  过敏/用药新建页(与 `mine` 的档案缺口目标一致)。
- 声明式布局插件 `luminous.record-quick-layout` 通过 `contributes.layoutTemplates`
  把 record 表面换成快记模板(`calendar.strip` → `quick_entry.daily` →
  `timeline.daily`);启用后由设置页写 `SurfaceLayout`,关闭不回写用户布局,模板
  资产随 `plugins/luminous.record-quick-layout/layouts/record-quick.json` 下发。
- 月份日历仍是静态占位(待后端 API);内嵌迷你趋势卡(`trend.mini`,挂在快速录入与类型筛选之间)
  消费 Lucent `GET /api/v1/user/record/trends?date=YYYY-MM-DD&period=week|month` 的服务端
  范围聚合(经 `DailyRecordTrendRepository` / `LucentRecordTrendRepository`,锚点为选中日期,
  周 7 天/月 30 天并带上一等长窗口均值与 Δ)。空档天不画 0、覆盖率只计有记录天;记录不足
  2 天的类别保持灰态,全部类别不足时整卡显示引导;未登录预览不请求趋势数据。客户端逐日
  聚合口径已退役;`trends` 静态字段仍保留给旧看板模型,不再驱动任何趋势 UI。

- 开源导入组件包按领域拆为六个官方 builtin 插件，均默认关闭、独立挂闸：
  - `luminous.health-kit`：日历热力图、饮水进度卡/周柱、饮水水滴进度计、饮水目标环、趋势折线/柱图、体重趋势、睡眠摘要卡与睡眠分期图；习惯进度环由 habit 注册，测量进度图由 workout 注册，record 表面仍把这些 id 列在 owned 里；
  - `luminous.meal-kit`：餐食摘要、宏量营养环与三大营养素目标条；计划摘要由 plan 注册，record 表面仍把该 id 列在 owned 里；
  - `luminous.workout-kit`：运动组件由 workout 注册，record 表面仍把这些 id 列在 owned 里；
  - `luminous.labs-kit`：化验组件由 labs 注册，record 表面仍把这些 id 列在 owned 里；
  - `luminous.meds-kit`：用药组件由 meds 注册，record 表面仍把这些 id 列在 owned 里；
  - `luminous.cycle-kit`：周期组件由 cycle 注册，record 表面仍把这些 id 列在 owned 里。
  vendored 源码放在 `presentation/widgets/imported/{calendar,meal,health}/`；关闭的插件对应组件不注册、
  不进默认布局，启用后可在对应 surface 的组件目录中可选挂载（record 全部；labs 组件可在 review；
  `drug.blister_strip` / `drug.stock_card` 可在 medicine/today；`dose.taper_timeline` 可在 medicine；
  `dose.history_calendar` 可在 medicine/review）。`cycle.phase_cards` 由 cycle 的 `domain/phase.dart`
  从实际周期事件本地推导周期日/阶段/下次经期/易孕期（不调用上游 RapidAPI/Gemini 预测，无实际经期事件时隐藏），
  与 `drug.stock_card` 都以紧凑视觉 + `HitTarget` 44dp 命中区呈现。来源与完整许可见 `THIRD_PARTY_NOTICES.md`，截图页为 `plugins/health-kit`、
  `plugins/meal-kit`、`plugins/workout-kit`、`plugins/labs-kit`、`plugins/meds-kit`、`plugins/cycle-kit`。
  数据就绪的组件均提供创建/编辑（及对应删除）入口：餐单计划、化验报告与结果行、药品库存、
  减量计划、周期事件；编辑走共享 `ImportedEditorScaffold`，提供显式关闭按钮、内联校验错误
  （`Semantics` liveRegion）和 `HitTarget` 44dp 命中区（仅扩展不可见命中区，不改变紧凑
  视觉与布局高度），长表单可滚动并随键盘避让。共享控件（返回/图标/标题按钮、PillChip、
  对话框动作按钮、情绪档位与周期 chip）同样经 `HitTarget` 获得 44dp 命中区。
  可空字段更新仍走生成客户端，通过请求对象的 `toJson` 覆写显式发送 `null`，不手写传输层。

- 新增 vendored：WaterPulse（水滴进度计）、FITNS（周目标柱/交互柱图/睡眠摘要/体重趋势）、health_tracker_reports（化验指标卡/生命体征趋势/对比表/趋势指示与生命体征输入原语）、Cura（化验趋势带/结果行/文档行/时间线，Apache-2.0 NOTICE）、medication-tracker（药品库存卡/泡罩板/减量时间线/剂量历史月历/剂量日弧与 notice 内容卡）、awesome-period-tracker（周期阶段卡/周期日历/症状与流量 chip，BSD-3）、mhabit（习惯进度环，Apache-2.0）。`water.week_bars`、`health.bar_chart`、`vitals.weight_trend` 与 `sleep.summary_card` 接现有记录数据；`meal.plan_summary` 读 `/api/v1/plans`、化验组件读 `/api/v1/labs` 与 `/api/v1/labs/trends`、用药组件读 `/api/v1/meds/*`、周期组件读 `/api/v1/cycle`、习惯进度环读 `/api/v1/habits` 与 `/api/v1/habits/checkins`。新增数据层统一走生成客户端 + `HealthExtensionCacheDao`（`extensions/health_extension_cache_entries.dart`）cache-first 缓存与后台刷新，写操作成功时清理对应前缀；瞬时写失败（断连/超时或 408/429/5xx，且非服务端声明的不可重试）把原始 HTTP 请求序列化进 `pending_sync_queue`（`health_plan` / `health_lab` / `health_med` / `health_cycle` / `health_habit`），由 `SyncWorker` 重放后清理对应缓存前缀，语义拒绝（4xx 校验、不存在等）不入队直接返回失败。入队与重放逻辑集中在 `lib/core/database/sync/health_extension_sync.dart`，后台 isolate 经 `appSyncHandlerRegistrars` 同样注册；Mine 同步失败列表为四类条目展示本地化实体名。组件在有真实数据时渲染，缺失时隐藏，不伪造默认值。`cycle.symptom_chips` 与 `cycle.flow_picker` 的切换直接经 `/api/v1/cycle` 写回（无对应事件时当天新建），失败回滚并提示。
