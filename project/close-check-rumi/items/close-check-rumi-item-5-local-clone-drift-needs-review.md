# 本機兩個 Windows clone（agent-framework／agent-space-rumi）的 git 落差需要人工檢視才能處理

## 現象

`/framework-verify`、`/space-verify` 這次執行都回報 `DIRTY`：

- `C:\Users\Synology\.claude\agent-framework`：落後 origin 4 個 commit（含 `49c10ac`
  project-run 治理錨點重構），且有 staged 未 commit 的 wiki-save 全面重寫（見
  [[close-check-rumi-item-3-wiki-save-version-mismatch]]，同一批改動）。
- `C:\Users\Synology\.claude\agent-space-rumi`：與 origin **真分歧**（6 ahead / 13 behind），
  另有未提交的 `commands/close-check-rumi.md` 局部修改與
  `skill/permission-lifecycle/hook-pretooluse-block.ps1` 整檔刪除。

## 為什麼 Claude 不能直接處理

1. `agent-framework` 落後 4 個 commit 且本地有 staged 未 commit 內容——單純 `git pull` 可能與
   staged 內容衝突，且該 staged 內容是否完整可用尚待人工確認（見 item 3），不能貿然先 pull
   再處理。
2. `agent-space-rumi` 是真分歧（雙向都有獨有 commit），需要理解雙邊各自 6 個和 13 個 commit
   的實際內容才能決定合併策略（rebase / merge / 挑選其中一邊為準），這是需要人工判斷的
   合併衝突情境，貿然自動 rebase/merge 有覆蓋掉一邊工作的風險。且本地還有未提交的刪除
   （`hook-pretooluse-block.ps1`）與局部修改（`commands/close-check-rumi.md`，即本指令自己），
   意圖不明，需先確認是否為故意的工作中內容。

## 建議下一步

使用者親自檢視兩邊 log（`git log origin/master..master` 與反向），決定合併策略；
`agent-space-rumi` 的 `commands/close-check-rumi.md` 本地修改建議優先確認內容，
因為這正是本次執行的指令本體，若是意圖中的規則調整應該完成並正式提交，而非放著當
未提交的漂浮狀態。
