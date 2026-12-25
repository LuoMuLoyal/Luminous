---
id: luminous-feature-skills
type: module-design
title: 技能 skills
parent: luminous-architecture
status: active
owner: frontend
---
# lib/features/skills — 助手技能

一句话：管理助手技能的安装、本机扫描导入、启停与正文查看。

## 职责与边界

- 管：已安装技能列表与详情、目录安装、本机 harness 根目录扫描、文件夹 / SKILL.md 导入、启停与删除。
- 不管：助手对话（assistant）、连接器（connectors）、插件贡献同步（plugins）。

## 对外契约

- 路由（presentation/routes.dart）：`/settings/ai/skills`、`/settings/ai/skills/:id`，由 `lib/app/router.dart` 注册；设置隐私区提供入口。
- 导出：`presentation/providers/list.dart`、`detail.dart`；`SkillDraft` 解析在 `domain/services/skill_package.dart`。
- 被依赖：plugins 启用技能贡献时读 `skillsListProvider` 与 `SkillsRepository`；assistant 能力面板跳转 `Routes.settingsSkills`。

## 不变量

- 本机导入先解析为 `SkillDraft` 再写入仓库；解析失败不落盘。
- 列表变更后失效 `skillsListProvider`。

## 依赖禁区

- presentation 不 import 其他 feature 的 data / 普通 presentation。
