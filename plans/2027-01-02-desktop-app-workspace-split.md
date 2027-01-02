---
status: active
owner: frontend
updated: 2027-01-02
---

# 双应用 pub workspace 拆分与桌面工作台重建

Created: 2027-01-02

> 状态：**待实施**。范围：Luminous 仓库结构改造（`apps/mobile` + `apps/desktop` +
> 共享 packages，Dart pub workspace）、共享业务层抽取、桌面端独立 presentation 与
> 工作台重建、移动端平板 shell 预留。Web 与鸿蒙在拆分期间保持现有构建可用。
>
> 实施完毕后删除本文件；稳定结论搬进 `docs/reference/architecture.md`、
> `docs/reference/routing.md`、各 feature README 与根 `AGENTS.md`。
> 不触碰工作树里已有的插件相关 dirty 改动。

## 一、结论与目标形态

采用 **双 Flutter 应用 + 共享业务包的 Dart pub workspace**，不再走“单 app 内靠
`Breakpoints` 切两套壳”的路线：

- **apps/mobile**：Android / iOS / 鸿蒙的发布二进制（手机 + 平板共用同一个商店条目）。
  内部保留 `PhoneShell` 与新增 `TabletShell` 两套 presentation/壳；不包含桌面工作台。
- **apps/desktop**：Windows / macOS / Linux 的独立 Flutter 应用。独立入口、路由、
  composition root、窗口管理、插件集合与桌面 presentation；承载三栏工作台、多标签、
  命令面板、快捷键、Inspector、表格与桌面分屏登录。
- **packages/**：业务与基础设施共享，不放任何页面/壳/路由表：
  - `luminous_core`：现有 `lib/core` 中平台无关基础设施 + `lib/shared`（网络、数据库、
    存储、认证/推送契约、日志、插件协议、平台端口等）；不含桌面/手机壳。
  - `luminous_features`：各 feature 的 `domain/`、`data/`、`application/`，以及
    与 UI 无关的 presentation state/controller/view-model（列表分页筛选、表单状态、
    任务轮询、错误映射等）。先单包聚合、内部按 feature 分层，稳定后再按需拆 headless
    子包，避免一次生成几十个包。
  - `luminous_design`：设计 token、主题、字体、图标、基础控件，以及手机/平板/桌面
    共用的自适应原语（pane、可拖宽分栏、InspectorHost、DataTable、DesktopSheet 等）。
  - `luminous_l10n`：ARB 合并/生成与共享本地化包。
  - 现有 `generated/lucent_api`、`pkgs/luminous_native_bridge`、`pkgs/llama_native`、
    `pkgs/paddle_ocr_native-0.1.1` 变为 workspace 成员（保留现有路径，避免无意义搬迁）。
  - `pkgs/screenshots` 保留开发工具包，但 host 改为按 `mobile` / `desktop` 分别驱动。

核心原则：

1. **业务不复制**：domain/data/application/controller 只存在共享包里一份；两个 app
   不各自实现仓储或业务规则。
2. **展示彻底分开**：每个 app 拥有自己的 `main.dart`、路由表、shell/工作台、页面与
   布局、DI/ProviderScope overrides、平台插件集合与平台适配器。桌面与手机不共享页面
   骨架；只共享设计 token、基础控件和少量明确标为“内容组件”的可复用片段。
3. **编译期边界**：apps 可依赖 packages，packages 不可依赖 apps；apps 之间不互相
   依赖。依赖不写进 `pubspec.yaml` 就编译报错（analyzer 规则提升为 error）。
4. **平板在 mobile 内解决**：Android/iOS/鸿蒙商店是单二进制，不能为平板拆第二个
   mobile app；平板作为 `apps/mobile` 内的第三套 `TabletShell`/presentation，复用
   `luminous_design` 的自适应原语。
5. **Web 暂不拆第三个 app**：拆分期间 Web 继续留在 `apps/mobile` 现有部署链路；
   Web 是否改用桌面工作台 presentation/独立 `apps/web` 另立决策，不在本计划里顺手做。

## 二、依据：其他项目的成熟做法（2027-01 调研）

- **Sesori Apps Monorepo**：`client/app`（mobile shell）与 `client/desktop`
  （desktop shell）是独立 Flutter app；共享纯 Dart `module_core`（业务/仓储/cubits）、
  `module_app_ui`（l10n、共享自适应 UI）、`module_prego`（设计系统）、
  `module_auth`/`module_persistence`；壳专属 DI、导航回调、平台策略只留在各自 app。
  与本计划最接近。
- **mattioli.OS (Evolve)**：独立 `mobile/` 与 `desktop/` Flutter 客户端，共享本地 Dart
  核心包（sync/verification/targets）。
- **Nivio**：`nivio_mobile`、`nivio_desktop` 等独立包；桌面端需要替换
  `google_sign_in`/Firebase stub，因为 Windows 没有对应实现——平台插件能力差异是独立
  app 的现实理由。
- **Very Good Ventures Feature-First Clean Architecture**：`apps/*` 只做组合；feature
  按 domain/data/presentation 分独立包，可存在只有 domain/data 的 headless feature；
  包边界由 pubspec + analyzer (`depend_on_referenced_packages`、
  `implementation_imports`) 强制。
- **Moodiary**：Dart pub workspace + `foundation → core → feature_base → feature → apps`
  单向分层，适合参考 workspace 与检查脚本，但它是单 app。
- **Dart 官方 pub workspaces**：单根 `pubspec.yaml` 声明成员，单 lockfile + 单
  `package_config.json`，降低 analyzer 内存并强制统一依赖解析。
- **Flutter Google Earth 案例**：mobile 与 desktop 两套 UI flavors 按设备选择、会话内
  保持稳定；说明两套交互是合理产品形态，本计划进一步把 flavor 提升为 app 边界。

## 三、现状基线（2027-01-02）

- 当前 Luminous 根即唯一 Flutter 应用包（`name: luminous`），`pkgs/*` 与
  `generated/lucent_api` 已通过 path 依赖作为准 workspace 成员。
- 代码按 feature 垂直切片（37 个 feature、约 81 个 `presentation/pages` 页面），
  `lib/features/<f>/{domain,application,data,presentation}` 由
  `luminous_lints --clean-layers` 约束。
- 桌面端已有局部实现：`ShellPage` 在 `width >= Breakpoints.desktop` 时切侧栏、
  `DesktopTabShell`、Today 桌面双栏、`DesktopDetailPane`（目前仅支持药品详情）。
  但多数页面仍走 `PageScaffold` 手机壳，`Breakpoints.*` 散落 109 处，登录页仍是
  手机表单居中；不存在独立桌面 presentation 或多标签工作区。
- 平台插件混在同一个 pubspec：移动专属（JPush、health、scanner/OCR、workmanager、
  local notifications 等）与桌面专属（window_manager、window chrome 等）共处；
  desktop 平台也存在 `url_launcher_windows` 等窗口/平台差异。
- 工具链全部以根包为中心：`scripts/contract/bootstrap.dart`、`scripts/docs/generate.dart`、
  `scripts/workflows/*`、`tool/luminous_lints`、`pkgs/screenshots/host`（import
  `package:luminous/...`）、`.github/workflows/deploy-*.yml`、鸿蒙 `ohos/rawfile`
  指向根 `build/web`。

## 四、实施步骤

### 4.1 建立 pub workspace 与共享包骨架（保持应用行为不变）

1. 根 `pubspec.yaml` 改为 workspace 协调入口（或先保留根 app 并添加 workspace 成员，
   再在 4.2 把 app 迁入 `apps/mobile`）；所有成员 pubspec 加 `resolution: workspace`，
   根生成唯一 `pubspec.lock` 与 `.dart_tool/package_config.json`；删除成员各自的
   lockfile。
2. 现有 `pkgs/luminous_native_bridge`、`pkgs/llama_native`、
   `pkgs/paddle_ocr_native-0.1.1`、`pkgs/screenshots`、`generated/lucent_api` 纳入
   workspace；确认 hooks（`sqlite3mc`）、native assets 在 workspace 下仍正常。
3. 抽 `packages/luminous_design`：先迁移现有 `lib/core/design`（tokens/theme/layout）
   与不依赖 feature 的通用 widgets（`core/widgets` 中纯 UI 原语）；桌面/平板共用原语
   （`WorkspacePane`、`MasterDetailLayout`、`InspectorHost`、`ResizableSplit`、
   `DataTable`、`DesktopSheet`、`CommandPalette`、`ShortcutScope`、`ContextMenu`）
   在该包新增并配套 widget tests；用 Forui 已有的 resizable/menu/dialog 等能力优先，
   不自写重复交互。
4. 抽 `packages/luminous_l10n`：把 ARB 合并、`flutter gen-l10n` 与生成产物移入共享包；
   更新 `scripts/l10n/arb_tools.dart` 与 `scripts/contract/bootstrap.dart`；两个 app
   依赖同一 l10n，不再各自生成一份文案。
5. 抽 `packages/luminous_core`：
   - 迁移 `lib/shared/domain` 与 `lib/core` 中平台无关部分（network、database、
     storage、auth、push、logger、plugins、config、utils、analytics、feedback、forms、
     errors、i18n、router 常量/动作映射/深链规则等）；
   - 处理含 Flutter/平台依赖的 core 文件：Flutter 依赖可进 Flutter package，平台
     通道/原生适配保留端口接口，由各 app 注入；
   - `lib/core/widgets`、`lib/core/design`、`lib/core/theme` 只留共享控件；页面级
     控件下沉到对应 app。
6. 抽 `packages/luminous_features`：
   - 迁移全部 feature 的 `domain/`、`data/`、`application/`；
   - 审计 `presentation/providers`：与 UI 无关的 controller/view-model/表单状态/列表
     分页筛选/定时刷新迁移到 `luminous_features` 的 `presentation_state`（或
     feature 的 `application` 适配层），纯 Widget/页面/布局/仅 UI 的 provider 留 app；
   - 保留四层 lint 规则，路径改为多包扫描；`luminous_lints --clean-layers` 与
     `scripts/arch/guard.dart` 配置更新到 workspace，新增包间依赖规则：
     apps → packages 单向、packages 不 import apps、feature 不 import 其他 feature 的
     内部层；
   - analyzer 根配置把 `depend_on_referenced_packages`、`implementation_imports`
     提升为 error。
7. 平台插件清单审计：按每个依赖标注 `mobile` / `desktop` / `shared` / `web`，
   拆分 `apps/mobile/pubspec.yaml` 与 `apps/desktop/pubspec.yaml` 的依赖集合；
   共享包只声明自身真正需要的依赖。形成对照表并落到各自 pubspec 注释与文档。
8. 该阶段验收：`dart pub get`（workspace 根）、`flutter analyze`、共享包单测通过；
   现有 app 仍能 `flutter test`、构建（至少 analyze + host tests；平台构建在下一阶段
   迁移后回归）。

### 4.2 迁移现有应用为 `apps/mobile`

1. 把根 Flutter app 迁入 `apps/mobile`（`luminous` → 包名 `luminous_mobile`，下同）：
   迁移 `lib/app`、`lib/main.dart`、各 feature 的 **mobile presentation**、`android/`、
   `ios/`、`ohos/`、`assets/`（拆分共享/应用资产）、`l10n` 引用、启动图标/闪屏配置、
   `web/`（暂定保留现有 Web 部署）；桌面壳相关代码（`features/shell/.../desktop*`,
   `DesktopSidebar`、`DesktopDetailPane`、`DesktopTabShell`、桌面专属页面分支）从
   mobile presentation 中移除，准备迁往 `apps/desktop`。
2. `apps/mobile/lib/app` 只保留移动端组合根：手机/平板路由、ProviderScope overrides、
   移动平台适配器（JPush、health、scanner/OCR、通知、后台同步、深链等）；移动专属
   依赖留在 `apps/mobile/pubspec.yaml`。
3. 恢复手机端原有行为：`PageScaffold`、底部导航、手机 push 页面、`Breakpoints.desktop`
   相关分支清理（mobile 不再有桌面壳判断）；回归并更新既有测试与
   `pkgs/screenshots` host（import 改到新包名/路径，catalog 保留 phone 档）。
4. 更新工具链与 CI 路径：`scripts/support.dart` 的 repoRoot/各子 root、
   `scripts/contract/bootstrap.dart`、`scripts/docs/generate.dart`、生成模板、`tool/`
   脚本、`flutter test`、`.github/workflows/ci.yml`、`deploy-android.yml`、
   `deploy-ios.yml`、`deploy-harmonyos.yml`、`deploy-web.yml`（web 暂用
   `apps/mobile` 构建）、`ohos/` 内 Web 制品路径与断言。
5. 验收：`apps/mobile` 的 `flutter analyze`、`flutter test`、至少 Android debug/
   runner 构建与 web release 构建通过；鸿蒙 workflow 路径检查通过；移动端视觉无回归。

### 4.3 新建 `apps/desktop` 与桌面工作台

1. 新建独立 Flutter 应用 `apps/desktop`（Windows/macOS/Linux runners），仅依赖
   `luminous_core`、`luminous_features`、`luminous_design`、`luminous_l10n`、
   contracts/native 包与桌面插件（`window_manager`、`desktop_drop` 等）；不依赖
   `apps/mobile`。
2. 桌面组合根与壳：
   - `DesktopWorkbenchShell`：左侧可收起侧栏 / 顶部面包屑与操作栏 / 中央工作区 /
     右侧可拖宽 Inspector 或 Assistant Dock；
   - **工作区多标签**：打开/关闭/切换/固定/恢复标签，标签承载实体或工作区视图
     （药品详情、记录编辑、报告、设置页等）；标签状态、选中实体、筛选、分栏宽度
     持久化到本地 KV（后续可接 Lucent 布局同步）；支持 `Ctrl/Cmd+W`、`Ctrl/Cmd+Shift+T`
     等桌面快捷键；
   - 全局 `CommandPalette`（`Ctrl/Cmd+K`）与快捷键注册表，统一命令/动作/路由入口；
   - 通用 `InspectorHost`：支持多目标类型（药品、记录、通知、设置子项、模型、连接器、
     运行器等），可 pin/dock/关闭；`DataTable`/列表多选/排序/筛选/右键菜单；
   - 桌面 `main.dart` 挂 `window_manager`、桌面窗口标题栏/拖动区、尺寸与最小窗口约束；
3. 桌面 presentation（各 feature 在 `apps/desktop/lib/features/<f>/presentation` 内
   独立实现，只复用共享内容组件）：
   - **认证**：左右分屏登录/注册/找回密码（品牌侧 + 表单卡），Enter 提交、inline 错误、
     桌面 OAuth/Passkey 入口、环境/账号状态；不套手机 `PageScaffold`；
   - **Onboarding**：桌面设置向导/任务清单，可跳过、可回看；
   - **Today**：可编辑 widget 网格 dashboard，右侧可选 Today 议程/助手 Dock；
   - **Record**：时间线/日历 + 记录表 + 右侧详情/编辑侧板；新建/编辑侧板内多列字段、
     批量操作、拖拽分类；
   - **Medicine**：药品目录表格/筛选/对比 + 右侧 Inspector；提醒编辑侧板；搜索接入
     CommandPalette；
   - **Review**：筛选/历史 + 报告画布/预览 + 导出/分享侧栏；
   - **Mine/Settings**：设置中心左侧导航 + 内容 + 子项详情；账号/安全中心/会话/AI
     模型/连接器/Runner/Channel/Plugin 列表-详情表格；
   - **Assistant**：常驻右栏/可拖宽 Dock、线程列表、文件拖放；
   - **Customizer**：桌面 WYSIWYG 布局工作室（设备预览、拖拽缩放、属性面板）；
   - **Scan / Search / Notifications / Clinic / Legal / Plugins**：按桌面交互重写
     （上传/拖放/面板/命令面板/收件箱，消灭手机全屏 push 与底部 sheet）。
4. 桌面端不 import `apps/mobile` 的任何代码；共享能力通过 packages 提供。若发现
   某内容组件两端确实相同（如药品详情正文、图表卡片），下沉到
   `luminous_design`/共享内容包并补两端测试，不复制。
5. 桌面端验收：`flutter analyze`、`flutter test`、Windows/macOS/Linux 至少本机
   runner 构建通过；新增 desktop golden 截图套件；核心页面满足“无手机底部 sheet /
   无居中手机返回头 / 有工作台 pane 或表格 / 支持键盘与右键 / 1024–1280 窗口可降级”。

### 4.4 移动端平板 shell（`apps/mobile`）

1. 在 `apps/mobile` 内建立形态选择：`compact`（<600）走 `PhoneShell`，`medium/expanded`
   （600–1199）走 `TabletShell`，并把宽度判断收口到 shell 层（不再散在页面内）。
2. `TabletShell`：`NavigationRail` + 列表-详情双栏（可退化为单栏），复用
   `luminous_design` 的 pane/inspector/侧板/表格原语；触控优先、不使用桌面专属右键/
   多标签/命令面板默认常驻；支持折叠屏/旋转/窗口尺寸变化保留选中态。
3. 平板的各 feature presentation 在 `apps/mobile` 内新增（例如平板详情侧栏、平板
   表单侧板），不改动共享 domain/data/application；为关键路由补 tablet golden 截图。
4. 验收：手机形态无回归；平板宽度下主流程（登录、Today、Record、Medicine、Review、
   Settings）为双栏/rail 布局；原有 `Breakpoints.desktop` 分支全部移除或收口到
   `TabletShell`。

### 4.5 测试、工具链与文档

1. 测试：
   - 共享包单测（domain/data/application 迁移后原测试迁入对应 package）；
   - `apps/mobile`：现有 widget/integration 测试迁移并通过，新增 tablet golden；
   - `apps/desktop`：工作台壳、标签管理、快捷键、Inspector、核心页面 widget/golden；
   - `pkgs/screenshots`：拆 `host/mobile` 与 `host/desktop` 两套运行入口，catalog
     增加 desktop 帧并支持按 app 输出；不把手机截图误跑在桌面壳上。
2. 规则与门禁：
   - `luminous_lints --clean-layers`、`scripts/arch/guard.dart` 适配多包/多 app；
   - 根 analyzer 配置把包依赖规则设为 error；
   - `scripts/workflows/daily.dart`、`scripts/docs/verify.dart`、CI 增加
     `apps/mobile` 与 `apps/desktop` 矩阵（analyze/test，平台 build 按 workflow）。
3. 文档：
   - 更新根 `AGENTS.md`（Stack/Commands/Architecture 中的目录与命令）、
     `docs/reference/architecture.md`、`docs/reference/routing.md`、
     `docs/reference/state-management.md`、`lib/features/*/README.md`（若随迁移移动路径）；
   - 按仓库规则向 `docs/logs/migration-log/2027-01-02.md` **追加**当日条目（不覆写）；
   - 完成后删除本计划文件。

## 五、完成标准

- 仓库为 Dart pub workspace：`apps/mobile`、`apps/desktop` 均可独立 analyze/test/
  build；共享包单 lockfile、单工具链；apps 不互相依赖。
- domain/data/application/controller 只有共享包一份，无跨 app 复制；桌面与手机各自
  presentation 不共享页面骨架与路由表。
- 桌面端提供独立工作台：多标签、三栏/Inspector、命令面板/快捷键、右键/多选/拖表格、
  分屏登录、桌面专属插件；核心页面桌面验收清单全部通过。
- 移动端保留原手机体验并在平板宽度提供 `TabletShell`（rail + 双栏），一个移动 app
  二进制覆盖手机/平板。
- 现有 Web 与鸿蒙构建链路仍可用（路径已更新）；CI、screenshots、docs 门禁通过。

## 六、风险与决策记录

1. **包数量与构建时间**：先单 `luminous_features` + 四层 lint，不一次性拆 37 个 feature
   包；后续只把需要独立边界/复用的 feature 拆成 headless 包。重点观察 `build_runner`
   与 `flutter test` 耗时。
2. **共享边界判断**：迁移 `presentation/providers` 时逐个标注“UI 状态/业务状态”，
   拿不准的放共享 `presentation_state` 并在两个 app 各写薄适配，避免两端行为漂移；
   禁止把 Flutter Widget/导航依赖带进共享业务包。
3. **Web 归属**：计划期间 Web 留在 `apps/mobile`；是否改为 `apps/desktop` 的 web
   runner 或新增 `apps/web` 待桌面工作台稳定后单独决策，不在迁移中顺手改部署产品。
4. **插件能力差异**：桌面 app 只装桌面依赖、mobile 只装移动依赖；共享 core 用端口/
   条件实现隔离，避免 Windows 缺插件实现导致运行时异常。
5. **路径迁移风险**：鸿蒙 `ohos/` 的 Web rawfile、contract/docs 脚本、截图 host、
   CI 路径都硬编码根包；4.2 每迁一步立即跑对应构建/门禁，保持可回退。
6. **桌面旧代码迁移**：现有 `DesktopSidebar`/`DesktopTabShell`/`DesktopDetailPane`
   的视觉资产与 Tokens 可复用，但壳结构与多标签状态机在 `apps/desktop` 重写；不把
   mobile 的 `PageScaffold` 带进桌面。
7. **发布与标识**：`apps/mobile` 保持现有 ApplicationId/BundleId 与签名配置；
   `apps/desktop` 使用新的 application id/版本号策略，CI 密钥沿用现有 workflow 变量。
