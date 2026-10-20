---
kind: functional
---

# close-check-rumi-scan

- 提供 `script/reverify.py`：讀 close-check-rumi 專案 `items/` 裡每個待辦的 `reverify` block，執行其中的唯讀檢查，每個 item 輸出一列結果。
- 每個 item 剛好一列，格式為 `RESULT<TAB>檔名<TAB>說明`，依檔名排序；`README.md`、底線開頭的檔、非 `.md` 檔不算 item。
- 結果只有五種：`STILL-TRUE`、`RESOLVED`、`MANUAL`、`NO-BLOCK`、`ERROR`；任何語法或白名單問題一律 `ERROR` 且該 item 的檢查全部不執行；沒有 block 的 item 一律 `NO-BLOCK`，不會被誤判成 `RESOLVED`。
- 只執行白名單內的唯讀指令（`ls`、`test`、`grep`、`head`、`wc`、`cat`、`stat`、`git log/status/rev-parse/branch --list`），含 `; & | < > $ ( ) \` 與反引號的指令不執行。
- 腳本不封存、不改 STATE.md、不寫任何檔案；封存仍由 `/close-check-rumi` 依自己的規則處理。
- 檢查沒跑成（路徑不存在、`~` 無法展開、指令啟動失敗、逾時、非正常結束碼）時不會判 `RESOLVED`，而是 `ERROR`；`~` 開頭的參數會先展開；`grep` 無符合、`test` 為假這類正常的結束碼 1 仍照條件判定。
- 只用 Python 3 標準函式庫，檔案純 ASCII，在 Windows 與 Linux 都能執行；參數錯誤以 exit 2 結束且 stdout 為空。
- 自測 `tests/reverify_test.py` 覆蓋五種結果、六種 ERROR 情境、存在的路徑、不存在的路徑、`~` 路徑、`grep` 無符合、白名單外指令未被執行、items 與 world 未被改動、參數錯誤，且全部通過。
- `commands/close-check-rumi.md` 步驟 5 先跑腳本、只讀結果表，並要求新寫的待辦使用 reverify block。
- 已在真實 close-check-rumi 待辦上試跑，每個 item 剛好一列，目前沒有 block 的項目全部是 `NO-BLOCK`。
- NAS 上才查得到的檢查不在白名單內（沒有 `ssh`），改寫成本機鏡像上的指令或 `manual:`；舊待辦自由文字轉成 block 另案處理。
