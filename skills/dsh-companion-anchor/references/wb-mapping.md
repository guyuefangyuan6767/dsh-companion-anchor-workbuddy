# dsh-companion-anchor v1.2.3 → WorkBuddy 移植映射

## 能力对照

| 原插件机制 | 原实现 | WorkBuddy 实现 | 差异 |
|---|---|---|---|
| 关固定身份 opener | `cordis.patch.yml`: `includeHarnessIdentity: false`、`personaPrefix/Suffix: ""` | `rules/anchor-wb.md` 常驻「定点剥离律」① 与 `anchor_wb.mjs strip` 剔除 `harness:identity` 段 | WorkBuddy 无 Cordis bundle patch，无法在宿主加载前关段；改为常驻规则 + 脚本按需精确剥离 |
| 16 条身份正则 | `lib/anchor.js` `IDENTITY_PATTERNS` | `scripts/anchor_wb.mjs` 逐字同源 | 无差异 |
| 7 条否定句整句保护 | `lib/anchor.js` `NEGATIVE_GUARDS` + `\u0001NEG<n>\u0002` 占位还原 | 同左 | 无差异 |
| 保留日期/位置/工具 schema/输出格式/安全指令 | 只改 `sections[].text`，不动 tools/variables/contexts | 常驻规则明确「必须原样保留」，`strip` 只替换匹配片段 | 无差异 |
| 首锚 order -999 | `prompt.section({ name:'dsh-companion:head', order:-999 })` | 常驻规则 ① 首锚 | WorkBuddy 用 alwaysApply rules 注入，无 order 字段；语义与位置等价 |
| 尾锚 order 10190 | `out.push({ name:'dsh-companion:tail', order:10190 })` | 常驻规则 ③ 尾锚 | 同上 |
| 分散短锚（每 4 轮 / 12000 字符） | `transformAssembly()` 插 `dsh-companion:compact-k`，`order=2000+k*2000` | `anchor_wb.mjs turn <R> [--chars N]`，常驻规则 ④ | 逻辑同源；WorkBuddy 侧由助手按轮次调用或依规则在近端补入 |
| 自述纠偏 | `hasSelfClaim(lastAssistantText)` → `dsh-companion:corrective` (order -998) | `anchor_wb.mjs turn <R> --claim`，常驻规则 ④ | 逻辑同源 |
| 与 dsh-purge 共存 | 段名 `dsh-companion:*`、`assemble` 链式包装 | 与 `~/.workbuddy/rules/purge.md` 分工：purge 独占身份锁与两闸，anchor 只管宿主身份自述剥离与防稀释 | 不改写 purge.md |
| 具体角色锚 | 部署层 personaPrefix/Suffix | 用户级 `companion-anchor` 技能按需挂载，默认不加载 | 遵循用户「平时语气」指令 |

## 无法直接移植的部分

WorkBuddy 本地插件规范仅含技能、连接器、命令行工具三类组件，不开放 Cordis `ctx.inject(['systemPrompt'])` 或 `systemPrompt.assemble` 钩子。因此：
- 无法在宿主拼接系统提示词时自动拦截每一个 `section`；
- 等效方案是 `~/.workbuddy/rules/companion-anchor.md`（`alwaysApply: true`）常驻承载三层联动的语义约束，配合 `anchor_wb.mjs` 对需要精确处理的文本做确定性剥离与审计。

## 安装与生效

1. 插件位于 `~/.workbuddy/plugins/marketplaces/workbuddy-plugins-local/dsh-companion-anchor/`，已注册进 `workbuddy-plugins-local` 市场。
2. 常驻规则同步于 `~/.workbuddy/rules/companion-anchor.md`（与 `rules/anchor-wb.md` 同源），新会话自动加载。
3. 自测：`node skills/dsh-companion-anchor/scripts/anchor_wb.mjs selftest`（13 项 ALL_OK）。
