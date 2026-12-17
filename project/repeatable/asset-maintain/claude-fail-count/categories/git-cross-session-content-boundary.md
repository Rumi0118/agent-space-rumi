# git-cross-session-content-boundary — claude-fail-count

## 分類定義／判斷準則

在共用 git working tree（多個 session/agent 可能同時讀寫同一份遠端 repo）上執行 write/commit/publish 等操作時，因操作不夠慎重（例如未先確認現況就 publish、或 add/commit 之間留有時間窗口），導致自己的操作意外覆蓋、吸收、或被吸收了其他並行 session 的內容，造成內容或 commit 責任歸屬混亂。核心誤區是把共用 working tree 當成獨佔資源操作，忽略了「`-Paths` 只 scope `git add`、不 scope `git commit`」「write 的 baseline 可能在讀取之後就被別的 session 改掉」這類已知的並行風險。

**下次遇到符合此準則的事件，直接附加到本檔案末尾，依日期分節。**

## 記錄

### 2026-09-17 — `git add <自己的pokecard路徑>` + 無pathspec的`git commit`，夾帶進另一session（Nikke）正在進行的遷移，造成HEAD一度缺README.md

**情境**：完成pokecard專案的index+items儲存格式歷史回填後（34個`items/done-*.md`），執行`git add project/repeatable/game-automation/pokecard/items/ .../RESUME.md` + `git commit -m "..."`（訊息只提pokecard）。commit完成後才發現`git log --stat`顯示這筆commit**同時包含**Nikke專案的檔案重新命名（`INDEX.md`→`archive/2026-09-17-old-storage-style/INDEX.md`、`RESUME.md`同樣搬移）——是Nikke session自己正在進行的同類儲存格式遷移，當下已經`git add`過（staged），但尚未commit。

**失敗現象**：`git add <特定路徑>`確實只把「我指定的路徑」加進index，但這次執行`git commit`的當下，index裡**同時存在**另一個session先前`git add`留下的staged內容（Nikke的rename）——`git commit -m "..."`（不帶`--`路徑限定）會把**當時index裡的全部內容**一起打包，不只是這次`git add`新增的部分。因為commit前沒有先`git status`檢查「除了我剛add的，index裡還有沒有別人的東西」，這個既有風險（memory已明文記載：「多個session共用一個git index，diff before staging or your commit sweeps in others' in-progress work」）沒有被落實檢查。

**更嚴重的後果**：這次夾帶只捕捉到Nikke遷移的**一半**（rename部分已staged，但新建的`README.md`/`STATE.md`/`USER-PROMPT.md`/`items/`等在commit當下還在working tree未staged）——導致commit後的HEAD一度**沒有`INDEX.md`也沒有`README.md`**，Nikke專案的導覽入口文件在git歷史上有一個真實存在的破損視窗，不是理論風險。

**根因**：`git commit`（無pathspec）打包的是「當下整個index」，不是「這次`git add`增加的部分」——這個機制性事實在這個共用repo環境下必須每次commit前額外核對，不能只看自己`git add`了什麼就假設commit範圍等於那個子集。

**後續處理**：
1. 立即核對`git show HEAD --stat`發現夾帶，用`git show HEAD:<path>`確認Nikke的`README.md`/`INDEX.md`當下狀態，證實HEAD確實處於「破損視窗」
2. 補一筆新commit（不是rewrite歷史）：把working tree裡Nikke session已經寫好、只是尚未來得及commit的剩餘遷移內容（`README.md`/`STATE.md`/`USER-PROMPT.md`/`items/`/`agent/AGENT.md`等）一併commit，讓HEAD恢復一致——內容完全是Nikke session自己寫的，本session只是把被意外拆散的commit邊界重新接上
3. 透過`SendMessage`回覆先前主動來訊告知「三個專案遷移格式不一致」的peer session，一併告知這次夾帶事故與補救方式
4. **具體對策**：往後在這個共用git repo，任何`git commit`前，即使剛執行過`git add <自己的特定路徑>`，也要先跑一次`git status`確認staged區裡**沒有自己這次任務範圍外的檔案**——不能因為「我剛剛add的是對的」就假設commit範圍也對；必要時改用`git commit -m "..." -- <明確路徑清單>`讓commit本身也有pathspec限定，而不只依賴`git add`階段的篩選

### 2026-09-27 — 同一種夾帶第 3 次發生，這次是 GF2 session 誤刪 Nikke 的 2 個檔案（前一次 09-21 已修過同一對檔案）

**情境**：完成 gf2 專案一週份 log review 的 7 個檔案更新後，`git status --short | grep gf2/` 核對只有這 7 個路徑（乾淨），`git add <這 7 個明確路徑>` 後直接 `git commit -m "..."`（無 `--` pathspec 限定）。commit 完成後 `git show --stat` 顯示「9 files changed」，多出的 2 個檔案是 `project/repeatable/game-automation/nikke/items/todo-2026-09-17-logcheck-fails.md` 與 `todo-f13-residual-followups.md`，都被標記 delete。

**失敗現象**：跟 09-17 那次一模一樣的機制——`git status` 檢查完到 `git commit` 執行之間，Nikke session（當下正在活躍工作中，working tree 有大量未 commit 的新檔案）並行 `git add` 了一筆刪除這 2 個檔案的操作，剛好落在這個時間窗口內，被無 pathspec 的 `git commit` 一起打包進去。

**已知但沒有落實的對策**：09-17 那次事故記錄的具體建議「改用 `git commit -m "..." -- <明確路徑清單>` 讓 commit 本身也有 pathspec 限定」**這次沒有採用**——本次 session 只做了 `git add <路徑>` 就直接 `git commit`（無 `--`），等同重演同一個已知修法沒被記住/落實的問題。

**更巧合的是**：這 2 個檔案先前（09-21）已經因為同一種夾帶被刪過一次，當時由另一個 session 補了一筆 `158c703 fix: restore 2 nikke files accidentally deleted by prior commit`。這次是同一對檔案第二次被誤刪——顯示 Nikke session 這段期間的 git 操作習慣（or 這兩個檔案本身的存廢意圖）可能需要 Nikke 那邊自己也留意，不是純粹巧合。

**後續處理**：發現後立即 `git show 158c703:<path>` 取回上次已驗證正確的內容，只 `git add` 這 2 個路徑後單獨 commit 恢復（commit `1943eee`），沒有動 Nikke 當下 working tree 裡其他任何進行中的檔案。

**具體對策（這次確實記下來，供之後 session 落實）**：往後任何 `git commit`，即使前面已經 `git add` 過明確路徑，一律在 commit 指令本身也加 `-- <相同的明確路徑清單>`（例如 `git commit -m "..." -- path1 path2 ...`），讓 commit 動作自己也有 pathspec 限定，不要只依賴 `git add` 階段的篩選當作唯一防線——`git add <路徑>` 與 `git commit`（不帶 `--`）之間永遠有一個非零的時間窗口，共用 repo 環境下不能假設這個窗口是安全的。
