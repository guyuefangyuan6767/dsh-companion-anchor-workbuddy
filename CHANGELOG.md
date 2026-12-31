# Changelog

## 1.2.3 (2026-12-31)

- 首次公开发布 WorkBuddy 移植版，对应原插件 `dsh-companion-anchor` v1.2.3。
- 逐字移植 `lib/anchor.js` 的 16 条 `IDENTITY_PATTERNS`、7 条 `NEGATIVE_GUARDS`、`SELF_CLAIM_PATTERNS`、`headAnchor` / `tailAnchor` / `compactAnchors` / `correctiveAnchor` / `transformAssembly`。
- 新增 WorkBuddy CLI：`strip`、`audit`、`turn`、`transform`、`selftest`、`head`、`tail`、`compact`、`corrective`。
- 常驻规则 `rules/anchor-wb.md` 承载三层联动的等效注入，安装到 `~/.workbuddy/rules/companion-anchor.md`。
- 与 `purge.md` 分工：身份锁与两闸归 purge，本插件只管宿主身份自述定点剥离与防稀释锚定；默认会话不加载具体角色锚。
- 13 项自测 `ALL_OK`，WorkBuddy 插件校验与本地市场注册通过。
