# agent-workspace 暫存 clone 被進行中的 split-all 迴圈持續弄髒，/close-check-rumi 步驟 3 無法收尾對齊（2026-11-12）

- 建立：2026-11-12（/close-check-rumi 步驟 3／6）
- 類型：他 session 併發中工作
- Priority：中

## 現象

- 2026-11-12 /close-check-rumi 步驟 3 已把 agent-workspace 暫存 clone `~/.claude/tmp/tsc-20261111/aw` 的他人 WIP 備份到 `backup/pre-sync-20261112-020336-clone`（sha `41bd111a`），並以 `git-sync-upload-ahead` 發布 token-saving 遺留 item（上游 `bbec539`）。
- 之後另一個 session 的 split 迴圈仍在跑，持續把新的 split 產出寫進同一個 clone：
  - 行程：`run-split-one-20261112.sh`（PID 13256、13276），子行程 `queue.py split-all --project C:/Users/Synology/.claude/tmp/tsc-20261111/aw/asset-maintain/token-saving`（`timeout 280`）
  - log：`C:\ClaudeCode\tmp\split-one-run-20261112.log`，10:46 時已進入 `[try2]` 第二輪；`sa-items.txt` 共 28 個 item，第一輪 28 個都已輸出 END 或 ERROR，其中有 `table call failed: values` 的 ERROR（例如 `items/todo-prl-lint-tmp-false-positive-and-pycache-20261021.md`、`items/todo-project-run-local-improve-in-use.md`）
  - 10:46 時 clone 狀態：`git status --porcelain` 有 44 行，HEAD `a82feaa`，origin/master `bbec539`
- agent-workspace 的 NAS 層與上游已同步；只有這個本機暫存 clone 一層不乾淨。

```reverify
check: git -C C:/Users/Synology/.claude/tmp/tsc-20261111/aw status --porcelain
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

這是另一個 session 正在跑的行程，它寫進 clone 的 split 產出還沒完成。收尾的 session 不得 kill 他人行程；行程還在寫的時候做 `git-snapshot-backup -Align`，對齊後馬上又會被弄髒，備份內容也只是半成品。

## 建議下一步

1. 確認 `run-split-one-20261112.sh` 與 `queue.py split-all` 都已結束（`Get-CimInstance Win32_Process | ? { $_.CommandLine -match 'queue.py split-all|run-split-one' }` 沒有結果），並看 log 最後一輪的 END／ERROR。
2. 在 clone 帶 `GIT_AUTHOR_NAME=c GIT_AUTHOR_EMAIL=c@x GIT_COMMITTER_NAME=c GIT_COMMITTER_EMAIL=c@x` 跑 `synology-agent-script git-snapshot-backup -Align`（建立新的 `backup/pre-sync-<ts>-clone`），再跑 `git-sync-ff`，最後 `git-sync-branches -PruneStale`，確認 `missing_count`／`mismatch_count` 都是 0。身分問題見 [[todo-snapshot-backup-no-git-identity-and-lock-timeout-not-aligned-20261111]]。
3. 新的備份分支依 `/git-fix` Leftovers 規則，在 token-saving 專案寫一筆待合併 item（同 `items/todo-split-wip-backed-up-to-pre-sync-20261112-020336-clone.md` 的格式）。split 的 `table call failed: values` 錯誤由 token-saving 專案自己的 item 追蹤，不在本 item 範圍。
