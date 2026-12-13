# Page-catalog screenshot generator

Renders every page in the app's screenshot catalog at the Pixel 8 Pro frame
(1344×2992 px @ dpr 3) **with simulated data**, on the host, in well under a
minute — plus a set of extra captures for capabilities whose interesting state
only exists after a tap (proposal confirmation, expanded tool sources, the photo
recognition dialog).

This is not the e2e path. The Android `integration_test` harness needs an
emulator and roughly 3 s per page; `flutter_test` drives a fake clock and
rasterizes on the host, so the whole set finishes in one pass.

## Run

```powershell
cd Luminous
flutter test tool/screenshots/generate.dart --update-goldens
```

Outputs land in `outputs/screenshots/` (gitignored). Every capture is addressed
along three axes — **module / platform / frame** — and rendered to two formats
under one root:

```text
outputs/screenshots/
  png/                              ← generate.dart writes this
    medicine/
      phone/
        index.png                   模块根页
        index-scrolled.png          首屏以下的翻页帧
        search.png                  二级页
        search-scrolled.png
        long/
          index.png                 整页长截图
      desktop/
        index.png                   同一页面的桌面档，与手机档并排
        search.png
    settings/ assistant/ auth/ scan/ generative/ …
  webp/                              ← to_webp.dart derives this, same tree
```

Rules the path encodes:

- **module** is the feature the page belongs to. The five tab roots are one
  catalog group (`shell`) but five modules — each belongs to the tab it opens —
  so `today/phone/index.png`, not a `shell/` bucket.
- **platform** is the frame size: `phone` (1344x2992) or `desktop` (2560x1600).
  The same page at both sizes sits side by side under one module, which is what
  makes the comparison reviewable.
- **frame** is the suffix, not a numbering prefix: no suffix for the first
  screen, `-scrolled` for a page-turn frame, and `long/` for the whole page at
  dpr 2 (it is an order of magnitude taller, so it cannot share the directory).
- **page** carries no module name and no `1_`/`2_` ordering prefix. A module's
  own root page is `index`, matching how a landing page is named on the web.

`MANIFEST.md` and `_rendered_text.txt` stay at the root of `outputs/screenshots/`.

### WebP

`png/` is ~23 MB for the full set; `webp/` is ~5 MB at width 1000 / quality 80.

```powershell
$env:SHARP_PATH = 'D:/path/to/sharp'
dart run tool/to_webp.dart --src outputs/screenshots/png --dst outputs/screenshots/webp
```

`tool/to_webp.dart` is a general PNG→WebP converter: it mirrors the source tree
into the destination, and every knob (width, height, quality, effort, lossless,
overwrite, dry-run) is a flag — `--help` lists them. It has no knowledge of
screenshots. Point it at any directory.

It skips files whose target is newer than the source, so after a partial
regeneration only the changed captures are re-encoded; `--overwrite` forces a
full pass. `--dry-run` prints the plan without writing.

`sharp` is not a Dart dependency; `SHARP_PATH` (or `--sharp <path>`) points at
the package. It does not need to be inside this repository.
## 桌面档

除手机档（Pixel 8 Pro 448×998 @ dpr 3）外，同一份 catalog 还会再生成一档桌面尺寸：

| 档位 | 逻辑尺寸 | dpr | 窗口 chrome | 输出 |
| --- | --- | --- | --- | --- |
| phone | 448×998 | 3 | `false` | `<tab>/` 与 `long/` |
| desktop | 1280×800 | 2 | `true` | `desktop/` |

1280 落在 M3 `large` 档（≥1200），侧边栏、分组标签、三层底色与桌面密度都会出现。
`desktopChrome: true` 让窗口按钮与拖拽区一起入镜——那是桌面端自身的验收对象，
用手机档的 `false` 截出来看不到。

桌面档覆盖两级页面，与手机档一一对应：

- **一级页**（五个 tab 根页，`shell` 组）→ `<tab>/desktop/index.png`，5 张；
- **二级页**（其余全部分组）→ `<module>/desktop/<page>.png`，与手机档同名，
  避免与一级页在同一个目录里重名。

只截首屏，不产出 `_scrolled` 与整页长截图（`longCapture: false`）：桌面内容区一次
能容纳更多，而 1280×800 的整页图会是一张高度远超宽度的怪图。

```powershell
# 只跑桌面档（一级页 + 二级页抽样）
flutter test tool/screenshots/generate.dart --update-goldens --plain-name "generate desktop/"
```


每种页面产出：

| 帧 | 文件 | 何时产出 |
| --- | --- | --- |
| 首屏 | `<page>.png` | 总是 |
| 滚到底 | `<page>-scrolled.png` | 内容溢出一屏的一半以上时 |
| 长截图 | `long/<page>.png` | 内容溢出一屏时（整页，dpr 2） |

**每一帧都是设备视口**：手机档 1344×2992，桌面档 2560×1600，长截图除外。
截图集里不允许出现被裁短的「尾帧」——比例本身就是评审对象之一。

### 滚动帧：直接滚到底

以前是「滚到 `maxScrollExtent × 0.55` 再截一张」，结果是：

- 只冒头一点点的页面（提醒详情/提醒编辑只溢出十几像素）第二帧和首屏几乎
  逐像素相同——纯粹是重复图；
- 高出好几屏的页面（用药 3 屏、回顾 2.7 屏）只到中段，页面尾部没有任何帧；
- 对话类页面进页面时已经贴底，再往下拖不动，「滚动后」= 首屏原样。

现在是**滚到 `maxScrollExtent`（页面底部）**再截一张完整视口（`_bottomScrollOffset`）：
第二帧看到的是页面尾部，与首屏在纵向错开半个屏以上，不会出现「几乎相同」的重复图。
溢出不足半屏的页面不产这一帧（那点位移就是首屏复制，尾部由长截图覆盖）。

### 长截图高度包含页面 chrome

长截图的帧高是「内容总高 + chrome」（`_frameHeight - viewportDimension`，即底部
tab bar / 安全区）。只按内容高画帧时，滚动视口会跟着缩小同样多，最后一屏会被
骨架裁掉一截——页面尾部看起来是被切断的。

extras（同路由的特定状态：弹层、抽屉、候选面板）不产出滚动帧与长截图——它们
的状态本身不占整页，滚动帧只会是首屏的原样复制。

搜索页（`/medicine/search`）是**提交驱动**的：生成器必须补一次 `submitQuery`，
只写 `updateQuery` 会截到「输入框有字、下面一片空白」。回顾页趋势的三个维度
同理：中文字面量在页面里出现三次，`find.text('饮水').last` 打到的是图例，正确做
法是通过 `reviewTrendDimensionProvider` 选中维度。

顶部不渲染桌面窗口条：生成器给 `LuminousApp` 传 `desktopChrome: false`，
否则在 Windows 上跑测试会把「最小化/最大化/关闭」画进移动端页面截图。

To iterate on a few pages, filter by test name:

```powershell
flutter test tool/screenshots/generate.dart --update-goldens --plain-name "reminder"
```

Then tile the results into contact sheets:

```powershell
python tool/screenshots/contact_sheet.py outputs/screenshots build/contact
```

## Component crops

### 按 key 导出（首选）

组件要进组件库时，不要在源码之外猜它的边界。把目标包进 `Exportable`
（`lib/core/widgets/common/exportable.dart`），在 `generate.dart` 的
`_componentCaptures` 里登记同一个 key，跑一次截图就会多出
`<module>/<platform>/components/<name>.png`：

```dart
Exportable(
  capture: const ComponentCapture(
    key: Key('component:medicine-home-search-bar'),
    name: 'home-search-bar',
    note: 'Medicine home search entry',
  ),
  child: MedicineSearchBar(...),
)
```

截的是那个重绘边界自身的像素，所以不含页面背景、不含相邻区块，命名也不需要
OCR。位图按设备像素比产出（手机档 3x、桌面档 2x），与页面帧同档。key 找不到时
生成器记进 `missingComponents` 并在 teardown 里报告，不会让整轮失败。

### 兜底：整页裁剪

没法给源码加 `Exportable` 时才走这条路——UI 一改就要重跑截图、OCR 和人工复核。

`crop_components.py` cuts **meaningful blocks** out of the captures — a section
title together with its card/list (``健康档案`` + five rows), a labelled form
field, a chip row, a dialog — so they can be reused as a component library.
Output lands in `outputs/components/<group>/` plus a `MANIFEST.md` mapping every
crop back to its source capture and pixel box.

```powershell
# first run: OCR labels the crops and drops skeleton/placeholder blocks
python -m pip install --target %TEMP%\ocr-libs rapidocr-onnxruntime
python tool/screenshots/crop_components.py --ocr-libs %TEMP%\ocr-libs

# later runs reuse outputs/.ocr-cache (per-capture OCR result keyed by hash)
python tool/screenshots/crop_components.py --ocr-libs %TEMP%\ocr-libs
```

Without `--ocr-libs` the script still runs (`--no-ocr` explicitly), but names
fall back to `<capture>__<index>.png` and flat skeleton bars cannot be dropped.

How it decides what a component is:

1. the page canvas colour is the mode of the capture's border ring;
2. foreground = pixels that differ from that canvas;
3. connected components over that mask (row run-lengths + union-find, no
   scipy/cv2 dependency); a near-full-screen sheet (chat/dialog) is segmented a
   second time from its own fill colour, so bubbles on it are found;
4. keep only surface-like blobs: high fill ratio (text lines and blurred
   ghosts fail), minimum size, and **clear of the frame edges** — a block the
   viewport cuts off is the "incomplete" case;
5. dialog captures (dimmed scrim) keep only the bright panel;
6. blocks are grouped into meaningful units: a section title plus the list it
   heads is one block (rows continue while gaps stay small), and rows of
   neighbouring chips/tabs/segmented controls are joined into one block; a
   list the viewport cuts off falls back to its fully visible rows;
7. blocks with no OCR text and no saturated accent colour are skeleton bars and
   are dropped;
8. crops are deduplicated by content hash (identical captures and repeated
   widgets are written once).

Only phone captures (portrait) are processed: `desktop/` and landscape frames
are a different viewport class, and `long/` duplicates the same pages at
another scale.

## How it works

`generate.dart` imports only the **catalog constants** from
`integration_test/screenshots/page_catalog_screenshot_test.dart` — the list of
routes and file names. It does not import or reuse any e2e fixture, page
helper, or fake data.

For each catalog entry it:

1. sets the frame size and device pixel ratio on `tester.view`;
2. builds a fresh `ProviderContainer` with `retry: null` (see below) and mounts
   `LuminousApp`;
3. navigates with `router.go(...)` (taps would be far more brittle across ~45
   pages);
4. pumps until settled and captures via `matchesGoldenFile`.

### Extra captures

The catalog is one shot per route, so `_extraCaptures` adds states that a
single at-rest route cannot show. They reuse the same pump/capture path and are
numbered after the catalog (`46`–`54`):

| Shot | Surface |
| --- | --- |
| `46_assistant_write_proposal` | `create_daily_record` draft awaiting confirmation |
| `47_assistant_write_confirmed` | the same proposal after the server-side approve |
| `48_assistant_source_detail` | source strip expanded: coverage / confidence / ambiguities / citation |
| `49_assistant_capabilities` | capability panel tool list (incl. a non-permitted tool) |
| `50_assistant_conversations` | conversation drawer with recent conversations |
| `51_assistant_replaced_answer` | regenerated answer: the superseded bubble greyed with「已替换」 |
| `52_scan_photo_method_picker` | OCR vs AI recognition method sheet |
| `53_scan_photo_recognize_ocr` | OCR-path recognition result |
| `54_scan_photo_recognize_ai` | AI-path result with the candidate list expanded |

Extras drive real widgets (`showMedicineBoxScanSheet`, `MedicineRecognizeDialog`,
`AssistantProposalCard`) — none of them is a screenshot-only mock-up, and the
assistant fixture is injected through `SimulatedAssistantRepository(conversation:)`
rather than by editing `lib/`.

Two details make the scan extras work:

- **Dialog host context.** The app's `Localizations`/`Navigator` live *inside*
  `LuminousApp`, so the root element has neither. `_hostContext` takes the
  navigator's first child, which is what a real `onPress` callback receives.
- **Image decode.** `Image.file` reads asynchronously and never completes in the
  fake-async zone, so the 60×60 box thumbnail captures blank. The generator
  synthesises the photo and precaches the `FileImage` inside `tester.runAsync`
  first.

### Things that will bite you

- **Fake clock, not wall clock.** `tester.pump(Duration)` advances a fake clock,
  which is why a page takes ~0.7 s on the host instead of ~3 s on a device.
  Anything compared against `clock.now()` (e.g. a proposal's `expiresAt`) must
  be anchored to the real clock, or the card renders as expired.
- **Fonts.** `flutter_test` rasterizes with a test font that draws every glyph as
  an empty box. Real faces must be registered under the exact family names the
  app asks for — notably `packages/forui/Inter` for CJK, plus the Forui
  Lucide/Phosphor icon families. Registering a CJK face under a made-up name
  silently does nothing. The generator reads the CJK face from the host
  (`C:\Windows\Fonts`), so the captures are not portable beyond Windows without
  adjusting `_cjkFontCandidates`.
- **`matchesGoldenFile` is the only usable raster path.** Manual
  `RepaintBoundary.toImage` + pump deadlocks in this binding
  (flutter/flutter#49317).
- **Pending timers fail the capture.** `AutomatedTestWidgetsFlutterBinding`
  asserts that no timer outlives the widget tree. Two causes were fixed here:
  Riverpod's auto-retry timers (disabled with `ProviderContainer(retry: ...)`)
  and disposal registered via `addTearDown`, which runs *after* the invariant
  check. Disposal now happens inside the test body, followed by explicit
  `pump(Duration.zero)` / `pump(1s)` / `pump(5s)` drains.
- **Plugin channels.** Without stubs, the bootstrap throws
  `MissingPluginException` for `window_manager`, `path_provider`,
  `package_info`, `connectivity`, `permission_handler`, and `mobile_scanner`.
  All are stubbed in `_installPlatformStubs()`. `PermissionStatus` and the
  scanner's authorization state are **positional ints** (`1` = granted /
  authorized); the scanner's `state` method returns that int, while `start`
  returns the view configuration.
- **Placeholder ids.** The catalog points at e2e fixture ids
  (`e2e-allergy-1`, `__mock_cn_ibuprofen__`, …). `_resolveRoute` rewrites those
  onto the simulated dataset so the committed catalog stays untouched.
- **Collapsed sections capture as headers only.** The medicine detail is an
  accordion, and every section starts closed. A plain route capture of
  `medicine/detail-drugbank-reactions` therefore showed six section headers and
  no reactions at all — the frame had to be discarded. `screenshotCatalog` is
  `const`, so it cannot carry the `prepare` closure that opens the section;
  those taps live in `catalogPrepares` in `generate.dart`, keyed by `group/id`,
  and `runCatalogPrepare` merges them with the catalog's own `prepare` field.
  **Any capture of an accordion-spawned surface needs an entry there.**

## Simulated data

All content under `simulated_fakes_*.dart` is authored for this generator: a
plausible mid-use account (陈静, 2026 dates, 高血压 + 2 型糖尿病, three current
medicines, penicillin/pollen allergies). **No e2e fixture is reused**, and
cross-page coherence is deliberately not a goal — only that every page renders
populated rather than as an empty/error state.

- `simulated_fakes_shell_a.dart` — Today / Record / DailyRecord / Review dashboards
- `simulated_fakes_shell_b.dart` — Mine / medicine box / health context / suggestions
- `simulated_fakes_misc.dart` — notifications, reminders, assistant, health sync,
  search, risk check, legal, support, settings (incl. MCP connectors / skills),
  scan, medicine detail
- `simulated_fakes_review.dart` — event review + review history
- `simulated_fakes_assistant.dart` — the extra assistant conversations (pending /
  confirmed write proposal, rich tool envelope, replaced answer) and the
  medicine-box recognition results

Review-section fixtures must use the **real contract fact codes**
(`health_event`, `observed_changes`, `completed_actions`, `active_check_in`);
a wrong code renders the section's "暂时无法展示这部分内容" fallback. The same
applies to assistant tool ids: `localizeToolName` maps a fixed set, and an
unknown id falls back to the raw id.

`_ensureBoxPhoto` draws the recognition dialog's box "photo" into the system
temp directory at capture time, so there is no committed binary; it is fixture
decoration, not app content.

### Why the auth and reminder providers are overridden directly

Two seams read a different provider than the obvious repository:

- The five shell tabs render signed-out unless `authSessionProvider` is
  overridden, so the generator installs a simulated signed-in session.
- The reminder pages read `medicineReminderRemoteDataSourceProvider` rather than
  `reminderRepositoryProvider`, so overriding only the repository leaves them on
  the real network path. The generators override the presentation providers too.

