# 本機 agent-workspace clone 因 state-link-rewrite 發布流程累積多個 backup/pre-sync 分支

## 現象
- 2026-10-28 `/project-run`（asset-maintenance STATE 連結改寫）在本機 clone `C:/ClaudeCode/agent-workspace` 先 commit，再用 `git-sync-upload-ahead -TempWorktree` 發布，wrapper 每次對齊前都建 `backup/pre-sync-<時間>` 分支（本輪新增 `20261028-075640`〔10 個獨有 commit〕、`080013`〔2 個〕、`080317`、`080417`、`080810`；另有同日稍早的 `062745`）。獨有內容的對應已在上游：34ac0eed、4cacdeac、07d5d660、fb62fc40、197a0c39（SHA 不同是 squash 發布的結果）。
- 本機 `master` = `origin/master` = `197a0c39`，工作區乾淨。
- 本機 clone 為唯讀鏡像，本輪遵守步驟 2 規則：不自動發布備份分支內容。

```reverify
check: git -C C:/ClaudeCode/agent-workspace branch --list backup/pre-sync-20261028-075640
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理
備份分支是否還有價值（例如保留 Contract 前後的細粒度 commit 作為歷史證據）屬使用者價值裁示；清除分支屬破壞性操作，規則不許自行清除。

## 建議下一步
確認 `[[todo-git-sync-upload-ahead-tempworktree-aligns-local-onto-lagging-nas-origin-20261028]]` 修好後不再需要這類備份；之後由使用者本人清掉 `backup/pre-sync-20261028-*`（內容皆已在上游，若要看原稿先留著）。
