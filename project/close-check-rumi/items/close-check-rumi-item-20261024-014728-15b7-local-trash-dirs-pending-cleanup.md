# 本機 C:\ClaudeCode\tmp\.trash\ 累積約 20 個被擋刪除的暫存目錄，待清

## 現象
- `C:\ClaudeCode\tmp\.trash\` 下累積約 20 個目錄，尚未清掉：
  - 2026-09-17 至 2026-10-24 的日期目錄；
  - 另有 `qa-t`、`20260929-agent-space-rumi-stale`。
- 來源都是 hook 擋下刪除後，依規則搬進來的內容。

```reverify
check: ls /c/ClaudeCode/tmp/.trash
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理
- 這些內容會在 .trash，正是因為刪除被 hook 擋下。
- 依規則不能換 shell 或換工具繞過，需要使用者授權，或使用者自己刪。

## 建議下一步
- 使用者確認後，手動清空 `C:\ClaudeCode\tmp\.trash\`，或一次性授權 agent 刪除。
- 不確定是否零價值的，用 `synology-agent-script archive-move` 封存到 NAS，再清空本機。

## 本地佇列

（2026-10-25 /auto-project-run 加入）

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/close-check-rumi/items/close-check-rumi-item-20261024-014728-15b7-local-trash-dirs-pending-cleanup.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ccr-cls-15b7 | delegate/ccr-cls-15b7/out/classify.tsv | 待回收 |

## State Tracker

- 2026-10-25：分類 task `ccr-cls-15b7` 已上本地佇列，回收前不要自行製作。
