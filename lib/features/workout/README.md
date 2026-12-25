---
id: luminous-feature-workout
type: module-design
title: 运动分析 workout
parent: luminous-architecture
status: active
owner: frontend
---

# lib/features/workout — 运动分析与运动组件

从 My-Workouts（MIT，`32ea39b`）与 PulseFit（MIT，`3b4282f`）移植的运动分析纯规则：
Epley 1RM / PR、按周几排程、打卡日统计，以及训练量、7 日容量、动作历史与训练摘要。
`presentation/` 承接 record 表面上的肌群图、动作库、轨迹预览与测量进度图。

## 职责与边界

- 管:`domain/entities/workout.dart`（`WorkoutExercise` / `WorkoutDay` /
  `WorkoutSession` / `WeightRecord`）、`domain/strength/one_rep_max.dart`、
  `domain/schedule/weekly_schedule.dart`、`domain/attendance/gym_attendance.dart`、
  `domain/sessions/workout_analytics.dart`，以及 `body.anatomy_map`、
  `workout.exercise_library`、`workout.route_preview`、`trend.measurement_progress`。
- 不管:日常记录录入与时间线（record）、健康平台读取（归 `health_data`）。

## 对外契约

- 无独立路由；组件经 `presentation/components/catalog.dart` 注册，由 `lib/app/composition/components/registry.dart` 装配。
- 被依赖：record 表面仍把这些组件 id 列在 owned 里。
- 所有结果均为一般健身估算，**不是医疗建议**。

## 不变量

- 1RM 公式与单位规范化沿用上游：`lbs` 先除以 `2.20462` 折算为 kg；`reps <= 1`
  直接返回重量；否则 `Epley: weight * (1 + reps/30)`。
- 周几编号为 `1=Mon .. 7=Sun`（与 `DateTime.weekday` 一致）。
- 打卡日期键为本地 `YYYY-MM-DD`，解析只接受 2000–2100 且日历上真实存在的日期。
- 7 日容量固定返回参考日往前 7 个自然日（含当天），缺数据的日期补 0；周均时长
  只统计已结束的会话（与上游一致）。
- 动作历史只保留会话内该动作训练量 > 0 的点，并按日期升序。

## 许可声明

- My-Workouts（`chathushkaimasara/My-Workouts`，commit `32ea39b`，MIT，
  Copyright (c) 2026 Chathushka Imasara）。
- PulseFit（`TheodorAbel/PulseFit-Fitness-App`，commit `3b4282f`，MIT，
  Copyright (c) 2026 Abel Tewodros）。
