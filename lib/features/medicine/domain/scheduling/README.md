---
id: luminous-domain-medicine-scheduling
type: module-design
title: 服药排程纯领域端口 scheduling
parent: luminous-feature-medicine
status: active
owner: frontend
---

# medicine/domain/scheduling — 服药排程纯领域端口

从 [DoseWise](https://github.com/MalicKAbdullah/dosewise)（commit `cc9ac1e`，
MIT，Copyright (c) 2026 Abdullah Malik）移植的纯 Dart 排程、暂缓、依从率与库存
逻辑。零 Flutter / Riverpod / Drift 依赖，只做领域计算，不写库、不发通知。

## 文件与职责

- `schedule.dart`：`DoseTime`、`Schedule`（`weekly` / `interval` / `asNeeded`）、
  `LuminousWeekday`。
- `scheduled_medication.dart`：`ScheduledMedication`，排程所需的最小药物投影
  （`id`、`schedule`、`startDate`、`endDate`、`archived`）。
- `scheduled_dose.dart`：`ScheduledDose`，稳定 key 为
  `'$medicationId|${time.toIso8601String()}'`。
- `dose_scheduler.dart`：`DoseScheduler.generate` / `forDay`，闭区间展开、按时间再
  按药物 id 排序。
- `snooze_service.dart`：`SnoozeService`，以 dose key 为键的不可变暂缓表。
- `adherence_calculator.dart`：`AdherenceCalculator` / `AdherenceStats` /
  `DayAdherence`，提供 `period` / `daily` / `forMonth` / `perMedication` /
  `perfectDayStreak`。
- `dose_record.dart`：`DoseRecord` / `DoseOutcome`（`taken` / `skipped`）。
- `refill_service.dart`：`MedicationSupply` + `RefillService`，消耗、退回、补货、
  库存天数与低库存判断。

## 口径

- **星期编号**：与 Luminous `MedicineReminderItem.daysOfWeek` 一致，`0=周日..6=周六`
  （`DateTime.weekday % 7`），不是 Dart 的 `1=周一..7=周日`。`LuminousWeekday.of`
  是唯一换算点。
- **interval 锚点**：从 `startDate` 起每 N 天（含起始日）；用 UTC 日历日期差计算，
  跨月、跨年、跨 DST 不漂移。
- **DST 安全**：推进日期用 `DateTime(year, month, day + 1)` 而非加 24h；`forDay`
  取该日历日的 `00:00`–`23:59:59.999`。本地墙上时间保持 `DoseTime` 原值，DST
  跳过的本地时刻由 Dart 本地时间规则归一化。
- **依从率**：只统计 `time <= now` 的应服剂次；`missed = scheduled - taken - skipped`；
  `scheduled == 0` 时 `rate == null`。当天未服完不打断连续全勤天数，未排程日既不加
  也不断。
- **库存**：未开启库存追踪（`currentStock == null`）时消耗/退回返回 `null`；
  库存不会低于 0；补货数量必须为正。`daysOfSupplyLeft` 按每周应服次数 / 7 或
  每日次数 / 间隔天数估算并向下取整，`asNeeded` 或未追踪返回 `null`。

## 许可声明

本目录为 MIT 许可作品的改编：Copyright (c) 2026 Abdullah Malik。Permission is
hereby granted, free of charge, to any person obtaining a copy of this software and
associated documentation files (the "Software"), to deal in the Software without
restriction, including without limitation the rights to use, copy, modify, merge,
publish, distribute, sublicense, and/or sell copies of the Software, and to permit
persons to whom the Software is furnished to do so, subject to the following
conditions: The above copyright notice and this permission notice shall be included
in all copies or substantial portions of the Software. THE SOFTWARE IS PROVIDED "AS
IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO
THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR
ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR
OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR
OTHER DEALINGS IN THE SOFTWARE.

排程与依从率仅为日常用药管理参考，不构成医疗建议。
