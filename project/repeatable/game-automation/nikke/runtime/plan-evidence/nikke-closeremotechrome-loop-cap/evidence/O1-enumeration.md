# O1 enumeration（45 項；逐項實際開檔／執行核對）

N = `<DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/Nikke.sikuli/Nikke.py`
L = `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog`

## (a) `CloseRemoteChrome` 出現處：3
1. `:216` `def CloseRemoteChrome():`
2. `:260` `    CloseRemoteChrome()`（`InfinitePass()` 內）
3. `:269` `    CloseRemoteChrome()`（`InfinitePass()` 內）
插入錨點（改動前）：`:217 wait(14)`、`:218 while not exists("1780493586634.png"):`、`:219 matches = common.pic_click(...find_all)`。

## (b) log／截圖證據：9
1. (b1) `Nikke_2026-10-22_Log.txt:47` `13:52:33_InfinitePass_enter check`
2. (b2) 同檔 `:46` `14:14:23_ExitAPP_Start`
3. (b3) 主 log 檔內新在上，:46 與 :47 相鄰，b1／b2 之間無任何其他行（無 `check sign`、`Infinite Enter`、`BackTitle_WhileForceBreak`）
4. (b4) `Detail\Nikke_2026-10-22_Log.txt`：`1780491282640` 實測 **159 行**；最舊 `:596 13:49:08`、最新 `:78 14:12:56`；`1782040338310` 159 行，最舊 `:595 13:49:11`、最新 `:77 14:13:00`。13:53 起的連續迴圈首筆 `:549 13:53:31`（13:49:08 為正常 1 輪，其餘 158 輪）。
5. (b5) `Detail\Nikke_2026-10-21_Log.txt`：4 行 `1780491282640`（`:79 23:37:51`、`:128 23:33:30`、`:2004 06:29:19`、`:2053 06:25:12`）＝4 次呼叫各 1 輪
6. (b6) 10-22 13:49：`:596 13:49:08 find_all Found`、`:595 13:49:11 1782040338310 Not Found`（1 輪後離開）
7. (b7) 截圖 `Detail\135110_1780481669791.p.png`（Read 開圖）：Chrome 遠端桌面內 NIKKE 大廳畫面，時鐘下午 01:51，遊戲停在大廳
8. (b8) `Detail\` 內檔名時間 135200～141400 之間無任何 `.png`（僅 `135102_`、`135110_` 在前、`141554_` 在後；awk 區間篩選輸出為空）
9. (b9) NAS `<NAS-SMB>\OldData\00 Old Game Log\Record\Detail\Nikke_2026-10-01～10-20_Log.txt` 共 20 日：每日 `1780491282640` 呼叫次數 2～6 次、**max_rounds=1**（每次呼叫皆 1 輪；合計 76 次呼叫）。加本機 10-21（4）、10-22 13:49（1）＝正常基線 81 次呼叫皆 1 輪；10-22 約 13:53 起的 158 輪是唯一例外。

## (c) `WhileForceBreak` 行：12（grep 實測與起草相同）
| 行 | 分類 | 所在函式 |
|---|---|---|
| 105 | 有效上限 | `StartNikkeLauncher` |
| 157 | 有效上限（common.savelog） | `BackTitle` |
| 464 | 有效上限 | `FrontlineBaseGetHeartPeopleAsk` |
| 544 | 有效上限 | `FrontlineBaseGetHeartStep` |
| 580 | 註解中 | `FrontlineBaseRecycleRoomUpdate` |
| 664 | 有效上限 | `FriendSendGift`（本修法先例） |
| 665 | CapturePic 行（檔名含 WhileForceBreak） | `FriendSendGift` |
| 709 | 有效上限 | `PVProokie` |
| 756 | 有效上限 | `FinishBattle` |
| 848 | 有效上限 | `SimulationRoom` |
| 1041 | 有效上限 | `OpenBox` |
| 1316 | 有效上限（`right click WhileForceBreak`） | `ExitAPP` |

## (d) sikulix-maintain-checklist 11 組：11
1. 群組1 修復註解紀律：適用——新增 1 行指標註解；PROJECT.md §9 +1 列。
2. 群組2 check-fallback 呼叫兩次：不適用——未動 FLOW 步驟。
3. 群組3 精準度優先於延長 timeout：不適用——不是樣板／timeout 調整，是迴圈上限。
4. 群組4 find vs exists：不適用——不新寫 check lambda。
5. 群組5 多症狀分開：適用——只記此症狀；不併 PVP DEFEAT、scheduler 缺跑。
6. 群組6 HEAD 快照隔離：不適用——不 commit game 倉；單點 Edit 保留 WIP。
7. 群組7 使用者範例先查出處：不適用——使用者沒給程式碼範例。
8. 群組8 簡化 vs 減少 state：適用（對照）——未做 STATE FLOW，列待裁示。
9. 群組9 成功後單次確認閘：不適用。
10. 群組10 跨帳號長呼叫：不適用（Nikke 單帳號）。
11. 群組11 Pattern 2 find 誤套多 click：不適用——函式本身用 find_all＋逐一 click，未改。

## (e) 基線：1
- sha256 `abc058cf9958a4170453a72d78de385dc16576ac88d62d0a251951d539673864`（與起草參考值相同）；64342 bytes；CR=0、LF=1378、tab=0。
- `git diff -U0`（game 倉 `Sikulix.dota.v1.4/Sikulix-new/Nikke.sikuli/Nikke.py`）：**18 hunk**；`77 insertions(+), 35 deletions(-)`；全文存 `O1-baseline-gitdiff-U0.txt`。
- before 快照：scratchpad `Nikke.before.py`，sha256 同上。`jy_compile.py` 複本 sha256 `f3b543c7…8eb2` 與原檔一致。

## (f) 前置檢查：3
1. (f1) `game-sikulix-index` 於本 session 先前（第一次 /project-run，InterceptionBOSS）已載入；本次未重載（如實記錄）。
2. (f2) `ListAgents`：main NIKKE [632ee3]；peers：Ankulua-gf [c8cd02] idle、GF2 [9f1bad] busy、Pokecard [79618f] busy、Pokecard 遊戲自動化確認 [df867f] offline。沒有其他 Nikke session。
3. (f3) `Get-CimInstance Win32_Process`（java）：僅 PID 4336 `javaw.exe -jar ...SKL\sikulix.jar`（空白 IDE、無 `-r`，既有 F5 現象，不阻擋）；**沒有帶 `-r ...Nikke.sikuli` 的行程**。

## (g) 既有紀錄：6
1. (g1) `items/todo-2026-10-22-closeremotechrome-20min-loop-0153-1413.md`：本任務的事實來源 item（open，僅記錄事實）；本次在檔尾追加一節。
2. (g2) `PROJECT.md:63` `| CloseRemoteChrome | 213 | |`：行號已過期（實際 216），改動後再 +7；處置 defer。
3. (g3) `plans/nikke-flow-state-candidate-audit/...md:24`：把 `CloseRemoteChrome` 歸為「遠端連線層，非遊戲頁面流程」；本任務一致，不做 STATE FLOW。
4. (g4) 同 plan `evidence/o1-a-function-table.md:32`：`10 | CloseRemoteChrome | 216–225 | F…遠端層 | N/A | … | 不做清單 | accept`。
5. (g5) `items/todo-nikke-flow-state-candidates.md:49`：把 `CloseRemoteChrome` 列入 Contract 不做清單；一致。
6. (g6) `items/todo-2026-10-06-backtitle-15min-timeout-after-infinitepass.md:14`：10-06 BackTitle 15 分鐘 timeout 的 Detail 描述，提到沒有 `CloseRemoteChrome()` 的圖（`1780491282640`／`1782040338310`…）；那是 BackTitle 症狀，與本迴圈不同，不合併。

## (c2) 行號位移盤點（不增計數）
插入 7 行後 `CloseRemoteChrome` 之後所有行號 +7：PROJECT.md §3 CODE INDEX 與 §9 既有列（如 `:1183`、`:947-950`、`:717-718`、`:377-384`）行號會不準；處置 defer 至下次整表 CODE INDEX 重生。

## Findings
- F1 `Nikke.py:218` `CloseRemoteChrome()` 的 while 無上限（10-22 約 158 輪）→ **fix**（O2）
- F2 PROJECT.md CODE INDEX／§9 行號已過期且改動後再位移 → **defer**
- F3 迴圈 20 分鐘成因、14:13 後停止原因、主 log 無 `check sign` → **accept**（未判定，不在本修法範圍）
- F4 `common.CapturePic` 截 22 字元（`common.py:208`），診斷截圖實際檔名 `HHMMSS_CloseRemoteChro.png` → **accept**（寫進 item）
- F5 STATE FLOW 化 → **accept**（既有 audit 判遠端層 N/A，列待裁示）

## 計數：(a)3 + (b)9 + (c)12 + (d)11 + (e)1 + (f)3 + (g)6 = 45
