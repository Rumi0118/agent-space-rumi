# redo 說明（2026-10-15）

## 為什麼 redo
第 1 次執行（Evidence commit `40e45fe`）經 QA 執行後審核退回，只有 V5 不成立：
- **D1**：統計 log 時，暫存檔寫進 `/tmp`（4 個），不在本 session scratchpad 內，違反 V5「Wtmp 每一項位於本 session scratchpad 內」。
- **D2**：`runtime/PROCESS_LOG.md`、`STATE.md` 的 `stat -c %y` 在寫入前沒有獨立量測，「寫入前後各記一次」缺前一次。

## 處置（Contract amend `b8588a2`，驗收標準一字不改）
整個重做：evidence 目錄各檔全部重建；item 先以 `item_before.md`（sha256＝B-item，已驗）復原後重寫。第 1 次的 evidence 保留在 git 歷史（`40e45fe`）。

## redo 與第 1 次的差異
1. 所有暫存檔只寫 scratchpad（`TMPDIR` 指向 scratchpad 下 `redo/`）；`/tmp` 無新寫入。
2. S1 另含 `PROCESS_LOG.md`／`STATE.md` 的 `stat`，取得時刻 02:48:27，早於 Contract amend、item 復原與任何 evidence 寫入；S2 於 item 最終寫入後取得，兩者相等（見 V4_untouched.txt、V5_boundary.txt）。
3. `commands_on_R.txt` 由 wrapper 逐次追加，不事後整理。
4. 實測時點改為 02:50:59（數值與第 1 次相同）。
5. item 的 C6 補充段改為逐行貼出 `GeneralFunction.lua:155–165` 的字面內容；`item_anchor_check.md` 改為逐行清單。
6. B-item 的 mtime 欄位在 redo 不適用（復原後 mtime 必為復原時刻 2026-10-15 02:50:57），以 sha256、行數、LF、大小判定（見 B_item_check.txt）。

## 揭露：redo 內的嘗試次序
- 嘗試 1：`redo_live.sh` 第 1 次執行，`git show 40e45fe` 因環境變數 `GIT_DIR` 指向 game repo 而報 `invalid object name`，腳本在刪除任何檔案之前中止，沒有任何寫入。
- 嘗試 2：第 2 次執行完成，但 log 日期解析的 awk 有誤（年份欄位輸出為 `2026--txt`，計數錯誤）；修正 awk 後整支腳本重跑（會清掉並重建 evidence，並再次復原 item），最後一次的結果即為本 evidence 內容。前一次的輸出沒有被引用。
- 這兩次嘗試都只寫 evidence 目錄與 scratchpad；item 於最後一次重跑時被復原並驗證 sha256（B_item_check.txt）。

## 未處理
- `/tmp` 內第 1 次留下的暫存檔（若尚存）：`/tmp` 目前有 `2a692e1d-…tmp`（4.9 MB、02:43）等檔，無法證明是本 session 所建，故不刪、不引用。
