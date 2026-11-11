# git-sync-upload-ahead 遇到本機他人未提交檔案就整個拒絕，每次手打 stash 再 pop

- 建立：2026-11-11（/close-check-rumi Intent 2：不需要 LLM 介入的固定動作）
- 類型：固定動作待腳本化
- Priority：中

## 現象

2026-11-11 /auto-project-run 發佈 agent-workspace 時，本機 clone 領先 origin 15 個 commit、origin 另有 2 個 commit（分叉），工作區有他人併發的 `delegate/prm-split-*` 未提交與未追蹤檔。`git-sync-upload-ahead`（未帶 `-TempWorktree` 以外的任何處理）回 rc=1：「local commits cannot be rebased on to origin/master ... Nothing was uploaded. Clean the working tree」。實際處理是手打下列固定步驟：

1. `git stash -u -q`
2. 重跑 `git-sync-upload-ahead`（成功，上傳 4 個、刪除 1 個）
3. `git stash pop -q`
4. `git fetch -q; git rev-list --left-right --count origin/master...HEAD` 確認 `0 0`

agent-framework 另有一次類似情形（只有 `__pycache__` 未追蹤，上傳成功後回 `dirty-worktree`），需手打 `git stash -u -q; git reset -q --hard origin/master; git stash pop -q`。

## 為什麼 agent 不能直接處理

腳本本身的行為要改（先用 stash 隔離他人未提交內容再 rebase、結束後還原，或不 rebase 工作區改用暫存 worktree 上傳），屬 `synology-agent-script` 的修改，不在當下 /project-run 的 Contract 範圍；手打 stash 只是繞過。

## 建議下一步

在 `git-sync-upload-ahead` 加入：偵測到他人未提交／未追蹤檔且本地與 origin 分叉時，自動 `stash -u`、上傳、`stash pop`，失敗時保留 stash 並印出 stash 名稱；上傳成功後 `dirty-worktree` 只在 `git diff origin/master HEAD` 為空時自動對齊。加測試覆蓋分叉＋他人 dirty 兩種組合。參照 [[todo-upload-ahead-nas-toctou-and-uncommitted-wip-20261007]]。
