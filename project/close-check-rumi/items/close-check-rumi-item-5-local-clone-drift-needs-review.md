# 本機兩個 Windows clone（agent-framework／agent-space-rumi）的 git 落差需要人工檢視才能處理

## 現象

`/framework-verify`、`/space-verify` 這次執行都回報 `DIRTY`：

- `C:\Users\Synology\.claude\agent-framework`：落後 origin 數個 commit，且有 staged 未 commit 的 wiki-save 全面重寫（見
  [[close-check-rumi-item-3-wiki-save-version-mismatch]]，同一批改動）。
- `C:\Users\Synology\.claude\agent-space-rumi`：與 origin **真分歧**（ahead/behind 雙向都有），
  另有未提交的 `commands/close-check-rumi.md` 局部修改（即本指令自己正在調整的內容）。

## 已排除的項目

- `skill/permission-lifecycle/hook-pretooluse-block.ps1` 原本在本機 clone 顯示為刪除（git status `D`），
  經比對 jenkins host 端同一 repo 確認該檔案在遠端完整存在、未被刪除，且實際部署生效的副本
  （`C:\Users\Synology\.claude\hooks\permission-lifecycle\hook-pretooluse-block.ps1`）從未受影響——
  這只是本機 git 來源樹單獨掉檔，不是 junction 連動、也不影響任何實際運作。已直接用
  `git checkout -- skill/permission-lifecycle/hook-pretooluse-block.ps1` 復原，不需要使用者處理，
  也不歸類進待辦。

## 為什麼 Claude 不能直接處理（剩餘部分）

1. `agent-framework` 落後數個 commit 且本地有 staged 未 commit 內容——單純 `git pull` 可能與
   staged 內容衝突，且該 staged 內容是否完整可用尚待人工確認（見 item 3），不能貿然先 pull
   再處理。
2. `agent-space-rumi` 是真分歧（雙向都有獨有 commit），需要理解雙邊各自的實際內容才能決定合併
   策略（rebase / merge / 挑選其中一邊為準），這是需要人工判斷的合併衝突情境，貿然自動
   rebase/merge 有覆蓋掉一邊工作的風險。本地未提交的 `commands/close-check-rumi.md` 修改
   意圖明確（本次指令調整內容，已透過 asset-set + execute-division 走治理流程發布到遠端，
   本機工作區本身故意留著未 commit，因本機與 origin 已分歧，不走本機一般 push）。

## 建議下一步

使用者親自檢視兩邊 log（`git log origin/master..master` 與反向），決定合併策略。
