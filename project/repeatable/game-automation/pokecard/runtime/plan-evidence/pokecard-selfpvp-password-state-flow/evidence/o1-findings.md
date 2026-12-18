# O1 結果：Self_pvp_password 歷史嘗試窮盡 audit（2026-10-22 執行；Contract 凍結於 commit 7c90121）

腳本：`o1-audit.ps1`（本資料夾）。輸出：`o1-attempts.csv`（147 列，每次嘗試一列）、`o1-days.csv`（23 天）、`o1-no-setup.csv`（445 列）、`o1-summary.txt`、`o1-f-context.txt`（R4=f 逐筆前後 10 行；本次無 f，檔案不存在即為 0 筆）、`o1-no-setup-nf0-context.txt`、`o1-e-20261011-1234-context.txt`、`o1-callsites.txt`（Q4）。

## D3：決策（先於 O2 開工）
- Q1a（host 與 guest 皆 Failed 但同次嘗試仍有 `setup check`）＝**0**。
- Q1b（對話框首次可見時間上界）：有 Found 的嘗試 133 筆（＝147 − R4a 14），最小 0、最大 **12** 秒；分佈 [0,5)＝128、[5,10)＝1、[10,15)＝4；**Q1b ≥ 17 秒的嘗試＝0**。
- 依凍結規則：D1 不成立（Q1a＝0 且無 Q1b≥17）→ **D2 成立**，O2 採 Background 設計。

## 計數對帳（I-1-3：`checked` ＝ scope 總數）
- 日期 23 天（2026-09-30..10-22），**MISSING＝0**（NAS Detail 09-30..10-20 共 21 天；本機 Detail 10-21、10-22 共 2 天）。10-22 為進行中 log，讀取當下最新一行 16:35:44，作為截止點。
- `Self_pvp_password setup` 行：逐日加總 **147**＝腳本列舉 `checked` **147**（含 09-30..10-20 的 142 次，起草盤點 142 一致，另 10-21 的 2、10-22 的 3）。
- `setup check` 行逐日加總 **128**；其中 **124** 屬於 147 次嘗試之內（M），另 **4** 行是「進入時 marker 已可見」的入口（`run Enter_self_pvp_password` 緊接 `Self_pvp_password setup check`、中間沒有 `setup` 行；10-01 15:29:54、10-02 16:48:07、10-07 20:14:37、10-15 15:37:09，見 `o1-no-setup-nf0-context.txt`）。128＝124＋4。
- N−M＝147−124＝**23**，全部歸類（R4a 14、R4c 4、R4e 5，**R4f＝0**）。
- 沒走到 `setup` 的進入 445 筆：441 筆為 `set_btn` Not Found 後 outer `fail`（10-03 367、10-05 21、10-13 53），4 筆為上述 marker 已可見。

## R4 分類（全部 147 筆，成功＝同次嘗試出現 `setup check`）
| 類別 | 成功 | 未成功 | 備註 |
|---|---|---|---|
| a host X ∧ guest X | 0 | 14 | 對話框 20 秒窗內兩圖皆未出現 |
| b host X ∧ guest F（R4b，含成功與未成功） | 4 | 0 | 晚到；guest Found 於 setup 後 +14／+15／+15／+15 秒 |
| c host F ∧ guest X | 0 | 4 | |
| d host F ∧ guest F ∧ ok X | 0 | 0 | |
| e host F ∧ guest F ∧ ok F 但無 `setup check` | 0 | 5 | |
| f 其他 | 0 | 0 | |
| ALLOK（host F ∧ guest F ∧ ok F ∧ 有 `setup check`） | 120 | 0 | |
合計 147。成功 124＝ALLOK 120＋R4b 4。

## Findings 與 disposition
| # | 事實 | 不能說 | disposition |
|---|---|---|---|
| F1 | R4a 14 筆（account1×9、account2×5；10-03×1、10-04×1、10-05×3、10-07×7、10-08×2），全部未成功；`setup`→outer `fail` 47–51 秒 | 對話框為何沒出現（點擊被吃／載入延遲／別的畫面）**成因未知**；host Failed 的失敗截圖在 NAS Detail 與本機 Detail 皆為 **0 張**（`o1-callsites.txt`），**沒有畫面證據**，不得以推論代替 | **fix**（O2：提早結束；不宣稱降低出現率） |
| F2 | R4b 4 筆（10-02 17:08:12、10-03 16:16:42、10-06 17:00:12、10-07 18:56:13），全部**成功**，Q1b 依上列時序為 12／12／11／12（10-06 17:00:12 為 11） | host Failed 不等於對話框不存在 | **accept**（作為 D1 反證檢查，結果＝不推翻；O2 設計保留 20 秒窗） |
| F3 | R4c 4 筆（10-02 17:07:24、10-03 16:15:53、10-06 16:59:23、10-07 18:55:24），全部未成功，緊接著 R4b 成功的下一輪（`o1-attempts.csv` 的 PrevR4 欄僅為描述） | guest 找不到的成因；與下一輪 R4b 的關係**不編因果** | **defer** |
| F4 | R4d 0 筆 | — | **defer**（無事件） |
| F5 | R4e 5 筆（10-03 16:12:54、10-03 00:49:27〔檔案 10-03〕、10-05 20:13:16、10-11 12:34:47、10-13 16:19:13）：三圖皆 Found，無 `setup check`。其中 4 筆有 outer `fail`（`setup`→`fail` 26 秒）；10-11 12:34:47 沒有 outer `fail`，且 12:35:13（`ok_btn` Found 後 `wait(7)` 結束的同一秒）`battle self ready` 已看到 marker（`o1-e-20261011-1234-context.txt`） | `wait(7)` 是否太短、marker 為何當下看不到，**成因未知**；與對話框無關，**O2 不改善這一類** | **defer** |
| F6 | `set_btn` 快速 Not Found 迴圈：10-03 367、10-05 21、10-13 53 次（共 441），每次之後 outer `fail` | 成因未知 | **defer**（範圍外，只記次數與日期） |
| F7 | 缺 log 的天：0 | — | 無 |
| F8 | 失敗路徑（非成功且有 outer `fail`）`setup`→`fail` 22 筆：min 26／max 51／avg 43.5 秒；R4a 47–51、R4c 41–42、R4e 26；成功路徑 `setup`→`setup check`（124 筆）min 25／max 38／avg 26.7 秒 | 這是實測；23 秒是算式，不是實測 | **fix**（對應 O2(h)；只改 R4a 類） |

## Q4
Self_pvp_password 唯一呼叫點 `PokeCard.py:800`；`PersonalEnterSelfPVP` 呼叫點 `:1086`；`pvp_password_input_host/guest.png` 僅出現在 `:756–757`；6 個樣板檔皆存在，mtime 皆為 2026-06-01（`o1-callsites.txt`）。

## 腳本審視紀錄（誠實揭露）
首次執行時 Q1b 統計因 PowerShell `0 -ne ''` 比較為假而漏掉 Q1b＝0 的 35 筆（顯示 98 筆、min＝1）；修正為 `$null` 比較後重跑，最大值 12 不變，結論不變。以本檔數字為準。
