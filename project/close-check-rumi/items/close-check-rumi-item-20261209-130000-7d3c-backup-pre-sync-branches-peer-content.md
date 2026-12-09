# 本機 clone 的 backup/pre-sync-* 分支保存他人未發布內容，待原 session 或使用者決定合併或丟棄

來源：/close-check-rumi 收尾（機器 10401-DT-010，2026-12-09）。歸屬：本專案收尾待辦。

## 現象

收尾步驟 3 三層同步時，為了不丟他人內容，先存成備份分支再對齊上游。四個 repo 現在三層皆乾淨一致，但本機 clone 留有下列分支：

- agent-knowledge：`backup/pre-sync-20261209-120344-knowledge-local`（commit `fa1eec5`，他人 srm-ui-operate 修改，3 檔：`srm/srm-ui-operate/README.md`、`SKILL.md`、`USER-PROMPT.md`）；另有較舊的 `backup/pre-sync-20261202-021855`。
- agent-space-rumi：`backup/pre-sync-20261209-035405-clone`、`backup/pre-sync-20261209-040440-clone`（內容為本機 MEMORY 快照與 PLAN.md 補註，已另行發布為 91ddb3c、6e9e74d，疑為重複）。

```reverify
check: git -C C:/Users/User/.claude/agent-knowledge branch --list backup/pre-sync-20261209-120344-knowledge-local
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

knowledge 那三檔是治理檔，作者與是否仍要發布不明；規則要求他人未發布內容不得丟棄、也不得代為決定發布，所以只能留備份分支。rumi 兩支疑為已發布內容的重複，但刪分支屬破壞性動作，需有人確認。

## 建議下一步

原 session 或使用者檢查 `fa1eec5` 的 srm-ui-operate 修改：要保留就走 asset-set／execute-division 流程發布；不要就刪除該分支。rumi 兩支確認內容皆已發布（91ddb3c、6e9e74d）後可刪。
