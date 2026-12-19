---
type: architecture-design
title: 设计系统
description: token 体系与组件规范。
status: stable
generated:
  by: "team:frontend"
  at: "2026-12-16T00:00:00Z"
x-luminous-id: luminous-design-system
x-luminous-owner: frontend
x-luminous-parent: /reference/architecture.md
---

# Design System

本文档是设计系统总览：根主题、Token、组件基线与通用组件约定。历史迁移记录见 [Design_System_Migration](../archive/2026-08-31-doc-governance/Design_System_Migration.md)（已归档）。

## 根主题

- 根主题为 Forui-led，当前通过 `lib/core/theme/family.dart` 暴露主题族目录。
- Forui 0.24.0 移除了除 `neutral` 外的所有预定义颜色方案。`LuminousApp` 现通过 `_familyColorOverride()` 函数在 `FTheme.neutral` 基础上覆盖 `primary` / `primaryForeground` 来模拟原有 `blue / green / orange / red / rose / slate / violet / yellow / zinc` 主题族的 light/dark 颜色变体，再派生 app 的 `ThemeData`。
- 在 app 根注入 `FTheme`，替代 earlier green-skewed auth look。
- **Scaffold 背景色策略（2026-08-27）**：scaffold 背景从纯白（`colors.background` = `#FFFFFF`）改为淡灰（`colors.secondary` = `#F5F5F5`），卡片背景保持纯白（`colors.card`）。通过灰底 vs 白卡的色差实现层次分离，不再依赖边框。`FCard` 默认样式和 `todayCardStyle` 的 neutral/soft/emphasis tone 已去掉边框（`BorderSide.none`）；urgent/warning tone 保留语义色边框（警示而非分隔）。移动端所有 tab 页面的背景色由顶层 `ShellPage` 的 `FScaffold` 统一提供，不再在各页面手动 `DecoratedBox(color: colors.background)`。桌面端 `DesktopTabShell` 内容区背景同样从 `scaffoldStyle.backgroundColor` 取值。桌面端 sidebar 保留纯白背景（`colors.background`），与灰色内容区形成对比。

## Shell 与页面 chrome

- `ShellPage` 直接使用 Forui shell 原语：
  - `FScaffold` 作为页面框架
  - `FBottomNavigationBar` 作为移动端 tab bar，支持传统与玻璃拟态外观（`NavConfig.appearance`；Forui `backgroundFilter` + 半透明 decoration；高对比回退传统样式）
  - `FSidebar` 作为桌面端 rail
  - 保留现有 tab/routing 状态模型；assistant 是默认隐藏的特殊 tab，可加入底栏
- shell 的 tab 图标、桌面设置/帮助动作、折叠开关、sidebar brand mark 均使用 Forui 自带的 Lucide 图标，替代 Material 图标。
- 共享子页 chrome 也使用 Forui 原语：
  - 子页直接组合 `FScaffold` / `FHeader`
  - `AppBackButton` 使用 Forui 图标按钮
  - 共享状态/对话框壳使用 `FCard` / `FButton` / `FDialog`
- **窗口标题栏自定义**：`window_manager` 设置 `TitleBarStyle.hidden` 隐藏原生标题栏；`DesktopWindowChrome`（`lib/core/widgets/common/control/desktop/window_chrome.dart`）在应用顶部渲染 32px 全宽拖拽区 + 窗口控制按钮（Windows/Linux），位于 `bootstrap.dart` 的 app builder 中以 `Column` 布局包裹整个应用；侧边栏 header 保留 `DragToMoveArea` 作为额外拖拽区；macOS 系统红绿灯按钮自动叠加，sidebar header 左侧加 70px padding 避免重叠。
- **桌面端 CRUD 路由侧面板化**：Record create/detail/edit 和 Medicine reminder new/detail/edit 路由在桌面端使用 `sidePanelPage`（右侧滑入面板，maxWidth 560，半透明遮罩，`barrierDismissible`），移动端降级为 `slidePage`（全屏）。
- **桌面端拖拽支持**：Record 时间线卡片包裹 `Draggable<TimelineDragData>`（仅 `recordId != null` 且桌面端），可拖拽到日历日期单元格（`DragTarget`）改变记录日期；源卡片半透明，目标日期高亮，成功后 `DataChangeTopic.dailyRecords` 触发看板刷新。移动端不启用拖拽。
- **桌面端右键上下文菜单**：Record 时间线卡片、Medicine 用药记录项、Mine 归档项均接入 `FContextMenu.tiles`（桌面端右键触发，移动端长按触发），提供"查看详情"/"编辑"等操作。
- **桌面端 Hover 态**：`DesktopHoverCard` 通过 `MouseRegion` + `AnimatedContainer` 追踪 hover，悬浮时背景/边框变为 primary 色调；移动端 pass-through。
- **桌面端 Settings 主-从布局**：≥1200 使用 `_SettingsMasterDetail`（左导航 260px 高亮当前分组 + 右内容滚动），移动端保持单列长滚动。
- **断点体系**：`compact=360` / `mobile=600` / `tablet=960` / `smallDesktop=1080` / `desktop=1200` / `wide=1400` / `ultrawide=1920`。`LayoutScale` 在 1200–1400 和 ≥1400 使用不同 `maxContentWidth`。`gridCrossAxisCount` 在 ≥1920 使用 6 列。

## Token 清理

- `AppColorTokens` 与 `AppTypographyTokens` 已删除。
- `AppShadowTokens` 也已删除且未替换：
  - 其 level1/level2 值先内联，后从 `app_toast.dart`、`app_state_views.dart`、`today_components.dart` 完全移除，
     以匹配更平的 Forui-first 视觉方向。
  - 后重新引入为 `ElevationTokens`（`lib/core/design/tokens/elevation.dart`），提供 `raised` / `glow` / `shadowColor` 三个方法，暗色模式 alpha 自动补偿。
- 所有 `App*` 前缀已移除（2026-07-09）：
  - `AppSpacingTokens` → `Spacing`
  - `AppRadiusTokens` → `RadiusTokens`（避免与 Flutter `Radius` 冲突；`RadiusTokens` 已于 2026-08-30 退役，圆角统一走 `context.theme.style.borderRadius.*`）
  - `AppTypographyToken` → `TypographyToken`（`TypographyToken` 已于 2026-08-30 退役，字体统一走 `context.theme.typography.body/display.*`）
  - `AppAnimationDurations` → `DurationTokens`（`abstract final class`，避免与 Flutter `Durations` 冲突；现位于 `motion.dart`）
  - `AppBreakpoints` → `Breakpoints`
  - `AppResponsiveSizing` → `ResponsiveSizing`
  - `AppLayoutScale` → `LayoutScale`（值对象）+ `AppLayoutTokens` → `LayoutScaleResolver`（静态工具）
- `lib/core/design/color/semantic_color.dart` 中 `SemanticColor` enum：
  - 6 个语义色：`primary`、`success`、`warning`、`info`、`destructive`、`neutral`
  - 每个 `SemanticColor` 解析为 `SemanticColorPalette`（10 个预计算 tone：`solid`/`foreground`/`muted`/`subtle`/`border`/`shimmerBase`/`disabled`/`borderStrong`/`fill`/`fillStrong`）
  - `SemanticColors` 通过 `FColors.extensions` 注入，暗色模式 alpha 自动补偿
  - 数据/领域层使用 `SemanticColor`；widget 通过 `palette(context)` 或 `solid/muted/subtle/border/shimmerBase/disabled/borderStrong/fill/fillStrong(context)` 解析

## 命名

- 所有 token 类名无 `App` 前缀，通过 barrel `design.dart` 统一导出。
- `Spacing` / `IconSizeTokens` 以语义名（`xs`/`sm`/`md`/`lg`/`xl`/`xl2`...）为主命名；`DurationTokens` / `Breakpoints` / `ResponsiveSizing` 仍暴露 `level*` 主命名。
- 字体（2026-08-30 起）：`TypographyToken` 已退役，统一使用 Forui `context.theme.typography.body/display.*`（`FTypeface` scale：`xs3`/`xs2`/`xs`/`sm`/`md`/`lg`/`xl`/`xl2`/`xl3`/`xl4`）。app 主题走 **desktop（紧凑）基线**（2026-10-13 起字阶与组件几何一致），对应 `xs2`/`xs`/`sm`/`md`/`lg`/`xl` = 10/12/14/16/18/20px。**不要**按 touch 基线（12/14/16/18/20/22）推算字号。
- **行高统一 1.0**（2026-10-13 起）：Forui 各档自带行高（`sm` 1.25、`md` 1.5、`lg` 1.75）会让 16px 的字占 24px 高的行框，是界面纵向空散的最大来源。`appThemeData` 经 `_flattenLineHeight()` 把每一档压到 1.0，行框高度=字号；纵向节奏交由显式间距控制。**不要再给文本加 `height:` 覆盖**（长文 Markdown 的 `legal`/`ai` 正文除外，它们保留 1.6/1.7 的阅读行高）。
- **字重两档制**（2026-10-13 起）：正文 `w400`、强调 `w700`，**没有第三档**。此前 `w500`/`w600`/`w700`/`w800` 四档混用（同一类"小块标题"在不同文件里不同写法），而 app 不内置 CJK 字体——Inter 只有拉丁字形，中文一律回落系统字体，系统字体只暴露约两个真实字重面（Regular + Bold/Medium），四档在真机上本就区分不出来。规则按 Meta 公开体系（400/700）收敛。
- 圆角（2026-08-30 起）：`RadiusTokens` 已退役，统一使用 Forui `context.theme.style.borderRadius.*`（`FBorderRadius` scale：`xs2`/`xs`/`sm`/`md`/`lg`/`xl`/`xl2`/`xl3`/`pill`）。需要裸 `double` 时用 `.xxx.topLeft.x`，需要 `Radius` 时用 `.xxx.topLeft`。
- `DurationTokens` 和 `MotionTokens` 为 `abstract final class`（非 `class + const _()`），位于 `motion.dart`。
- `MotionTokens` 提供 4 个 curve token：`entrance`（easeOutCubic）、`exit`（easeInCubic）、`standard`（easeInOut）、`snappy`（easeOut）。
- `IconSizeTokens`（`icon_size.dart`）提供 8 级 icon size（`xs`~`xl4`；全量值见生成的 [token 清单](generated/design-tokens.md)）。原 level5=32 已拆分为 xl=28（suggestion card）和 xl2=32（avatar/hero）。其 `level1`~`level8` 向后兼容别名已于 2026-09-11 退役。
- `LucideIconBridge`（`lucide_icon_bridge.dart`，generated）提供 name→IconData 正查 (`resolve`) 和 IconData→name 反查 (`nameOf`)。反查使用预计算 `_reverseMap`（O(1)），而非每次 keystroke O(N) 扫描。
- `SemanticIcons`（`semantic_icons.dart`）是全 App **唯一**图标入口，全部为 Lucide（`FLucideIcons`）字体图标；业务代码不直接引用 `FLucideIcons`（`icon_picker_sheet.dart` 例外——它是用户可选图标的调色板，按设计直接枚举 Lucide）。数据驱动映射（后端字符串/枚举 → 图标，如 `SuggestionIconMapping`）保留 `IconData` 形态不换。
- **一个语义一个图标（铁律）**：每个语义名必须映射到**互不相同**的字形，跨 Lucide/Phosphor 的「同形不同名」（如 `circleCheck` vs `checkCircle`）同样算重复。**严禁同一页面出现两个含义不同但图标相同的点**。校验方法：对 `lib/**` 扫描「不同语义名 → 同一字形」的全局重复与逐文件碰撞（`lib/core/design/tokens/semantic_icons.dart` 的定义 + 各调用点的 `SemanticIcons.*` 引用）。iconMind SVG 注册表已于 2026-10-27 删除。
- `ElevationTokens`（`elevation.dart`）提供 `raised(FColors)` / `glow(Color)` / `shadowColor(FColors)` 方法。
- `GradientTokens`（`gradient.dart`）提供 `semanticFill(SemanticColorPalette)` / `tintFade(Color, Color)` 两个命名渐变模式；禁止内联 `LinearGradient`，必须走 token。
- 旧的 `xxs/xs/...` 与 `xs/sm/...` 别名曾在所有调用点迁移后被移除；2026-08-30 起 `Spacing` / `IconSizeTokens` 以语义名（`xs`/`sm`/`md`/`lg`/`xl`/`xl2`...）为主命名，其 `level*` 向后兼容别名已于 2026-09-11 全部退役。

## 主题偏好

- 旧主题调色板变体（`classic / bluePink / yellowGreen`）与 `theme.palette` 偏好已从活跃 UI/state 中移除。
- 当前主题偏好仅为模式（`theme.mode`）。

## 颜色

- **取色分层职责（2026-08-30 起）**：`background`/`card`/`foreground` 三个基础面色是 Forui 主题系统的"画布层"色，走 `context.theme.colors.*` / `SurfaceTokens.*` 按需取用是合理分层（`SemanticColor` 无对应 tone，不强行映射）；语义色（`mutedForeground`/`primary`/`destructive`/`primaryForeground`/`border`）统一走 `SemanticColor.*`（如 `SemanticColor.neutral.solid(context)`、`SemanticColor.primary.solid/foreground(context)`、`SemanticColor.destructive.solid(context)`、`SemanticColor.neutral.border(context)`）。两者职责不同，不是"双轨制"而是"分层职责"。
- **主题取法约定（2026-08-30 起）**：同一方法内对同一来源（`context.theme.style.borderRadius` / `context.theme.typography` / `context.theme.colors`）取用 ≥2 次时，在方法顶部提取一次局部变量（`final borderRadius = context.theme.style.borderRadius`、`final typography = context.theme.typography`、`final colors = context.theme.colors`）再使用，避免重复解引用；单次使用保持内联。
  - `SemanticColor.*.tone(context)`（如 `SemanticColor.neutral.solid(context)`）保持每次调用直接传 `context` 的规范形态，不做变量化。
  - 自带 `context` 参数的内嵌闭包（如 `FBadge.raw(builder: (context, style) {...})`）内照常直接 `context.theme.*`，不引用外层方法提取的变量，避免取值来源漂移。
- `RecordTypeColors`（`lib/features/record/domain/entities/record_type_colors.dart`）已删除。
- 每种记录类型的颜色对现在表示为 `SemanticColor` token，在 widget build 时解析。

## 间距与布局

- 间距使用 `Spacing` token（语义名 `xs`~`xl8`；全量值见生成的 [token 清单](generated/design-tokens.md)）。
- **上半档位已收紧**（2026-10-13 起）：`xl`（卡片内边距）、`xl2`（卡片间距）、`xl3`（区块分隔）、`xl4`（页面级留白）四档按实测密度下调；**当前值以生成的 [token 清单](generated/design-tokens.md) 为准**，本文不复述数值。依据是对齐成熟 App 的实测密度——Material 卡片内边距 16dp，微信/美团卡片内部约 16px、卡片间 8–12px。下半档（`xs`~`lg`，即行内节奏与控件内边距）未动，`xl5`+ 是页面级/hero 留白，不属密度范畴。**新增布局优先复用现有档位，不要内联新的像素值。**
- 标题与其内容的间距全应用统一走 `context.titleContentGap`（`TitleContentGapTokens`）：值取自 Forui 主题
  `context.theme.style.borderRadius.lg`（14px，与 `Spacing.lg` 同值），覆盖区块标题/分组标签 →
  其直接统领的内容（`TodaySection`、`ReviewSectionCard`、各设置页 `SettingsSectionLabel` 调用点等）；
  标题与副标题/说明之间的紧凑间距不适用本约定，桌面端布局的区块分隔各自处理。
- 硬编码像素值正被项目范围地替换为 token 引用，即使这些 token 值本身在向 Forui 靠拢。
- 断点引用 `Breakpoints` 常量；不出现硬编码 `600`。
- 响应式尺寸 helper 位于 `lib/core/design/layout/responsive_sizing.dart`，用于卡宽、sidebar 宽、grid 高、可缩放 hero/chart
   尺寸。
- 对话框宽度 token 位于 `lib/core/design/layout/layout_scale.dart`：`LayoutScaleResolver.dialogMaxWidth`、`wideDialogMaxWidth`、`dialogStandardMaxWidth`（具体值以代码为准）。快速记录选择/确认类弹窗统一使用
  `dialogStandardMaxWidth`，避免 `maxWidth: 440` 硬编码分散在多处。

## 组件基线

- status pill：填充 alpha `0.12`，圆角 `context.theme.style.borderRadius.sm`。
- panel 圆角：`context.theme.style.borderRadius.lg`。
- section header 字重：`w600`（设置页分组标题统一用 `SettingsSectionLabel`，见"反馈与通用组件"）。
- icon badge：`IconSizeTokens.xl3`（48px）；text action 图标：`IconSizeTokens.sm`（16px）。

## 路由过渡

- auth 页面：`CustomTransitionPage` + `FadeTransition`（400ms in / 280ms out）。
- drill-down 子页：`SlideTransition` + `FadeTransition`（220ms in / 150ms out）。

## 交互

- Today 与 Mine 页面支持下拉刷新：`RefreshIndicator` + `AlwaysScrollableScrollPhysics`。
- `ShellPage` 使用 lazy tab loading（按当前 index 渲染页面，替代 `IndexedStack`）；仅当前 tab 的 provider 在启动时触发，Riverpod 缓存使切回瞬间完成。

## 图表

- 记录趋势图表使用 `fl_chart`（`LineChart` / `BarChart`），不手写 `CustomPainter` 图表。

## 对话框

- 共享对话框 helper：`showAppDialog` / `DialogShell`（`lib/core/widgets/common/dialog/dialog_shell.dart`），在 `showFDialog` + `FDialog` 之上统一 `maxWidth`/`maxHeight`、共享 padding、滚动行为与键盘 inset。
- `showAppDialog` 支持 `barrierDismissible` 参数（默认 `true`）；需要不可点击遮罩关闭的场景（如扫码处理遮罩）传 `false`。
- `RecordNlpDialog` 与 `MedicineAddPrecheckDialog` 已使用该 helper；新对话框优先走 `showAppDialog`，不裸调 `showFDialog`。

## 反馈与通用组件

- `Toast` 从 Forui theme 值解析颜色与图标处理，不依赖旧兼容主题层。
- `StateMessageView`（`lib/core/widgets/common/feedback/state_message.dart`）的 `description` 参数为可选——仅需标题+图标的空态/错误态（如帮助页）不传重复描述文案。页面级空态传 `card: false`：默认的 `FCard` 面在页面级布局里会缩到内容宽度(约页面 1/3)并因内部纵向滚动视口撑满可用高度，形成「盖在页面背景上的白色圆角矩形」；`card: false` 时内容直接铺在页面背景上，且不再套纵向滚动视口。
- `StateErrorView`（同文件）通过 `LayoutBuilder` 检测父级是否有界高度：无界时 fallback 到 `SizedBox(height: 320)`，使 `SingleChildScrollView` 在 `SliverList` 或无 `Scaffold` 的测试环境中不会因 `Viewport` 获得无界高度而崩溃。
- `_LoadingTimeoutWrapper`（`lib/core/widgets/common/feedback/page_state.dart`）同样以 `LayoutBuilder` 检测：有界高度时用 `Expanded` 填充，无界高度时用 `mainAxisSize: MainAxisSize.min` 不强制 `Expanded`，避免子 widget 的 `Expanded` 在无界 `Column` 中触发 `RenderFlex` 异常。
- `resolvePageViewState`（同文件）直接按数据状态解析 loading/error/ready——**不再** 在 session restore 期间无条件返回 `PageViewStateLoading`。结合 `authGuarded` 的离线优先（restore 期间有 stored session 则走 cache-first fetch），有本地缓存数据的 provider 在冷启动时直接展示数据而非骨架屏（2026-09-10 修订）。
- `IconActionButton`（`lib/core/widgets/common/control/icon_action_button.dart`）是全 App 唯一的顶栏图标按钮实现，`showBadge` 在右上角叠加红点（未读消息提醒等）；各模块顶栏统一引用 core 版本。
- `showForuiDatePicker`（`lib/core/widgets/common/control/date_picker.dart`）是全 App 共享的日历日期选择器，基于 `showFDialog + FCalendar.grid` 封装，统一记录/提醒/健康表单等所有日期选择入口。
- 设置页统一引用 `settingsPageVerticalPadding(BuildContext)`（响应式垂直 padding）与 `SettingsSectionLabel`（分组标题：`typography.body.xs` + `w700` + `SemanticColor.neutral.solid(context)` + `Spacing.sm` 水平 padding），不再各自手写响应式三元表达式或分组标题实现。
- 账号/资料列表（个人信息、账号管理、账号安全中心概要）直接组合 Forui `FTileGroup` + `FTile`，不设行封装：`title` 放标签、`suffix` 放箭头（有状态图标时用 `Row(mainAxisSize: min)` 排在箭头左侧）、`prefix` 放头像、`onPress` 放跳转/编辑、注销行走 `variant: FItemVariant.destructive`。分组卡片、组内分隔线、按压/焦点反馈全部由 Forui 提供。列表行是读侧、点击后进入编辑面是写侧——**不再**把字段渲染成常驻可编辑输入框（2026-09-12 个人信息/账号管理改版，2026-09-13 收口到 Forui tile 并删除自绘行/自绘卡片）。**值列必须贴右且不被压没**：`details` 传 `AppTileValue`（`lib/core/widgets/common/control/desktop/tile_value.dart`），它把文本包成非 `Text` 的受限宽度组件——Forui 的 tile 内容布局在 `details` 是 `Text` 时优先给 `title`，长标签（或大字号缩放）会把值列压到 0 宽；包一层后值列先测量、标签退让，值列上限 55% 内容宽，两列都保住。值列文案只放**当前值**，不放说明性长句（跳转行不传 `details`，说明留在目标页或弹窗）。
- 分组卡片统一用 `FTileGroup`（`physics: NeverScrollableScrollPhysics()` + `divider: FItemDivider.full`，嵌在页面滚动视图里），外观取主题 `tileGroupStyle`（`colors.card` 白底 + 1px subtle 描边 + 组内分隔线）；组与组之间靠留白。设置页与账号/资料页因此同一套观感，不再各自手写无边框白卡片。**单行卡片也是 `FTileGroup`，别写 `FCard(child: FTile(...))`**：没有 `FTileGroup` 祖先时 tile 取主题 `tileStyles`，其默认 `contentDecoration` 本身就是「白底 + 1px 描边 + r10」的卡片，套进 `FCard`（同色描边 + r14）就是双层卡片。
- Auth 页与其它子页同一套骨架（2026-09-13 删除 `AuthShell`/`MobileAuthShell`/`DesktopAuthShell`/`AuthFormPanel` 整条壳层）：`PageScaffold` → `SingleChildScrollView` → `ResponsiveContentFrame` → `Padding(vertical: width < Breakpoints.mobile ? Spacing.xl2 : Spacing.xl3)` → 内容。不再有白色卡片面板、不再有 `Center + ConstrainedBox(maxWidth: 560)` 的窄列约束，内容直接铺在页面级背景上（登录/注册/忘记密码的品牌 logo 与副标题作为内容首项保留）。
- 单字段编辑统一用 `showAppEditSheet` / `showValueEditSheet` / `showTextEditSheet`（`lib/core/widgets/common/dialog/edit_sheet.dart`）：标题居中、内容由 body 提供、底部取消/保存。文本型 sheet 自己持有 `TextEditingController` 并在自身 `State.dispose` 释放——调用方只 await 路由 pop，若由调用方释放会在退场动画期间触发「controller used after being disposed」。
- 多字段底部 sheet 用共享外壳 `SheetSurface` + `SheetDragHandle`（`lib/core/widgets/common/dialog/sheet_drag_handle.dart`）：Forui 的 `showFSheet` 只给布局/手势/遮罩、**不画背景**，不套外壳会把内容直接画在变暗的页面上；`SheetSurface` 负责 `colors.card` + 圆角顶边并让底边贴到视口外。配 `useSafeArea: true` 时**内部不要再套 `SafeArea`**——Forui 只补上/左/右（`SafeArea(bottom: false)`），再套一层会把内容连同背景抬离底边、露出下面的暗色页面，看起来像「sheet 与底部 tab 栏之间的间隙」。参考实现：`lib/features/record/presentation/widgets/dialogs/sleep_quick_entry_sheet.dart`、`lib/features/record/presentation/widgets/dialogs/water_quick_entry_sheet.dart`。
- 需要「往上拖展开」的 sheet：`showFSheet(mainAxisMaxRatio: null)` + body 内 `DraggableScrollableSheet(expand: false, initialChildSize/minChildSize/maxChildSize, snap: true)`；builder 拿到的 controller **必须**交给内部可滚动组件（否则手势不联动），并按 Forui 注释补 `ScrollConfiguration(dragDevices: {touch, mouse, trackpad})` 以支持桌面/Web 拖动。`mainAxisMaxRatio: null` 只是解除高度上限，单靠它拖不上去；也不要把「内容本身就矮」当成不用展开的理由——没有可展开余量时上拖是空操作，用户会读成「拖不动」。反过来，**内容本体就是长列表的 sheet 不必包** `DraggableScrollableSheet`：`mainAxisMaxRatio: null` 已让它长到整屏、内部滚动即可（`scan/presentation/pages/barcode_scanner.dart` 的两处扫码 sheet）。字段较多时**不要**用 `FSelect` 的弹出层承载选项（空间不足会被裁到只露前几行且拖不动），改用内联 pill chip 行——共享组件 `PillChip`（`lib/core/widgets/common/control/pill_chip.dart`）就是这套配方，record 的睡眠质量与症状严重度/目录行已接入（review 的范围 chip 仍是页面级私有实现，视觉同源）。
- 骨架 shimmer（`lib/core/widgets/common/feedback/skeleton.dart`）每帧只允许一个 `ShaderMask`：`SkeletonShimmer` 通过私有 `_ShimmerScope` 使嵌套实例直接返回 child，`StateSkeletonView` 也提供该作用域（实测每帧 `saveLayer` 从 ~22 降到 ~1）。
- 减少动画（`prefersReducedMotion`,定义在 `lib/core/accessibility/motion.dart`）下骨架不建 shimmer mask，退化为静态块；判断入口同时读 `MediaQuery.disableAnimations` 与 `accessibleNavigation`。Forui `FProgress`/`FCircularProgress` 只认平台级 `AccessibilityFeatures`，不受应用内设置影响（已知缺口）。

## Auth 与表单

- auth 页面（login/register/forgot-password/change-email/account-settings）直接组合 `FButton` / `FTabs` / `FToast` / `FDialog`，页面骨架与其它子页一致（原 `auth_shell.dart` 壳层已删除，见上）。
- 主表单页模式：`Form` + `GlobalKey<FormState>` + `FTextFormField.email/password` + `AutovalidateMode.onUserInteraction`。
- 表单验证经 `AuthValidationMixin` 与 `CooldownTimerMixin` 共享（`lib/features/auth/presentation/providers/shared/form_mixin.dart`），`RegisterFormNotifier` / `PasswordResetNotifier` / `LoginFormNotifier` 均使用；email 校验委托 `email_validator` package，auth provider 内不保留手写 email regex。
- register form 带真实 Forui `FCheckbox` terms/privacy consent gate，用户接受前禁用账户创建。
- account settings 页面按 `FTabs` 分为 overview/profile/email/identity 与 password/delete-account 两个 pane，各 pane 渲染在单个外层 `FCard` 内。

## 输入控件

- 输入类控件统一 Forui：`FTextField` / `FTextFormField` / `FSelect` / `FSwitch` / `FCheckbox`；不新增 Material `TextFormField` / `DropdownButton` / `Switch` / `Checkbox`。

## Markdown 渲染（2026-08-03 起，2026-08-17 F-4 扩展）

- `lib/core/design/tokens/markdown_style.dart` 为全 App Markdown 渲染样式的唯一入口（`MarkdownStyle` 抽象类），所有 `MarkdownBody` 调用点禁止本地 `fromTheme(...).copyWith(...)` 漂移。
- 两套预置：
  - `MarkdownStyle.legal(context)` — 正式文档（法律文书详情、帮助页 FAQ）：正文 sm (16px) / 行高 1.7、h1-h3 强层级递减、中性 `SemanticColor.neutral.border(context)` 引用左条。
  - `MarkdownStyle.ai(context, {background, paragraphWeight, emphasizeLinks})` — AI 生成内容（聊天气泡、Today 摘要/建议、报告总结）：正文 sm / 行高 1.6、`SemanticColor.primary.solid(context)` 引用左条与列表 bullet、代码块圆角 + 等宽字体 + 主题背景；`background` 传入气泡/容器底色使代码背景自适配，`paragraphWeight` 支持摘要 w600 / 报告总结 w700 覆盖。
- F-4 扩展（2026-08-17，仅 `MarkdownStyle.ai`）：
  - 标题完整字号阶梯 h1-h6：h1→lg (w700)、h2→md、h3→sm（同正文、加粗区分）、h4→xs、h5→xs2、h6→xs2（降一档字重收尾），各带递减 `*Padding`。
  - 列表缩进走 `Spacing` token（xl=20/级），bullet 与文字间距 `listBulletPadding` sm=6。
  - 引用块：primary 4px 左侧色条 + `SemanticColor.primary.subtle` 底色（深浅色自动适配），四边 padding。
  - 表格：`tableColumnWidth: IntrinsicColumnWidth` —— flutter_markdown_plus 检测到该列宽类型时自动把表格包进横向 `SingleChildScrollView`，窄屏可横向滚动而不是挤压列；表头 `colors.secondary` 背景 + `SemanticColor.neutral.border(context)` 边框不变。
  - **代码块限制（已记录）**：flutter_markdown_plus 把 `pre` 硬编码为横向 ScrollView，样式表无折行开关；折行会破坏代码缩进，故保持库默认横向滚动，不硬造自定义 builder。
- 链接契约（F-4，仅助手消息气泡）：链接默认不自动跳转；点击先弹确认对话框（`assistantMarkdownLink*` 文案，取消复用 `commonCancel`），确认后经 `ExternalUrlLauncher` 打开；仅放行 http/https 方案。表格列数 / 链接域白名单硬校验规则未定，暂不做。
- 两套均基于 `Spacing` / `SemanticColor` 与 Forui `FColors` / `context.theme.typography.body/display.*` 解析（圆角走 `context.theme.style.borderRadius.*`），深浅色自动适配；代码块/行内代码/表格/分割线/链接统一接入主题 token。
- 全部 6 处渲染点已迁移：legal 2 处（`legal/detail.dart`、`settings/help.dart`）+ ai 4 处（`assistant/chat_adapter.dart` 的助手气泡、`today/summary.dart`、`today/suggestion_interactive.dart`、`report/ai_summary.dart`）。
