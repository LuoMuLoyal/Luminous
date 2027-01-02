---
id: luminous-feature-plugins
type: module-design
title: 插件 plugins
parent: luminous-architecture
status: active
owner: frontend
---
# lib/features/plugins — 官方插件目录

一句话：浏览官方插件目录、读写安装启用状态，并在启用时同步技能、连接器、布局与规则贡献。

## 职责与边界

- 管：插件目录与安装状态、启用确认与权限披露、离线本地目录回退、启用后的 contributes 同步；目录消费 Lucent 下发的完整 `contributions`（组件/布局模板/技能/连接器/工具/规则/设置/模型/资产/tabs/routes/actions）与 `network`，本地清单仅作离线回退并校验贡献与权限匹配；`presentation/providers/runtime.dart` 把启用清单与宿主插件内核同步。
- 不管：连接器 CRUD（connectors）、技能 CRUD（skills）、表面布局编辑（customizer）。

## 对外契约

- 路由（presentation/routes.dart）：`/settings/ai/plugins`，由 `lib/app/router.dart` 注册；设置隐私区提供入口。
- 导出：`presentation/providers/list.dart` 的 `pluginEnabledProvider`；`domain/entities/plugin.dart` 的 `OfficialPluginIds`。
- 被依赖：scan 通过 `scan.ocr` 动作贡献与 `OcrService` 服务 token 消费 OCR 能力；shell 通过 `activePluginTabsProvider` 获取 tab 注册表；`app/composition/components/registry.dart` 按已启用插件在清单中声明的 `componentIds` 过滤组件注册表；`app/router.dart` 挂载 `pluginHostRoutesProvider` 与声明式 `pluginRoutesProvider`。

## 不变量

- Lucent 目录失败时回退 `PluginsLocalCatalog`；安装列表失败时视为空，沿用 `defaultEnabled`。
- 启用带权限的插件先确认；取消则失效列表以恢复开关。成功切换不弹 toast。
- 启用技能 / 连接器贡献时：缺失则安装或创建，已存在则只打开启用；禁用只关启用，不删用户凭证或技能正文。
- 每个宿主组件都只归属一个内置插件清单的 `contributes.components`；关闭插件即移除其组件，布局引用按未知 id 降级跳过。
- 表面可挂组件（`surfaces`）与默认布局由插件清单 `contributes` 驱动：`scripts/plugins/generate_bundled.dart` 生成同步内置目录 `bundled_catalog.generated.dart`，启动时即由 `BundledPluginCatalog` 构建表面目录与组件注册表，不再在 feature catalog 中写死表面定义。
- `layoutTemplates.isDefault` 声明该表面的默认布局，仅作为无用户布局时的回退，启用/关闭核心插件不会覆盖用户自定义布局。
- `contributes.settings` 为类型化设置项（boolean / string / number / select，带本地化 title/description/defaultValue/options），在插件设置页按启用插件分组渲染，值经 `PluginSettingsStore` 持久化到 `KvStore`（键 `plugin.<id>.settings.<key>`）。
- `contributes.assets` 声明插件静态资产（id / path / kind / sha256），`PluginAssetLoader` 相对插件根加载并校验 sha256，拒绝绝对路径、反斜杠与 `..` 越界路径。
- `contributes.actions` 声明插件动作能力（id / 本地化 title/description）；`pluginActionsProvider` 只聚合已启用插件的动作，`pluginActionEnabledProvider(id)` 供宿主入口判断（如 `scan.ocr` 驱动药盒 OCR 入口），禁用即撤销。
- `contributes.tabs` 声明导航 tab（id / path / 本地化 title / group / icon / order / defaultVisible / special / public）；shell 的 tab 注册表、图标文案、桌面侧栏分组、branch 路由与公开前缀均由启用插件实时派生，核心五个 tab 与 assistant 入口都由对应的 `luminous.*-core` 插件贡献；没有宿主页面绑定的 tab 回退到同路径声明式路由，第三方声明式插件可完整贡献导航页面。
- 宿主 feature 以 builtin 插件模块接入：每个插件的 tab 页面、路由表、动作处理器通过 `PluginContext` 注册为可逆效果，随启用态激活/卸载；`app/router.dart` 不再静态 import 各 feature 路由表。
- `contributes.routes` 声明插件页面路由（id / path / title / component / public）；`pluginRoutesProvider` 解析已启用插件的路由与其声明式组件，`appRouter` 动态注册为 `GoRoute` 并随启用态撤销，`public` 路由自动加入未登录可访问前缀；builtin 路由由 active 宿主动作模块通过 `pluginHostRoutesProvider` 提供。
- 插件内核（`lib/core/plugins`）提供服务 token / 类型化事件 / 可撤销效果：卸载插件会撤销其服务、事件监听、tab 页面、宿主路由与动作处理器；`luminous.ocr` 以 `OcrService` 能力接缝提供 OCR 实现；其他宿主能力可按同一 token 机制提供与替换。
- `contributes.components[].render.engine = a2ui` 的组件由组合根按贡献动态注册，用 A2UI v1.0 引擎渲染（支持内联 `messages` 或相对插件根的 `entry` JSON）；内置描述符优先。
- 布局/技能/连接器/规则同步直接使用目录已解析的 `contributions`，不再重复解析 `plugin.json`。
- `luminous.assistant-core` 通过 `assistantRepositoryToken` / `assistantAttachmentsRepositoryToken` 提供助手会话与附件仓库服务；`luminous.models-core` 通过 `assistantModelsRepositoryToken` 提供模型配置仓库服务；对应核心 provider 由 `pluginServiceProviderOverrides()` 覆盖解析，插件禁用即撤销。
- `luminous.safety-core` 通过 `safetyRiskRepositoryToken` 提供用药风险规则引擎仓库，并拥有安全页面路由；宿主绑定惰性构造风险检查仓库，核心 `medicineRiskCheckRepositoryProvider` 通过插件服务覆盖解析。
- `luminous.sync-core` 通过 `syncWorkerToken` 提供 `SyncWorker` 服务；宿主绑定以 `provideLazy` 延迟创建 worker 并注入存储插件的 `KvStore` 服务（Wi-Fi-only 偏好），卸载插件时停止连接监听；同步偏好与待同步队列通过核心 `syncWorkerProvider` 的插件服务覆盖解析。
- `luminous.auth-core` 通过 `sessionStoreToken` 提供 `LucentSessionStore`、通过 `authGatewayToken` 提供 `AuthSessionGateway`；会话存储使用存储插件的 `KvStore` 服务（web 回退也走该服务），`resolvedAuthGatewayProvider` 经惰性工厂解析 feature 实现；核心 auth providers 通过 `pluginServiceProviderOverrides()` 绑定到运行时服务，禁用插件即撤销。
- 核心偏好控制器（locale/theme/accessibility/developerSettings/featureFlags）改为通过 `kvStoreServiceProvider` 读取与写入；应用组合根把该核心 seam 覆盖到插件存储服务 `kvStoreProvider`，隔离测试默认仍回落进程级 KV。
- 清单 `contributes.services` 声明插件提供的服务 id 与本地化说明（要求 `service.provide` 权限按 id 覆盖），类型化契约贯通 Lucent 响应、GraphQL/REST 与本地目录；内置插件清单声明 storage.kv/storage.database/auth.*/network.client_factory/sync.worker/scan.ocr/safety.risk_repository/assistant.*/models.repository。
- `luminous.models-core` 通过 `localAssistantToken`（`local.assistant`）懒提供 `LocalAssistant` 本地助手运行时，卸载时释放已加载模型；核心 `localAssistantProvider` 由插件服务覆盖解析。
- `luminous.analytics-core` 通过 `productEventServiceToken` 提供产品事件服务，宿主绑定懒构造 `ProductEventService` 并注册待同步重放 handler；核心 `productEventServiceProvider` 由插件服务覆盖解析，禁用即撤销。
- `luminous.shell-core` 通过 `talkerToken`（`core.logger`）提供宿主日志服务，`talkerProvider` 由组合根覆盖解析；`luminous.notification-core` 通过 `localNotificationGatewayToken`（`core.local_notifications`）懒提供本地通知网关，卸载时关闭 tap 事件流，核心 `localNotificationGatewayProvider` 由插件服务覆盖解析。
- `luminous.storage-core` 同时通过 `imageCompressionToken`（`media.image_compression`）提供图片压缩服务；快记/记录编辑/助手/扫描入口改经 `imageCompressionProvider` 按需压缩，数据节省偏好从存储插件服务读取，插件禁用即失效。
- `luminous.today-core` 通过 `todayRepositoryToken`（`today.repository`）懒提供 `TodayRepository` 今日仪表盘聚合仓库，组合根用 `createHostTodayRepository` 注入各 feature 领域仓库与日志服务，核心 `todayRepositoryProvider` 由插件服务覆盖解析，禁用插件即撤销。
- `luminous.record-core` 通过 `recordDailyRepositoryToken`（`record.daily_repository`）懒提供 `DailyRecordRepository`，组合根用 `createHostDailyRecordRepository` 注入数据源、DAO、待同步队列与同步 worker；核心 `dailyRecordRepositoryProvider` 由插件服务覆盖解析，禁用插件即撤销。
- `luminous.medicine-core` 通过 `medicineWorkspaceRepositoryToken`（`medicine.workspace_repository`）懒提供 `MedicineWorkspaceRepository`，组合根注入健康上下文/剂量日志/提醒仓库与工作区 DAO；核心 `medicineWorkspaceRepositoryProvider` 由插件服务覆盖解析，禁用插件即撤销。
- `luminous.review-core` 通过 `reviewRepositoryToken`（`review.repository`）、`reviewDashboardRepositoryToken`（`review.dashboard_repository`）与 `reviewDigestRepositoryToken`（`review.digest_repository`）懒提供回顾仓库服务；核心对应 providers 均由插件服务覆盖解析，禁用插件即撤销。
- `luminous.mine-core` 通过 `mineRepositoryToken`（`mine.repository`）懒提供 `MineRepository`，核心 `mineRepositoryProvider` 由插件服务覆盖解析，禁用插件即撤销。
- `luminous.notification-core` 通过 `notificationRepositoryToken`（`notification.repository`）懒提供通知收件箱仓库，核心 `notificationRepositoryProvider` 由插件服务覆盖解析。
- `luminous.legal-core` 通过 `legalRepositoryToken`（`legal.repository`）懒提供 `LegalRepository`，核心 `legalRepositoryProvider` 由插件服务覆盖解析。
- `luminous.record-core` 同时通过 `recordRepositoryToken`（`record.repository`）懒提供记录仪表盘仓库，核心 `recordRepositoryProvider` 由插件服务覆盖解析。
- `luminous.settings-core` 通过 `userSettingsRepositoryToken`（`settings.user_settings_repository`）懒提供 `UserSettingsRepository`，核心 provider 由插件服务覆盖解析。
- `luminous.plugins-core` 通过 `executablePluginLoaderToken`（`plugins.executable_loader`）提供隔离可执行插件加载边界：`JsExecutablePluginLoader` 使用 `jsf` QuickJS 独立运行时、JSON-only 调用、资源上限与失败自动销毁；Web 与未配置 Wasm 运行时失败关闭。
- 外部可执行插件包：`{manifest, assets, executable}` 的可执行段携带 `runtime=javascript`、`entrypoint`、`source` 与 Ed25519 签名字段；安装要求 `plugin.execute` 权限与信任键（`LUMINOUS_PLUGIN_TRUST_KEYS`）验签，启用创建隔离会话、禁用/卸载关闭、启动恢复会话，拒绝未签名/篡改/无权限/运行时不可用包且不落盘。
- 可执行插件能力注入：宿主通过 `lumenHost.call(capability, method, payloadJson)` 暴露受控 JSON 能力；只有 manifest 声明 `plugin.capability` 对应资源的能力（当前内置 `storage.kv` 与 `core.logger`）才会注入，`storage.kv` 键自动隔离到 `plugin.<pluginId>.exec.*`，未授权/非法参数失败。
- 可执行插件动作派发：`pluginActionHandlerProvider` 在无 builtin handler 时将 `contributes.actions` 派发到已启用可执行插件的 `onAction` JSON 函数；禁用插件后 action 与 handler 同步失效。
- `luminous.safety-core` 通过 `medicineRelationsRepositoryToken`（`safety.relations_repository`）懒提供药品关系图仓库，核心 `medicineRelationsRepositoryProvider` 由插件服务覆盖解析。
- `luminous.connectors-core` / `luminous.skills-core` / `luminous.runners-core` / `luminous.channels-core` 分别通过 `connectorsRepositoryToken`（`connectors.repository`）、`skillsRepositoryToken`（`skills.repository`）、`runnersRepositoryToken`（`runners.repository`）、`channelsRepositoryToken`（`channels.repository`）懒提供对应仓库；核心 providers 由插件服务覆盖解析，禁用插件即撤销。
- `luminous.health-data-core` 通过 `healthContextRepositoryToken`（`health.context_repository`）提供健康上下文仓库；`luminous.medicine-core` 同时通过 `reminderRepositoryToken`（`medicine.reminder_repository`）与 `doseLogRepositoryToken`（`medicine.dose_log_repository`）提供提醒与剂量日志仓库；对应核心 providers 由插件服务覆盖解析，禁用插件即撤销。
- `luminous.customizer-core` 通过 `layoutRepositoryToken`（`customizer.layout_repository`）提供表面布局仓库；`luminous.search-core` 通过 `searchRepositoryToken`（`search.repository`）提供药品搜索仓库；核心 `layoutRepositoryProvider` / `medicineSearchRepositoryProvider` 由插件服务覆盖解析，禁用插件即撤销。
- `luminous.network-core` 通过 `networkClientFactoryToken` 提供 `LucentClientFactory`；`lucentDioClientProvider` 由组合根覆盖为从插件服务取工厂，保留 baseUrl/locale/session 注入并随配置重建客户端，禁用插件后网络 provider 失效。
- `luminous.storage-core` 同时通过 `databaseToken`（`storage.database`）懒提供 `AppDatabase`，卸载时关闭数据库；`resolvedDatabaseProvider` 从运行时解析并覆盖核心 `appDatabaseProvider`，DAO 与同步 worker 经其访问本地库。
- `luminous.storage-core` 通过 `kvStoreToken` 提供本地键值存储服务；`kvStoreProvider` 从活跃插件运行时解析该服务，插件设置、布局缓存、生成缓存与设置存储等消费方经服务访问存储，禁用插件即移除服务。宿主模块可用 `HostServiceBinding` 在插件 scope 内注入/替换服务。
- 插件设置页提供 profile 选择对话框、JSON 插件包导入入口（按 schema 校验 + 内联文本资产校验）与外部插件卸载确认；外部 A2UI `entry` 资产从已安装记录读取。隔离可执行插件加载边界与外部声明式包校验见 [插件架构与边界](../../../docs/explanation/plugin-architecture.md)。
- 外部声明式插件生命周期：`ExternalPluginStore` 持久化外部插件包到 KV（`plugins.external.installed`），`ExternalPluginsController` 提供 install / setEnabled / uninstall；安装校验保留官方 id、declarative 类型、可移除、权限覆盖与禁止路径型资产贡献；外部插件条目并入 `pluginsListProvider`，启用/禁用实时驱动 tab/路由/动作/设置，插件设置页对开关走外部生命周期分支；卸载删除贡献与持久化记录。
- 新增 profile/bundle 组合层：`plugins/bundles/*.json` 定义有序插件配置行，`plugins/profiles/*.json` 按顺序堆叠 bundle 并附加 patch（可覆盖 enabled、remove 或挂载插件）；`resolvePluginComposition` 在空行表上逐层解析，默认 profile 与全部官方清单 `defaultEnabled` 一致，`pluginProfileSelectionProvider` 把选择持久化到 KV。启动/列表由 `pluginCompositionProvider` 提供的有效启用表驱动，用户安装开关仍为更高优先级。
- 清单 `dependencies.plugins` 由 `resolvePluginDependencies` 解析为有效启用态：依赖缺失、被禁用或循环依赖的插件不会激活（`luminous.ocr` 依赖 `luminous.medicine-core`）；禁用被依赖插件时其贡献、路由、tab 与服务一并失效。
- 清单的 `contributes` 必须被自身 `permissions` 覆盖：布局写 surface、技能/连接器/工具/规则按 scope+resource 匹配，组件贡献要求至少一个 `*.read` 权限；不满足时本地目录拒绝加载该清单。

## 依赖禁区

- presentation 不 import 其他 feature 的 data / 普通 presentation；同步连接器与技能时走对方 repository 接口与 providers。
