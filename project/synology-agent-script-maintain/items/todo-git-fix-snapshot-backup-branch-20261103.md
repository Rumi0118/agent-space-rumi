# git-fix 的「不動 working tree 把 dirty 內容快照成 backup/pre-sync-* 分支」每次都手打一串 git plumbing

- 建立：2026-11-03（/close-check-rumi Intent 2：不需要 LLM 介入的固定動作）
- 類型：固定動作待腳本化
- Priority：中

## 現象

2026-11-03 依新版 git-fix（agent-space-rumi 3556151）把他人未提交內容存成備份分支時，在 NAS agent-workspace 與本地 agent-framework、agent-workspace clone 各手打一次同一串步驟（產生上游 `backup/pre-sync-20261103-013500`、本地 `backup/pre-sync-20261103-014349`）：

1. `GIT_INDEX_FILE=<暫存 index> git read-tree HEAD`，再 `GIT_INDEX_FILE=<暫存 index> git add -A`
2. `git write-tree`，再 `git commit-tree <tree> -p HEAD -m <msg>`
3. `git update-ref refs/heads/backup/pre-sync-<YYYYMMDD-HHMMSS> <sha>`
4. NAS 端：`git push origin backup/pre-sync-<ts>`，再 `git ls-remote origin` 確認；本地 clone 不 push
5. `git checkout HEAD -- <tracked paths>`，untracked 檔移到 trash，刪掉暫存 index

只有 repo 路徑與時間戳會變，沒有 LLM 判斷；git-fix SKILL Part A 步驟 2／4／5 每次遇到他人 WIP 都要重做。

```reverify
manual: 確認 synology-git-backend 或 synology-agent-script 是否已有一個 action 完成上述 1-5 步（快照成 backup/pre-sync-* 分支並還原 working tree）；有就算已解決
```

## 為什麼 agent 不能直接處理

做成哪個工具的 action、命名、是否同時處理還原與 trash 搬移，屬於工具設計取捨，需使用者裁示；本項只記錄這個固定動作存在。

## 建議下一步

在 `synology-git-backend`（NAS 端，含 push 與 ls-remote 確認）與 `synology-agent-script`（本地 clone，不 push）各加一個 action，例如 `snapshot-backup-branch`：輸入 repo 與要備份的範圍，輸出分支名、sha、檔案清單，可選擇接著還原 working tree。完成後 git-fix SKILL 步驟 2／4 改成呼叫該 action。相關：[[todo-upstream-single-file-plumbing-push-20261103]]。
