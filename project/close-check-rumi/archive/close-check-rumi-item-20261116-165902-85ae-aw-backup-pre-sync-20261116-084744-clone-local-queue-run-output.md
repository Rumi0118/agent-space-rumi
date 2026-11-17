# 2026-11-16 步驟 3：agent-workspace 備份分支 backup/pre-sync-20261116-084744-clone（local-queue 執行產出與 check.sh 修改）待原 session 合併或收掉

## 現象

本機 agent-workspace clone 在 `/git-fix` 時有未提交內容，歸屬屬 execute-item-tdd-maintain 與 local-queue 的併發工作（作者 session 已不在），已用 `git-snapshot-backup -Align` 備份成分支 `backup/pre-sync-20261116-084744-clone`（tip 3de2817e5a0b249dae48149361d286091b9e479d，本機／NAS／上游三層 SYNCED），並把 master 對齊到 3fab0ba528bf00f16acab13b7ae0c5b41f35b64d（三層一致、乾淨）。分支內容：

- `asset-maintain/execute-item-tdd-maintain/delegate/` 下的 local-queue 執行產出：`out/`、`prl-run.log`、`review.tsv`、`prl-failure.txt`
- 被修改的 `check.sh`：`asset-maintain/asset-maintenance/delegate/`、`asset-maintain/project-running-maintain/delegate/`、`asset-maintain/token-saving/delegate/`
- delegate 目錄 `todo-synocam-execution-record-prompt-paraphrase-and-ak-paths-20261030-split-c1／c3／c3-i／c5／c6`

本機另存一份在 `C:\ClaudeCode\tmp\.trash\20261116\agent-workspace-20261116-084744`。

```reverify
check: git -C C:/Users/User/.claude/agent-workspace branch --list backup/pre-sync-20261116-084744-clone
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

這些是 local-queue 的執行產出與 task 內 check.sh 的修改，是否已被 `collect` 回收進 item、是否仍需要，只有原 session 或使用者能判斷；`branch-absorb` 對此類 delegate 產出的吸收率不能當作已落地的證明，自動合併或刪除可能丟掉尚未回收的結果。

## 建議下一步

1. 確認 `execute-item-tdd-maintain` 的 `todo-synocam-execution-record-prompt-paraphrase-and-ak-paths-20261030` 各 split task 已 collect 完成（`queue.py collect --item ...`）。
2. 已回收或不需要 → 用 `synology-agent-script` 的 `git-delete-branches -Bundle -Branches backup/pre-sync-20261116-084744-clone` 收掉（會先做可還原的 bundle）。
3. 仍需要的檔案 → 用 `git show backup/pre-sync-20261116-084744-clone:<path>` 取出放回對應 delegate 目錄再提交。
