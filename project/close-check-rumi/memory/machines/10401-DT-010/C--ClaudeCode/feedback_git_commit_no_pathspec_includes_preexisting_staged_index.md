---
name: feedback-git-commit-no-pathspec-includes-preexisting-staged-index
description: git commit 不帶 pathspec 時會連同「別人早就 staged 在 index 裡、跟我這次 git add 無關」的異動一起送出，即使我自己只 git add 了自己的檔案；在多 session 共用同一個 NAS working tree（如 agent-workspace、agent-space-rumi）的情境下必須改用 git commit -- <path>
metadata:
  node_type: memory
  type: feedback
  originSessionId: bb93bc9f-ec3d-44a8-9109-e38aae102dde
  modified: 2026-10-01T02:45:20.799Z
---

在 `agent-workspace`（NAS 端 `/home/jenkins/agent-workspace`）發布 wiki-save 筆記時，先
`git status --porcelain` 確認過範疇（依 [[feedback_git_publish_requires_paths_scope]] 的既有
教訓），也只對自己新增的檔案下了 `git add <明確路徑>`，但 `git status` 當下顯示另一個 session
已經把 `asset-maintain/project-running-maintain/items/todo-context-management-compaction-draft.md`
的刪除**放進 index（第一欄顯示 `D`，代表已 staged，不是只在 working tree）**。隨後執行
`git commit -m ...`（沒有帶任何 pathspec）——這個指令會 commit **整個 index 當下的內容**，不是只
commit「這次 `git add` 動到的檔案」，於是那個不相干的刪除被一起夾帶進我的 commit、一起 push 到
`git.synology.inc:snq/agent-workspace.git` 上游，事後才發現。

**Why**：`git add <path>` 只是把該路徑的異動放進 index，不會影響 index 裡原本就存在、由別人放進去
的其他項目；`git commit`（不帶 pathspec）一律以「當下整個 index」為準，兩者是獨立機制。「先
`git status` 檢查範疇、只 `git add` 自己的檔案」這個既有防線只能擋住「working tree 裡別人未 staged
的異動」，擋不住「別人已經 staged 在 index 裡」這種情況——這正是本次中招的地方，跟
[[feedback_git_publish_requires_paths_scope]] 原本描述的 `git add -A` 誤夾帶是不同的失敗模式
（那個是自己 add 的範圍太大，這個是 add 的範圍雖然精準，但 commit 本身沒有限定範圍）。

**How to apply**：在任何多 session 共用同一份 working tree 的 repo（`agent-workspace`、
`agent-space-rumi` 這類 NAS 端 non-bare working tree）發布改動時：
1. `git status --porcelain` 檢查完，若看到任何條目**第一欄**（index 狀態）非空白（`M `/`A `/`D `/
   `R ` 等），代表已有別人 staged 未 commit 的內容——不能只靠自己 `git add` 的動作限定範圍。
2. `git commit` 一律帶 `-- <path1> <path2> ...` 明確限定要 commit 的路徑（例如
   `git commit -m "..." -- 00-SNQ-wiki/inbox/xxx.md`），不要依賴「我只 add 了這些」就假設
   commit 範圍是安全的。
3. 若已經不慎連別人的 staged 內容一起 commit+push（如本次），修復方式是另開一個新 commit 把被誤刪
   /誤改的檔案還原到誤觸前的版本（`git show <上一個 commit>:<path> > 還原內容`），而不是用
   `git reset`/`git revert` 整個 commit（那樣連自己真正要發布的內容也會被一起撤銷），並在 commit
   訊息裡說明這是修正意外夾帶、把決定權留給原本進行中那個 session。

**2026-10-01 二度復發（`git.synology.inc:snq/agent-workspace.git`）**：同一個錯誤再次發生——這次
連 `git add` 前的 `git status --porcelain` 範圍檢查都做了、也只對自己的檔案下了明確路徑的
`git add`，但 `git commit -m ...` 依然沒帶 `-- <path>`。事後 `git show --stat` 才發現 commit
多夾帶了一個我檢查當下完全不存在、在「`git add`→`git commit`」這個極短窗口內被另一個 session
新建並 staged 的檔案（`00-SNQ-wiki/inbox/session-20261001-104342-close-check-rumi-item14-step6.md`，
peer 自己已完成的 wiki-save 筆記）。這次結果是良性的（新增而非刪除、內容完整且是對方本來就要
發布的成品，未造成資料遺失），但證明本條教訓第 1 點「`git status` 檢查完才能判斷安全範圍」這個
心法本身有盲點——**檢查時間點與 commit 時間點之間永遠存在競態窗口，不管窗口多短**，`git status`
乾淨不代表 `git commit` 當下的 index 仍然只有自己的內容。唯一真正安全的做法是不論 `git status`
看起來多乾淨，`git commit` 永遠無條件帶 `-- <path>`，不把「剛剛檢查過」當成可以省略 pathspec 的
理由。
