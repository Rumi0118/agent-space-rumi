# exits_table.md -- plan pokecard-claim-completion, O1 完成標記與正常延續表（E0，資料先行；僅記事實，不斷言成因，disposition 全空白）

資料來源：`evidence/episodes_report.txt`（raw end-signature table，由 `episodes.py` 對 10-30、10-31 兩日主 log + Detail log 產出）、`evidence/episodes.csv`（19 列）、凍結副本 `evidence/baseline/PokeCard.py`（sha256 A14498D7B4F8B1CB18EBAE7D1268CBADA30FFA6327C77EBBFB374E0C6C723376，1617 行）。
表建立前未做分類；下方「資料中實際出現的結尾」先由資料列出，才對照程式碼。

## 1. 正常接續（先寫死，Contract L81）與 handler STATUS 賦值行重新核對（E0）

| 函式 | 正常接續 | handler 賦值行（baseline 實測） | 核對 |
|---|---|---|---|
| daily_get | daily_reward | `PokeCard.py:1385  acc["status"] = STATUS_DAILY_REWARD`（`handle_daily_get`，閘門：1375 `if daily_get(...)` 且 1383 `if backtitle_ok`） | 與 Contract 起草值 1385 相同 |
| daily_reward | mail_receive | `PokeCard.py:1401  acc["status"] = STATUS_MAIL_RECEIVE`（`handle_daily_reward`，閘門：1399 `if daily_reward_v2(...)`） | 與起草值 1401 相同 |
| mail_receive | exit | `PokeCard.py:1416  acc["status"] = STATUS_EXIT`（`handle_mail_receive`，閘門：1415 `if mail_receive(...)`） | 與起草值 1416 相同 |

另三條以計時離開（非正常接續）：`1370`（handle_daily_get）、`1394`（handle_daily_reward）、`1410`（handle_mail_receive）皆為 `time.time() - acc["status_time"] > SECONDARY_TIMEOUT` 分支內 `acc["status"] = STATUS_EXIT`，並於 1372／1396／1412 設 `acc["secondary_timeout"] = True`，接著空 return（1373／1397／1413）。log 對應行為 `<account> <func> timeout -> STATUS_EXIT`（1367／1391／1407）。

注意（Contract L81）：daily_reward 成功後直接轉 mail_receive，不寫 `daily_reward done` 行。

`episodes.py` 使用的正常接續表（凍結）：`{'daily_get': 'daily_reward', 'daily_reward': 'mail_receive', 'mail_receive': 'exit'}`（見 episodes_report.txt 末行）。

## 2. 各 `X done` 行在程式碼的寫入位置（baseline 行號與條件）

| log 字串 | 程式行 | 所在函式 | 寫入條件（原文位置） | 備註 |
|---|---|---|---|---|
| `daily_get done` | 966 | `daily_get` 內 `_claim_free_gift` | 959 `pic_click(1780569059301.png)` 成功，且 961-962 的 step2、step3 兩次 `pic_click(wait)`（1780563002355.png、1780563024597.png）皆成功（964 `if not (step2 and step3): return False`），並已呼叫 965 `BackTitle(acc)` | 條件式內沒有領取後樣板（領取後樣板 1780563047420.png「已兌換」在 977／983／986） |
| `daily_reward done` | 998 | 舊 `daily_reward` 內 `_open_reward_track_panel` | 997 `if common.pic_click("1780563024597.png", region=region)`（該圖內容為「OK」鈕） | 導覽步驟點到確認彈窗，不等於領完（Contract L67）。baseline 的 handler 已不呼叫舊 `daily_reward()`（1399 改呼叫 v2） |
| `daily_reward done` | 1098 | `daily_reward_v2` 內 `_open_reward_track_panel` | 1097 同上（OK 鈕） | 同上；v2 於 2026-11-01 加入，兩日 log（10-30／10-31 s1 範圍）沒有 v2 的 `DRv2` 行，見 §3 |
| `mail_receive done` | 1182 | `mail_receive` 內 `_open_mail_panel` | 1181 `if common.pic_click("1780563024597.png", region=region)`（OK 鈕） | 導覽步驟，不等於領完 |

OK 鈕樣板 `1780563024597.png` 內容由 E0 直接看圖檔確認為「OK」字樣按鈕；E0 未在遊戲內驗證該彈窗出現的時機（E0 不啟動遊戲）。

## 3. log 中完成標記的實際出現次數（PowerShell Select-String -SimpleMatch，主 log）

| 檔案 | `daily_get done` | `daily_reward done` | `mail_receive done` | `mail_receive get card` | `get_reward` | `DRv2` |
|---|---|---|---|---|---|---|
| PokeCard_2026-10-30_Log.txt | 2 | 1 | **0** | 0 | 0 | 0 |
| PokeCard_2026-10-31_Log.txt | 2 | 1 | **0** | 0 | 0 | 85 |

- `mail_receive done` 在兩日的主 log 與 Detail log 皆為 0 次（與 Contract L67 一致）。1182 該路徑在這兩日 log 中沒有被記錄到，這是 finding（O1／O2 都列）。
- 10-31 檔 `DRv2` 的 85 行全部落在檔案行 3–551（檔案最新端），都位於第二個 `PokeCard start`（檔案行 634，18:56:52）之後的 `PokeCardTest` 測試區（時間含跨午夜到 2026-11-01 00:53:24）；第一個 session（行 634–4106，s1@14:33:13）內沒有 `DRv2` 行。該檔第二個 session 沒有 Status tick（episodes.csv 該檔 6 段全屬 s1）。
- 10-31 檔行 1–633 為 `PokeCardTest` 測試 harness 輸出（`DRv3`／`DRv4`／`DRv2` 的 START／try／lock），非排程 handler tick；E0 未對其做任何解讀。

## 4. 資料中實際出現的「事件段結尾」（由 episodes_report.txt raw end-signature table 轉列；19 段）

欄位：函式｜是否有 `X done` 行｜是否有 `X timeout` 行｜最後 tick 之後同帳號的下一個 Status｜該 done 行寫入位置｜段數｜依 Contract (i)–(v) 的結尾分類（episodes.csv）

| # | 函式 | `X done` 行 | `X timeout` 行 | 下一個 Status（同帳號、同 session） | done 行程式位置 | 段數 | 同帳號再入同函式 | 與 §1 正常接續 | 結尾分類（episodes.csv） |
|---|---|---|---|---|---|---|---|---|---|
| T1 | daily_get | 有 | 無 | daily_reward | 966（見 §2） | 4 | 否 | 是（1385） | 多tick完成 ×4 |
| T2 | daily_get | 無 | 無 | daily_reward | —（log 沒有 done 行） | 2 | 否 | 是（1385） | 多tick完成 ×2 |
| T3 | daily_reward | 有（`daily_reward done`） | 無 | daily_reward（同帳號再入） | 998 或 1098（兩者字串相同；該兩日 log 無 `DRv2` 行，E0 僅記事實不斷言是哪一條） | 2 | **是** | 不適用（先判 (iii)） | done後同帳號再入同函式 ×2 |
| T4 | daily_reward | 無 | 無 | mail_receive | —（正常路徑不寫 done，Contract L81） | 5 | 否 | 是（1401） | 多tick完成 ×5 |
| T5 | daily_reward | 無 | 有 | exit | — | 1 | 否 | 否（1394 計時離開） | timeout->STATUS_EXIT ×1 |
| T6 | mail_receive | 無（`mail_receive done` 0 次） | 無 | exit | —（1182 從未觸發） | 4 | 否 | 是（1416） | 一次完成 ×2、多tick完成 ×2 |
| T7 | mail_receive | 無 | 有 | exit | — | 1 | 否 | 否（1410 計時離開） | timeout->STATUS_EXIT ×1 |

說明（僅事實）：
- 資料中**沒有出現**：檔案結束、session 切斷、被取代。
- 合計：多tick完成 13、一次完成 2、timeout->STATUS_EXIT 2、done後同帳號再入同函式 2 = 19（與 episodes_report.txt 一致）。「一次完成」2 段皆為 mail_receive、tick 數 1、算法一失敗行 0（10-30 s2 10:49:34 account1；10:50:59 account2）。
- T2（daily_get 無 done 行卻轉 daily_reward）：依 baseline 程式碼，`daily_get()` 回 True 的路徑只有 967（需經 966 寫 done）與 987（`flow_done or pic_click(已兌換)`）；log 沒有 done 行，故這 2 段不是經 966 之後回傳。屬程式碼＋log 的對照事實，E0 未驗證實際走了 987 的哪個分支。
- T4（daily_reward 無 done 行轉 mail_receive）符合 Contract L81 的注意事項。
- T3 兩段：10-30 account2 16:18:18–16:22:29（8 tick，done 行 16:22:50，再入首 tick 16:23:14）；10-31 account1 15:56:19–16:00:34（8 tick，done 行 16:00:53，再入首 tick 16:01:29，該再入段為 T5 的 33 tick timeout 段）。成因**不明**，E0 不斷言（Contract O1(3)）。

## 5. 各結尾類型對照 `handle_*` 程式碼的意義（僅陳述程式碼行為）

- T1／T2：`daily_get()` 回 True → 1377-1385 做最多 3 次 `BackTitle(acc)`，成功才賦 STATUS_DAILY_REWARD；若 BackTitle 全失敗則狀態不變（下一輪 tick 仍是 daily_get）。
- T3：`X done` 只代表導覽步驟點到 OK 鈕（§2），之後是否再進入同函式取決於 handler 的閘門回傳；handler 閘門 1399 為 `daily_reward_v2(...)` 回傳真值，否則狀態不變、下一輪仍是 daily_reward tick。
- T4：`daily_reward_v2()`（baseline）／舊 `daily_reward()` 回 True → 1400-1401 賦 STATUS_MAIL_RECEIVE；不寫 done 行。
- T5／T7（及 daily_get 的對應 1370）：`SECONDARY_TIMEOUT` 到期，賦 STATUS_EXIT、`secondary_timeout=True`、拍 `*Stuck` 截圖（1369／1393／1409）。
- T6：`mail_receive()` 回 True → 1416 賦 STATUS_EXIT。`mail_receive()` 的回傳只有 1211 `return result`（result＝1208 `run_flow` 結果，語意見 §6 範圍外聲明）；內層 1183／1191 是 FLOW action 的回傳；詳見 exits.txt。

## 6. 範圍外聲明（Contract O2 L104）

FLOW `check` lambda 的實際判定語意在 `libs\common.py` 的 `run_flow`，不在本 audit 區間內；本 audit 只判定 PokeCard.py 內各 check 的條件式本身。

## 7. E0 備註

- 起訖與 G1–G8 原始輸出見 `evidence/exits_raw.txt`、`evidence/baseline/func_ranges.txt`；逐條分類見 `evidence/exits.txt`（58 條）。
- 本表所有 disposition 欄為空白（Contract L15）。
