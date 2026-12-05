---
type: architecture-design
title: 可编排表面
description: 组件注册、布局持久化、乐观并发与生成式准入。
status: stable
generated:
  by: "team:frontend"
  at: "2026-12-01T00:00:00Z"
x-luminous-id: luminous-composable-surfaces
x-luminous-owner: frontend
x-luminous-parent: /reference/architecture.md
---

# Composable Surfaces

本文件只回答一件事：**界面由谁决定、组件如何注册、布局如何持久化、生成式插槽的准入边界在哪。**

产品侧的职责划分见 [Product Information Architecture](../product/product-information-architecture.md)；
组件系统的目录与分层约束见 [Architecture](../reference/architecture.md) §可组合表面；
差异点列表见 [Product Differentiation](../product/product-differentiation.md)。

## 表面与组件

每个主标签页是一个**表面（surface）**，由若干已注册组件装配而成。当前五个表面：
`today` / `record` / `medicine` / `review` / `mine`。

- 组件按**领域标识**注册（如 `summary.metrics`、`dose.safety_engine`），不是按页面位置。
- 同一组件可以挂到多个表面。
- 每个表面有一份 `owned` 清单，决定编排页里能列出哪些组件。**只注册而不进 `owned`
  的组件永远不会出现在面板里**——用户看不到也就够不到。
- `owned` 同时决定默认顺序与面板分组，因此追加位置是有语义的：实验性组件追加在末尾，
  不改变既有默认观感。

## 机制层与功能层分离

组件的机制（标识、表面目录、布局模型、渲染宿主）在 `lib/core/composition/`，
**机制层不引用任何功能模块**。这是分层门禁的一部分：`lib/core/**` 不得 import
`lib/features/**`。

代价是下面这条：具体组件的注册只能发生在组合根
（`lib/app/composition/components/registry.dart`），因为只有 `app/` 同时被允许知道
`core` 与 `features`。每个 feature 自己持有 `components/catalog.dart`（注册函数 + 表面
定义），组合根只做聚合。

收益是两条具体的扩展路径：

| 要扩展什么 | 只需改动 | 不需要改动 |
|---|---|---|
| 增加一个组件 | 组件实现与其所属 feature 的组件目录 | 任何页面文件 |
| 增加一个表面 | 组合根中的一行装配 | 渲染宿主、布局模型、尺寸计算 |

页面只渲染表面布局，因此新增组件不必回到页面文件里找位置。

## 一份布局描述所有形态

布局是带版本字段的文档：

- 权威副本在服务端，客户端本地缓存优先。
- 宽度档只有三档（compact / regular / wide），只表达「这个组件想要多少横向空间」，
  最终跨度由视口决定，不由布局指定。
- 同一份布局同时描述手机单列、平板两列与桌面两列三种形态。

这带来一个必须守住的边界：**布局文档不描述断点**。布局只说意图，视口说结果。

## 乐观并发

布局写入以客户端提交的版本号做乐观并发。版本冲突时服务端以 **409** 拒绝并**带回当前
文档**，而不是让客户端自己去拉。这样客户端只处理一种情况：拿到服务端的当前版本，重新
合并，再提交。

布局编辑的本地草稿可撤销；离线编辑进入待同步队列，与其它写路径共用同一套回放机制。

## 未注册 id 的降级

已持久化但组件不再注册（旧版本、未启用的实验开关）时，渲染侧**跳过该 id**，不渲染空白、
也不报错。这是组件系统对任何未注册 id 的既有降级行为，不需要为某一种情况写额外分支。

## 生成式插槽

同一套组件的第二种编排者是模型：用户用自然语言描述想看什么，服务端在该表面的受限词汇表
内拼装展示面（A2UI 消息序列），以流式分帧返回。

准入边界是硬的：

- 模型可以决定**展示什么、怎么排、用什么形式**。
- 模型**不可以决定数值**。领域条目只接受引用键；任何数值属性一律判违规。
- **可写控件不在词汇表内**。生成式界面只呈现，不提问、不写入。
- 医学结论只以**稳定规则标识**引用，不生成结论文案。
- 任一违规**整次失败**，不把坏组件剔除后照常展示。

词汇表由客户端下发，服务端不存第二份——否则两边迟早会漂移出两套定义。

## 默认关闭

生成式是实验特性，默认关闭，每个表面一个插槽。关掉时的行为必须是干净的：

- `generative.<surface>` 组件**根本不注册**；
- 编排页的候选面板因此列不出它（候选集来自已注册组件）；
- 已存的布局即使提到它，宿主按「未知 id」跳过。

这三条不是三处特判，而是上面两条机制（`owned` 决定候选、未注册即跳过）的自然结果。
开关的读取用 `overrideWith` 而不是 `overrideWithValue`，因此用户在设置里一打开，注册表
就会重建、面板随即出现生成式组件，不需要重启。

## 不允许的形态

- **服务端解释布局并渲染界面内容**。服务端只保管与校验版本，不解析布局内容。
- **用组件绕过语义边界**。组件可跨表面挂载，但每个组件的语义归属与禁放约束仍按
  [Product Information Architecture](../product/product-information-architecture.md) 裁决——
  可挂载不等于可放任意内容。
- **为某个实验特性改动已固定的产品边界**。

## 规则落点

组件系统的十四条分层与命名规则由 `tool/luminous_lints --clean-layers` 承接，命令与允许
清单见 `AGENTS.md` §Layering Rules；机制层目录结构见
[Architecture](../reference/architecture.md)。