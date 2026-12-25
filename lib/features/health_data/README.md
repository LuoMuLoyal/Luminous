---
id: luminous-feature-health_data
type: module-design
title: 健康平台同步 health_data
parent: luminous-architecture
status: active
owner: frontend
---

# lib/features/health_data — 健康平台同步与 health-kit 组件

读取 iOS HealthKit 与 Android Health Connect 的健康指标并写入 daily record，提供统一指标实体、权限以及手动和前台自动同步能力。`presentation/` 同时承接 record 表面上的日历热力图、饮水、趋势、睡眠与体重趋势组件。

## 职责与边界

- 管:`HealthMetric`(13 类指标)/`HealthPermissionStatus`/`HealthSyncResult` 实体;
  `HealthSyncRepository`(平台可用性/权限/读取/syncToRecords);手动同步页
  `/health-sync`;自动同步偏好(本地 SharedPreferences);以及
  `calendar.heatmap`、`water.hydration_tile`、`water.drop_gauge`、
  `health.goal_ring`、`health.trend_chart`、`water.week_bars`、
  `health.bar_chart`、`health.sleep_chart`、`vitals.weight_trend`、
  `sleep.summary_card`。
- 不管:daily record 的存储、录入与时间线在 record feature(经
  `dailyRecordRepositoryProvider` 写入);习惯进度环在 habit;测量进度图在
  workout;健康档案(过敏/疾病/当前用药)在 health_context;后台自动同步执行器
  尚未接入(见 health_auto_sync.dart)。

## 对外契约

- 路由:`Routes.healthSync`;`presentation/routes.dart`:`HealthSyncRoute`
  (`/health-sync`)。
- 导出:`domain/entities/health_metric.dart`(`HealthMetricType`/`HealthMetric`)、
  `domain/entities/health_permission.dart`、`domain/repositories/health_sync.dart`
  (`HealthSyncRepository`);health-kit 组件经 `presentation/components/catalog.dart`
  注册，由 `lib/app/composition/components/registry.dart` 装配。
- 被依赖:record 表面仍把上述 health-kit id 列在 owned 里;写入口经 record 的
  `dailyRecordRepositoryProvider`。health-kit 组件读取 record 的
  `presentation/providers/` 接缝。

## 不变量

- 平台可用性:iOS 恒可用,Android 取决于 Health Connect SDK,desktop/web 恒不可用
  (`data/datasources/health_platform.dart`);`health` 插件只在该 datasource 触碰。
- 同步单向:只读健康平台 → 写 daily records,不回写健康平台;successCount>0 时必须
  广播 `DataChangeTopic.dailyRecords`(`health_sync_controller.dart`)。
- 步数路由:默认经 `data/datasources/steps.dart` 的 `NativeStepSource` 读取 KMP
  桥接;其余指标仍走 `health` 插件。native 能力不可用时跳过步数并在同步页显示
  原因,桥接异常回退插件;`nativeStepsEnabledProvider` 可整体关闭 native 步数。
- 自动同步偏好仅存 SharedPreferences(`PrefKeys.healthAutoSyncEnabled`),不上云;
  availability 不满足时强制 false(`health_auto_sync.dart`)。
- 测试锚点:`test/health_data/health_sync_repository_test.dart`(注入 fake datasource,
  不启真机)、`health_sync_providers_test.dart`、`mapper_test.dart`。

## 纯领域规则

- `domain/health/session_metrics.dart`：从 My-Workouts（MIT）移植的健康会话聚合纯逻辑 —
  区间样本时间加权重叠、24 点心率降采样、重叠运动区间合并算 active minutes、步数/热量
  阈值兜底、watch run / workout 提取；`HealthSessionMetrics.toActivityPayloads()` 投影为
  Lucent record 活动 payload（`exerciseTime` / `steps` / `distance`）。
- `domain/sleep/sleep_stages_analysis.dart`、`sleep_naps.dart` 与
  `domain/health/summaries.dart`：从 Open Wearables（MIT）移植的睡眠分期裁剪、显著觉醒、
  小睡分类（15 分钟–3 小时、06:00–20:00、主睡眠间隔与无时区 4 小时后备）、睡眠/活动日
  汇总与心率区间阈值纯规则（`max HR = 220 - age`，默认 190、下限 100）。
- 均为纯 Dart、零 Flutter/Riverpod 依赖；一般健康管理估算，不是医疗建议。

## 依赖禁区

- 跨 feature 只依赖 domain 接口/实体，或对方已发布的 `presentation/providers/` 接缝；不 import 其他 feature 的普通 presentation。
- 平台能力(health 插件)只进 `data/datasources/`;测试一律注入 fake datasource。

## 陷阱与决策

- 装配在 `data/providers/health_sync.dart` 直接 watch record 的
  `dailyRecordRepositoryProvider`,属既有 data→data 边缘;新代码经 domain 接口,
  勿再扩散。
- `healthAutoSyncExecutorConfigured` 是显式 capability seam(恒 false):后台自动同步
  未接入,接入时在同一边界验证,勿绕过 availability 判断。
- 血压/睡眠映射多个 `HealthDataType`,读取后需在 mapper 合并。
