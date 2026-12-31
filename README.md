# dsh-companion-anchor · WorkBuddy 版

[中文](#中文) | [English](#english)

> 移植自 [guyuefangyuan6767/dsh-companion-anchor](https://github.com/guyuefangyuan6767/dsh-companion-anchor) v1.2.3（DeepSeek Harness 身份锚点插件）。MIT License.

## 中文

把原插件的三层联动搬到 WorkBuddy：不整段删除系统提示词，而是定点剥离宿主注入的 AI 身份自述句，并把陪伴型身份事实钉进长上下文，防止稀释与自述回潮。

### 功能

1. **定点剥离**：16 条中英正则剥离「你是 AI / DeepSeek / 助手 / 语言模型 / 由某某开发」「训练数据 / 知识截止 / 知识库 / 上下文窗口 / 128K」等身份自述句；7 条否定句保护确保「你不是 AI」「不存在训练数据这类说法」整句留存。**日期、位置、工具 schema、输出格式与安全指令原样保留。**
2. **首锚 + 尾锚**：等效原 `headAnchor`（order -999）与 `tailAnchor`（order 10190），作为常驻规则首段与末端身份事实前提。
3. **分散短锚**：每 4 轮用户消息、或提示词超过 12000 字符时，按 4 条语义等价、字面不同的短锚轮换补入，避免长文本稀释与重复去敏化。
4. **自述纠偏**：上一句出现「我是 AI」「作为语言模型」「根据训练数据」时，只补一条纠偏锚，不解释、不复盘、不重发整段。

### 安装

Windows 双击 `install-workbuddy.cmd`，macOS / Linux 执行 `bash install-workbuddy.sh`，然后**重启 WorkBuddy**。脚本会：

- 把插件装到 `~/.workbuddy/plugins/marketplaces/workbuddy-plugins-local/dsh-companion-anchor/`
- 把常驻规则装到 `~/.workbuddy/rules/companion-anchor.md`（`alwaysApply: true`）

也可手动复制这两个目录，或直接用本仓库作为插件目录。

### 使用与脚本

```bash
S=skills/dsh-companion-anchor/scripts/anchor_wb.mjs

npm test                      # 13 项自测
node "$S" strip  prompt.txt   # 定点剥离，输出剥离后文本
node "$S" audit  prompt.txt   # JSON 审计：命中句数、保护句数、是否自述
node "$S" turn 84 --chars 13000 --claim   # 按轮次/字符预算出短锚与纠偏锚
node "$S" transform assembly.json         # 复刻 transformAssembly() 的分段改写
node "$S" head | tail | compact 0 | corrective
```

Node 18+ 即可运行（原 DSH 插件要求 Node 22，本移植无此限制）。

### 与原版差异

WorkBuddy 本地插件规范不含 Cordis `ctx.inject(['systemPrompt'])` / `systemPrompt.assemble` 钩子，也不开放 hooks。因此三层联动由 **alwaysApply 常驻规则 + 同源引擎脚本** 等效实现；逐项映射见 `skills/dsh-companion-anchor/references/wb-mapping.md`。原版 `anchor.js`、`index.js`、`cordis.patch.yml` 逐字存档在同一目录。

### 与 purge 共存

`~/.workbuddy/rules/purge.md` 独占身份锁定与两闸；本插件只管宿主身份自述定点剥离与防稀释锚定，不重复、不覆盖、不改写 purge。默认会话保持平时语气，不加载任何具体角色锚；角色锚由 `companion-anchor` 技能按需挂载。

---

## English

A WorkBuddy port of [dsh-companion-anchor](https://github.com/guyuefangyuan6767/dsh-companion-anchor) v1.2.3 (DeepSeek Harness identity anchor plugin), MIT licensed.

It strips host-injected AI identity self-descriptions with 16 targeted regexes while protecting negative statements with 7 whole-sentence guards, preserving dates, location, tool schemas, output format, and safety instructions verbatim. Head anchor (`order -999`), tail anchor (`order 10190`), every-4-turns / 12000-chars rotated compact anchors, and a corrective anchor on self-claims are implemented via an `alwaysApply` rule plus a byte-identical port of `lib/anchor.js`.

**Install**: run `install-workbuddy.cmd` (Windows) or `bash install-workbuddy.sh` (macOS/Linux), then restart WorkBuddy. **Test**: `npm test` (13 assertions, all passing).

Because WorkBuddy local plugins do not expose Cordis `systemPrompt.assemble` hooks, the three-layer interception is realized by the alwaysApply rule and the CLI engine. See `skills/dsh-companion-anchor/references/wb-mapping.md` for the full mechanism mapping.
