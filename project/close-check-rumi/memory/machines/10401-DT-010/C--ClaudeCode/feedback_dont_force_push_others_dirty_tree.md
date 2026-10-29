---
name: feedback-dont-force-push-others-dirty-tree
description: synology-git-backend publish 因遠端 working tree 不乾淨（其他 session 遺留未 stage 的檔案）導致 pull --rebase 失敗時，還是要把自己這個 session 該 push 的完成，不能就放著不管；只是不能用 add all 或去碰別人的檔案
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 30b63704-caac-4c8e-a75a-2987144f7af3
  modified: 2026-08-07T03:33:17.657Z
---

**這份記錄一開始寫錯方向過一次，已被使用者當面糾正——保留這段修正過程本身作為提醒。**

當 `synology-git-backend.ps1 -Action publish`（或透過 `asset.ps1` 間接呼叫）因為遠端 `git pull --rebase` 失敗而卡住——原因通常是遠端 working tree 有**其他 session** 留下的未 stage 修改（例如某個 runtime TODO.md、某份 PLAN doc 被另一個並行 session 改到一半）：

**根因**：`git push` 本身**不需要 working tree 乾淨**，只有 `git pull --rebase` 才需要（rebase 要重寫 commit 歷史，必須先有乾淨的工作區）。`synology-git-backend.ps1` 的 `publish` 動作把 commit → pull-rebase → push 三步绑死，只要 pull-rebase 因為別人的 dirty file 失敗，後面永遠到不了 push，即使自己的 commit 早就準備好了。

**正確做法**：
1. 自己的 commit 該做的照做（`-Paths` 明確列出自己這次要 commit 的檔案，絕不 `git add -A` 誤 stage 別人的東西）
2. 若 `publish` 卡在 `pull --rebase`，**不要就此放棄 push**——直接跳過 rebase 這一步，單純執行 `git push origin`：
   - 用 `synology-git-backend.ps1 -Action publish -SkipRebase ...`（但這條路仍會先跑一次可能因為「這次沒有新變更可 add/commit」而失敗的 add+commit，若 commit 早已完成、這次沒有新東西要寫入，這條路不適用）
   - 或者直接對已知連線資訊跑 `ssh -i <key> -p <port> <user>@<host> "cd <repo> && git push origin"`（不 add、不 commit、不 rebase，純粹把本地已經 commit 好的內容推上去）——這是實測驗證過可行的路徑：working tree 有其他 session 的 dirty file 完全不影響單純的 `git push`，2026-08-06 這次卡了 5 筆 commit 未推，用這個方式一次全部乾淨 push 成功（`Everything up-to-date`）
3. **不要做的事**：不要 `add all`、不要碰/清理/stash/discard 那些不屬於自己這次工作的檔案、不要為了讓 `pull --rebase` 通過而動別人還在進行中的修改

**Why**：這個問題已經被使用者提醒超過 10 次（跨多個 session）。第一次記錄這份 memory 時方向記錯——把「不要碰別人的東西」誤推廣成「commit 完就整個放棄 push」，被使用者當面糾正：**自己這個 session 該 push 的東西還是要真的推上去，不然等於把收尾丟給別人**。核心分界線是「不 touch 別人的檔案」，不是「不 push」。

**How to apply**：往後遇到 publish 卡在 `pull --rebase`（別人 dirty tree），先確認自己的 commit 是否已經在本地完成；若是，直接嘗試 `git push origin`（跳過 rebase，不碰別人的東西）；若 push 因為 non-fast-forward 失敗（代表 origin 真的有自己不知道的新 commit），才需要進一步判斷是否要 pull 合併，而不是直接放棄。

**延伸（2026-08-07）：pull-first 的 script 也同樣失敗**：不只 `publish`——任何 script 第一步就跑 `git pull --rebase` 的動作（例 `asset.ps1 -Action todo-complete`）在 dirty tree 下都會在 pull 這步直接卡死，連 edit/write 步驟都到不了。Workaround 同上：繞過 script，改用 SSH 直接手動 edit 遠端檔案（Python 腳本 via scp）+ targeted `git add <file> && git commit && git push`，完整跳過 pull 步驟。
