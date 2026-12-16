# Lucent 2026-12-15 改动：Luminous 前端同步计划

> 状态：**待实施**。2026-12-16 起草，基于 Lucent 当日合入的提交与 `docs/reference/generated/openapi.json`，不是只看提交标题。
>
> 目标：把昨天后端已经承诺、但 Luminous 还没消费或消费得不对的行为补齐。只做客户端与客户端契约；不在 Luminous 重写后端、不复制管理控制台、不为尚未开放的产品能力造入口。
>
> 执行完删除本文件。稳定的契约 / 入口约束写进相关 feature README，验证记迁移日志；其它文档不链到本计划。

## 一、调研范围与结论

审阅了 Lucent `2026-12-15` 从 `8ef87c53` 到 `c95b7c82` 的提交，重点比对 `08d6cc56`、`9d3109c9`、`d5e91cd5`、`85ecb5c3`、`3dfb4987`、`3868d202`、`53b5d4a1`、`73c20f0f` 对应的实际代码。把旧、新 OpenAPI paths 的全量结构比对后，**已有用户 API 没有删改，新增的是四条 `/api/v1/admin/...` 路由**。必须同步的是“这些新数据会被客户端展示 / 跳转 / 拉取”和“输出格式有新的消费面”，不是重新生成一份声明里看起来没变的客户端就结束。

Luminous 当前没有 `admin/notifications/send`、`admin/notifications/push-deliveries`、`admin/analysis/*` 等生成方法：上一次生成早于这些路由。`scripts/contract/bootstrap.dart` 会先生成并拷贝完整客户端，再用 `_filteredClients` 重做用户端切片；下一次 bootstrap 应正常把新增 admin 端点带进全量产物，这**不代表客户端要调用或给用户展示这些管理操作**。不要为了隐藏它们手改生成物 / 改过滤清单；管理权限由服务端门禁控制。新增用户通知或设置 DTO 后，才需要对应修改过滤切片所需的模型清单并重新生成。

### 1.1 逐项差异

| Lucent 昨天的实际改动 | Luminous 现状 | 本次处置 |
| --- | --- | --- |
| `POST /api/v1/admin/notifications/send` 创建 `system_announcement`，支持标题 / 正文 / 可选 `action` / `actionPayload` / `push` 开关；先建批次，逐人发送，响应包含站内与推送各自状态。 | 用户通知收件箱已有 `system_announcement` 类型、列表、详情、未读与删除；通知详情只映射 `action` 到路由，未消费 `actionPayload`。 | 后端管理表单不进客户端。同步的是“收到这种通知之后的体验”：新广播的收件箱数据可见、点开可到目标；不把发送成功伪造成推送已送达。见 §2.1、§2.2。 |
| 新投递台账区分 `sent` / `failed` / `not_configured` / `skipped` / `pending`；失败 retry 只重发 JPush，不重建站内通知。 | 客户端没有投递台账，推送到达只反映实际事件；没有后台确认送达的回执。 | 不需要客户端投递台账 UI 或 `pending` 状态。客户端不能因为推送点开失败就自行改未读 / 删除 / 重复操作；管理台重试后同一个站内通知只出现一次。不要从站内通知反推或展示推送投递状态。 |
| admin 分析刷新复用用户 Today 分析同一 owner 的冷却 / 预算 / 队列；成功后有 analysis 结果 / 来源版本变化；生成后 Today 通知走 `ai_today_summary`。 | Today 分析已有启动恢复 `_refreshOnResume`、显式刷新、数据变更监听、通知点开事件。推送到达只让未读重取；`ai_today_summary` 会重取分析。 | 后台刷新不是客户端手动刷新。补的是**不经本机触发的分析 / 推送**如何被客户端及时看到：不要靠用户重启才更新；刷新失败不能清掉已有卡片。见 §2.3。 |
| `system_announcement` 推送带 `extras.action = system_announcement`，管理端填了 action 时还带 `extras.target`；站内通知行把同一动作存在 `action`。Today 的站内通知行有模型生成的 `action`（长度受限，未必是已知 token），但当前 `deliverPushBestEffort` 只发 `title` / `body`。 | `routeForPushEvent()` 只认 `action = ai_today_summary → /`，其余 / 缺省 → `/notifications`，没有读 `target`；`mapActionToRoute()` 只认少数路由 token 和 `/...`，未映射直接不跳。 | 这是需认真补齐的输入边界：不是把任意字符串当路由。后台公告的 `target` 没被消费，Today 的站内详情与推送目的地也可能不同。两者都要用同一个安全解析并使用实际已有的字段。见 §2.2。 |
| 新 `AdminNotificationBatch` / `AdminPushDelivery` 表、lastError / attempts / userEmail 等后台运维数据。 | 用户端不消费这些表 / 字段；用户通知 DTO 没有变。 | 不应照 Prisma 建 Dart 模型或生成缓存表；客户端只拿它自己的通知契约。 |
| OpenAPI 导出同步写 `openapi.json` 与 `openapi.yaml`，以同一内存文档生成；YAML 不加锚点 / 别名。现有用户 API 声明未变。 | `scripts/contract/bootstrap.dart` 与 `scripts/support.dart` 仍认 `openapi.json`；生成客户端已有今天用户端的通知与设置 API。 | 不把 Luminous 脚本改成先读 YAML，不用 YAML 单独生成第二套客户端；现有工具只消费 JSON，不适用 YAML。以后如果改了输入格式，应写生成器兼容断言而不是手改生成客户端。契约刷新是**将来任何实际 DTO 变化时**的强制步骤，不是本次已落后一张声明。 |
| 昨天同一日 chore 还含几条 `admin` 数据浏览器 / 运维操作与 site 日志；`ops` DTO 仅补响应示例。 | 客户端没有这些页面，合约路径没有新增用户操作。 | 不为 admin 操作、示例、内部 metrics/audit 类型加端侧代码；后续真正改 `AssistantCapabilities` / 通知 DTO 时才要生成客户端变化与端到端集成。 |

### 1.2 不能顺手混进来的项

Lucent 昨天的 Tickets / Reminder wake / worker 改动属于后台编排。其站内通知类型已经有客户端接收面，但后端 **`DefaultDispatchPolicyReader` 仍让每个用户 `proactiveEnabled = false`，Trigger 的 observation 会被过滤**；现有用户设置没有生效的主动调度开关，也没有公开的 tickets API。不能把晨间提醒 / 每两秒的 Pass / Worker 状态塞成客户端设置，更不要用通知点开伪造调度成功。通知 outbox 发布的 `ai_proactive_suggestion` 带 `action: 'assistant'`、`actionPayload` 含 `source = 'agent_ticket'` 和 ticket / assignment / kind；将来真开放 proactive 时客户端可跳到助手，但不能声称这条通知能打开某张尚未公开的 Ticket 页。本次只保留类型可展示，不新增 Tickets 页面。

## 二、客户端要补的行为

### 2.1 系统公告：收件箱里的新鲜度与幂等

**证据**：`Luminous/lib/features/notification/presentation/providers/notification.dart` 的 `NotificationListController` 是 `AsyncNotifierProvider`（未保活）；其写入路径刷新未读或自己重拉。`lib/app/push_handlers.dart` 的 `FeaturePushEventHandlers.onReceive()` 只 invalidate `notificationUnreadCountProvider`；`lib/core/push/message_handler.dart` 的打开事件也经该处理器。`data/repositories/lucent.dart` 的 `findAll` 经 Drift 分页 DAO cache-first：命中就返回缓存，再按节流在后台重取并只回写 DAO，不通知已返回旧页的 controller。因此未读徽标会更新，**已停在收件箱的页仍可能展示旧行，直到用户手动刷新或触发重建**；管理员新发的公告也如此。

落地：

- 把“到达 / 点开 / 回到前台 / 用户下拉刷新”统一成一次通知数据失效：先使分页 DAO 的缓存失效（或强制走网络重取），再通知 inbox controller 重拉首屏，不能只做后台写回。仍保留分页正确性：用户正在滑下一页时不要用第 1 页替换此前已加载的其它页或回退页码；如 controller 已 dispose / 尚未构建，只失效即可，不主动制造无页面的请求。后台刷新结果和用户显式刷新并发时，以后返回的服务端事实为准，避免旧请求覆盖新结果。
- 到达与打开同一个通知不等于插入两条。以服务端 id 去重，优先重新拉取 / 替换服务端事实；不要本地追加一个猜测的新 unread 行、重复 `+1` 未读计数、伪造 `createdAt`，也不要按 (title, content) 猜 id。管理台重试一次推送 / 发一个相同标题的批次是不同通知，仍应显示为两条。
- 用户已读、删除通知的当前行为不回退；推送到达不能自动标已读，更不能删除。详情页若已经展示某条旧详情，被后台更新等情况刷新时应能保持 id / 失败态，不显示另一条的正文。
- 对服务器系统的 announcement 不建本地优先级 / 免打扰假设；与所有其它通知一样以服务端授权与投递为准。客户端没有 admin 发送能力，不需要原文里透出管理权限或 push 失败细节。

**验收**：模拟真实 JPush 到达（前台 / 冷启）与用户点开，inbox 首屏出现该公告；重复事件只一条；分页中不丢已加载的其它页；通知列表打开但未重建时也能看到新行；unread 只来自实际服务端读模型。widget / provider 测试用 fake gateway 与 fake clock，不连 JPush。

### 2.2 通知动作：共用映射，尊重 `actionPayload` 与未知输入

**证据**：详情页 `_handleAction` 把 `detail.action` 交给 `lib/core/router/action_route_mapper.dart` 的 `mapActionToRoute`，返回 null 就不导航。用户点击推送由 `routeForPushEvent` 根据 push extras 的 `action` 决定：今天只对 `ai_today_summary` 回首页，其余进收件箱。admin 公告的站内 `action` 和 push `extras.target` 是同一值，但 `routeForPushEvent` 目前忽略 `target`；分析 Today 通知的站内行存了 `action`，真推送 payload 仅 `title/body`，所以站内详情与推送目的地不保证一致。两类通知都要用同一安全映射，不能把映射的差别解释为两种用户可见行为都合理。

落地：

- 抽出一份可共享的 **安全目的地解析**：已知 token 映射到既有 GoRouter 页面；以 `/` 开头的站内路径只接受本 App 的合法路由，不允许外链 / 任意 scheme / `//host` 一类有歧义的字符串（现有 detail 直接把它交给 `context.push` 的风险边界一并收口）。未知 token、无法解析的 URL、跳转目标删掉 / 无权限都保留通知可读，留在当前 / 收到收件箱，不闪错误页。优先级不要散布在 core、notification、push 三处各自 switch。
- 站内详情优先用有意义的 `action` 目标，再看能识别的 `actionPayload` 路由信息；不要盲读 payload 中任意字段当代码或路由。若 payload 仅“来源 / date / ticketId”等元数据，它对普通通知只是不参与跳转，不制造不存在的 ticket 页面。`ai_proactive_suggestion → assistant` 可去助手，不要再掉到默认收件箱；今天摘要 `ai_today_summary` 若带可解析的 action，优先去卡片指定目标，否则仍首页，不能因缺 action 而失效。其他已知 token 走公共白名单映射，保持现有设置 / 记录 / 药品等逻辑。
- **`ai_today_summary` 的前台副作用不是正文**：收到后仍刷新 Today 分析，今天通知的直达目标与“打开首页让卡片刷新”分开决定。`onReceive` 不能因新增导航而触发页面跳转：只有用户点开才导航。`emitAiSummary` / `invalidateTodayAnalysis` 保留。
- 针对新的 admin 系统公告，后台 `action` 是可选自由文本（trim 非空、最大 200），并非已经校验的 Luminous 路由。站内从 `action`、推送从 `extras.target` 取候选，走同一个安全解析；`extras.action = system_announcement` 是“推送类别”，不是站内目的地。合法站内 route 可达；未知 / 危险字符串有明确不跳的测试。管理台 placeholder 是示例，不应在客户端据此写死 `/settings/notifications` 以外的固定映射。没有 target 时应到 inbox / 保持当前，不把字符串 `system_announcement` 当路由推。分析 Today 的富目的地只有服务端站内 action；若推送到点开仍只到首页，先保留可靠安全的首页回落并允许前台 Today 分析刷新，要补齐推送直达则需要 Lucent 在 push payload 里带可解析目的字段（见 §三）。不要只靠通知内容文案猜目的地。
- 从通知点开不重复标记未读，不跳过详情页的已读 / 删除等既有写路径。推送携带的明文只有 title / body / 可识别 extras，不记录或展示整个 raw payload。

**验收**：一份表驱动测试覆盖 system announcement、有 / 无 action、已知 token、合法站内 path、外链、`//` / 非 http scheme、未知 token、缺失 payload 与 `date/source` 这类非路由元数据；同一输入从 inbox 与从 JPush / 冷启 / 前台打开得到同一目的地。前台到达不导航，点开才导航；`ai_today_summary` 缺 action 仍刷新首页并有前台分析失效，未知通知类型走 fallback 不崩。

### 2.3 Today 分析：后台触发之后不用用户重启或手动刷新

**证据**：Lucent 新 admin refresh 不是生成一个新用户 API，它只是 owner 的另一个调用方；成功后仍会写 `ai_today_summary` 通知，可能异步排队。用户端 `TodayBriefingNotifier` 已有 resume 刷新，`todayBriefingAnalysisControllerProvider` 监听记录 / 用药等数据变更；但 `summary.dart` 对 `pending` 只显示提示，且 `data/repositories/lucent_briefing.dart` 映射 TodayBriefing 时丢弃了响应里的 `retryAfterSeconds`，领域实体也没有该字段，因此当前没有服务端延迟驱动的自动重取。前端不轮询“管理员刷新了没有”；只靠直接 push 的到达或下次 resume。

落地：

- 复用现有 `_refreshOnResume`、显式 refresh 和用户数据总线；不要在通知里再多造一个“强刷”调用用户刷新端点（可能触发冷却 / 预算，后台本已生成时反而可能覆盖，也会让“点开通知已看到新内容”变成额外收费动作）。收到 `ai_today_summary` 的到达 / 打开只 invalidate / 重新读分析；已有读取失败保留旧卡片，不要把失败投影成空摘要。
- 先在领域实体与 repository mapper 保留可空 `retryAfterSeconds`；由用例 / 提供者按 date 保存“下次只读时间”，不把业务计时塞进 widget。当读者处于 pending 且服务端返回该值时，增加有界、可取消的读取节奏：按该延迟读取现有分析，只读、不调用 refresh / generate；有结果或达到终态 / 上限即停。取消在页面不再监听、用户登出或 dispose 时发生。重复 push / 多次 resume 合并，不并行堆积多个请求；paused/resumed 时重新对齐服务端时间与版本。没有 `retryAfterSeconds` 或处于 stale / failed / empty 时不要发明无限高频轮询，用现有手动或数据触发。
- 用 sourceVersion / computedVersion / computedAt / materializationStatus 判断是否变化，只展示真实服务器的完成结果；乐观替换摘要 / 估算时间不可接受。`date` 是分析目标日期，跨午夜时不要把昨天的 pending 更新写进今天的卡片；按 date 或现有 provider 组织方式核对后再更新。读结果未知 / 被网络切断，保持上一卡片并可重试，不临时清掉非空正文。
- 不新增针对 tickets 或 push 送达的 UI 状态；管理员动作和投递重试不向用户数据面泄漏。若这条 admin 刷新在冷却内直接返回 current read，客户端照常接受老结果，不认为后端没有刷新到就是客户端 bug。

**验收**：后台先把分析标 pending → 读取可见 pending；无推送时 scheduled 只读一次并拿到 ready，更新卡片后停止计时；resume 取消旧 timer / 重新读；重复 push 不增加请求并发；超时 / 网络失败保留既有正文并显示之前状态；登出 / dispose 后无泄漏、无过期响应写 state。用可控 `Clock` / timer 与假 Today 仓库断言调用序列，不用真实睡眠测试。

## 三、需要动的所有权与约束

| 位置 | 改什么 | 不改什么 |
| --- | --- | --- |
| `lib/features/notification/presentation/providers/notification.dart` + 本 feature README / tests | 列表新鲜度 / 刷新、详情只取真实服务端事实、按 id 幂等 | 不把通知数据挪进 settings，不从页面 import data 实现跨 feature。 |
| `lib/app/push_handlers.dart`、`lib/app/composition/**` | 把 incoming / opened / resume 接到通知失效、只读分析更新；跨 feature 只在组合根接线 | core 不 import features；沿用现有 `PushEventHandlers` 的 feature-free seam，不直接改 `core/push` 去 import `features/notification`。 |
| `lib/core/router/action_route_mapper.dart`、`lib/core/push/event_handlers.dart`、`lib/features/notification/presentation/pages/detail.dart` | 一个白名单目的地解析器、未知回退、dispose 等 UI 生命周期由页面拥有 | 不把外部 URL 交给 `context.push`；不为了通知新增任意路由或后台公开 Tickets 页面。 |
| `lib/features/today/presentation/providers/briefing.dart`、相应 widgets / tests | server retryAfter 驱动的只读等待、生命周期、已有数据复用 | 不把刷新按钮窃换成自动写请求，不从错误卡片进入轮询风暴。 |
| `lib/features/notification` / `lib/core/push` / `today` 的 README 与迁移日志 | 完成后把“行为合同”写回相应 README；L10n 如有变化按源 ARB → merge → gen-l10n 与 localization 参考同步 | 不写一份不会维护的“通知现状”新文档，不改历史日志。 |

不新增数据库 / 投递表 / 用户 API。推送 payload 不是 OpenAPI 里的 DTO，如果要把 Today 推送的目的地补齐，改 Lucent 的 `deliverPushBestEffort` 与其测试即可，不因此手写客户端模型或重写 OpenAPI；若同时确认需要新的用户可见 DTO 字段，再按契约链处理。只在客户端需要新增可见文案时改 `lib/l10n/src/` 的 ARB 源并生成，不硬编码新增中文字符串。

## 四、实施顺序

### A. 先钉住协议与现有行为

把本次需要的动作表、服务端 notification DTO 的 action / actionPayload 与推送 extras 形状、Today 的 pending 读模型写成端侧表驱动测试或 fixture；给 inbox / push / Today 现况补失败用例（尚未刷新、未知 token 掉入错误入口、pending 不重取）。确认现在生成的 Lucent 用户通知 API 和设置 API 可编译；不调用 admin 方法，不为了同类运维操作加端侧代码。没有真实改动的 OpenAPI 不为了形式重写一批产物。

### B. 通知失效与安全导航

先做共用 destination resolver 及通知列表刷新，并把 inbound push、inbox detail、系统 announcement 与 Today push 接到同一个入口；写清合法路径边界与未知兜底。补 test：列表数据会被 invalidate，跨页保持、duplicate id、后台重试不重复、公告无 action 仍可读 / 有已知 target 才可跳，前台只是到达不跳。推送补目的地只改 Lucent push data，若未改则对 Today 推送保留首页并接受站内详情的已知目的地，不把未消费的 `target` 说成已经能跳。

### C. Today 只读跟进

补由服务端 retry 延迟与现有生命周期驱动的读取等待、可取消 / 锁定日期 / 版本比较；保留 `_refreshOnResume`、显式 refresh、失败保留旧卡片。服务端不新增任何 API；若排队实际未完成，最终仍由既有 resume / 手动刷新或下一次推送触达。

### D. 文档、清理和回归

用同一组用户场景回归（先发一封新公告 → 未打开收件箱先见徽标 → 打开列表见行 → 点开或停留按白名单；管理员给用户刷新 Today → pending → ready / push）。更新涉及的 feature README 与 `docs/logs/migration-log/2026-12-16.md`（只追加当日段），确认没有把 Tickets、管理台、投递台账或 YAML 写成已经产品化。完成后删除本文件。

## 五、验证与完成定义

- **窄测试**：`flutter test test/core/push/message_handler_test.dart test/core/router/action_route_mapper_test.dart` 以及 notification / today 对应新增和既有 provider、widget、详情 / 列表测试；运行前按实际新增文件补路径，不把以下示例路径当成已经存在的测试。`flutter analyze` 只收尾于真实通过的变更，不能用 lint 配置松动来绕过。
- **行为断言**：§2.1–§2.3 的验收都通过；没有新增网络接口，fake gateway / fake clock 足以验证，不把真实推送设备或 JPush key 作为必需条件。实际设备 E2E（android / ios 推送权限、前台和冷启点击）在可运行时验证，取不到时明确写未验证。
- **收尾**：看最终 diff 只包含上述 Luminous 文件与文档；不碰兄弟仓库的 dirty，不改生成物手写，不提交密钥。按仓库约定 `dart run scripts/workflows/daily.dart` 跑宽检查；任何因环境未跑的命令都如实记入迁移日志。计划文件实施完毕后删除。
- **完成定义**：管理员新发 / 重试的系统公告到达客户端后，未读与打开后的 inbox / detail 都是服务器的真实最新状态；用户能从有明确目标的公告 / Today 卡片到达正确且安全的 App 页面，未知目标不会跳错；后台刷新 Today 时无需客户端打写请求或重启，即可从 pending 读到完成且旧内容不丢。管理 API、投递内部状态和尚未启用的 Tickets 不泄漏进用户端实现。
