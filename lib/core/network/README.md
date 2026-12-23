---
id: luminous-core-network
type: module-design
title: 网络层 core/network
parent: luminous-architecture
status: active
owner: frontend
---

# lib/core/network — Lucent HTTP / SSE 网络层

所有 Lucent 后端请求的唯一出口:`generated/lucent_api` 生成客户端 + Dio 装配与拦截器链
(token 注入/401 刷新、重试、错误映射、trace)+ SSE 流式客户端 + Problem Details
错误契约。

## 职责与边界

- 管:`client/`(Dio 实例、auth/retry/error/trace 拦截器、会话 token 存储、SSE、
  **对象存储直传** `object_upload.dart`、端点解析 `base_url.dart`)、`contract/`(路径常量、
  错误码、Problem Details → `LucentFailure` 映射)、根 barrel `api.dart`。
- 不管:业务 repository(各 feature data 层);`LucentFailure` 类型定义在
  core/errors/lucent_failure.dart;构建期环境变量读取(`LUCENT_BASE_URL` /
  `LUCENT_PROD_BASE_URL` 的声明与解析)在 `../config/`,本层只消费解析结果;
  生成客户端由 Lucent OpenAPI 导出后经 `dart run scripts/contract/bootstrap.dart`
  再生成。

## 对外契约

- 导出:barrel `api.dart` 一站式 re-export `lucent_api` 与本层符号(`LucentClient`、
  `LucentDioClient`、`LucentSseClient`、`LucentApiPaths`、`LucentErrorMapper`、
  `ProblemDetails`、`lucentClientProvider` 等),消费方 import `api.dart` 即可。
- 被依赖:几乎所有 feature 的 data 层(经 `lucentClientProvider` 取 `LucentClient`)、
  core/database/sync/worker.dart(重放用主 Dio)、core/auth(会话/trace 上报)。

## 不变量

- 全部请求走本层装配的同一 Dio;拦截器顺序 trace → 自定义 → auth → retry → error
  (test/core/network/dio_client_test.dart 与 interceptors/ 各测试锁定)。
- 错误映射只解析 RFC 9457 Problem Details(`application/problem+json`),旧 success
  envelope 不再解析(test/core/network/problem_details_test.dart、
  target_error_contract_test.dart)。
- GraphQL 客户端位于 `graphql/`：`gateway.dart` 是薄传输（`POST /api/v1/graphql`），把
  GraphQL `errors[].extensions` 映射到同一 `LucentFailure` 词汇；`schema.g.dart` 由
  `scripts/contract/generate_graphql.dart` 从 Lucent 导出的 `schema.graphql` 生成，禁手改。
  插件桥（`features/settings/data/datasources/plugins_remote.dart`）通过该网关读取目录/安装
  并提交安装状态；REST 生成客户端继续保留。

- 本层**不持有用户文案**:任何失败只携带 `NetworkErrorCode` / Problem Details 字段,
  文案在展示点经 `NetworkErrorL10n.map` 由 `NetworkErrorCode` 现算,
  传输诊断为英文开发者串(`LucentErrorMapper._networkDiagnostic` 仅有
  `DioExceptionType.<type>`)。写期望用户读到的句子会与 ARB 漂移,
  并在未透传 l10n 的调用点漏出英文。
- SSE 请求 `receiveTimeout = 0`(AI 首 chunk 可超 10s),仅连接类错误按指数退避重连
  (test/core/network/sse_test.dart)。

## 依赖禁区

- 不 import 任何 `features/**`(core 禁反向依赖 feature);不依赖 UI widget。
- 业务代码不得绕过本层自建 Dio / HTTP 客户端。

## 陷阱与决策

- 端点解析集中在 `client/base_url.dart` 的 `LucentBaseUrl.normalize`:编译期 define、
  开发者设置里存的地址、用户手输的地址**都要过这一层**再进 Dio。没有 scheme 的
  `host:port`(`203.0.113.10:3000`)会让 `BaseOptions` 抛
  `FormatException: Scheme not starting with alphabetic character`,而它发生在
  `lucentDioClient` provider 的构建里,异常会把整棵 provider 图打成 error 态(红屏
  `ProviderException`),不是一次普通的请求失败。归一化同时补 `http://`、裁掉尾部
  `/`,非法值回退到 `LucentBaseUrl.fallback`,不向上抛。
- `LucentBaseUrl.value` 只决定**默认端点**,release 缺少 `LUCENT_BASE_URL` 时回退到
  平台本地地址并打日志,不再抛 `StateError`;运行时切换由
  `设置 → 高级设置 → 开发者选项 → API 端点` 负责(`lucentBaseUrlProvider` 在所有构建
  模式都读开发者设置,`LUCENT_BASE_URL` 只做未选择时的默认)。
- token 刷新走独立 `refreshDio`,避免刷新请求再次触发拦截器递归;它的 trace 拦截器
  不挂 `onTraceId`、不回写 `TraceContext` / `lastTraceIdProvider`,防止刷新请求的
  trace 冒充用户可见 trace(见 dio_client.dart 注释)。
- 刷新入口唯一:`LucentDioClient.refreshSession()`(内部 `AuthInterceptor.refreshSession()`)
  是唯一允许触发刷新的公开入口,它与 401 自动刷新共用同一个在途合并槽。业务侧**不得**自行
  调用生成客户端的 `auth.refreshSession()`:Lucent 的 refresh token 一次性
  (`claimSessionForRefresh` 原子抢占),并行两次刷新必有一次 401,而 401 分支会清掉本来
  有效的会话(test/core/network/interceptors/auth_interceptor_test.dart 的
  `_SingleUseRefreshAdapter` 用例锁定)。
- 401 刷新的触发面是**两个码的白名单**(`_isRefreshableCode`):`AUTH_TOKEN_EXPIRED`(access
  token 自然过期)与 `AUTH_REQUIRED`(guard 认定这个 access token 完全不可接受——缺头/畸形/
  `JWT_ACCESS_SECRET` 轮换导致签名失效)。refresh token 是服务端保存的不透明串,这两种都能
  续期;把 `AUTH_REQUIRED` 当终态会在密钥轮换时把全网持有旧 token 的设备直接登出。
  `AUTH_REFRESH_TOKEN_INVALID` / `AUTH_WRONG_PASSWORD` / `AUTH_PASSWORD_NOT_SET` 及其余 401
  不刷新——刷新修不好它们,只会白耗一次性 refresh token;可刷新但本地没有 refresh token 时
  同样清会话(test/core/network/interceptors/auth_interceptor_test.dart 锁定)。
- 会话 token 必须**原子落盘**:`LucentSessionTokens` 以单键 JSON 载荷写入(`session_store.dart`),
  不得拆成两次写。读者观察到「新 access + 旧 refresh」的半更新对,就会把已消费的 refresh token
  再次提交,触发上一条同样的 401 清会话(test/core/network/session_store_test.dart 锁定)。
- 401 清会话只清**发出该请求时使用的那份 token**:`AuthInterceptor` 在请求 `extra` 记录
  `authTokenUsed`,回包若发现存储中的 access token 已被新登录/刷新轮换,则忽略旧 401、不擦除
  `sessionStore` 也不触发 `onSessionExpired`(避免登录后旧受保护请求迟到把新会话清掉;
  `test/core/network/interceptors/auth_interceptor_test.dart` 锁定)。
- 写请求默认不重试:需 `extra['retryEnabled'] = true` 且带 `Idempotency-Key` 头
  (client/retry_policy.dart,test/core/network/retry_policy_test.dart)。
- 服务端给的等待时间要封顶:Problem Details 的 `retryAfter` 与 `Retry-After` 头都先过
  `RetryPolicy.maxRetryAfter`(60s)再等待。Lucent 的 Redis 限流器把以**毫秒**计的封禁
  TTL 交给 `@nestjs/throttler` 序列化成**秒**,观测到约 60s 的封禁会下发
  `Retry-After: 58233`;照单全收就是把请求和等它的页面挂起约 16 小时
  (client/retry_policy.dart 类注释)。
- `api.dart` re-export `lucent_api` 是有意的 barrel 例外,移除会强迫每个 data 文件追加
  第二个 import(文件头注释已说明)。
- 对象存储直传只有一条链路:`presignFileUpload`(经类型化 `files/upload` 取签名)+
  `putPresignedObject`(直传 PUT)。两条规则只在这一处表达——PUT **不带** Bearer
  (`skipAuthorization`)且**不过** 401 刷新(`skipAuthRefresh`),存储侧 401/403 不能
  去消费一次性的 refresh token。新增加的上传路径(头像等)一律走这两个函数,勿再手写 Dio。
- 存储侧错误**不经**集中 mapper 归类:对象存储回的是自家 XML/HTML,不是 RFC 9457
  `application/problem+json`,`_fromProblemResponse` 会抛 `FormatException` 把失败降级成
  `unknown`。`putPresignedObject` 因此自带薄分类:403 → business(签名 URL 过期,可重试)、
  其它有响应 → server、无响应 → network;连通性错误码复用
  `LucentErrorMapper.errorCodeFromDioType`,与集中 mapper 同一套词汇。
- `PresignedUpload.uploadUrl` 是**只写**签名,不能当图片地址读;需要可读 URL 时用
  `requirePublicUrl()`——未配置 `*_PUBLIC_BASE_URL` 的环境会明确失败,而不是把 PUT URL
  当成可读地址返回(scan 曾经如此,表现为「上传成功但服务端读不到图」)。
- 拦截器单一职责拆分的决策见 ../../../docs/reference/adr/0004-network-layer-separation.md。
