---
id: luminous-domain-record-nutrition
type: module-design
title: 营养目标估算纯领域端口 nutrition
parent: luminous-feature-record
status: active
owner: frontend
---

# record/domain/nutrition — 营养目标估算纯领域端口

从 [qtuwn/Calories-Tracking](https://github.com/qtuwn/Calories-Tracking)（commit
`2897c97`，MIT，Copyright (c) 2026 qtuwn）移植的纯 Dart 目标计算器与宏量营养素
归一化工具。已移除 Flutter Material 颜色、越南语文案与字符串枚举，输入改为
`Gender` / `GoalType` / `ActivityLevel` 枚举，警告改为 `GoalWarning` 供展示层本地化。
零 Flutter / Riverpod 依赖。

## 文件与职责

- `goal_models.dart`：`Gender`、`GoalType`、`ActivityLevel`、`GoalWarning`、
  `BmrInputs`、`GoalInputs`、`MacroGrams`、`MacroPercentages`、`GoalResult`。
- `bmi_calculator.dart`：`BmiCalculator` + `BmiCategory`（WHO 18.5 / 25 / 30）。
- `macro_utils.dart`：`MacroUtils` 百分比归一化、校验与按比例换算克数。
- `goal_calculator.dart`：`GoalCalculator`。
- `weekly_statistics.dart`：从 ahkurdev/Calories（Caloris，MIT，commit `847682b`，
  Copyright (c) 2026 Ahmad Kurniawan）移植的 `HealthStatisticsCalculator` 日/周统计规则：
  周均只按有记录的天数求平均（缺测日不补 0）、计日天数、活跃天数、体重按时间首尾变化、
  高频食物前五名（计数降序、同数按名称升序），以及面向摘要的 `toAiJson()`。

## 公式与常量

- **BMR（Mifflin-St Jeor）**：男 `10W + 6.25H - 5A + 5`；女
  `10W + 6.25H - 5A - 161`（W=kg，H=cm，A=岁）。
- **TDEE**：`BMR × activityMultiplier`；`ActivityLevel` 提供 1.2 / 1.375 / 1.55 /
  1.725 / 1.9。`GoalInputs.bmr` / `tdee` 可显式覆盖派生值。
- **热量差**：`1 kg ≈ 7700 kcal`，`kcalPerDayPerWeek = 7700 / 7`。
  - 减脂缺口钳制在 `300..1000 kcal/天`（默认配速 0.5 kg/周）。
  - 增重盈余钳制在 `150..600 kcal/天`（默认配速 0.25 kg/周）。
- **热量下限/上限**：下限 `max(1200 女 / 1500 男, 1.1 × BMR)`；增重上限
  `min(2.2 × BMR, TDEE + 700)`。
- **宏量目标**：蛋白质减脂 `2.0 g/kg`、其余 `1.8 g/kg`（4 kcal/g）；脂肪减脂
  `27%`、其余 `30%`（9 kcal/g）；碳水取剩余热量（4 kcal/g），下限 0。
- **BMI**：`kg / m²`；健康参考区间常量 `18.5..27.5`，`BmiCategory` 使用 WHO
  阈值 18.5 / 25 / 30。颜色与文案由展示层决定。
- **ETA**：`ceil(|目标体重 - 当前体重| / 每周配速)`；维持、无目标、配速 ≤ 0 或
  差值 < 0.1 kg 时为 0。
- **警告**：配速被钳制 → `GoalWarning.paceClamped`；目标热量与预期差超过 1 kcal
  → `GoalWarning.targetCaloriesClamped`。
- **宏量归一化**：百分比先钳到 0..100 并保留 1 位小数；若蛋白 + 碳水已超过 100%
  则按比例缩放并把脂肪置 0，否则由脂肪吸收舍入误差使合计恰为 100%。
  `gramsFromPercentages` 使用默认 `20/50/30` 比例，非有限或负输入抛
  `ArgumentError`。

## 注意

所有输出均为一般健康管理估算，**不是医疗建议**；临床决策请咨询专业人员。

## 许可声明

本目录包含两份 MIT 许可作品的改编：Copyright (c) 2026 qtuwn（Calories-Tracking，
`goal_calculator.dart` / `goal_models.dart` / `macro_utils.dart` / `bmi_calculator.dart`）与
Copyright (c) 2026 Ahmad Kurniawan（Caloris，`weekly_statistics.dart`）。Permission is hereby
granted, free of charge, to any person obtaining a copy of this software and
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
