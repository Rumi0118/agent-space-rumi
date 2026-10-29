---
name: feedback-synology-git-backend-publish-stages-all
description: synology-git-backend.ps1 -Action publish 預設會用 -Paths 只 stage 呼叫端指定的檔；不傳 -Paths 才 fallback 回舊版 git add -A（會捲入所有 pending 變更）
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 47806c7c-4b1b-4f96-b6d0-5d584c0f3413
  modified: 2026-08-05T05:32:19.268Z
---

`synology-git-backend.ps1 -Action publish` v1.0.x 在遠端 working tree 上跑 `git add -A`，把**所有**未 staged 的變更都一起 commit（不只 caller 剛 `-Action write` 的檔）。**v1.1.0（2026-08-05）已修復**：新增 `-Paths <string[]>` 參數，傳了就只 `git add -- <path1> <path2> ...`；不傳才 fallback 回 `git add -A`（印警告，向後相容）。

**Why**：backend 的 publish 動作是「送出 pending 批次」的抽象，git 實作原本用 `add -A + commit + push`，圖的是 caller 不用自己管哪些檔要 add。副作用：若 remote working tree 有別 session / 別人手動改的檔，下一個 publish 會把那些改動一併帶走。實測過兩次：2026-07-31 Step 9 cleanup commit `2c5fc90` 意外把別 session 的 `M TODO.md` 一起送出；2026-08-05 `asset-todo add` 又意外把未 commit 的 `02-skills/behaviors/asset-storage-path/` SKILL 草稿捲進 commit `73a7ca3`。第二次事件促成使用者直接要求修掉根本原因，而不是繼續靠「publish 前跑 status 檢查」這種人工紀律。

**How to apply（現行版本）**：
- **任何知道自己剛 `-Action write` 過哪些檔的呼叫端，一律要傳 `-Paths`**——這才是預設應該走的路徑，不是「進階選項」
- `asset-todo.ps1` v1.1.0+ 已內建傳 `-Paths @($todoPath)`；直接呼叫 backend（不透過 asset-todo 之類的 wrapper）的場合，呼叫端自己要記得加
- 只有在「本來就是要一次帶走整批未知檔案」的情境（很少見）才刻意不傳 `-Paths`，且要先跑 `-Action status` 確認 tree 內容符合預期
- 對安全性要求高的 sync（例 secrets），仍建議走 per-file `git add + commit` 手動 pattern，不走 backend publish

**適用範圍**：所有走 asset-storage-path §A 呼叫 backend publish 的 consumer。已知仍未跟進傳 `-Paths` 的呼叫端：`asset-git.ps1`（目前仍走 fallback + 警告，之後應比照 asset-todo 補上）。其他 backend（SMB / github）如果之後實作 publish 語意，應該一開始就設計成「呼叫端顯式指定 paths」，不要重蹈 `git add -A` 的覆轍。

**與其他 memory 的關係**：
- [[reference-synology-git-commit-gotchas]] 講 commit-push 塊本身的坑（quote escape / Remove-Item guard），本 memory 講 publish 語意；兩者互補。
