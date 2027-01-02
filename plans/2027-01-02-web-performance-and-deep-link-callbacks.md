---
status: active
owner: frontend
updated: 2027-01-02
---

# Web 首屏加载与深链/回调：采用 Dart/Flutter 生态成熟方案

Created: 2027-01-02

> 状态：**待实施**。本计划只记录 Luminous Web 首屏性能、SEO/可抓取性、
> 深链与 App ↔ 网页版 Luminous 回调链路。实施完毕后删除本文件；稳定结论搬进
> `lib/core/router/README.md`、`lib/features/auth/README.md` 与
> `docs/reference/architecture.md`。
>
> 原则：**能用依赖就用依赖，少写自维护基础设施**；官方 SDK 能力优先，
> 成熟插件其次，手写只保留业务策略（路由白名单、state/一次性码校验、UI）。

## 一、现状基线（2027-01-02 仓库检查）

### 1.1 Web 首屏

- CI 使用 Flutter 3.50.0（`.github/workflows/deploy-web.yml`），`flutter build web --release`
  走 dart2js + CanvasKit，没有 `--wasm`（注释记录 skwasm 在移动浏览器有布局 bug）。
- 本地旧产物体积参考（实测，改动前需重新构建取新基线）：
  - `main.dart.js` 10.79 MB（gzip 约 2.75 MB）
  - `canvaskit.wasm` 7.28 MB（gzip 约 2.92 MB）
  - `drift_worker.js` 360 KB，`sqlite3.wasm` 750 KB
- `web/index.html` 通过外部 `<script src="flutter_bootstrap.js" async>` 加载，未内联
  `{{flutter_bootstrap_js}}`；有静态 splash 图片，但 `removeSplashFromWeb()` 没有调用点。
- `web/flutter_bootstrap.js` 固定 `renderer: 'canvaskit'`，普通 Web 仍从 gstatic 拉
  CanvasKit 与 CJK 回退字体（只有 `?shell=ohos` 切到壳内字体）。
- `lib/main.dart` 在 `runApp` 前依次 `await` Hive 偏好存储、后台同步初始化、桌面窗口、
  Sentry 初始化、JPush 初始化；Sentry/JPush/后台同步都不是首帧必需。
- `flutter build web` 仍生成已废弃的 `flutter_service_worker.js`；`build/web/canvaskit/`
  还带 `skwasm*`、`wimp*`、`*.symbols`（鸿蒙 workflow 已手动裁剪，Web 部署未裁）。
- 已有 `ShellDeferredContent`（延后一帧构建），不是代码级拆包；代码中尚无
  `deferred as` / `loadLibrary()`。

### 1.2 深链与回调

- 路由：`go_router: ^17.2.3`（pub 最新 18.2.1），默认 hash URL 策略，未配置
  `usePathUrlStrategy`；已有公开分享路由与 `redirect` 守卫。
- 深链接收：`app_links: ^7.2.2`（pub 最新，`uni_links` 已停更并由它替代），但被包在
  自写 `DeepLinkSource` 的 io/stub/noop/fake 条件导出层里；Web 端直接 no-op，OAuth 回调
  走同源查询参数。
- 原生配置：Android Manifest 已有 `autoVerify` App Links 与自定义 scheme 兜底，
  iOS `Info.plist` 已有 URL scheme、`DeepLink.example.xcconfig` 有占位 `luminous.invalid`；
  **但没有关闭 Flutter 3.27+ 默认 deep link handler**（`app_links` 与默认 handler 会冲突）。
- OAuth 传输存在大量自维护代码：
  - 桌面自写 `HttpServer` loopback 回调服务器（`oauth_callback_listener_io.dart` + 内嵌
    ok/bad HTML，`oauth_callback_listener_stub.dart`）；
  - iOS 自写 `com.devluo.luminous/auth_session` 平台通道（`SceneDelegate.swift` +
    `external_url_launcher.dart` 的 `authenticateOAuth`）；
  - `oauth_handlers.dart` 中大量分支与取消/释放逻辑。
- 通用「App 跳网页版完成操作再回调」尚未抽象：目前只有 OAuth 专用契约与桌面 loopback。
- Lucent 后端已有 OAuth `state` 校验与回调 URI 白名单；通用 handoff 还需要
  「创建一次性操作 → 回调一次码 → 兑换结果」的契约。

## 二、调研结论与依赖选型（2027-01-02）

### 2.1 首屏加载

参考官方文档（Flutter 3.50，2026-12 更新）：
<https://docs.flutter.dev/deployment/web>、
<https://docs.flutter.dev/platform-integration/web/initialization>、
<https://docs.flutter.dev/platform-integration/web/wasm>、
<https://docs.flutter.dev/perf/deferred-components>、
<https://flutter.dev/blog/whats-new-in-flutter-3-50>。

| 方案 | 所属 | 结论 |
|---|---|---|
| 内联 bootstrap（`{{flutter_bootstrap_js}}`） | Flutter SDK | 采用。消除启动时额外一次网络往返，`onEntrypointLoaded` 中更新加载阶段进度 |
| 启动关键路径减负（Sentry/JPush/后台同步/数据库延后） | 应用代码 | 采用。无需依赖，收益直接；Sentry v10 的 `extendAppStart` 可后续升级用于度量，不在本任务强绑 |
| `--no-web-resources-cdn` 自托管 CanvasKit | Flutter SDK | 采用。避免 gstatic 在弱网/国内不可达；同步补齐 Web 构建的渲染器产物裁剪（对齐鸿蒙 workflow） |
| 自托管/子集化 CJK 回退字体 | Flutter assets + 现有脚本 | 采用。Web 正常路径也使用本地字体切片，不再依赖 `fonts.gstatic.com`；复用 `scripts/ohos/fetch_fallback_fonts.py` 思路 |
| deferred import（`deferred as` + `loadLibrary()`） | Dart 语言 / Flutter Web | 采用拆分重 feature；Web 生成独立 `*.js`；Flutter 3.50 的 `--enable-wasm-deferred-loading` 仅在切 Wasm 后评估；与 `--web-content-hash` **不兼容** |
| `--web-content-hash` | Flutter 3.50 SDK | 作为与 deferred 的二选一决策：若不启用 deferred 则开启；若启用 deferred 则暂缓，等官方兼容 |
| Wasm / skwasm | Flutter 3.50 SDK | 先做时间盒验证：在 3.50 复测移动浏览器布局 bug；即使修复，GitHub Pages 无法下发 COOP/COEP，只能单线程；需要多线程时需先决定换托管/CDN |
| `WebParagraph` 浏览器原生文本布局 | Flutter 3.50 预览 | 仅记录为后续评估，不在本次启用（Chrome 实验能力） |
| 废弃 service worker | Flutter SDK | 移除旧注册/产物；如需要离线缓存，用 `precache_manifest.json` + Workbox（外部构建链），不手写 SW |
| 第三方 splash / loading 包（`web_splash`、`splashscreen` 等） | pub 包 | **不采用**：只改启动后 UI，无法早于 Flutter 引擎绘制；HTML splash + bootstrap 回调已足够 |
| `web` / `dart:js_interop` | Dart SDK / pub | 如需在 Dart 侧打 User Timing 标记，直接声明 `web` 依赖 + `dart:js_interop`（Wasm 兼容）；不手写 JS 字符串桥 |

### 2.2 深链、回调与依赖替换

参考官方与规范：
<https://docs.flutter.dev/ui/navigation/deep-linking>、
<https://docs.flutter.dev/ui/navigation/url-strategies>、
<https://pub.dev/packages/app_links>、
<https://pub.dev/packages/flutter_web_auth_2>、
<https://pub.dev/packages/go_router>、
RFC 8252 §7（原生 App 浏览器回跳）。

| 能力 | 依赖/规范 | 计划动作 |
|---|---|---|
| Web/原生路由与 URL 深链 | `go_router`（已有 17.2.3） | 保留；本任务不升级 18（避免迁移混入），升级另立任务。Web 采用 SDK `flutter_web_plugins` 的 `usePathUrlStrategy()` |
| GitHub Pages 路径路由回退 | `web/404.html` 标准 SPA trampoline | 采用；保留 base href `/Luminous/` 与查询参数；若 Pages 能力不够再评估自定义域名/CDN |
| 原生/桌面接收 App Links、Universal Links、custom scheme | `app_links` 7.2.2（已有） | 保留并在 Android `flutter_deeplinking_enabled=false`、iOS `FlutterDeepLinkingEnabled=false` 关闭 Flutter 默认 handler；去掉自写 io/stub/noop 接收层，生产路径直接在一次 provider 中接 `AppLinks()` |
| 打开系统浏览器 / 网页 | `url_launcher`（已有） | 保留薄封装（外链策略/测试注入），不再承载 OAuth 平台通道 |
| App 发起网页完成并拿回调（OAuth 及通用 handoff） | **`flutter_web_auth_2` ^6.1.0（新增）** | 替换自写桌面 loopback `HttpServer`、自写 iOS `auth_session` 平台通道、自写回调 HTML/轮询分支；Android 用 Auth Tab/Custom Tab，iOS/macOS 用 ASWebAuthenticationSession，桌面按选项用 WebView/loopback，Web 如需弹窗用其标准 `auth.html`；注意 6.x 要求 Dart ≥3.13 / Flutter ≥3.47（本地与 CI 已 Flutter 3.50，需确认 pubspec 下界并同步） |
| 回调解析与 state 校验 | 业务策略 + 现有 `OAuthCallbackParser` / Lucent 后端 | 保留业务校验与 `OAuthPendingStore`，不外包安全策略；通用 handoff 沿用 state + 一次性码 |
| OAuth/OIDC 通用库 | `flutter_appauth`、`openid_client`、`oauth2` | 不引入：后端合同已固定，`flutter_appauth` 不支持 Web，引入会重写现有登录链路 |
| 停更包 | `uni_links` | 不使用（已标记 discontinued，由 `app_links` 替代） |
| 静态/SSR 内容站 | `jaspr` / `jaspr_content` | 首选成熟路线：用 Dart 生成真正的 HTML/CSS 静态站或 SSR（Flutter/Dart 官方文档站即使用），承载营销、帮助、文档与公开落地页 |
| Flutter 路由预渲染/语义镜像 | `crawlable` 0.1.0（待评估）、`esen_seo` 0.16.0（待评估） | 作为“不想单独做内容站”的备选：从语义树/Widget 树生成静态 HTML、meta、OG、JSON-LD、sitemap；两者都年轻（`crawlable` 2026-12 发布、`esen_seo` 仍在活跃开发），需小范围试点并检查依赖解析（`esen_seo` 依赖 analyzer 约束）后再决定，不作为唯一 SEO 方案 |
| 纯客户端 SEO 包 | `seo_renderer`、`seo`、`flutter_web_seo`、`flutter_easy_seo` | 不采用为主方案：仅在 JS 执行后注入 DOM，社交预览爬虫、多数 AI 爬虫和关闭 JS 的抓取器看不到；只能作为辅助 meta/DOM 镜像 |
| 关键词/结构化数据 | Schema.org JSON-LD | 直接输出到服务端 HTML；可选 `llms.txt`（对 AI 助手是加分项，但 Google 明确不用于搜索排名，不当作核心 SEO） |

## 三、实施步骤

### 3.1 Web 首屏性能

1. **建立基线**：重新 `flutter build web --release`，记录产物大小、Chrome Trace/Lighthouse
   的 FCP/TTI/TBT 与 `performance.mark` 时间；在 `web/flutter_bootstrap.js` 与 Dart 入口
   打 User Timing（`flutter_first_frame` 等，使用 `package:web` + `dart:js_interop`，
   条件导入只在 Web 生效）。
2. **启动关键路径改造**（`lib/main.dart` / composition root）：
   - `runApp` 前只保留 binding 与首帧必需的本地偏好初始化；Sentry 初始化、JPush 初始化、
     后台同步调度、非关键远程配置/缓存预热改到 `addPostFrameCallback` 或首次使用时惰性触发；
   - 保留错误捕获与失败日志；Web/桌面/移动平台差异走现有 `kIsWeb`/平台判断；
   - 核对 drift Web worker 与 `sqlite3.wasm` 是否首次打开数据库才加载，若否改成惰性打开；
   - 确保 splash 在首帧渲染后由 `removeSplashFromWeb()` 正确移除。
3. **Web 启动壳与构建**：
   - `web/index.html` 改为内联 `{{flutter_bootstrap_js}}`，去掉外链
     `<script src="flutter_bootstrap.js">`，在 bootstrap 的 `onEntrypointLoaded` 阶段
     更新 HTML 进度/状态；移除已废弃的 service worker 注册与 `flutter_service_worker.js`
     依赖（如产物仍生成，确认部署不上传）；
   - `deploy-web.yml`（与鸿蒙 workflow 对齐）加 `--no-web-resources-cdn`，构建后裁剪
     未使用的 `canvaskit/skwasm*`、`wimp*`、`*.js.symbols` 与 `*.map` 公开文件；
   - 字体：下载/生成自身所需的 CJK 回退切片放进站点资产，Web 正常路径也配置
     `fontFallbackBaseUrl` 指向本站点同源目录，不再依赖 gstatic；脚本沿用
     `scripts/ohos/fetch_fallback_fonts.py` 的来源与校验方式，避免手抄字体来源；
   - 决策 gate：若暂不启用 deferred import，则加 `--web-content-hash` 并让部署按
     hash 文件名缓存；若启用 deferred import，记录二者不兼容，暂不加该 flag。
4. **重 feature 代码拆包**：
   - 用实际路由/依赖分析选出非首屏重 feature（候选：扫描/OCR、图表密集页、
     AI 助手、运行器/生成式 UI 等），在路由构建处改成 `deferred as` + `loadLibrary()`
     的薄壳，加载期间显示统一 loading 占位与失败重试；注意被首屏/共享代码直接 import
     的库不会被拆出；
   - 不删除现有 `ShellDeferredContent`（运行时渲染占用仍有用），两者职责在注释/文档中写清。
5. **Wasm/skwasm 验证（时间盒）**：在 Flutter 3.50 重新构建 `--wasm` 验证移动浏览器
   布局 bug 是否仍存在、复核登录/SSR/插件路径；确认托管能否提供 COOP/COEP 与 Brotli。
   若不可行则记录结论并保持 CanvasKit，不阻塞其他步骤；可行时另开变更切
   `--wasm --enable-wasm-deferred-loading`。
6. **验证指标**：重新构建并对比基线（首屏传输字节、FCP/TTI、首帧时间）；跑
   `flutter analyze`、`flutter test`、`flutter build web --release`，确认无新增运行时日志警告。

### 3.2 深链与回调

1. **Web URL 策略与分享深链**：
   - `pubspec.yaml` 加 SDK 依赖 `flutter_web_plugins`，在 `main()` 调用 `usePathUrlStrategy()`
     （在 `runApp` 前）；
   - 添加标准 `web/404.html` 路径回退脚本（保留 path/query/hash，适配 GitHub Pages
     `/<repo>/` base 路径），确保刷新 `/medicine/detail/...` 等公开路由不 404；
   - 核对 `--base-href`、分享链接生成处（clinic summary 等）与 `llms.txt`/sitemap 不回归；
   - 若不接受路径策略，回退到 hash 策略并记录理由，不同时保留两套。
2. **原生深链接收收口到 `app_links`**：
   - 在 `android/app/src/main/AndroidManifest.xml` 的 Activity 加
     `flutter_deeplinking_enabled=false`，`ios/Runner/Info.plist` 加
     `FlutterDeepLinkingEnabled=false`（按 Flutter 官方迁移文档）；
   - 删除 `deep_link_source.dart` / `deep_link_source_base.dart` /
     `deep_link_source_io.dart` / `deep_link_source_stub.dart` 的条件导出样板：
     在 `lib/core/router/deep_link.dart` 的 provider 内直接构造 `AppLinks()` 的初始链接与
     `uriLinkStream`，保留 `isAcceptedDeepLink` 业务过滤与测试用 provider override；
   - 更新 `lib/core/router/README.md` 的契约说明与 `test/core/router/deep_link_test.dart`。
3. **用 `flutter_web_auth_2` 替换手写 OAuth/回调传输**：
   - 增加依赖 `flutter_web_auth_2: ^6.1.0`，按包要求同步 `environment.sdk` 下界与
     Flutter 约束；确认 `material_ui` 版本兼容；
   - 在 `external_url_launcher` 上保留最小适配（或直接调用包）：
     `FlutterWebAuth2.authenticate(url:, callbackUrlScheme:, options:)`；
     iOS/Android/桌面统一返回 callback URI，取消映射为现有静默返回逻辑；
     Universal Link 场景按包文档传 `httpsHost` / `httpsPath`；
   - 删除自写实现：`lib/features/auth/data/datasources/oauth_callback_listener*.dart`
     （含 loopback `HttpServer` 与 HTML）、`OAuthLoopbackCallbackListener` provider、
     `oauth_handlers.dart` 的 loopback/system-auth-session 分支、`lib/core/router/
     external_url_launcher.dart` 的 `authenticateOAuth` 方法通道、
     `ios/Runner/SceneDelegate.swift`（及可能 AppDelegate）里自写
     `com.devluo.luminous/auth_session` 代码与相关测试；
   - Web OAuth 先保持现有同源 `/login/oauth/{provider}` 路由回调（成熟、无弹窗拦截
     问题）；只有产品明确要弹窗式流程时才启用包的标准 `web/auth.html` + popup，
     不手写 `postMessage` 协议；
   - 保留 `OAuthCallbackParser`、`OAuthPendingStore` 的 state 校验与冷启动排队逻辑；
     回归 iOS/Android/Windows/macOS/Linux 的登录取消、超时、重复点击、深链已配置/
     未配置分支。
4. **通用 App → 网页版 Luminous → App handoff**：
   - 抽象一个业务端口（如 `WebHandoffLauncher`），底层复用 `flutter_web_auth_2`
     的 `authenticate`（App 发起、需要直接拿到回调结果）与 `url_launcher` + `app_links`
     （网页从外部链接打开 App）；不要新增自写平台通道；
   - 与 Lucent 对齐契约（跨仓）：
     - `POST` 创建一次性操作会话：返回授权/完成 URL、`state`、过期时间；
     - 网页完成后回调到 App Link/Universal Link 或自定义 scheme，仅携带一次性 `code`
       与 `state`；后端兑换时校验 `state`、一次性消费、过期与来源白名单；
     - 沿用 OAuth 的回调 URI 白名单规则，不在 query 放长期 token；必要时跑
       `pnpm export:openapi` 与 Luminous 的 `contract/bootstrap.dart` 同步生成客户端；
   - 原生端统一由 `deepLinkStreamProvider` / `flutter_web_auth_2` 返回值进入
     GoRouter 路由（新增 typed callback 路由），按现有登录守卫与鉴权恢复顺序消费；
     未知/非白名单路径保持 `RouteNotFoundPage` 兜底。
5. **App Links / Universal Links 上线配置**：
   - 由真实 Web 域名提供 `/.well-known/assetlinks.json`（Android 包名 + SHA-256 指纹）
     与 `apple-app-site-association`（team/bundle id + 路径），iOS 配置 Associated
     Domains；部署 workflow/文档记录由哪个域名托管（GitHub Pages 的 `/<repo>/` 不能作为
     universal link 根域名时必须用自有域名或独立站点托管）；
   - CI/构建把 `DEEP_LINK_HOST`、`DEEP_LINK_SCHEME`、Dart define 的
     `LUMINOUS_DEEP_LINK_HOST/SCHEME` 对齐，去掉 `luminous.invalid` 占位；
   - 验证 Android `adb` Intent、iOS `xcrun simctl openurl`、桌面回调、Web 刷新/分享链接；
     鸿蒙壳单独确认 scheme/URL 接收方式，不支持则记录限制。
6. **测试与文档**：
   - 单测：路径策略下的分享/回跳、deep link 接受/拒绝、OAuth 取消/成功/状态不匹配；
   - Widget/集成：`flutter test`（含 auth/router 相关用例）、`scripts/workflows/daily.dart`；
   - 更新 `lib/core/router/README.md`、`lib/features/auth/README.md`、
     `docs/reference/architecture.md`、`docs/reference/routing.md` 中已过时的 deep link /
     OAuth 平台通道 / loopback 描述；按仓库规则向
     `docs/logs/migration-log/2027-01-02.md` 追加当日条目（不覆写）。

### 3.3 SEO 与可抓取性

1. **先修正应用壳的静态元数据**：`web/index.html` 当前仍是模板标题/描述
   （`luminous` / `Health_Assistant_Flutter`）、没有 Open Graph/Twitter/canonical/
   `lang`。改为真实的站点名称、描述、默认分享图、`og:*`、`theme-color`、语言与
   `robots` 指令；社交预览爬虫（微信、Telegram、X、iMessage 等）不执行 JS，
   meta 必须直接出现在返回的 HTML 源文件中。
2. **页面分级，不指望 App 登录后页面被索引**：
   - 可索引：营销/帮助/法律页面、公开药品详情等无登录预览页；每个页面有唯一
     `<title>`、`description`、`<h1>`、canonical、内链；
   - 不索引：登录后页面、带 token 的私人分享页（如 clinic summary）输出
     `noindex`（由服务端 HTML 或 robots 规则控制），不写入 sitemap；
   - 文档/营销内容优先放到真正的静态/SSR 内容面（Jaspr SSG 或现有文档站托管），
     用链接/CTA 打开 Flutter Web 应用，避免让 CanvasKit 承担内容页 SEO。
3. **选择并验证 Flutter 路由可抓取方案（试点）**：
   - 若坚持只维护 Flutter 代码：对 `crawlable` 与 `esen_seo` 做小范围试点（只挑首页
     与 1～2 个公开分享路由），验证 Flutter 3.50 下生成静态 HTML、meta/OG、JSON-LD、
     `sitemap.xml`、`robots.txt`、`404.html` 是否可用、与 path URL 策略/deferred/
     `--web-content-hash` 是否冲突、依赖是否与现有 analyzer 约束兼容；
   - 试点通过后再给公开路由加 `Seo.page`/标题与语义标签；不通过则走 Jaspr 独立内容站
     或后端/边缘 SSR，不把年轻包硬塞进主链路；
   - 预渲染/SSR 对真实用户和爬虫返回同一份 HTML（不按 User-Agent 做隐藏内容，避免
     cloaking 风险）。
4. **动态公开页（药品详情、分享页等）**：数据随 API 变化时，静态构建快照不够；由
   Lucent 后端或独立可部署的 Dart shelf/边缘层在返回 HTML 首屏中包含真实标题、描述、
   OG 图与正文（同一 HTML 再启动 Flutter 或直接 CTA 打开 App），并输出正确的 HTTP
   状态码（404/410 不返回 200 空壳）；不把长期 token 放进可被缓存的 HTML。
5. **配套文件与结构化数据**：
   - `robots.txt`、`sitemap.xml`（含主要公开路由与最后修改策略）、`canonical`、
     中英互链 `hreflang`（如有双语路由）；
   - `Organization` / `WebSite` / 公开药品页的 `MedicalWebPage` / `Drug` 等 JSON-LD
     由数据模型生成，不手抄错字段；
   - 视需要生成 `llms.txt`，但不以它替代搜索 SEO。
6. **验证**：用 `curl`/查看源代码（禁用 JS）检查首屏 HTML 含标题、正文与 OG 标签；
   用社交预览调试工具或本地解析验证抓取；Google Rich Results Test 校验 JSON-LD；
   Lighthouse SEO 检查；确保私有页无索引且 sitemap/robots 无冲突。

## 四、依赖变更汇总

- 新增：`flutter_web_auth_2: ^6.1.0`；SDK 依赖 `flutter_web_plugins`；
  如需 Dart 侧 User Timing，声明直接依赖 `web`（并用 `dart:js_interop`）。
- 保留不改/仅使用：`go_router`、`app_links`、`url_launcher`、`drift`、`sentry_flutter`。
- SEO 备选依赖：`jaspr` / `jaspr_content`（成熟静态/SSR 路线）；
  `crawlable` / `esen_seo` 仅试点验证后再决定是否纳入依赖。
- 明确不引入：`uni_links`（停更）、`flutter_appauth`（无 Web）、
  `web_splash` / `splashscreen` 等纯 UI splash 包；不把纯客户端 SEO 镜像包作为主方案。
- 删除的自维护代码：桌面 loopback 回调服务器与 HTML、iOS `auth_session` 平台通道、
  `deep_link_source_*` 条件导出层（按 3.2 条目执行）。

## 五、验证与完成标准

- Web：`flutter analyze`、`flutter test`、`flutter build web --release` 通过；
  `deploy-web.yml` 产物无 gstatic 运行时依赖（CanvasKit/字体同源）、无未裁剪渲染器与调试
  文件、启动进度可见、首屏指标相对基线下降；路径路由刷新/分享链接正常。
- 原生/桌面：OAuth 登录成功/取消/失败路径通过；Android App Links 验证通过并有自定义
  scheme 兜底；iOS Universal Link 与 ASWebAuthenticationSession 正常；桌面不再自行绑定
  loopback 端口（或按包默认配置工作）；深链冷启动与热启动都只导航一次。
- 文档：`dart run scripts/docs/verify.dart --verify` 通过；`lib/core/router/README.md`
  与 `lib/features/auth/README.md` 不再描述已删除的手写传输。
- SEO：禁 JS 抓取的 HTML 源含真实标题/描述/OG/正文；公开页可被索引且出现在 sitemap，
  私有页 noindex；JSON-LD 通过 Rich Results 校验，Lighthouse SEO 无阻断问题。
- 工作树只包含本计划范围改动；不触碰当前 dirty 的插件相关文件。

## 六、风险与待确认

1. `flutter_web_auth_2` 6.x 在本仓的实际兼容性：需验证 Logto/Pocket ID 的 Passkey/
   WebAuthn 在 Android Auth Tab、iOS ASWebAuthenticationSession 下行为与现有系统浏览器
   一致；若某平台不安全或不兼容，仅在该平台保留系统浏览器路径，不整体回退。
2. GitHub Pages 的限制：不能设置 COOP/COEP 与自定义 Cache-Control，且路径深链依赖
   `404.html` 回退；若首屏目标需要 Wasm 多线程或强缓存，需要另行决策换托管/CDN。
3. `--web-content-hash` 与 deferred import 互斥：按 3.1 第 3 步的 gate 选择；切换时
   同步检查部署缓存策略。
4. 通用 handoff 需要 Lucent 后端新增一次性操作码/兑换契约；若后端暂不提供，先用
   OAuth 现有回调合同做垂直试点，不先做无后端的通用协议。
5. 鸿蒙壳的深链/回调能力未在 `app_links` 与 `flutter_web_auth_2` 文档中确认，需真机
   验证或保留壳内自定义处理。
6. SEO 包选型风险：`crawlable`（0.1.0，2026-12 发布）与 `esen_seo`（0.16.0，活跃开发）
   都较年轻且需与 Flutter/analyzer 版本验证；Jaspr 路线更成熟但需要独立内容页面与
   部署面。动态公开页的 SSR 依赖 Lucent 后端或额外托管能力，GitHub Pages 纯静态托管
   无法按请求生成 meta。
