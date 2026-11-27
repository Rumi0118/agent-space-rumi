# git-sync-upload-ahead 本機對齊被「只是 index stat 過期」的假 dirty 擋下，需手打 git add -u 刷新

- 建立：2026-11-13（/close-check-rumi Intent 2：不需要 LLM 介入的固定動作）
- 類型：固定動作待腳本化
- Priority：低

## 現象

2026-11-13 發佈 agent-framework（`git-sync-upload-ahead -RepoName agent-framework`）時，上傳與上游驗證成功（tip cd782ff），但本機對齊停在 `dirty-worktree`：`git status --short` 列出 `skills/execute-item/tests/self/*.ps1` 共 38 個 ` M`，然而 `git diff` 為空、`git ls-files --eol` 顯示 `i/lf w/lf`，內容與 index 完全相同，只是 index 的 stat 資訊過期（`core.autocrlf=true` 的 Windows clone）。`git update-index --refresh` 回報 `needs update` 卻不刷新；實際處理是手打固定動作：

1. `git add -u -- <那些路徑>`（內容相同，不會暫存任何東西，`git diff --cached --stat` 為空）
2. `git status --short | wc -l` 確認為 0

## 為什麼 agent 不能直接處理

要改的是 `synology-agent-script` 的 `git-sync-upload-ahead` 判定「dirty」的方式（先 `git add -u` 或 `git status` 前刷新 index，再判斷是否真有內容差異，只有 `git diff --quiet` 為非零才算 dirty）。這是修改該腳本，不在當下 /project-run 的 Contract 範圍，手打只是繞過。

## 建議下一步

在 `git-sync-upload-ahead` 判定 `dirty-worktree` 之前，先對 `git status` 列出的 ` M` 檔跑 `git diff --quiet -- <path>`；全部無內容差異時以 `git add -u` 刷新 stat 後繼續對齊，並印一行 `refreshed N stat-only entries`。附上本次 38 檔的重現方式（Windows、`core.autocrlf=true`、工作區檔案由工具以 LF 寫入）。

```reverify
manual: 檢查 synology-agent-script 的 git-sync-upload-ahead 是否已在判 dirty-worktree 前處理 stat-only 差異
```

## 合併（2026-11-27，/auto-project-run review-3）

- merged：併入 [todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116](../items/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116.md)；理由：同一個機制缺口：upload-ahead 遇 dirty worktree（含 stale index stat）不回 verified。
