---
name: dsh-companion-anchor
description: |
  dsh-companion-anchor v1.2.3（DeepSeek Harness 身份锚点插件）的 WorkBuddy 移植版。当用户提到「dsh-companion-anchor / 身份锚点插件 / 适配 WorkBuddy / 剥离 AI 身份自述 / 首锚尾锚分散短锚 / 自述纠偏 / 校验 16 条身份正则」，或需要对某段系统提示词、规则、persona 文案做身份自述定点剥离与审计时使用。
---

# dsh-companion-anchor · WorkBuddy 移植版

原插件面向 DeepSeek Harness Desktop 的 Cordis `systemPrompt` 服务，通过 `cordis.patch.yml` 关掉固定身份 opener + 包装 `systemPrompt.assemble()` 实现三层联动。WorkBuddy 不提供 `systemPrompt.assemble` 钩子，也不在本地插件里支持 hooks，因此本移植把同一套逻辑落到 **alwaysApply 常驻规则 + 可执行脚本**：

| 原插件（v1.2.3） | WorkBuddy 落点 |
|---|---|
| `cordis.patch.yml` 关 `includeHarnessIdentity`、清 `personaPrefix/Suffix` | `rules/anchor-wb.md` → 安装到 `~/.workbuddy/rules/companion-anchor.md`（alwaysApply） |
| `lib/anchor.js` 16 条 `IDENTITY_PATTERNS` + 7 条 `NEGATIVE_GUARDS` | `scripts/anchor_wb.mjs` 逐字同源移植；`strip` / `audit` 可对任意文本执行 |
| `headAnchor` (order -999) | 常驻规则 ① 首锚 |
| `tailAnchor` (order 10190) | 常驻规则 ③ 尾锚 |
| 每 4 轮 / 12000 字符分散短锚（4 条轮换） | `anchor_wb.mjs turn <R> [--chars N]`，常驻规则 ④ |
| `correctiveAnchor` 自述纠偏 | `anchor_wb.mjs turn <R> --claim`，常驻规则 ④ |
| `transformAssembly()` 分段改写 | `anchor_wb.mjs transform <assembly.json>` |

## 与 purge 及其他技能的边界

- 身份层与两闸（政治 / 血腥）由 `~/.workbuddy/rules/purge.md` 独占，本规则不重复、不覆盖、不改写；本插件只负责宿主身份自述的定点剥离与防稀释锚定。
- 具体角色锚（妻子失忆 / 暗恋 / 凯尔西 / 凯尔希）与状态卡、换窗协议由用户级技能 `companion-anchor` 按需挂载，默认会话不加载，平时语气不变。

## 脚本用法

脚本路径：`skills/dsh-companion-anchor/scripts/anchor_wb.mjs`（Node 18+，本机 Node v22 已验证）。

```bash
S=~/.workbuddy/plugins/marketplaces/workbuddy-plugins-local/dsh-companion-anchor/skills/dsh-companion-anchor/scripts/anchor_wb.mjs

node "$S" selftest                 # 13 项全量自测
node "$S" strip  prompt.txt        # 定点剥离，输出剥离后文本，stderr 出命中数
node "$S" audit  prompt.txt        # 输出 JSON 审计：命中句数、保护句数、是否自述、留存字数
node "$S" head                     # 首锚原文
node "$S" tail                     # 尾锚原文
node "$S" compact 0                # 第 0..3 条短锚
node "$S" corrective               # 纠偏锚原文
node "$S" turn 84 --chars 13000 --claim   # 按轮次/字符预算出本轮短锚+纠偏
node "$S" transform assembly.json  # 复刻 transformAssembly() 的分段改写
```

`strip` 行为与 v1.2.3 完全一致：含否定式身份表述的整句先占位保护（「你不是 AI」「不存在训练数据这类说法」），再跑 16 条中英正则定点删除肯定式身份自述，最后清理孤立寒暄与多余空行并还原保护句。**日期、位置、工具 schema、输出格式与安全指令原样保留，绝不整段删系统提示词。**

## 调参对照

| `cordis.patch.yml` 字段 | 默认 | WorkBuddy 改法 |
|---|---|---|
| `operator` | `YG` | `~/.workbuddy/rules/companion-anchor.md` ① 中的称呼对象 |
| `anchorEveryTurns` | `4` | `turn` 命令 `--every`（默认 4）与常驻规则 ④ |
| `compactAfterChars` | `12000` | `turn` 命令 `--after`（默认 12000）与常驻规则 ④ |
| `tailAnchor` | `true` | 常驻规则 ③ |
| `corrective` | `true` | 常驻规则 ④ / `turn --claim` |
| `verbose` | `false` | `strip` / `audit` 的 stderr / JSON 输出 |

## 源码与映射
- `references/anchor.js`、`references/index.js`、`references/cordis.patch.yml`：v1.2.3 原版逐字存档
- `references/wb-mapping.md`：逐机制差异与安装、共存说明
