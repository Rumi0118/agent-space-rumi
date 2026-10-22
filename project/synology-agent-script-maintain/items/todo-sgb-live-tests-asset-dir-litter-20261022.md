---
source: done-sgb-upload-guard-upstream-baseline-20261022 /gate-qa note（2026-10-22）
original_date: 2026-10-22
status: todo
---

## Live 測試在 asset 目錄留下 gitignored 的稽核檔

gate-qa 第一輪 note：Live 測試（`publish-temp-worktree`、`upload-guard`）執行後在 `skill/synology-git-backend/` 留下 `publish-ignorenoise-audit.log`、`publish-tempworktree-audit.log`、`upload-guard-audit.log`（皆 gitignored）。其中前兩個存在時會讓 `upstream-baseline-behavior` 變 RED。評估讓測試把稽核檔導向暫存目錄（`-AuditLogPath`）或測後清除。

Linked mechanism item: [done-sgb-upload-guard-upstream-baseline-20261022](../archive/done-sgb-upload-guard-upstream-baseline-20261022/item.md).
