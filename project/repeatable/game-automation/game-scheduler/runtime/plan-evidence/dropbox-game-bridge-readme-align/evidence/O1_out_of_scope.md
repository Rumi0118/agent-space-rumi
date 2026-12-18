# O1 範圍外發現（disposition 一律 defer；本計畫不改）

| id | 位置 | 事實 | disposition | 後續 |
|---|---|---|---|---|
| OS-1 | `CHANGELOG.md` v1.3.0 | 條目只寫「移除 DropboxRealSync 鏡像段＋Push 每 10 分鐘」，沒有 2026-08-21 起鏡像改指 `R:\CloudData\...` 這項；契約 `targets` 不含 CHANGELOG | defer | `TODO.md` 已有「CHANGELOG.md 補 v1.3.0」項（TODO.md:255），交 `todo-management` 另案 |
| OS-2 | `PURPOSE.md` | 全文 grep `RealSync`、`分鐘`、`R:\CloudData` 只有第 23／26 行的歷史敘述（07-24 事件、設計目的），未見現行路徑或頻率宣稱 | defer（無需改） | 無 |
| OS-3 | `TODO.md:247`、`TODO.md:255` | 兩個 dropbox-game-bridge 項目（README 對齊、CHANGELOG 補 v1.3.0）在 README 對齊完成後，前者過時 | defer | 本計畫完成後依 `todo-management` 另案處理，本計畫不改 `TODO.md` |
| OS-4 | README 舊 L9 | 見 F-04：「不寫入任何 .sikuli/.py」與拉回行為語意不一致 | defer | 需作者裁決是否改措辭 |
| OS-5 | README 舊 L84 | 見 F-12：`-Priority 7` 說明與 XML 無 `<Priority>` 不一致 | defer | 需先確認 Task Scheduler 對省略 Priority 的實際行為再改 |
| OS-6 | README 舊 L135 | 引用的 memory 檔 `home/project_sikulix_game_automation.md` 在本機 memory 目錄查無（`ls` 該目錄無 `home/`），但 memory 為機器本地、不在 8 個來源內 | defer | 不判定，僅記錄 |
