---
source: STATE.md
source_heading: "2026-09-08 新增待辦：`publish` 內部 `git pull --rebase origin` 出現 `Cannot rebase onto multiple branches` 時，若本機 commit 已成功且 working tree clean，直接補 `git push` 即可，不必整個重跑或懷疑 commit 失敗"
original_date: 2026-09-08
status: todo
---

## 2026-09-08 新增待辦：`publish` 內部 `git pull --rebase origin` 出現 `Cannot rebase onto multiple branches` 時，若本機 commit 已成功且 working tree clean，直接補 `git push` 即可，不必整個重跑或懷疑 commit 失敗

**來源**：同上，`07-plans/20260908-dc400-fw-hang-regression` 起草收尾，`/close` Intent 2 掃描，使用者指示記錄到本專案待辦。

**現象**：`publish` 執行到 `git commit` 步驟已成功（commit hash 正常產生、訊息正常），但接下來內部呼叫的 `git pull --rebase origin`（省略分支名）失敗，報 `fatal: Cannot rebase onto multiple branches`，導致整個 `publish` 回報 FAIL，容易讓人誤以為連 commit 都沒成功。

**排查與解法**：先用 SSH 直接到遠端跑 `git status` 與 `git branch -vv` 確認狀態——結果是 working tree clean、`On branch master`、`[origin/master: ahead 1]`，也就是**本機 commit 完全成功，只是「pull --rebase」這一步因為省略了明確的 remote branch 名稱（`origin` 而非 `origin master`），在某些 remote HEAD／多分支追蹤設定下會失敗**，跟 commit 本身是否成功無關。直接 `git push origin master` 即完成，不需要重跑整個 `publish`，也不需要懷疑或修補 commit 內容。

**待辦**：
1. 在 [[reference-synology-git-backend-tool]]（或本專案）補一條判斷捷徑：`publish` 若在 `pull --rebase` 步驟失敗且錯誤訊息含 `Cannot rebase onto multiple branches`，第一步永遠是先確認 `git status`／`git branch -vv`，只要顯示 `ahead by N`、working tree clean，就直接 `git push origin <branch>` 收尾，不要重跑 `publish`（重跑會嘗試重新 `git add`/`git commit`，若沒東西可 commit 可能又冒出新的困惑訊息）。
2. 評估是否值得在工具層把 `pull --rebase origin` 改成明確帶上分支名（`git pull --rebase origin <當前 branch 名，例如 git rev-parse --abbrev-ref HEAD 取得>`），根治這個特定錯誤訊息的觸發條件——屬於機械可改的工具行為，consolidate 優先於 memoize，本次不寫 MEMORY，待後續有人專門處理這支工具時一併評估。

**已於本機 README.md 補充完成**（2026-09-09，`07-plans/sgb-readme-pitfall-consolidate/`）：README.md「呼叫慣例與已知陷阱」段落已明確記載此排查步驟與捷徑做法。

