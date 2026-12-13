# luminous_screenshots

Luminous 页面目录截图：**YAML catalog**、包内 **`output/`**、宿主生成器。

## 布局

```text
pkgs/screenshots/
  catalog/           # 声明式页面目录（唯一真相）
  fixtures/data/     # YAML 夹具数据（连接器等）
  host/              # 依赖 App 的生成器与 Simulated*（由 Luminous flutter test 编译）
  lib/               # catalog domain + YAML loader（本包，不依赖 luminous）
  tool/generate.dart # 入口
  output/            # 产物（gitignore）
```

本包 **pubspec 不依赖** `luminous`（避免 path 环与超长 `pub get`）。`host/` 在 analyzer 中排除，运行时由 App 的 `flutter test` 编译。

## 运行

在 `Luminous/`：

```powershell
flutter test pkgs/screenshots/tool/generate.dart --update-goldens

# 单页
flutter test pkgs/screenshots/tool/generate.dart --update-goldens `
  --plain-name "generate shell/today"
```

产物：

```text
pkgs/screenshots/output/
  png/<module>/<platform>/index.png
  png/<module>/<platform>/<page>-scrolled.png
  png/<module>/<platform>/long/
  png/<module>/<platform>/components/
  MANIFEST.md
  _rendered_text.txt
```

平台：`phone`（1344×2992）与 `desktop`（2560×1600）。只出 PNG（已去掉 webp 流程）。

## Catalog

见 [catalog/README.md](catalog/README.md)。e2e 设备截图同一份 YAML：

`integration_test/screenshots/page_catalog_screenshot_test.dart`

## 依赖方向

- App `dev_dependencies` → `luminous_screenshots`（path）
- `luminous_screenshots` → 仅 `yaml` / `meta`（无 App）
- `host/*` → `package:luminous` + `package:luminous_screenshots`（测试编译）
