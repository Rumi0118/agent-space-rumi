# item 75：`agent-workspace` NAS 工作樹第四度有併發未提交異動，且 NAS 本地 HEAD 與上游分歧（ahead 3 / behind 4）

來源：`/close-check-rumi` 2026-10-07 步驟 2。與 [[close-check-rumi-item-68-agent-workspace-nas-tree-concurrent-session-wip-uncommitted]]、[[close-check-rumi-item-70-agent-workspace-nas-tree-concurrent-wip-second-recurrence]]、[[close-check-rumi-item-73-agent-workspace-nas-tree-concurrent-wip-third-recurrence-and-autostash-conflict]] 同型，第四次出現。

## 現象

- 上游 `git.synology.inc` `agent-workspace` master 已含本輪我方發布的 `6295be0`、`ae88f9a`、`53f50eb`、`7015395`（token-saving 收尾、待辦移交、wiki-save 筆記），這四個 commit 是用暫時 worktree 直接推上游的。
- NAS `/home/jenkins/agent-workspace` 工作樹 HEAD 在 `79624e9`，相對上游 `ahead 3 / behind 4`：
  - NAS 獨有 3 個 commit（另一個 session 的 asset-maintenance 專案，heavy path）：`6eb4c8c` Contract、`e8f7b30` Plan + execute-target、`79624e9` Plan QA Gate passed（asset-set upload-path check）。尚未 push 到上游。
  - 上游獨有 4 個 commit 即上述我方的四個。
- NAS 工作樹同時有約 10 筆未提交異動：`asset-maintain/agent-workspace-maintain/STATE.md`、`items/todo-slides-ai-collab-update-refs.md`；`asset-maintain/project-running-maintain/` 的 `STATE.md`、三個 todo、`slides/project-run-operation/README.md`、以及被刪除的 `items/todo-slides-project-run.md`；`synocam/synocam-web-ui-autotest/runtime/items/` 的 `INDEX.md` 與兩個 test 檔。
- 本輪沒有碰這些檔案（只用 `git commit --only`／暫時 worktree 發布自己的路徑），所以四層（本機無 clone／NAS／上游）HEAD 不一致，`agent-workspace` 步驟 2 未能收斂。

## 為什麼 agent 不能直接處理

- 未提交異動屬仍在進行的 session，有半成品（`todo-slides-project-run.md` 被刪除但搬移目的地不明），代為 commit 會固化中間狀態；用 `pull --rebase --autostash` 在 item 73 已造成 STATE.md 衝突。
- NAS 獨有的 3 個 commit 是對方進行中重量路徑的 Contract／Plan，要由對方決定何時 push；先 `pull --rebase` 會改寫它們的 hash，也會與未提交異動搶工作樹。

## 建議下一步

1. 負責 `asset-maintenance`（asset-set upload-path check）、`project-running-maintain`、`agent-workspace-maintain`、`synocam-web-ui-autotest` 的 session 各自完成後 commit，在 NAS 端 `git pull --rebase origin master`（工作樹乾淨後）再 `git push origin master`，三層才會對齊。
2. 對齊後驗證：`git rev-list --left-right --count HEAD...origin/master` 為 `0 0`、`git status` 乾淨。
3. 結構性對策同 item 68/70/73：發布一律走暫時 worktree 或 `--only` 路徑，不 autostash；多 session 共用 NAS 工作樹的併發問題請在 [[close-check-rumi-item-63-concurrency-guard-needed]] 一併設計。

## 2026-10-07 稍後補充（同日第二輪 `/close-check-rumi`，另一個 session／machine 的收尾）

- **HEAD 已收斂，工作樹仍髒**：本輪核對時 NAS `agent-workspace` 的 `ahead 3 / behind 4` 已消失——對方 session 的 asset-maintenance commit（`3050b1e`…`b4f3a8d`）已進上游；本輪的 wiki-save 筆記 commit `172e6d2`（3 則 inbox 筆記，用 `publish -Paths … -IgnoreNoise` 發布）已用 NAS 原生 `git push origin master` 推上游。NAS HEAD＝上游＝`172e6d2`；本機無 clone。
- **未提交異動仍是同一批 9 個檔案**（`agent-workspace-maintain/STATE.md`、`items/todo-slides-ai-collab-update-refs.md`、`project-running-maintain` 的兩個 todo 與 `slides/project-run-operation/README.md`、被刪除的 `items/todo-slides-project-run.md`、`synocam-web-ui-autotest/runtime/items/` 的 `INDEX.md` 與兩個 test 檔）。它們的 mtime 全部是 `10:45:21.18x`（同一瞬間），且 `git stash list` 有一筆 `stash@{0}: On master: autostash`（同樣 10:45:21）——判斷是另一個 session 跑 `pull --rebase --autostash` 時還原／殘留的結果，不是人正在逐檔編輯；內容語意一致（`todo-slides-project-run` → `done-slides-project-run` 的連結改名，`archive/done-slides-project-run.md` 已在 HEAD），但 `todo-slides-project-run.md` 在 HEAD 仍存在，所以工作樹是「改名收尾做了一半」。
- **本輪沒有 commit 這批異動**：理由同 item 73／75 原文（無法確認擁有者已完成；synocam 的 76 行新增與 stash 內容不屬於本輪任務）。本輪只提交自己的三個 inbox 檔。
- **`publish` 的已知副作用再度出現**：因工作樹髒，`publish -IgnoreNoise` 在 commit 成功後 `git pull --rebase origin` 以 "cannot pull with rebase: You have unstaged changes" 失敗，commit 留在 NAS 本機未 push，需手動 `git push`（已做）。這是 STATE.md 已有記載的 `publish-ignorenoise-then-rebase-fails` 同型問題，髒工作樹不清掉就每次都會復發。
- 另順帶：同輪發現 NAS `agent-framework` 有 2 個未 push 的 commit（`70db588`、`30784eb`，wiki-save 相關，工作樹乾淨），已用 NAS 原生 `pull --rebase`＋`push` 推上游，並 `merge --ff-only` 對齊本機 clone（`30784eb`）；該 repo 三層已一致，不需另立 item。

### 補充後的建議下一步（取代上方第 1 點的前提）

1. 由擁有者（`project-running-maintain` slides 收尾的 session／`synocam-web-ui-autotest` 的 session）確認該批異動：完成者 `git add -- <自己的路徑>` ＋ commit ＋ push；若是殘留，則 `git stash show -p stash@{0}` 對照後 `git checkout -- <路徑>`（務必先確認內容已在上游或 stash 內）再 `git stash drop`。
2. 清乾淨後驗證：`git status` 乾淨、`git stash list` 為空、`git rev-list --left-right --count HEAD...origin/master` 為 `0 0`。
3. 結構性對策不變（見 item 63／68／73）：避免 `--autostash`；髒工作樹存在時 `publish` 一律預期要手動補 push。
