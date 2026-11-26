# 部署層有 5 個 skill 不在任何 manifest（grill-me、grilling、qa-checklist-generator、synoagentcli、tdd）

## 現象

2026-11-27 /close-check-rumi 步驟 4：`/framework-verify` 的孤兒掃描列出 DEPLOYED-ONLY：`skills/grill-me`、`skills/grilling`、`skills/qa-checklist-generator`、`skills/synoagentcli`、`skills/tdd`（本機 `~/.claude/skills/` 有，但 agent-framework／agent-space-rumi 的 manifest 沒登記，來源不在任何同步 repo）。verify 本身仍為 OK（46/46）。另一筆 `commands/asset-set.md` 的 manifest 缺漏已由 `todo-asset-set-command-missing-manifest-entry-20261125` 追蹤，不在本項。

```reverify
check: ls C:/Users/User/.claude/skills/tdd
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

這 5 個是各機器手動放入或第三方 skill，要納入哪個 repo（framework／space／維持機器專屬）、或直接移除，屬於資產歸屬的價值判斷；收尾流程中沒有人可確認，且誤刪本機 skill 會影響日常工作。

## 建議下一步

逐一判斷：要跨機共用者放進 agent-framework 的 `skill/` 並加 manifest 項目；機器專屬者在 verify 的排除清單註明；不再使用者以 `archive-move` 處理。處理後重跑 `/framework-verify` 確認孤兒清單只剩已追蹤項目。
