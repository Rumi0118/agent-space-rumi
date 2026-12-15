# git-fix 沒有規定：另一個 session 正在主分支上跑（本機領先 commit＋NAS 未提交檔）時怎麼處理

來源：/git-fix（2026-12-15，機器 User 帳號）。使用者原話：「git 問題用 /git-fix 處理 如果 /git-fix 沒有寫怎麼處理，建一個 item 讓 /git-fix 補上闕漏的能力」。歸屬：git-fix 收尾同步流程，本專案。

## 現象

```reverify
check: nas git -C /home/jenkins/agent-workspace status --porcelain
still-true-if: contains todo-check-gate-ready-inv7
manual: 本機 agent-workspace clone 是否仍領先 origin/master（git rev-list --count origin/master..HEAD）
```

- 2026-12-15 18:21 跑 /git-fix 時，agent-workspace 本機 clone 領先 origin/master 3 個 commit（8a8d0407b、16357def2、77a7b9b1b，`project-run inv7-fix: ...`，最新一個 18:15），NAS 工作樹有 2 個未提交項目（`project-running-maintain/STATE.md`、`items/todo-check-gate-ready-inv7-counts-quoted-spec-pass-as-verdict-20261215/`）。
- 這些都是 session `local_8600a535`（/project-run todo-check-gate-ready-inv7-...）的進度，當時 list_sessions 顯示 `isRunning: true, state: working`。
- 其他三個 repo（agent-framework、agent-knowledge、agent-space-rumi）已三層同步，分支收斂完成；只有 agent-workspace 未處理。

## 為什麼 agent 不能直接處理

git-fix README 寫「沒有例外：不論檔案多新，結束時三層都必須乾淨」，Part A 步驟 2／5 要求他人內容先備份到 `backup/pre-sync-*` 再對齊；但步驟 9 只對「分支」寫了進行中不關閉，主分支上的進行中工作（同機另一個 session 正在 commit、正在 publish）沒有規定。照備份再對齊做，會把正在跑的 run 的工作目錄與本機 commit 抽走，打斷那個 run（它正是另一個 item 在等的修正）。使用者裁示：git-fix 沒寫的情況就開 item 補能力，而不是當場自行決定。

## 建議下一步

1. 在 git-fix README／SKILL 補一條：怎麼判定「進行中的 session」（例如 list_sessions 的 isRunning／state，或 commit 時間與 project-run 的 start／end 標記），以及判定成立時的處理（例如本輪略過該 repo、在報告列出、等它 end 後重跑；或用 git worktree 隔離）。
2. 補上後重跑 /git-fix，處理 agent-workspace 並跑 Part A 步驟 9 的 git-sync-branches，再封存本 item。

## 2026-12-15 收尾補充（/close-check-rumi）

- 同樣情形再次出現：agent-workspace 本機 clone 有另一個 live session（project-running-maintain 的 project-run）正在寫入的未提交變更（STATE.md、`todo-project-run-contract-misses-completion-user-prompt-append-spec-rewrite-20261214/` 內檔案，收尾期間仍有新檔出現），因此本輪沒有備份再對齊該 clone。NAS／上游兩層與 `nas-rev-sync` 一致且乾淨（HEAD 17f1a3c8a）；三個 `backup/pre-sync-*` 分支經 branch-absorb 為 100% 已吸收，已用 git-delete-branches 刪除，四個 repo `git-sync-branches` 的 missing_count、mismatch_count 皆為 0。
- 未對齊的只有 agent-workspace 本機 clone 的工作樹，等該 session 結束後重跑 /git-fix。
