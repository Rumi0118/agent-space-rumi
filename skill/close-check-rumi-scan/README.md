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
- `commands/close-check-rumi.md` 步驟 5 在新待辦寫完後跑 `check_block.py`，有 `FAIL` 必須補齊重跑到 exit 0，缺 block 的新待辦因此被機械擋下，而不只靠規則文字。
- 已在真實 close-check-rumi 待辦上試跑，每個 item 剛好一列，目前沒有 block 的項目全部是 `NO-BLOCK`。
- NAS 上才查得到的檢查不在白名單內（沒有 `ssh`），改寫成本機鏡像上的指令或 `manual:`。
- 提供 `script/check_block.py` 作為新增待辦的閘門：檔名時間戳在截止點之後的 `close-check-rumi-item-*` 缺 `reverify` block、block 為空或語法錯、檢查不在白名單時，逐項列為 `FAIL` 並以 exit 1 結束；舊編號與較舊時間戳的 item 只計入 skipped；閘門不執行任何檢查、不寫任何檔案，參數錯誤以 exit 2 結束且 stdout 為空。
- 提供 `script/convert_block.py` 把舊待辦的自由文字重驗方式轉成 block：指令由腳本抽出、模型只能回答每條指令 `still-true-if` 的方向、block 由腳本組裝，不讓模型產出整段 block。
- 轉換遇到 `ssh`、白名單外、含 `/home/` 或相對路徑、方向不明的指令時一律寫成 `manual:`，不會因本機查不到而被誤判成 `RESOLVED`；追加 block 時不改動原文任何位元組，已有 block 的 item 不重複追加。
- 自測 `tests/gate_test.py` 與 `tests/convert_test.py` 涵蓋閘門的通過與各種失敗、截止點選項、不執行檢查、參數錯誤，以及轉換的抽取、組裝、追加、冪等與不改原文，且全部通過。
- 已在真實 close-check-rumi 待辦上重跑 `reverify.py`，`NO-BLOCK` 只剩原本就沒有重驗方式的項目。
- reverify block 支援 `check: nas <指令>`：由 `reverify.py` 以固定主機的 ssh 在 NAS 上執行唯讀指令；`nas` 之後的指令套用與本機相同的白名單、禁字元與禁 `--output`，另要求至少一個 `/home/jenkins/` 開頭的絕對路徑、不得含 `~` 與 `..`；主機與連接埠固定（可由環境變數覆蓋供測試），不接受 block 內指定主機。
- `nas` check 連不上或 ssh 本身失敗（結束碼 255）一律 `ERROR`，不會因條件 `exit-nonzero` 或 `empty` 成立而變成 `STILL-TRUE`，更不會 `RESOLVED`。
- `still-true-if` 新增 `not-contains <text>`（輸出不含該文字時現象成立），供「`ls <目錄> | grep <字>` 改寫成不用管線」的轉換使用。
- `convert_block.py` 能把 `ssh <NAS> "<單一唯讀指令>"`、`ssh <NAS> "cd <絕對路徑> && git <子指令>"`（改寫為 `git -C`）、`ssh <NAS> "ls <目錄> | grep <純字面字>"`（改寫為 `ls` 加 `contains`／`not-contains`）、以及指令中直接帶 `/home/jenkins/` 絕對路徑的白名單指令，轉成 `nas` check；含 `ps`、其他主機、其他管線或複合語法的仍寫成 `manual:`。
- 自測 `tests/nas_test.py` 以假 ssh（不連網）涵蓋 `nas` 的白名單拒絕、路徑規則、255 為 `ERROR`、`contains`／`not-contains`、轉換的各種改寫與保留 manual，且全部通過。
- 已在真實 close-check-rumi 待辦上重新轉換並重跑 `reverify.py`，可機械重驗（非 `MANUAL`／`NO-BLOCK`）的待辦數明顯高於轉換前，每個 `RESOLVED` 都已回頭讀原文確認。
