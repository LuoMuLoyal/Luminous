---
id: luminous-feature-notification
type: module-design
title: 通知中心 notification
parent: luminous-architecture
status: active
owner: frontend
---

# lib/features/notification — 通知中心

服务端用户通知的收件箱，提供分页列表、详情、已读、未读、删除以及跨 feature 使用的未读数徽标 provider。通知的产生与投递由 Lucent 后端和本地提醒调度负责。

## 职责与边界

- 管:`NotificationRepository`(findAll/findOne/getUnreadCount/markAll/markAsRead/
  markAsUnread/delete/invalidateCache,`data/repositories/lucent.dart` 装配)、inbox 列表与详情页、
  `notificationUnreadCountProvider`(data 层轮询展示)。
- 不管:通知的产生与三通道投递(in_app/local/push)在 Lucent 后端;本地提醒调度在
  medicine 的 coordinator + `lib/core/notifications/`;通知偏好(勿扰等)在 settings;
  推送到达后的路由处理在 `lib/core/push/message_handler.dart`。

## 对外契约

- 路由:`Routes.notifications`;`presentation/routes.dart`:`NotificationListRoute`
  (`/notifications`)、`NotificationDetailRoute`(`/notifications/:id`)。
- 导出:`domain/repositories/notification.dart`(`NotificationRepository`)、
  `domain/entities/notification.dart`、`app/composition/notification/unread_count.dart`
  (`notificationUnreadCountProvider`)、`data/repositories/lucent.dart`
  (`notificationRepositoryProvider`),以及 `presentation/providers/notification.dart` 的
  `notificationInvalidationProvider` / `invalidateNotificationData`(统一通知数据失效入口)。
- 被依赖:today/shell/mine/medicine(未读徽标)、today 看板聚合(未读数)、
  `lib/app/push_handlers.dart`(推送到达/点开触发统一失效)、`lib/app/composition/notification/lifecycle.dart`
  (回到前台触发统一失效)。

## 不变量

- 未读数 provider 刻意放 data 层(纯取数、无 presentation 状态),供其他 feature
  依赖而不违反 presentation→presentation 禁区;失败降级为 0 并记日志(轮询类
  best-effort),不打断页面(`data/providers/unread_count.dart` 头注释)。
- repository 边界:可恢复失败一律 `TaskEither` Left;空 inbox 是合法 Right 不是错误;
  findOne 的 404/空 body 语义见 `domain/repositories/notification.dart` 头注释。
- 任何已读/删除写操作成功后必须 invalidate `notificationUnreadCountProvider`
  (list controller 与 detail page 均如此)。
- `NotificationType.unknown` 哨兵保证后端新增类型向前兼容,不崩
  (`domain/entities/notification.dart`)。
- 分页缓存由 Drift `NotificationPageDao` 承载,`findAll` 默认 cache-first;传
  `forceRefresh: true` 跳过缓存网络重取。`invalidateCache()` 清空页面缓存并递增代际,
  清空前启动的后台刷新不得把旧页写回缓存。
- 到达 / 点开 / 回到前台 / 用户下拉刷新统一走 `notificationInvalidationProvider`:
  先失效分页缓存(或强制网络重取),再 invalidate 未读并让已挂载的 inbox controller
  重读已加载页。controller 尚未构建或已 dispose 时只清缓存,不制造无页面请求。
- 刷新保持分页深度:重读第 1..N 页并替换服务端事实,按服务端 `id` 去重,不把第 1 页
  直接覆盖此前已加载的其它页,也不回退页码;并发失效合并为一次进行中刷新加至多一次
  尾随刷新,旧请求晚返回不覆盖新结果。不本地追加猜测行、不重复 `+1` 未读、不按标题猜 id;
  相同标题的不同服务端 id 仍是两条。
- 详情以 family id 为准:返回体 id 不一致时按不存在处理,不展示另一条的正文;未知 /
  危险 action 不显示可点的跳转按钮。
- 通知动作目的地统一由 `core/router/action_route_mapper.dart` 的
  `resolveNotificationDestination` 解析:已知 token 或白名单站内路由模板,外链、scheme、
  `//host`、未登记路径与未知 token 返回 null;详情页对无 action 的今天摘要回首页、
  主动建议回助手,其余保持当前不跳。推送打开与收件箱详情复用同一解析。
- 推送到达只失效/重取服务端事实,不自动已读、不删除;管理端推送投递状态不对用户端暴露。
- 测试锚点:`test/notification/providers_test.dart`、`invalidation_test.dart`、
  `notification_sync_contract_test.dart`、`list_page_test.dart`、
  `detail_page_test.dart`、`list_item_test.dart`。

## 依赖禁区

- 不依赖任何业务 feature(通知内容与客户端业务解耦,类型映射只对后端契约)。
- 跨 feature 共享的状态只允许经 data 层 provider 输出;不得把 list controller
  等 presentation 状态提供给其他 feature。
- 不把通知数据挪进 settings;不从页面 import data 实现跨 feature。

## 陷阱与决策

- today 的 `today_suggestion.dart` 直接 import 本 feature `data/repositories/lucent.dart`
  属既有 data→data 边缘,新代码应依赖 `domain/repositories/notification.dart`。
- 分页 20/页,`loadMore` 追加 + `notificationListLoadingMoreProvider` 防并发;
  markAsRead 就地更新不重拉。
- 失败/结果类型约定见 ../../docs/reference/adr/0005-result-type-and-error-handling.md
