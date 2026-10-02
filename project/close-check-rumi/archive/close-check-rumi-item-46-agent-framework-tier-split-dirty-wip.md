# item 46：本機 `agent-framework` clone（`C:\Users\User\.claude\agent-framework`）有 3 個檔案未提交，屬 project-run tier-split 進行中功能開發

## 現象

2026-10-02（本輪 `/close-check-rumi` 第二次完整重新執行，步驟 2）對
`C:\Users\User\.claude\agent-framework`（這台機器的 local clone）核對三層同步狀態時，發現 HEAD 與
`origin/master` 一致（皆為 `d707871a23632af1ac50d670820e79316bd3473d`），不落後/不領先，但工作樹有
3 個已追蹤檔案的未提交修改：

- `commands/project-run.md`（1 行）
- `skills/project-run/README.md`（1 行）
- `skills/project-run/SKILL.md`（14 行）

逐檔 diff 可辨識為同一組連貫、有完整意圖的改動：將輕量路徑（light path）QA 驗收機制從依賴
`/contract-check` subagent，改為原生做法——逐條核對 item 檔自身 `## Contract` 驗收條件、對照實際
改動、把誠實證據與 PASS/FAIL 逐條記錄在 item 檔內。三個檔案的修改彼此一致（`commands/project-run.md`
的引用、`README.md` 的「輕量路徑」說明、`SKILL.md` 的「QA (both tiers)」步驟描述，三處同步改寫），
不是半成品。

交叉比對 `C:\Users\User\.claude\executions\verify-artifacts\exec-20261002-tier-split\`、
`C:\Users\User\.claude\executions\cov-artifacts\exec-20261002-tier-split\`（約 47 支
`cov-asset-set-N.ps1`/`cov-project-run-N.ps1` 覆蓋檢查腳本）、`skills/project-run/notes/
commands-step2.3-inspection.md`、`skills/project-run/tests/self/`（內含 `cov-project-run-bullets.txt`
等，最新時間戳 2026-10-02 11:03），時間戳集中在本輪執行前 1-2 小時內，判斷這是一組**仍在進行中**的
`project-run` tier-split 相關 execute-item TDD 迴圈產物，與此 3 檔未提交異動高度相關（同一主題、
時間相近）。

與 [[close-check-rumi-item-9-agent-framework-local-dirty-wip]] 為同模式姊妹發現（本機 clone 有
未提交異動需人工判斷），但物件是不同批次的異動內容——item 9 記載的 7 個檔案（`framework-lifecycle`
LOCAL_AHEAD/DIVERGED 狀態擴充、「重量路徑進度持久化」規則）已不在本輪 diff 中，應已於某次中間
commit 收斂完成；本項是在那之後新產生的、完全不同主題的 WIP，不可合併視為同一項延續。

## 為什麼 agent 不能直接處理

- `agent-framework` 是共用治理資產庫，依標準做法（[[feedback_dont_touch_other_sessions_commit]]），
  對其內容的 commit/push 屬於治理層決策，agent 不能自行判斷「這組 WIP 是否已完整到可以定案」並代為
  提交或捨棄——即使三個檔案看起來彼此一致、無殘缺。
- 時間戳證據顯示這極可能是另一個 session（或同一使用者在其他時段）正在進行中、尚未完成的
  execute-item TDD 迴圈的一部分（coverage 腳本、notes 檔仍留在 executions 目錄下，顯示流程尚未走到
  最終 commit 步驟），貿然 commit 或捨棄都有破壞他人進行中工作的風險。

## 建議下一步

使用者可自行到 `C:\Users\User\.claude\agent-framework` 執行 `git diff` 確認這 3 個檔案（`commands/
project-run.md`、`skills/project-run/README.md`、`skills/project-run/SKILL.md`）的完整內容後，
二選一：

1. 若 tier-split 這組「輕量路徑原生 QA 驗收」改動已經是這次 execute-item 迴圈的最終定案內容，直接
   `git add -- commands/project-run.md skills/project-run/README.md skills/project-run/SKILL.md &&
   git commit && git push`（或指示 agent 代為執行，屆時 agent 會照辦，但仍需這次明確指示，不可視為
   本記錄已預先授權）；commit 後一併確認 `C:\Users\User\.claude\executions\{verify-artifacts,
   cov-artifacts}\exec-20261002-tier-split\` 與 `skills/project-run/notes/
   commands-step2.3-inspection.md` 是否該隨同收尾清理（若已走完整個 TDD 迴圈，這些屬過程產物，
   依 Session 收尾規則可封存或刪除；若尚未走完，應保留）。
2. 若 tier-split 工作尚未完成，先在本機（或負責的 session）繼續完成，稍後再一併 commit——本記錄
   僅為追蹤，不預設立場。

## 2026-10-03 補充（本輪，`/close-check-rumi` 步驟 5 回顧處理既有 `items/` backlog）：確認已 push，結案移至 archive/

本輪直接核對 `C:\Users\User\.claude\agent-framework`：確認 commit `2706c18`
（「project-run: 輕量路徑 QA 改用原生逐條核對程序，解除 /contract-check 誤綁定」）已存在於
本機 clone 歷史中，`git show --stat` 確認內容正是本項記載的 `skills/project-run/README.md`、
`SKILL.md`、`commands/project-run.md` 三處輕量路徑 QA 描述改寫；目前 `git status --porcelain=2
--branch` 顯示 `branch.ab +0 -0`、工作區完全乾淨，HEAD 已推進至 `e2b7567`（其後還有更多後續
commit），確認這組 WIP 已完整定案並成功 push 到 NAS/上游，三層完全一致。本項結案移至 archive/。
