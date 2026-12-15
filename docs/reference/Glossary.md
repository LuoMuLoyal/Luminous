---
type: reference
title: 术语表
description: 术语表。
status: stable
generated:
  by: "team:frontend"
  at: "2026-12-15T00:00:00Z"
x-luminous-id: luminous-glossary
x-luminous-owner: frontend
x-luminous-parent: /product/product-vision.md
---

# Glossary

工程与运行时术语单一来源。产品领域语言见 [Product Vision](../product/product-vision.md)。

## 仓库与运行时

- **Lucent** — 后端 + Web monorepo（NestJS API、文档站、Lumine、推理 sidecar）。API 提供方。
- **Luminous** — Flutter + KMP 客户端，本仓库。
- **Lumine** — 药品知识工作台（Tauri 2 + TanStack Start），与本站同源自 Lucent 的 `apps/lumine`。
- **Luminous-watch** — 独立的 Kotlin + Compose for Wear OS 伴侣应用。

## 客户端技术

- **Forui** — Flutter UI 库，项目当前根主题来源。参见 [Forui Reference](forui-reference.md)。
- **Riverpod** — 状态管理方案。参见 [State Management](state-management.md)。
- **GoRouter** — 路由方案，使用 `StatefulShellRoute`。参见 [Routing](routing.md)。
- **KMP** — Kotlin Multiplatform 共享层（`native/`），承载步数、基线差值、跨日切分等平台无关逻辑。
- **OpenAPI Client** — 从 Lucent `openapi.json` 生成的 Dart 客户端。参见 [OpenAPI Client](openapi-client.md)。
- **Surface（表面）** — 一个可编排的页面单位，由已注册组件装配。参见
  [Composable Surfaces](../explanation/composable-surfaces.md)。
- **Component（组件）** — 以领域标识注册（如 `summary.metrics`）的展示单元，可挂到多个表面。
- **ADR** — Architecture Decision Record，见 [adr/](adr/README.md)。

## 产品与数据语义

- **可组合个人智能体** — Luminous 的产品定位：界面由已注册组件装配，能力通过连接器、技能和
  工具扩展，业务领域以模块接入；当前接入个人健康管理、用药与医学信息查询。
- **静默待命、适时主动** — 后台进程常驻并维护任务队列与个人上下文；模型按事件调用，空闲时
  不产生推理请求；提醒、建议和任务由事件触发。
- **Wake 调度（事件唤醒）** — 常驻进程负责接收事件与保存状态，模型只在有候选事件或任务输入
  时启动；参照 SuperAgent 原型的 Source、Gate、Eval、Ticket、Assignment 与 Subscription 模型。
- **覆盖率高（coverage）** — 「已观测数 / 应观测数」。缺失表示未知，不以零代替。参见
  [Coverage and Abstention](../explanation/coverage-and-abstention.md)。
- **弃权（abstain）** — 证据不足、证据冲突或无法落到明确动作时的第四类输出，与结论并列。
- **健康观察（observation）** — 有起止的观察期，期间每日确认变化，结束生成分段回顾。
- **观察槽位（slot-aware dose log）** — 用药打卡合同：单条 dose log 携带提醒标识与计划时刻，
  幂等标记，区分同一天内多个提醒；未确认不等于漏服。
- **提案式写入（proposal）** — 助手产出带有效期的草案，用户确认后才原子落库。
- **可引用 / 推导待复核 / 结合记录** — 三类结论标注，证据强度不同，不得同形呈现。
- **双图谱** — 中文说明书图谱（GraphRAG）与英文本体图（OAG），各自建图、各自溯源、不合并。
- **就诊摘要（visit summary）** — 按字段导出的就诊材料，可预览、导出 PDF、生成可撤销分享链接。

## 设计 token

- **SemanticColor** — 二维语义颜色枚举（6 色 × 10 tone），数据/领域层使用，widget 处解析。
- **Spacing** — 间距 token，语义别名 `xs`/`sm`/`md`/`lg`/`xl`/`xl2`… 为主命名
  （`level1`–`level12` 为向后兼容别名）。
- **DurationTokens** — 动画时长 token，路由过渡 + widget 动画。
- **Breakpoints** — 响应式布局断点（600 / 840 / 1200）。
- **ResponsiveSizing** — 响应式尺寸 helper（卡宽 / sidebar 宽 / grid 列数）。
- **LayoutScale** / **LayoutScaleResolver** — 响应式布局刻度值对象 + 解析器。

## 可观测性

- **Talker** — `talker_flutter` 日志基础设施，替代 `debugPrint`，支持运行时级别过滤与 Release
  静默；无外部 sink 时的兜底出口。
- **traceId** — W3C Trace Context 的追踪标识；客户端注入 `traceparent`，服务端回写
  `traceresponse`，失败条目持久化该标识以便事后回溯。