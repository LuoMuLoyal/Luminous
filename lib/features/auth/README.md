---
id: luminous-feature-auth
type: module-design
title: 认证与账号 auth
parent: luminous-architecture
status: active
owner: frontend
---

# lib/features/auth — 认证与账号

一句话:登录/注册/找回密码/账号设置/设备会话管理,并经 core 桥接提供全 app 的会话事实来源。

公共规则(l10n、TaskEither 仓库边界、跨 feature import 禁令)见仓库根 AGENTS.md,本文件只写本目录特有约定。

## 职责与边界
- 管:邮箱密码/验证码登录注册、外部 OIDC 登录(Logto OAuth / Pocket ID 通行密钥;按 `GET /auth/providers` 动态渲染，系统浏览器授权后经 Web 路由、深链或 loopback 回调自动完成)、会话恢复/刷新、设备会话查看与吊销、改邮箱/改密码/注销账号。
- 不管:路由 redirect 守卫(lib/app/router.dart)、token 持久化(`lucentSessionStoreProvider` 属 lib/core/network)、`authGuarded` 工厂(lib/core/providers/)。

## 对外契约
- 路由(presentation/routes.dart):`Routes.login` / `loginOauthLogto|PocketId` / `register` / `forgotPassword` / `account` / `accountChangeEmail` / `accountSessions` / `accountSecurityCenter`(均为 `@TypedGoRoute`,经 `auth_routes.$appRoutes` 注册)。重置密码页**没有**独立路由:验证码/新密码在同一条 `/forgot-password` 流程里。
- 导出:domain/entities/session.dart(`AuthUser`/`AuthSession`/`AuthLinkedIdentity`,core/auth 消费)、domain/entities/provider.dart(`OAuthProviderId`/`AuthProvider`/`AuthProviderKind`)、presentation/providers/shared/data_access.dart(`authRepositoryProvider`、`oauthLoopbackCallbackListenerProvider`)。
- 被依赖:app/router.dart redirect、mine/settings 的账号入口(账号管理 `/account`、个人信息 `/profile` 均经 `pushAuthRequiredRoute` 先做登录引导)。同仓其它 feature 读会话走 `core/providers/session/session_snapshot.dart`;需要富类型 `AuthUser` 时走 `presentation/providers/session_state.dart`(本 feature 的 barrel)。

## 登录引导只有一种形态:先弹框

- 任何「这个操作需要账号」的入口一律走 `core/widgets/auth/required_dialog.dart` 的
  `pushAuthRequiredRoute`(带目标路由)或 `requestSignIn`(只需登录、无目标路由)。
  两者都先弹 `auth-required-dialog`,用户点「去登录」才跳 `/login`。
- **不要在点击处理里直接 `context.go/push(loginRoute…)`**——那是被淘汰的形态:
  界面毫无征兆地跳走,用户不知道发生了什么。唯一例外是按设计本就该直达登录页的
  登出入口(未登录时按「退出登录」)与预览态账号入口,它们用
  `loginRouteForCurrentLocation` 直跳。
- `requestSignIn` 内部已处理三件事,调用方不必重复:pending 态不弹、回跳地址取当前
  location、`mounted`/已在登录页时不重复 push。

## 不变量
- 会话状态只在 core/auth/session_provider.dart 的 `authSessionProvider` 上变更;presentation 读它经 `core/providers/session/session_snapshot.dart`(只读接缝),不直接 import `core/auth/session_provider.dart`——`--clean-layers` 的 R5 会拦。
- 网络连通性错误不清 session store(`isNetworkConnectivityError` 分支);远程 logout 失败不得把用户置为登出。
- 仓库方法一律 `TaskEither<LucentFailure, T>`;会话恢复有超时地板(isTimeout),防冷启动挂死骨架屏。
- 显式刷新只能经注入的 `LucentDioClient.refreshSession` 回调(`LucentAuthRepository.refreshSession` 的第三个
  构造参数)执行,与 401 自动刷新共享在途合并槽;直接打生成客户端的 refresh 端点会与拦截器抢用同一个
  一次性 refresh token,后到者的 401 会把有效会话清掉(见 lib/core/network/README.md)。

## 依赖禁区
- 不 import 其他 feature;loopback 回调监听由 `data/datasources/oauth_callback_listener.dart` 条件导出(io/stub),Web 编译面不直接依赖 `dart:io`。

## 陷阱与决策
- 外部 OIDC 回调有**四种自动来源**,全部汇到同一个 `completeOAuthLogin` 调用,不要为某一种单写分支:
  1. **GoRouter query 参数**(`?code=&state=`)——Web 端当前页跳到 `/login/oauth/logto` 或
     `/login/oauth/pocket-id`,由 `useOAuthCallbackHandler` 直接读;
  2. **iOS ASWebAuthenticationSession**——经 `com.devluo.luminous/auth_session` 平台通道调用
     `AuthenticationServices`,系统会话直接返回回调 URL;自定义 scheme 与 HTTPS Universal Link
     均走同一入口,取消返回 `null`;
  3. **深链**(`app_links`)——Android Chrome Custom Tabs 或系统浏览器回跳,经
     `core/router/deep_link.dart` 的 `deepLinkStreamProvider` 广播,按
     `path == /login/oauth/{logto,pocket-id}` 过滤;
  4. **本机 loopback 回调服务器**(`data/datasources/oauth_callback_listener*.dart`)——**仅桌面端**
     在未配置 `LUMINOUS_DEEP_LINK_HOST`/`LUMINOUS_DEEP_LINK_SCHEME` 时绑定 `127.0.0.1` 临时端口,
     浏览器自动回跳 `http://127.0.0.1:<port>/login/oauth/{provider}`;移动端必须配置深链,
     未配置时登录页提示应用配置不可用。不要在 UI 暴露手工粘贴回调链接/授权码入口。
  深链与 loopback 回调都必须**等 `authSessionProvider.isLoading == false`** 再消费,否则
  `app/router.dart` 的 redirect 守卫会先把用户带走,回调被吞(`useOAuthDeepLinkHandler`
  里的 `pending` 缓冲就是为此存在)。解析统一走 `parseOAuthDeepLink`
  (`presentation/widgets/shared/oauth_deep_link.dart`,内部复用 `OAuthCallbackParser`),
  不写第二个解析器。自定义 scheme 按 RFC 8252 §7.1 用单斜杠
  (`com.devluo.luminous:/login/oauth/logto`);解析器同时兼容双斜杠
  `scheme://login/oauth/logto`(Dart 会解析成 `host == 'login'` + `path == '/oauth/logto'`,
  对非 http(s) 把 authority 拼回 path),单斜杠与三斜杠都要能识别。
- OAuth callback URI 的合法形状由**后端**决定(`AuthOAuthStateService.normalizeCallbackUri`):
  loopback `http` 带端口,或 `https` + `CORS_ORIGIN` 白名单 origin + 固定 provider 路径,
  或 `OAUTH_CALLBACK_SCHEMES` 白名单内的自定义 scheme(路径仍须精确匹配 provider 回调)。
  客户端 `nativeOAuthCallbackUri` 优先用 `LUMINOUS_DEEP_LINK_HOST` 拼 https 站点回调,其次用
  `LUMINOUS_DEEP_LINK_SCHEME` 拼单斜杠自定义 scheme 回调;桌面端两者都未配置时由 handler 启动
  loopback 回调服务器,移动端则报配置不可用。对应回调地址还须登记到 Logto / Pocket ID 客户端,
  并在 Lucent 放行(`CORS_ORIGIN` 或 `OAUTH_CALLBACK_SCHEMES`)。改这条约束要同步后端,别在客户端放宽。
- 回调 `state` 由 `OAuthPendingStore`(经 `KvStore`)在打开浏览器前持久化,`completeOAuthLogin`
  先校验 provider + state 再向后端换会话,不匹配直接报 `oauthStateMismatch`;这样 Web 同页跳转
  重载后也能防登录 CSRF(RFC 8252 §8.9)。不要为绕过校验而放宽。
- 头像上传返回 `UploadedAvatar(url, objectKey)`;若随后 `PATCH /account` 失败,
  notifier 调 `AvatarUploader.discard(objectKey)` 走 `DELETE /files/object`
  清理已 PUT 的对象。替换/移除旧头像的清理由服务端在资料更新时完成,客户端不传旧键。
- `LoginRoute.returnTo` 控制登录后回跳。
- 旧 `account_settings.dart`/`account_settings_helpers.dart`/`account_settings_sections.dart`(被 `AccountManagePage` 取代后不可达)已删除,勿再引入;账号页共用 helper 只保留 `account_manage_helpers.dart`。
- 账号页(`account_manage_sections.dart`)与账号安全中心只列可管理项,行直接用 Forui `FTile`(标签走 `title`/当前值走 `AppTileValue`/箭头走 `suffix`)并分组在 `FTileGroup` 里(版面、分隔线、按压反馈都由 Forui 提供,不再自绘行或卡片);值列只放**当前值**,纯跳转行不传 `details`,说明性长句留在目标页或弹窗。头像与昵称归个人信息页(`Routes.profile`),这里只跳转,不再持有 `AccountSummaryCard` 之类的第二份资料展示与编辑。
- 登录后的跳转一律走 `goAfterLogin(..., fallbackHome: true)`。`return-to` 不是必需的:退出登录与「去登录」链接都落在**裸 `/login`** 上,此时必须回退 `Routes.home`;漏传 `fallbackHome` 会让该调用成为静默空操作,表现为「登录成功却停在登录页」。`app/router.dart` 守卫的 `refresh()` 重定向只是兜底,受会话通知时序影响,不能当作登录后跳转的唯一依据。
- 外部登录统一经 `OAuthLoginController` 与 `startOAuthLogin`;不要再按厂商拆分支,也不要恢复应用内 WebView 或手工粘贴回退。
- 决策:会话守卫与 authGuarded 工厂见 ../../../docs/reference/adr/0003-riverpod-generator-and-auth-guard.md;TaskEither 边界见 0005-result-type-and-error-handling.md。
- 回调策略对齐 RFC 8252:iOS 使用 `ASWebAuthenticationSession`(自定义 scheme 或 iOS 17.4+ HTTPS callback,共享系统浏览器登录态且回调后自动收起);Android 用 `url_launcher` 的 `inAppBrowserView`(Chrome Custom Tabs,失败时回退外部浏览器)并靠 `app_links` 接收深链;桌面 loopback 仅绑 IPv4 loopback 且登录结束即关闭。全程不引入应用内 WebView,也不改 Lucent BFF 回调合同。
