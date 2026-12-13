# golden_screenshot 试用

在现有 `tool/screenshots/` 之外，用 [golden_screenshot](https://pub.dev/packages/golden_screenshot) 做最小试跑：设备框、`testGoldens`、模糊比对、按 locale/设备分子目录。

**不是**替换 `tool/screenshots/generate.dart`；不改动该生成器。试用代码全部在本目录；Today 用例只只读引用 `simulated_fakes_*` 作为数据夹具。

## 依赖

主工程 `dev_dependencies` 已加 `golden_screenshot: ^12.2.0`。

## 运行

```powershell
cd Luminous
# 最小探针（假页面）
flutter test tool/golden_screenshot/smoke_test.dart --update-goldens

# 真实首页（Today）
flutter test tool/golden_screenshot/home_test.dart --update-goldens
```

产物：

```text
outputs/golden_screenshot_trial/en-US/images/phoneScreenshots/probe.png
outputs/golden_screenshot_trial/zh-CN/images/phoneScreenshots/today.png
```

（`outputs/` 已 gitignore。）

### 已知坑（试用结论）

1. **不要** `import package:flutter/material.dart`：本包与 Luminous 都依赖 `material_ui`，`ThemeData`/`Scaffold` 会双定义冲突；只用 `material_ui` + `flutter/widgets.dart`。
2. 自定义 `locale: zh_CN` 时必须挂 `flutter_localizations` 的 Material delegates，否则 `AppBar` 报 `No MaterialLocalizations`。
3. iPhone/Mac 设备帧要 Apple SF 字体：`dart run golden_screenshot:download_apple_fonts`（Windows 需 7-Zip 在 PATH）。smoke 先只跑 Android。
4. 全应用页面不要套 `ScreenshotApp`：`LuminousApp` 已有 `MaterialApp`；试用首页用 `ScreenshotFrame.noFrame` + `find.byType(LuminousApp)`。

## 对照现有生成器

| | `tool/screenshots` | 本试用 |
|---|---|---|
| API | `matchesGoldenFile` 手写 | `testGoldens` + `expectScreenshot` |
| 设备框 | 自管 viewport | `ScreenshotApp` / 或 noFrame |
| 模糊比对 | 像素级 | 默认约 1% |
| 全应用 catalog | 有 | 无（smoke + today） |
