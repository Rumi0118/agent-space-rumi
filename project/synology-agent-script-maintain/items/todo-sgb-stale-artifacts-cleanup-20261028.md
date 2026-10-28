---
status: todo
original_date: 2026-10-28
source: [[done-sgb-publish-contract-spec-20261020]] /project-run /gate-qa 第 3 輪備註與 QA 報告 F2–F12（2026-10-28 收尾）
---

# synology-git-backend 周邊過時產物清理（allow rule、wiki 頁、.basehash、agent-knowledge 被刪檔）

從 [[done-sgb-publish-contract-spec-20261020]] 收尾拆出（不影響該 item 的 DONE 判定）：

- QA F8：`settings.local.json` 過時 allow rule、過時 wiki 頁面（改規則檔走 permission-lifecycle，需授權）。
- QA F9：各處殘留的 stale `.basehash`、`*.remote-latest`。
- `agent-knowledge` clone 有 3 個 tracked 檔被刪（`utils/claude-allow-click`），原因未歸屬；追查為何反覆出現 tracked 檔被刪。
