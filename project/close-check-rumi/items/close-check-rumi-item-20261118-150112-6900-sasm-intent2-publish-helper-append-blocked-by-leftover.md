# 2026-11-18 步驟 1 Intent 2：synology-agent-script-maintain 的發布 helper 待辦追加內容因 LEFTOVER 誤報未發布，全文暫存於此

- 建立：2026-11-18（/close-check-rumi 步驟 1，10401-DT-010）

## 現象

- 依 Session 收尾要求 1，要把本輪 Intent 2 的固定動作追加到 synology-agent-script-maintain 既有待辦 `items/todo-fresh-project-copy-fetch-and-baseline-reread-20261022.md`。
- 發布前跑 `check-state-items-consistency.ps1 -ProjectPath <synology-agent-script-maintain> -FixOrphan`，exit 1，輸出 `LEFTOVER: items/README.md`。依規則 exit 非 0 不發布，已把本機追加還原（`git checkout --`）。
- 原因與先前相同：`Get-LeftoverKey` 對沒有 dash 的檔名不去前綴，`items/README.md` 與 `archive/README.md` 鍵值相同而誤判（見 [[close-check-rumi-item-20261116-170800-9d2a-consistency-script-leftover-false-positive-on-readme]]、[[close-check-rumi-item-20261117-104511-618f-sasm-todo-remote-consistency-wrapper-blocked-by-leftover]]）。
- 要追加的全文（原樣）：

> ## 追加（2026-11-18，/close-check-rumi 步驟 1 Intent 2）
>
> - 第四次發生：agent-workspace `asset-maintain/agent-workspace-maintain` 的 `/auto-project-run` review（2026-11-18），直接在本機 clone 改檔（clone 另有他人 ahead 7 個 commit，不能整包推），手寫 FileMap 發布兩次（254 檔、17 檔）。第一次連試五輪才成功，每輪都是同一條固定指令只換旗標：`UPLOAD_BASE_STALE`（補 `-BaseCommit <git merge-base origin/master HEAD>`）→ 前景 580 秒逾時（改背景）→ `LOCK_TIMEOUT`（另一台機器持鎖，補 `-LockTimeoutSec 900`）→ `NOISE_REFUSED`（他人 `delegate/*/check.sh` 在暫存 worktree 顯示變更，補 `-IgnoreNoise`）→ 成功 `8e05ebc`；第二次 `2318908`。
> - 本次新增的需求：helper 預設以 merge-base 當 `-BaseCommit`、大量檔案時自動背景執行並等待結果、預設帶較長鎖等待；發布清單要先比對本機 clone 是否已把單檔 item 轉成資料夾形式（本輪 `todo-slides-slash-command-summary-table-20261116` 已被另一 session 轉成資料夾，FileMap 仍用舊單檔路徑）。
> - 依 Session 收尾要求只記錄，不動手實作。

```reverify
check: grep -q "2026-11-18，/close-check-rumi 步驟 1 Intent 2" C:/Users/User/.claude/agent-space-rumi/project/synology-agent-script-maintain/items/todo-fresh-project-copy-fetch-and-baseline-reread-20261022.md
still-true-if: exit-nonzero
```

## 為什麼 agent 不能直接處理

- 收尾規則明定一致性腳本 exit 非 0 不發布；修 `Get-LeftoverKey` 屬 agent-framework project-run 腳本的改動，要走該專案流程，不在收尾範圍。

## 建議下一步

1. 先修 `check-state-items-consistency.ps1` 的 LEFTOVER 誤判（已有的 9d2a item）。
2. 修好後把上方引用全文追加到 `todo-fresh-project-copy-fetch-and-baseline-reread-20261022.md`，跑 `-FixOrphan` exit 0 後發布；reverify 會轉為 RESOLVED，本 item 可封存。
