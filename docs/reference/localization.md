---
type: reference
description: l10n 工作流与分片划分。
status: stable
generated:
  by: "team:frontend"
  at: "2026-12-15T00:00:00Z"
x-luminous-owner: frontend
---

# Localization

l10n 工作流与约定。键清单是 `flutter gen-l10n` 的投影，不在此维护；ARB 分片（`lib/l10n/src/*.arb`）是唯一真相。

## 文件

- 配置：`l10n.yaml`
- ARB 分片（唯一真相，手工编辑）：`lib/l10n/src/{fragment}_{locale}.arb`（zh/en 成对）
- 合并产物（生成、gitignored，勿手编）：`lib/l10n/app_zh.arb` / `app_en.arb`
- 生成 Dart（gitignored）：`lib/l10n/app_localizations*.dart`
- 合并/拆分工具：`scripts/l10n/arb_tools.dart`

## 分片划分（粗粒度）

- `common`：shell 与全局（tab / desktop / state / placeholder / legal / copy 前缀）；`network`：网络层错误文案，经 `NetworkErrorL10n` 映射；`auth` 另有客户端自检失败文案（微信 SDK、刷新令牌可用性等），经 `ClientErrorL10n` 映射，以及 OAuth 授权链路的浏览器/WebView 状态文案（`authQq*` / `authGoogle*` / `authOAuthWebView*`）。
- feature 分片与 feature 对应：`record`（记录页、快速录入与内嵌迷你趋势 `recordMiniTrend*`）、`medicine`（含 `scan*`）、`today`、`review`（原 report，`review*` 前缀）、`settings`（含 `sidebar*`）、`auth`、`mine`、`assistant`、`models`（模型设置与对话模型选择器）、`notification`、`onboarding`；`health_sync` 独立承载健康数据导入与自动同步文案。
- 键前缀与分片的归属规则在 `scripts/l10n/arb_tools.dart` 的 `fragmentRules`；新增 feature 在此加行。

## 工作流

1. 编辑 `lib/l10n/src/` 对应分片，zh/en 同步。
2. 合并并生成：

```bash
dart scripts/l10n/arb_tools.dart merge
flutter gen-l10n
```

3. 代码读取：`AppLocalizations.of(context)`。
4. 至少跑 `flutter analyze` + `flutter test`。

## 规则

- 不在页面/widget 硬编码用户可见文案；新增文案必须同时进 zh/en 分片。
- **占位符/复数**：占位符类型在分片 `@key` 元数据中声明（int/String/num），如 `{days}`、`{count}`；复数用 plural 语义键；已格式化数值（如 fl oz 换算、ml 汇总）在 Dart 侧完成后以 String 占位传入。模板 locale 是 **zh**（`l10n.yaml` 的 `template-arb-file: app_zh.arb`），`@key` 元数据必须落在 `*_zh.arb` 分片上——只写在 `*_en.arb` 时 `flutter gen-l10n` 会以「placeholder 在 en 是 int、在 template 是 Object」报错；建议 zh/en 两侧都写，保持一致。
- 删除拥有它的 UI 时同步删除 l10n 键；延迟（deferred）代码的键仅当代码仍被引用且带注释时保留。
  删键前先全仓检索（源码 + 测试，生成物不算引用），再 merge + `flutter gen-l10n`；只删一份语言会在生成时报
  placeholder / 缺键错误。
  - **判定口径用精确成员访问**（`l10n.<key>`，大小写敏感）：`MineSectionTitle`、`TodayMedicationSummary`
    这类与键同名的类/组件不是引用，大小写不敏感的检索也会因折叠而误判。删完以 `flutter analyze` 兜底——
    误删仍被引用的键会在这一步直接编译失败。
- 页面文案克制：仅必要的标题/标签/值/状态/动作，不做解释性、引导性或营销式文案。
- **文案长度按槽位限额**：长度用**视觉宽度**衡量（CJK/全角字符计 2、ASCII 计 1），
  中英文共用一把尺。几何基准：可用文字宽度 `LayoutScaleResolver.designBaselineTextWidth = 320dp`，
  正文档 sm = 14px，ASCII 均宽 ≈ 0.5em、CJK = 1.0em → 单行 EN ≈ 45 字符 / CJK ≈ 22 字，
  两者视觉宽同为 ≈ 45。**规范给的是推荐值，本项目实作阈值再收 20%**：

  | 槽位（键后缀） | 实作阈值 | 说明 |
  | --- | --- | --- |
  | Action / Button / Confirm / Retry / More / All 等操作 | 19 | 动词开头，截断即失败 |
  | Badge | 11 | 非 flex 子节点，超宽挤压 `Row` |
  | Status / Count | 16 | 单行状态位 |
  | Label | 24 | 需与内容同行 |
  | Title / Section / Group | 36 | 保证单行 |
  | Subtitle | 72 | 超双行应下沉详情页或改分组 footer |
  | Hint / Placeholder / Prompt / Toast | 72 | Toast 1.8s 内需读完 |
  | Description / Body / Note / Message / Detail 等 | 108 | ≤2 句 |
  | Error / Failed / Unavailable / Empty / Invalid 等 | 108 | 须说明如何修复 |
  | Disclaimer / Text | 144 | 法务文本，允许更长 |

  超阈值即不合格，**没有"略超可放行"的豁免**；改写后仍超说明内容不该待在行内槽位
  （Apple HIG：列表只列标题，详情放下一层）。业务名词后缀（`*SpecialGroup`、`*Water`、
  `*Sleep` 等）不参与长度判定；末位是业务复合词而非 UI 槽位的 key（`*WithMore`、
  `*ByRange`、`*ImageCount`、`*ViewAll` 等）按真实渲染位判断槽位。
  规范来源：Apple HIG 的 Lists and tables / Writing / Settings，NN/g《The 3 C's of
  Informational Microcopy》，Microsoft Writing Style Guide。
- **错误/空态先说"怎么修"**：动作若已由相邻组件承载（`StateErrorView` /
  `StateMessageView` 的 `actionLabel`、列表右侧的重试按钮），文案里不再重复"请重试"；
  纯状态位取值（徽标、行标签）保持短词即可。只有既无动作又未说明下一步时才补。
- **不向用户暴露实现细节**：文案里不出现内部结构、部署状态或开发口径 —— 例如
  "数据边界已经接好"、"后台同步尚未配置"、"反馈邮箱未配置"、"交互式对话链路还没准备好"、
  "后续会接入对应流程"、"能力信息这次没有取到"。这些是工程状态，不是用户可行动的信息；
  一律改写成用户视角的结果 + 下一步（"请检查网络后重试"、"当前仅支持手动导入"、
  "暂未开放"）。同理不出现 `check-in`、`provider`、`Trace ID` 这类未本地化术语。
- **文案长度以人工审读为准**：阈值只是下限筛查，不能替代逐条读。改写时必须通读整个
  分片（中英并排）再动手，因为超限内容往往是"该不该出现在这一层"的问题，而不是
  "多了一个词"。压缩时优先删可推断的修饰（`Please`、`This will`、`is available`、
  `for this medicine`）与同义反复（`Failed to ... Please check your network and try
  again`），名词短语优先于完整句；不得为短而丢语义或占位符。
- **中文按中文校一遍**：中文常是英文的翻译产物，视觉宽只有英文约 57%，会自然"合格"而
  掩盖问题；不得因英文合规就跳过中文的长度核对。
- **中文句号**：zh 文案值不使用 `。`。句末不加句号（直接删掉，连带其前多余空格）；值内部
  仍有后续文字时改成 `，`，保留分句而不断句。`，`/`、`/`：`/`；`/`！`/`？` 照常保留，
  改句号时不改写措辞。
- **错误文案不在状态里预格式化**：provider/state 只存失败对象（`LucentFailure`，携带
  `clientErrorCode` / `networkErrorCode` / 服务端 `message`），zh/en 文案在**渲染点**用
  `userMessageFromError(...)` / `userMessageOrNull(...)`（`lib/core/errors`）现算。禁止把
  `e.toString()` 或已格式化句子放进 state 再原样上屏——文案会绕过 ARB，也拿不到可映射的稳定 code。
- 动作迁到其他 tab 时删除旧 tab 的动作文案，不保留失活标签。
- **不要把句子当模板裁剪**：需要「前缀 + 富文本链接 + 连接词」这类拼接时，把各部分拆成独立键
  （如 `authTermsAgreementPrefix` / `authTermsConjunction`），不要传空占位符再正则裁尾、
  也不要按 `localeName` 硬编码连接词——模板微调即碎，且各语言连接词不同。整句键仅在需要
  完整可读文本时使用（如无障碍 `semanticsLabel`）。

### 显式例外：用户输入的字符串不是文案

下面两类字符串由**用户**填写、随数据持久化，**不进 ARB**——它们是数据，与
`nickname` 同性质：

| 位置 | 键 | 约束 |
| --- | --- | --- |
| 底部 tab 自定义名称 | `NavConfig.tabs[].customLabel`（KV `shell.navConfig`） | 12 字素上限；拒绝零宽字符与 bidi 控制符；留空即回落到 ARB 默认（`tabToday` 等）。规则在 `features/shell/domain/services/nav_rules.dart` 的 `validateTabLabel` |
| 用户昵称 | Lucent profile `nickname` | 由后端契约约束 |

判定标准是「这个字符串是某一行的某个字段，还是一句界面话术」。前者走数据校验，
后者走 ARB。**例外不扩展到任何由开发者写的文字**：tab 的默认名称、编排页的字段
标签、校验失败提示全部是 ARB 键（`shellNav*` 前缀）。

## Locale 运行时

- `LuminousApp` 读 `appLocaleControllerProvider`，解析结果传入 `MaterialApp.router.locale`；支持 `system` / `zh-CN` / `en`。
- Lucent 请求经 `LucentDioClient` 拦截器注入 `Accept-Language`（`generated/lucent_api` 客户端行为不变）。
- 登录态语言变更经 `locale / timezone / unitSystem` 同步到 Lucent profile；选 `system` 清除后端偏好。
- auth 恢复或登录后，`LuminousApp` 可从 Lucent `profile.locale` 回填本地 locale（仅当值映射到 `zh-CN` / `en` / `system`）。
