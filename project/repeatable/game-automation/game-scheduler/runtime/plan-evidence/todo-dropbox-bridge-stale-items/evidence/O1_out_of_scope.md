# O1(7) 範圍外發現（2026-10-14）

disposition 一律 defer，不列入 O2。

| id | 發現 | disposition |
|---|---|---|
| OS-1 | `TODO.md` 第 242 行 `[遊戲點擊][Human] 手動刪除 D:\DropboxRealSync` 仍是待辦（Human 項目）；其前提（死路徑 `D:\DropboxRealSync`）與兩個 Claude 項目屬同一主題，但為人工動作，不屬本案 | defer |
| OS-2 | 前案 `dropbox-game-bridge-readme-align` 對 README 尚有 2 條 defer（F-04、F-12），不是 TODO 這兩個項目所列的主張；因此 README 項目的完成註記只寫「對齊 TODO 所列四處」 | defer |
| OS-3 | 兩個 TODO 項目由 `2db121a` 新增，而同一個 commit 已把 v1.3.0 條目寫進 CHANGELOG（降頻、DropboxRealSync 廢棄）。git 歷史上無法判斷 CHANGELOG 項目的這兩項在建立時是否已過時，與本案無關（本案只判斷現況） | defer |
