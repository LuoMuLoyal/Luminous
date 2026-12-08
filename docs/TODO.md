---
type: reference
description: 延后项与缺口跟踪；完成即删行。
status: stable
generated:
  by: "team:frontend"
  at: "2026-11-27T00:00:00Z"
x-luminous-owner: frontend
---

# Luminous TODO

Last updated: 2026-11-27

本文件记录仍缺失或被故意门控的工作。当前实现状态以代码与 `flutter test` 为准；规划以 `plans/` 为准。

## 产品闭环（仅剩延后项）

Product Loop Program 的延后项如下。

### 平台与验证

- 桌面端为与手机端平等的一等平台，共用 Flutter + KMP 客户端与 Lucent 后端（ADR-0008 2026-11-02 修订）；两端同步演进，差异只在布局与密度

- 原始健康数据可移植性导出
  - 当前仅能导出就诊报告 PDF；原始 JSON/CSV 导出另行立项，不能继续用 PDF 宣称数据可移植性

- 产品事件漏斗的受保护运营报表
  - 现有聚合 API 暂无消费面；0.1.0 后先做周报或简表，不建设实时 Admin Dashboard

- 纯数字药品查询的精确匹配
  - 当前前后端均不追加不可靠的数字特判；待有可验证的条码/批准文号语义后再立项

- Google OAuth 图标
  - 修复登录页 Google 图标的显示问题

## 2026-09-08 Review 页重组后置依赖登记（Review Page Restructure 波次）

以下为不在本期客户端范围的后置依赖，仅登记跟踪；落地后做一次 Wave 2 客户端适配并删除本条。

- Review 洞察的预置上下文入口（agentic 计划承接）
  - 现状：顶栏 [问助手] 为通用 `/assistant` 入口（与 today 同语义），不携带
    「看这个趋势 / 就此回顾问助手」的预置上下文
  - 待 agentic 计划 P1-1/P1-3 预置上下文能力就绪后升级入口，并复核这些默认不上屏的组件
    （`ai_summary.*` / `history.suggestion` 等）是否保留或归档
- Lucent observed-metric 域迁移（target 2026 Q4）后的 Wave 2 客户端适配
  - 现状：dashboard 维度仅 medication/water/sleep/general；趋势逐日 values 是
    旧版标量（deprecated） 投影，客户端无法区分「空档=无记录」与「0」；findings/patterns
    无证据引用（record id/日期）与反馈通道
  - 期望：维度扩展（mood/symptom/meal/activity）、逐日 presence（recorded: bool）、
    findings 证据引用与反馈字段；Lucent 侧 contract 变化后 `pnpm export:openapi`
    （Lucent）→ `dart run scripts/contract/bootstrap.dart`（Luminous）→ 按新实体改
    mapper 与 UI（替换 旧版标量（deprecated） 趋势渲染、趋势空档可视化、证据展开、反馈）

## 2026-10-16 客户端能力补齐的遗留项（深链 / 日历 / 许可）

- 深链与 App Link 的服务端校验文件未部署
  - 现状：`AndroidManifest.xml` 已按 `autoVerify="true"` 声明 `https://$(deepLinkHost)`
    App Link，iOS entitlements 已声明 `applinks:$(DEEP_LINK_HOST)`；但服务端
    `/.well-known/assetlinks.json` 与 `/.well-known/apple-app-site-association` 未部署，
    系统校验不通过时会退回自定义 scheme（链路仍可用，体验降级）
  - 阻塞：域名与部署属 Lucent 侧，已在 `Lucent/docs/TODO.md` 登记
  - 方案：服务端文件就位后，真机复验 `https://<域名>/login/oauth/qq?code=&state=`
    能直接进 app 并完成登录

- OAuth 回调的移动端自定义 scheme 未被后端放行
  - 现状：Lucent `normalizeCallbackUri` 对非 loopback 只接受 `https:` +
    固定 `/login/oauth/<provider>` 路径 + `CORS_ORIGIN` 白名单内的 origin。
    客户端 P0-3 因此改用 `https://<LUMINOUS_DEEP_LINK_HOST>/login/oauth/<provider>`
    作为回调，需该 origin 进 `CORS_ORIGIN` 才能用
  - 阻塞：契约属 Lucent 侧，已在 `Lucent/docs/TODO.md` 登记
  - 方案：若要走 `com.devluo.luminous://` 这类自定义 scheme 直达，需 Lucent 放宽
    `normalizeCallbackUri`；否则维持 https 中转形态

- 深链回调真机验证（A6）
  - 现状：客户端链路与单测已就位，但 Android/iOS 真机各跑一次「深链进 app 并完成登录」
    尚未执行（开发机为 Windows，iOS 只能靠 CI）
  - 方案：真机验证后把结论写进当日迁移日志

- `add_2_calendar` 写入结果真机验证
  - 现状：事件字段映射与失败分支有单测覆盖，但 `Intent.ACTION_INSERT`（Android）与
    `EKEventEditViewController`（iOS）的实际弹层行为、以及 iOS 授权弹窗文案未经真机确认
  - 方案：真机验证一次；iOS 侧注意 `NSCalendarsUsageDescription` 缺失会直接终止进程

- iOS 系统权限文案未本地化
  - 现状：`Info.plist` 的 `NSHealthShareUsageDescription` / `NSCameraUsageDescription` /
    `NSPhotoLibrary*UsageDescription` / `NSCalendarsUsageDescription` 是中文硬编码，
    英文用户在系统权限弹窗里看到中文
  - 方案：补 `en.lproj/InfoPlist.strings` 与 `zh-Hans.lproj/InfoPlist.strings`，
    并把两个 variant 加进 pbxproj 的 Resources 与 knownRegions

## 2026-09-06 OAuth 登入门槛调整（UI 隐藏）

- 微信登录与微信身份绑定入口在 UI 层面隐藏（登录页 `OAuthButtonRow` 与账号设置页
  `LinkedIdentitiesSection`），底层流程与代码保留，恢复只需改回显示参数。
  - 阻塞：微信开放平台「网站应用」需企业认证（300 元/年），当前无企业资质；
    待有资质后恢复入口并配置 `WECHAT_WEB_*` / `WECHAT_MOBILE_*` 环境变量

## 2026-10-03 移动端产物缺口（开发机为 Windows，iOS 只能靠 CI 验证）

- SwiftPM 迁移未完成（项目级暂时关闭）
  - 现状：`pubspec.yaml` 的 `flutter.config.enable-swift-package-manager: false` 让 iOS 依赖
    全部走 CocoaPods。原因是 `paddle_ocr_native`（本仓 `pkgs/` 下的 vendored fork）与
    `flutter_image_compress_common` 都没有 `Package.swift`：它们留在 CocoaPods、其余插件
    走 SwiftPM 时，链接期报 460 duplicate symbols（`libwebp` 同时来自 CocoaPod 与 SwiftPM
    依赖）
  - 约束：Flutter 会把「插件不支持 SPM」从警告升级为错误，且 CocoaPods 注册表
    2026-12-02 起转为只读
  - 方案：给 vendored 的 `paddle_ocr_native` 补 `Package.swift`（本仓自有包，可自主改），
    跟踪 `flutter_image_compress_common` 上游的 SPM 支持，然后重新打开 SwiftPM 并定位
    `libwebp` 的两个提供方（`ios/Podfile.lock` 已入库，可直接看依赖树）

- Android 产物没有 release 签名
  - 现状：`deploy-android.yml` 产出的 APK 在仓库没有 `android/key.properties` 时走 debug
    签名（`android/app/build.gradle.kts` 的 `hasReleaseSigning` 分支），可安装但不可上架
  - 方案：把 keystore 与 storePassword / keyAlias / keyPassword 配成 GitHub Secrets，
    在 workflow 里生成 `key.properties` 后再构建

- iOS 签名分发与 TestFlight 未接入
  - 现状：`deploy-ios.yml` 在托管 `macos-latest` 上用 `--no-codesign` 只产出未签名 IPA
    （`luminous-ios-unsigned-ipa`）；CI 里没有 Apple 证书与描述文件，
    产不出可分发 IPA，也传不了 TestFlight
  - 方案：把开发者证书（`.p12` + 密码）、App Store Connect API Key、描述文件配成 GitHub
    Secrets，改成 `flutter build ipa --export-method app-store` 并接入上传；同时在 Apple
    账号侧把 App ID 的 HealthKit / Sign in with Apple / Push Notifications 能力开出来
    （`ios/Runner/Runner.entitlements` 已声明 `com.apple.developer.healthkit`、
    `com.apple.developer.applesignin` 与 `aps-environment`，账号侧未开则签名报错）

- 微信 Universal Link 的 Associated Domains 未配置
  - 现状：`Info.plist` 的 URL Scheme 走 `$(WECHAT_MOBILE_APP_ID)`，但 entitlements 里没有
    `com.apple.developer.associated-domains`；微信登录入口当前在 UI 层隐藏（见 2026-09-06 条目）
  - 2026-10-16 更新：entitlements 已按深链计划补上 `applinks:$(DEEP_LINK_HOST)`
    （值来自 `ios/Flutter/DeepLink.xcconfig`，模板见 `DeepLink.example.xcconfig`），
    通用 App Link 的声明位置已就位；**但微信 Universal Link 仍缺**——它需要企业资质，
    且域名与 `WECHAT_IOS_UNIVERSAL_LINK` 是另一套取值
  - 方案：拿到企业资质后，把微信域名补进 `applinks:` 列表，并在 Apple 账号与
    `WECHAT_IOS_UNIVERSAL_LINK` 变量两侧配好

- iOS 系统权限文案未本地化
  - 现状：`Info.plist` 的 `NSHealthShareUsageDescription` / `NSCameraUsageDescription` /
    `NSPhotoLibrary*UsageDescription` 是中文硬编码，英文用户在系统权限弹窗里看到中文
  - 方案：补 `en.lproj/InfoPlist.strings` 与 `zh-Hans.lproj/InfoPlist.strings`，
    并把两个 variant 加进 pbxproj 的 Resources 与 knownRegions

- 推送与隐私清单待上架前确认
  - 现状：`NSUserTrackingUsageDescription` 未声明；Runner 自身没有 `PrivacyInfo.xcprivacy`
    （`paddle_ocr_native` 自带一份）
  - 方案：按 JPush SDK 实际调用的 API 决定是否需要 ATT 文案，并补 App 级隐私清单

## 延后（有明确原因）

- Review 的 AI 摘要与建议历史组件默认不上屏（Review Page Restructure P0-7）
  - legacy 兼容页已移除；`ai_summary.event`、`ai_summary.period`、
    `history.suggestion` 及相关 `sections/` 组件改为组件系统里的默认不上屏组件，
    用户可在编排页自行添加；`aiSummariesEnabled` 设置语义不变（Today 摘要仍受其门控）
  - 待 agentic 计划统一 AI 数据层（P0-3）后复核这些组件是否需要归档

- 药箱项「停用/归档」语义（F-2，0.1.0 后）
  - 现状：药箱项只能软删除，短期事件结束后「停药」会丢可见性
  - 方案：增加停用/归档状态，保留历史不出现在当前用药；涉及 health-context API 与药箱 UI
  - 依据：用药改造计划 3.3 节 F-2 与 2026-08-16 决策记录「处方 OCR、药箱停用/归档语义增强均为 0.1.0 后事项」；0.1.0 后按既有 P0→P1→P2 与全局依赖顺序恢复

- Flutter 3.47.1 升级（analyze/APK/Web 已通过，全量测试被语义回归阻塞）
  - 当前 `refactor` 已含全部配置类改动：fluwx 6.0.2 / health 13.3.2 / jpush 3.5.1、AGP 9.1.0 + Gradle 9.3.1 + built-in Kotlin、iOS 16.0 / macOS 12.0 部署目标、CI 版本、`LUMOS_GRADLE_MIRROR=aliyun` 镜像兜底（默认关闭）
  - 阻塞：flutter/flutter#191095 semantics 回归（MergeSemantics 嵌套兄弟 merge 组断言）在 3.47.1 上仍可复现；analyze、Android release、Web release 已通过，待上游修复后重跑全量测试再合并

- forui 0.25.0 toast dismiss 的 dispose-during-notifyListeners 风险
  - 现象：`FToasterEntry.dismiss()` 在 toast 入场动画完成前触发时，forui 非无障碍分支直接 `reverse()`，
    同步走到 dismissed 状态后在通知期间 `dispose()`（无障碍分支用 microtask 规避了同样问题）
  - 影响：连续 `Toast.show` 时旧 toast 可能在入场完成前被 dismiss，调试构建可能触发断言
  - 现状：toast 测试通过先完成入场动画规避；生产未复现，暂不处理，后续升级 forui 时留意
- AI 来源条元数据后端投影（F-14/F-15，0.1.0 后）
  - 现状：来源条组件与前端字段（confidenceNote/sourceVersion）已就绪；Lucent 的 `buildToolDetails` 尚未把摘要工具的 `confidenceNote`/`sourceVersion` 与说明书的批准文号/更新时间投影进 SSE `toolDetails`，前端「数据截至」行与元数据行待数据到达后自动生效
  - 依据：assistant 改造计划 F-14/F-15 P2 子项（实施完毕文件已删）；0.1.0 后按既有顺序恢复

- 助手记忆擦除入口与联动（F-9/F-2 遗留，0.1.0 后）
  - 现状：Lucent `DELETE /assistant/memory` 已就绪（全量擦除）；设置页尚无入口；删除会话不联动清理该会话记忆；`activateConversation` 路径不触发记忆提取（仅「新对话」触发）
  - 方案：设置页 AI 区接入擦除按钮；会话删除时清理其 `AssistantMemory`；激活路径补提取调度

- 助手重生与确认并发线程锁（0.1.0 后）
  - 现状：LangGraph time travel 重生与 confirm（HITL 挂起）并发操作同一线程时无 per-thread 锁，极端并发下可能状态竞争
  - 方案：为 regenerate/confirm 路径加 per-thread 互斥

- `lucent_dashboard.dart` 的 `// ignore_for_file: deprecated_member_use` 与 Q4 observed-metric 迁移强绑定
  - 现状：dashboard 维度仅 medication/water/sleep/general；趋势逐日 values 是 旧版标量（deprecated） 投影，客户端无法区分「空档=无记录」与「0」；`coverage_strip.dart` 使用 `ReviewObservedMetricCoverage` 枚举消费该投影
  - 目标：2026 Q4 Lucent observed-metric 域迁移后删除 ignore，`coverage_strip.dart` 调用点同步调整
  - 跟踪：`// tracked-by-TODO-ignore-deprecated-metric-migration`

## 2026-10-29 组件自带骨架/降级卡（组件化阶段留待决定）

- 现状：今日页移动端已改为「页面渲染表面布局」，`ComponentHostSliver` 只在
  `PageStateSwitch` 的 ready 分支内挂载，因此 4 个 section 现在遇到
  `PageViewStateLoading` / `PageViewStateFatalError` 时返回 `SizedBox.shrink()`，
  骨架与降级卡由页面级统一承担。
- 待决定的问题：一旦某个组件被单独挂到另一个表面（跨表面挂载），或某表面不走
  `PageStateSwitch`，这些 section 就没有自己的骨架/降级卡，会出现「整块空白」而不是
  「暂时无法获取」。
- 两条路线（互斥，选一条）：
  1. **维持页面级统一**：约束 `ComponentHost*` 只能挂在已过状态分流的页面内，
     在组件契约测试里加上这条断言；
  2. **组件自带**：每个 descriptor 声明 `loadingBuilder` / `errorBuilder`，
     `ComponentHost` 按 `PageViewState` 分发。代价是状态 UI 从一处变成两处，
     需要先统一文案与视觉（`commonStatusStale` / `commonStaleHint` 已存在）。
- 触发条件：做到「跨表面挂载」或任一表面绕过 `PageStateSwitch` 之前必须定案。

## 2026-08-20 Mine settings P2-1 deferred follow-up

- Lucent `AuthTokenService.listSessions()` 当前将每条会话的 `isCurrent` 固定为 `false`，Luminous 已实现收到 `isCurrent=true` 时撤销后登出的分支，但当前设备无法在会话列表中被标识；后续需在不暴露 refresh token 的前提下补齐服务端当前会话识别。

## 2026-09-11 上传链路与主题信号遗留

- 对象存储的孤儿对象清理（跨仓）
  - 现状：`/user/files/upload` 只签发上传凭证，后端没有删除对象的端点；用户上传头像/附件后放弃
    保存、或替换旧头像，对象会永久留在 bucket 里
  - 方案：Lucent 增加对象删除能力（或将前缀 + 时间的生命周期回收交给存储后端），客户端在
    「替换/移除」路径调用（已登记在 Lucent `docs/TODO.md`）

- 登录后守卫重定向未兜住的取证（观察项，未复现）
  - 背景：当日修的「密码登录成功后停在登录页」根因是 `goAfterLogin` 漏传 `fallbackHome`；
    按设计守卫的 `refresh()` 重定向本应兜住，且实测该链路本身是通的，故未能从代码复现该场景
  - 若复现，先查 `AuthSessionNotifier.build` 的 `client.onSessionExpired`：`!isLoading` 时任意
    不可恢复 401 会清空 UI 会话，而登录成功后 `healthContextSnapshotProvider` 失效触发的受保护
    请求正好落在该窗口
  - 方案：复现时先在该回调加日志取证，再决定是否收窄清会话条件

## 2026-09-11 助手流式排查遗留（Web 端无逐字流式）

- Web 端 `ResponseType.stream` 不真正流式：dio 的 Web 适配器（`dio_web_adapter`）用 XHR +
  `responseType = 'arraybuffer'`，整流 body 到齐后才交给 SSE 解析器，因此 Flutter Web 上助手回答
  是「一次性出现」，`streamingDraft` 的逐字追加只在原生端生效。
  - 现状：2026-09-11 已解除 Web XHR 的 10s 总超时（见当日迁移日志），功能可用但无流式体验；
    assistant / reports / today-analysis 三条 SSE 共用同一客户端，同等受影响。
  - 方案：为 SSE 单独提供 fetch + ReadableStream 的 `HttpClientAdapter`（或 Web 分支改用
    EventSource / `package:http` BrowserClient），需评估与鉴权拦截器、401 刷新路径的兼容性。

## 2026-10-04 硬编码文案迁移后仍留在代码里的三类串

- **记录指标中文标题会落库并上报**：`health_data/data/mappers/health_record_mapping.dart` 的
  12 处（`心率/血压/血氧/…`）作为 `DailyRecordCreateInput.title` 写入本地库并 POST 给 Lucent，
  不是纯展示文案——本地化需要「稳定指标键 + 渲染期查文案」，同时要能给已存的旧中文行兜底；
  另一条路是服务端拥有标题文案。属产品/后端决策（Lucent 侧见 `Lucent/docs/TODO.md`）。
- **超时哨兵不统一**：`review/presentation/providers/{dashboard,review}.dart` 的 4 处
  `review_*_timeout` 与已统一到 `NetworkErrorCode.receiveTimeout` 的 4 处客户端超时诊断语义相同；
  它们本身是稳定 code（非文案），本次未动，可后续合并。
- **prompt/关键词类中文不属文案**：OCR 纠错表与单位词表（`scan/domain/services/
  medicine_ocr_extractor.dart`）、命令面板模糊搜索别名（`core/widgets/common/dialog/
  command_palette.dart`）、日志文案、`DateFormat` 格式串——已确认不上屏，保持原状；
  若后续要支持多语言输入匹配，需要按语言维护词表而不是搬进 ARB。

## 2026-10-04 窄屏 sweep 的缩放放置（弹窗文本未被覆盖）

- `test/a11y/compact_text_scale_sweep_test.dart` 每个用例把 `scaledForTextScale` 包在
  `TestForuiApp.home` **之内**，而弹窗挂在根 Navigator 上（`home` 之外）——所以 sweep
  只覆盖页面文本，弹窗文本在任何缩放下几何完全相同（实测 1.3/1.5/2.0 一致）。
  头像裁剪弹窗的 57px 底溢正是因此漏网。
- 当前弹窗覆盖靠两个专门用例：`test/core/widgets/date_picker_test.dart` 与
  `test/core/widgets/avatar_crop_dialog_test.dart`，它们把缩放包在 MaterialApp **之上**。
- 若要 sweep 一并覆盖弹窗，需要把缩放上移到 `TestForuiApp` 之外（32 处用例机械改写）；
  页面断言不受影响（页面对两种放置都缩放），但改写前应先确认无页面依赖 `home` 内的
  MediaQuery 层级。

## 2026-09-02 代码审查遗留（08-30 / 09-01 review）

- range_picker_dialog 结果返回路径的 no_direct_navigator 豁免（09-01 审查 #3）
  - 现状：11 处 `Navigator.of(dialogContext).pop(value)` 是
    `showModalBottomSheet` / `showFDialog` 结果返回的惯用法（await 拿值），功能正确；
    `no_direct_navigator` 在观察模式下命中但暂不 block（白名单仅 core/router 与 shell）
  - 方案：lint 接入 CI（`--fatal`）前重构为弹层关闭专用封装，或把 dialog 结果返回路径
    加入 lint 白名单并附 `// allowed: dialog result return path` 注释；
    白名单不应扩大到普通导航

- archive 归档文档的 auth_form_mixin 旧路径与退役 wikilink（09-01 审查 #4，经维护者决定保留豁免）
  - 现状：`docs/archive/2026-08-31-doc-governance/` 下 Design_System_Components.md 与
    Project_Guardrails.md 仍引用 `providers/shared/auth_form_mixin.dart` 旧路径（实际文件
    已迁至 `.../shared/form_mixin.dart`）；Design_System_Components.md 还含指向
    Design_System 与 Design_System_Migration 的两个退役 wikilink（09ca01f8 迁移遗留）；
    `scripts/docs/links.dart` 的 `exemptRepoPaths` 豁免条目保留
  - 方案：下次触碰该归档目录时一并修正两处旧路径、把 wikilink 改为相对 markdown 链接，
    然后从 `exemptRepoPaths` 删除豁免条目（注意：归档文档进入变更集即触发 links check
    全量扫描，须一次性清干净）

- trend 图表零值与无数据的视觉区分（08-30 审查 W-1）
  - 现状：unknown 天不再补零后，用户主动记录的合法零值贴 X 轴，与「无数据」视觉难区分；
    `ReviewTrendSection` 由周期/预览组件装配；若把
    `observedMetric == null` 纳入空态判定，会在旧后端 scalar 兼容路径（observedMetric
    可空）误伤有数据的曲线
  - 方案：先确认 backend 对 zero-value 与 no-observation 的表达口径，再决定空态判定与
    图例文案（走 l10n + 同步 localization.md），并补 widget test 锁定
    `values:[0,0,0]` + observedMetric(observedCount=3) 不走空态

## 审查暂缓项

- Toast 同消息重放「有 action ↔ 无 action」切换时 suffix 不重建（已限定为既有已知限制并在 `core/feedback/toast.dart` 注释说明）。验收：可接受或为 Toast 增加重建能力。

- 超大文件拆分暂缓（Phase Guide 明确"现在不要做"）：`record/presentation/pages/detail.dart`（853 行）、`record/presentation/widgets/sections/quick_entry_panel.dart`（565 行）、`record/presentation/pages/edit.dart`（511 行）、`report/presentation/pages/page.dart`（438 行）、`settings/presentation/pages/page.dart`（184 行）
- 剩余约 80 处 `!` 强制解引用：均为安全模式（有前置 null check），留待逐步清理

## Not in P0-P3 Scope

- Women-health / period management
- Sports recovery
- Specialist health packs
- Other smart devices (watch already shipped; speakers/hardware not planned)
- Family profiles
- Skin recognition
- Desktop-first workflows

## P2/P3 Gated But Not Blocking Right Now

- 当前边界之外的额外已审核药品规则扩展
- 跨来源药品归一化与未审核相互作用扩展
- 固定 red-flag 规则、审核过的 offline-care 升级文案、help-resource 完整性
- Agent-assisted support discovery 或 map-backed nearby-care lookup
- 当前边界之外更深的药品安全规则覆盖与更清晰的 unsupported / low-confidence wording
- Environment-driven Today 或 Mine 建议
- 真实药品条码/OCR/拍照/处方识别流程

## 2026-08-31 文档治理归并（Mock_Or_Deferred / Next_Plan 承接）

- 用药安全后续（原 Next_Plan）：Allergy severity null-handling（`severity == null` 但 `reaction == 'anaphylaxis'`）；CN 来源药品对 interaction checker 不可见；Avoid-tier 升级策略（结构化 `avoid` 结论保持低于 red-flag）；跨语言重复匹配（「对乙酰氨基酚」vs "paracetamol"）；DrugBank 同义词过度泛化（不同 NSAIDs 共享同义词）
- 通知通道边界：真实 FCM/APNs 厂商直推与真实 SMS 投递均不启动（JPush 条件回退已实现：本地通知优先，能力上报后仅本地不可达/未确认时后台 JPush；提醒投递历史 in_app/local/push 三通道已落库，SMS 通道仍无）
- 独立 More tab 或通用 utility hub：不启动
- 未明确批准的付费或需要资质的外部服务：不启动
- 轻量心情记录连线：延后但保留
- 导出生命周期刻意轻量：无页内请求历史列表、无显式重试队列、clinic share link 无应用内链接管理（只能重新生成）

## 2026-08-31 文档治理遗留（doc-governance-overhaul 收尾）

- 七规则观察期收敛（`tool/luminous_lints`，warn 观察基线 27 处，全部为 `layered_import`）：`layered_import` 清零后按计划逐条转 error（`--fatal` 门禁接入 pre-push）
- `layered_import` 剩余 27 处真实违规待重构：presentation→presentation 跨 feature 页面/widget 17 处（settings/shared widget、medicine/routes、health_event/sheets 等）、data→data 10 处
- 七规则 IDE 插件集成：主包依赖图 freezed 钉 analyzer 12.x，而 analysis server 要求插件与其内置 analyzer 一致（14.1.0）；主包升级兼容 analyzer 14 后在 `analysis_options.yaml` 的 `plugins:` 接入 `luminous_lints`（当前仅 CLI 观察）

## 2026-10-30 arch_guard 剩余循环依赖

`arch_guard`（`dart run scripts/arch/guard.dart`，本地运行，不接 pre-push/CI）已从 7 组循环依赖降到 2 组，剩余两组暂按已知债务冻结在 `arch_guard_baseline.json`（只拦新增/扩大，不拦存量）：

- 259 文件主环（hub 是 `lib/app/router.dart`）：根因是 `core/widgets/**`（`back_button`、`required_dialog`、`connectivity_banner`、`page_state`）反向 import `lib/app` 的 router 与 session adapter，叠加 `app/composition` 内部 token↔装配互指。拆解要反转这两类接缝，工作量大于已修部分总和；`Routes` 常量表已下沉到 `lib/core/router/app_routes.dart`，那一步已消除 `core → app/router` 的一部分边
- `lib/core/database/database.dart` ↔ `daos/**`（15 文件）：DAO 反向 import 拿 `AppDatabase` 类型。
  **注意：把类型下沉到 `dao_owner.dart` 一类文件的思路已验证不可行**，别重复尝试。硬约束是
  drift 把 `AppDatabase`、生成的 `_$AppDatabase` 基类、全部 `$XxxTable` 表类型和 DAO mixin
  绑在 `database.dart` 这**一个库**里（`database.g.dart` 是 `part of 'database.dart'`），而
  `*.g.dart` 不得手改。于是「DAO 要 `AppDatabase`」与「`database.dart` 要 `@DriftDatabase(daos:)`
  列全 DAO」互为充要条件，不参与生成物就切不断。已实测失败的方案：① `part` 引入
  `AppDatabase`（表类型不在作用域）；② DAO 泛型改抽象基类 `implements GeneratedDatabase`
  （class，需重实现全部成员）；③ `typedef` 别名文件（别名仍须 import `database.dart`，
  环原样）；④ 把 `@DriftDatabase` 搬去新库（生成基类绑定注解所在库，搬走后生成物失效）；
  ⑤ drift_dev 的 `databases:` 选项（仅 CLI 迁移工具用，无独立库输出能力）。真要解开只能
  放宽「不得改生成物」并调整 drift 生成布局。
- 新引入循环由 `scripts/arch/guard.dart` 直接拦截；修完一组后 `dart run arch_guard --update-baseline` 收窄冻结清单

## 2026-11-27 端侧 LLM（`lib/features/settings` + `pkgs/llama_native`）

模型来源、原生库打包、app 接线三件事已完成，`flutter analyze` 与两侧测试都通过。
**但仍没有一次真实推理**，且 release 里还没有 `manifest.json`。以下按依赖顺序。

- **发布 `manifest.json`**（当前阻塞点）：`ModelRelease` 指向
  `flespark/luminous-models` 的 `v1` tag，该 release 与清单都还不存在。清单格式见
  `ModelManifest.decode` 的文档注释；`sha256` 与 `sizeBytes` 必须与实际要分发的字节
  完全一致——**不要在代码里手填哈希**，它只能从上传的那份文件算出。
- **真机验证**：Desktop 上 crate 编译通过、DLL 已生成，但模型从未被加载过。
  `contextLength`、`gpuLayers`、`threads` 的实际表现全部来自文档而非实测，
  第一次加载很可能要调这组参数。
- **GBNF 语法生成**：结构化输出应由 grammar 约束而非提示词祈祷。llama.cpp 原生支持
  GBNF，`GenerationOptions.grammar` 已能透传，但还没有 Schema → GBNF 的生成器。
- **设备可用性探测**：内存 + ABI 探测，决定能否加载以及用多小的 `contextLength`；
  不可用时降级到 Lucent 后端而不是崩溃。
- **settings 里的「端侧运行时」开关仍是空壳**：只存 SharedPreferences 并显示，
  没有任何代码读它去决定是否使用 `LocalAssistant`。接线前它对用户无效。
## 2026-12-08 Release 流水线（产物只进 workflow artifacts，不是分发）

- 现状：六条 `deploy-*.yml` 里只有 `deploy-web.yml` 真的对外发布（GitHub Pages）。
  Windows / Android / Linux / HarmonyOS 的产物走 `actions/upload-artifact`（14 天过期、
  需要登录才能下载），iOS 是无签名产物。站点侧因此没有可下载的直链：`install.sh` /
  `install.ps1` 与 `releases/latest/download/<asset>` 指向的资产目前都不存在。
- 目标：`v*` tag 触发的 release job，把各平台产物挂到 GitHub Release，资产名固定
  （`luminous-desktop-<os>-<arch>.<ext>`、`luminous-android-<abi>.apk`），并上传
  `SHA256SUMS`；站点侧已经按「固定资产名 + `releases/latest/download`」写好，产物到位
  即可对上。
- 依赖：上面「移动端产物缺口」里的 Android release 签名与 iOS 证书/描述文件必须先解决，
  否则挂上去的 APK 装不了覆盖、IPA 装不上设备。
- 另外两件分发前必须做的：macOS 的 dmg 需要 codesign + notarize（否则 Gatekeeper 拦），
  Windows 更适合 MSIX（zip 会触发 SmartScreen）。
