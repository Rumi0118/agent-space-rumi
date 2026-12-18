# 10-17 run 區段 E：`RunPool(limit,50)` account1 95 分＋account2 34 分（18:35:43→20:44:56，129 分 13 秒）（2026-10-17）

> 純事實＋規劃。總覽見 [todo-run-time-breakdown-20261017-overview.md](todo-run-time-breakdown-20261017-overview.md)。10-15 同階段的 account1 長迴圈是另一件事，見 [todo-account1-runpool-limit-enterbattle-fail-loop-20261015.md](todo-account1-runpool-limit-enterbattle-fail-loop-20261015.md)，本 item 不與它合併。

## 結構事實（程式碼 `PokeCard.py:1269–1290`）
`RunPool` 先把兩帳號 `enable=False`，再對 `run_list` 逐一 `enable=True`→`Game_run()`→`enable=False`；所以 account2 的視窗要等 account1 的 `Game_run()` 回來才被啟動（log：`EnterGame launching account2` 20:11:14，距 account1 開始 95 分）。`RunSelfPVP`（區段 B）則是兩帳號同一個 `Game_run`。`PROJECT.md` 提過 `RunPool` 曾因「RunSelfPVP 遺留視窗＋RunPool 新視窗雙開 CRD 撐不住」而在兩階段間插 `CloseRemote()`。

## 使用者裁示（2026-10-17，逐字摘要）
- **`RunPool` 一次跑一個是刻意的**：之前同時跑兩個延遲會超長；主因是遠端筆電效能不足；原本的 code 根本跑不到進戰鬥，會一直在 enter battle 那段 loop。
- **如果能修到兩個一起跑，那是最好，可以確實省時間。**
- 推論（不是使用者原話）：並行的前置條件是 `Enter_battle` 要先可靠；遠端筆電效能是並行的硬性限制，並行是否撐得住只能實跑才知道。

## account1（18:35:43→20:10:44，95 分 01 秒）
- 啟動：`launching account1` 18:36:32→`EnterGame OPEN 129s` 18:38:38→`Enter_battle FAIL` 18:40:59→`OK` 18:41:18→`GREEN LIGHT - FLOW complete` 18:42:03（到第一場戰鬥就緒共 6 分 20 秒）。
- 10 場戰鬥（`FLOW complete`→`BattleResult`）：

| # | FLOW complete | 結果 | 戰鬥時長 |
|---|---|---|---|
| 1 | 18:42:03 | lose | 4:48 |
| 2 | 18:49:52 | lose | 3:12 |
| 3 | 18:56:43 | win（6/50） | 10:45 |
| 4 | 19:10:01 | lose | 7:21 |
| 5 | 19:20:10 | lose | 3:52 |
| 6 | 19:27:27 | lose | 7:02 |
| 7 | 19:37:17 | lose | 3:15 |
| 8 | 19:43:21 | win（7/50） | 7:54 |
| 9 | 19:53:27 | lose | 6:54 |
| 10 | 20:03:40 | win（8/50） | 4:38 |

  之後 20:10:27 FLOW complete，20:10:29 `BattleResult energy use out`（`win_count=99`），20:10:44 `RunPool account=account1 DONE`。戰鬥時長合計 59 分 41 秒；3 勝 7 敗。
- 戰鬥以外約 35 分：啟動 6:20＋10 次「結果→下一場 FLOW complete」合計 28:31（每次 2:08–3:38）＋尾段 17 秒。
- 每次重新進場的 `Enter_battle FAIL`：1、4、5、2、3、4、3、3、2、4、2 次（含第一場前的 1 次），共 33 次；`Finish -> Enter_battle OK` 合計約 17 分 03 秒（每次 0:58–2:33）。

## account2（20:10:44→20:44:56，34 分 12 秒）
- 啟動：`launching account2` 20:11:14→`OPEN 128s` 20:13:18→`Enter_battle FAIL` 20:15:01→`OK` 20:15:19→`FLOW complete` 20:17:01（到就緒 6:17，其中 FLOW 本身 1:39）。
- 3 場：20:17:01→勝 20:22:44（5:43）；20:25:17→勝 20:31:48（6:31）；20:34:17→勝 20:42:26（8:09）；3 勝 0 敗（8/50）。`Finish`→下一場 `FLOW complete` 各 2:00、2:00、1:43。20:44:41 `energy use out`，20:44:56 `RunPool COMPLETE`。
- `Enter_battle FAIL` 共 9 次（1、3、3、2）。

## 兩帳號合併事實
- `Enter_battle FAIL` 42 次（33＋9）；進場循環共 15 個（account1 11、account2 4），**15 個循環都至少 FAIL 1 次**，沒有任何一個循環在第一次就 OK。
- 42 張診斷截圖 `HHMMSS_account{1,2}EBStuck.png` 存在於 `Detail\`（`stuck_capture_label` 機制）。**2026-10-17 已逐張看完全部 42 張**（圖內時鐘＝遠端桌面時鐘＝log 24h 時間）：
  - 畫面型態（我逐張手數）：牌組列表頁（底部導覽「對戰」分頁高亮，列出初級／中級／高級牌組）約 20 張；首頁（卡包區＋「得卡挑戰」「商店／兌換處」）約 19 張；單一牌組的「對戰規則／對戰！」確認頁 3 張（185421、192520、200137，account1）。account1 33 張、account2 9 張。
  - 帶載入圈圈（牌組列表第一列、或首頁卡包區中央／左上縮圖空白）11 張：account1 9 張（184729、184835、185342、185524、191802、192441、193508、194109、200059）、account2 2 張（202359、203301）；其餘約 31 張沒有載入圈圈，畫面看起來是已載入完成的正常頁。
  - **42 張全部是正常的遊戲頁面**：沒有錯誤對話框、沒有商店分頁／Google Play 蓋版、沒有桌面或 MuMu 視窗異常（區別於 A 區段的商店分頁事件）。
  - 畫面在首頁↔牌組列表↔對戰確認頁之間來回，與 `Enter_battle`／`BackTitle` 的重試路徑一致；但**沒有任何單一畫面型態佔多數到可以說「主導原因」**，載入圈圈也只佔約四分之一。
  - account2 視窗在遠端桌面右側（x≈1116–1633）、account1 在左側（x≈295–812）；兩者位置不同這點我只是看到，沒有證據顯示它與 FAIL 有關。
  - 一個值得記下的特徵：多數截圖停在「牌組列表頁」或「首頁」，也就是 FAIL 當下遊戲通常**已經在可操作的頁面**，這與「`Enter_battle` 的某個等待逾時太短」「點擊沒生效」「偵測圖沒比對上」都相容，**不能只靠截圖分辨**。需要 `Enter_battle` 各步驟的 detail log（`[pic_click][wait] Failed` 是哪一張圖）才能分開。

## 不能說
- 為何 10-17 的 account1 打了 10 場才能量用完、10-16 第一場就用完：無證據。
- 每場戰鬥時長 3–10 分鐘有多少是遊戲內對戰、有多少是腳本等待：log 沒有逐場分解。
- `Enter_battle FAIL` 的成因：42 張截圖全看了，畫面型態分散（見上），**沒有單一主導型態**；成因仍未知，需要 detail log 的 failed 圖片名才能分。
- 兩帳號並行是否可行：使用者說過去並行延遲超長、原 code 在 enter battle loop；現在的程式碼並行會不會還這樣：無證據（只有使用者描述的歷史，沒有那次 run 的 log）。為何依序：使用者已裁示是刻意（見上）。

## 效率可能性（僅規劃，未實作，已對 checklist 11 組核對）
| 構想 | 可能省（上界，未驗證） | 核對 | 風險／未驗證 |
|---|---|---|---|
| 1. 讓兩帳號在 `RunPool` 同一個 `Game_run` 並行（比照 `RunSelfPVP`） | account2 的 34 分大部分可與 account1 重疊；若 account2 在 account1 等待戰鬥時被輪詢，上界約省 30 分 | 群組 10（單執行緒長呼叫）：`PersonalEnterLimit` FLOW 約 42 秒～1:39、`Enter_battle` 內 `wait(10)`、`exists(…,90)` 會佔住主迴圈，期間另一帳號不被輪詢；戰鬥等待期（3–10 分）是輪詢式、可交錯 | **使用者 2026-10-17 已裁示：依序是刻意（遠端筆電效能不足、過去並行時 enter battle 一直 loop），但並行能做到是最好。前置條件＝`Enter_battle` 要可靠；效能上限只有實跑才知道。** 兩帳號 `win_count`、`target` 目前是各自的欄位，但 `limit` 的 `win_target` 判定在並行下是否互不影響：未核對；需走 `/project-run` Contract＋實跑驗證 |
| 2. 分類 42 張 `EBStuck` 截圖（唯讀、不改碼），看是否有主導畫面型態 | **已做完（2026-10-17）：沒有主導型態**（首頁約 19、牌組列表約 20、確認頁 3；載入圈圈 11）。下一步證據來源改為 detail log 的 `Enter_battle` 各步驟 failed 圖片名 | 群組 3（精準度優先）、群組 5（分開記錄）、對照已有 `BackTitle` 第 10 條「卡在對戰分頁」規則 | 零風險（只看 log）；FAIL 後的恢復時間有不可省的部分（觀察到最短 0:58） |
| 3. `Enter_battle FAIL` 後的 `BackTitle` 每次約 15–40 秒，之後再重試 | 與 2 同一上界 | 群組 3 | 需先有 2 的結論 |
| 4. 啟動期（account1 6:20／account2 6:17）內 `EnterGame OPEN`（約 128 秒）＋`Enter_battle`／FLOW | 約 2 分×2 | 群組 3 | `OPEN` 129 秒內含 `RunCMD` 啟動＋等視窗，縮短無證據 |

## 2026-10-17 後續：`Enter_battle` 逐步驟 detail log 已查完
結果見 [todo-enterbattle-fail-step-classification-20261017.md](todo-enterbattle-fail-step-classification-20261017.md)：上面「牌組列表約 20／首頁約 19／確認頁 3」＝步驟① FAIL 23（20＋3）＋步驟② FAIL 19；步驟③ 0。上面「不能說」裡「需要 detail log 才能分開」已完成，成因仍只有假設。

## 待使用者裁示
- 已答（2026-10-17）：`RunPool` 依序是刻意的；並行若能修到是最好。
- 已做：42 張 `EBStuck` 全看完（唯讀）。
- 待使用者：是否同意下一步「唯讀」查 `Enter_battle` 各步驟的 detail log（找 FAIL 時哪個 `pic_click`／`wait` 失敗、各 FAIL 前後 log），把 `Enter_battle` 失敗拆成具體步驟；再決定要不要起草 `/project-run` Contract。

## 2026-11-05 使用者要求 RunPool 改同時跑（裁示結果）
### 事實
- 使用者問「runpool 不是應該同時跑嗎」。核對原始碼：PokeCard.py:1506–1511 `RunPool` 以 `for account in run_list` 一次只 `enable` 一個帳號、各自呼叫 `Game_run()`；`RunSelfPVP`（:1514）才是兩帳號一起 `enable`。11-05 19:18 log 也是只有 account1 `battle`、account2 只印 `run.`。
- 使用者裁示：**改成同時跑，走修正流程**（`/game-fix`）。
- 10-17 的既有裁示（依序是刻意，因遠端筆電效能與過去並行時 enter battle 一直 loop；並行若能修到是最好）沒有被推翻：這次是明確要求要做，不是證據顯示舊問題已消失。
### 不能說
- 不能說並行不會再遇到 10-17 描述的 enter battle loop（無那次 run 的 log；現在的 `Enter_battle` 已有改動，但並行下是否穩定沒測過）。
- 不能說 `limit` 的 `win_target` 在並行下兩帳號互不影響（上方表格已寫「未核對」，仍未核對）。
### 下一步（尚未動手）
- 這輪 11-05 run 仍在跑（19:18 在 RunPool(limit) account1 戰鬥中，鎖在），**等它結束再動**：快照→改→單跑驗證→（選）6A。測試需要兩個帳號都有能量，先確認每日條件。
- 改法方向（未實作）：`RunPool` 在迴圈前把 `run_list` 內帳號全部 `enable`，只呼叫一次 `Game_run()`；之後核對 `Game_run` 的 `all_idle` 結束判斷與各帳號 `win_count`／`target` 並行下的行為，以及 `Enter_battle` 內長等待會不會餓死另一帳號（群組 10）。

### 補充（2026-11-05，使用者提供）：過去「一直 loop」已部分處理——把一個步驟的 90 秒改成 180 秒
- 使用者原話：「一直 loop 問題上次修了一部分，把 90 秒改成 180 秒處理過一個步驟」。
- 原始碼對照（唯讀）：PokeCard.py:702 `LimitPickReviewDeck` 的 `region.exists("1778060092404.png", 180)`，註解「準備畫面載入慢（11-03 實測 133s），等自動 OFF 出現」——與使用者描述吻合，但使用者沒指名是哪一行；不能說這就是他指的那一步。
- 同檔其他 90 秒等待仍在：:551、:740（`PersonalEnterLimit` FLOW `Enter_battie_limit` action）、:838（`pvp_s1_ready_wanfa.png`）。沒有證據它們是不是 loop 的成因。
- 對並行的意義（尚未驗證）：這類 `exists(…, 90/180)` 是單執行緒長等待（群組 10），並行時另一帳號在這 90–180 秒內不會被輪詢；「部分修過」代表 loop 可能還有其他步驟，並行實跑時要逐步看哪一個步驟再 loop。

## 2026-11-06 `RunPoolNew`（同時跑版）實跑一次（/game-fix）
### 事實
- 改動：PokeCard.py 新增並存函式 `RunPoolNew`（`RunPool` 不動）——迴圈前把要跑的帳號全部 `enable`、`status=home`，只呼叫一次 `Game_run()`，結束後 `enable=False`。**主流程 `RunPool(target="limit", win_target=50)` 沒有改接**（需使用者許可）。動手前快照：`D:\GameKnownGood\PokeCard\2026-11-06_0944\`。
- 測試方式：暫時把 `else` 分支（`daily_reward` 已存在）換成 `RunPoolNew(target="limit", win_target=1)`＋`CloseRemote()`，跑完已還原（`grep "#TMP\|#DBG"` 無輸出；與快照 diff 只剩 `RunPoolNew` 函式）。
- 實跑（主 log `PokeCard_2026-11-05_Log.txt`，`PokeCard start` 09:52:56 → `RunPoolNew START` 09:52:57 → `RunPoolNew COMPLETE` 10:16:15，約 23 分鐘）：兩帳號確實同時被輪詢（log 內 account1／account2 狀態交錯），沒有 Exception；`All account idle, stop loop` 10:16:15、`RemoteRun_lock.txt deleted` 10:16:18、結束後無 PokeCard java、無殘留遊戲畫面。
- account1：10:05:21 `BattleResult energy use out`，10:09:38 `WIN TARGET REACHED 99/1`→`ExitAPP`（10:09:48 finish）後 `idle`。
- account2：10:15:33 `Battle win`、`win count: 1/1`，10:16:10 `WIN TARGET REACHED 1/1`→`ExitAPP`（10:16:15 finish）→全部 idle。account2 這條 battle→勝場達標→EXIT 的路徑**有實際走過一次**。
- 餓死觀察（群組 10）：account1 進行 LimitPickReviewDeck／FLOW 期間（約 10:02:15→10:05:19），log 裡沒有 account2 的輪詢行，約 4 分鐘。
- `Enter_battle` 在雙帳號下仍有第一次 FAIL→BackTitle→再進的情形（10:01:02 account1、10:05:58 account2），與單視窗 09:36 的 FAIL 同型；細節與證據見 [todo-enterbattle-fail-step-classification-20261017.md](todo-enterbattle-fail-step-classification-20261017.md) 的 2026-11-06 節。
### 不能說
- 不能說「並行已修好」：只跑了 1 次、`win_target=1`；account1 在 10:05 能量用完，account1 的完整 battle→勝場達標路徑**這次沒走到**。
- 不能說 `win_target=50` 在並行下兩帳號互不影響（只驗了 target=1）。
- 不能說 10-17 的「並行時 enter battle 一直 loop」不會再發生（這次有第一次 FAIL 但都在下一次進場成功，樣本 1 次）。
- 不能說餓死對 `win_target=50` 的長跑有無實際傷害（只是觀察到一段 4 分鐘沒輪詢 account2）。
### 待裁示
- 是否把主流程 `RunPool(target="limit", win_target=50)`（PokeCard.py 約 :1611）改接 `RunPoolNew`（規則：接進主流程需使用者許可；改接後 `RunPool` 保留）。
- `else` 分支的 `RunPool(target="random", win_target=20, run_account1=False)` 是否也要同時跑（目前只有 account2 單帳號，同時跑沒有意義，未動）。

### 裁示結果（2026-11-06 10:25）
- 使用者選「接進去（舊的保留）」。已把主流程（`daily_reward` 未鎖分支，約 :1611）`RunPool(target="limit", win_target=50)` 改為 `RunPoolNew(target="limit", win_target=50)`，原行以註解保留；`RunPool` 函式本體未動。`else` 分支 `RunPool(random, 20, run_account1=False)` 未動。
- **尚未在 `win_target=50`、兩帳號都有體力的正式 run 上驗證**；下一輪正式 run 要看：兩帳號各自 `WIN TARGET REACHED`、有無 enter battle loop、account 輪詢餓死的實際影響。此節不是「已修復」。
- 退回方式：把該行改回 `RunPool(...)`（註解行取消、`RunPoolNew` 行註解）。上面「待裁示」第一項已裁示（接進去）。

## 2026-11-06 /game-log-review pokecard：11-05 16:14 那輪 RunPool(limit) 的耗時（舊 `RunPool` 逐帳號依序版）

### 事實
- 該輪 RunPool(limit,50) 19:06→20:34:11（約 88 分鐘），20:34:11 `MAIN: RunPool(limit) done -> CloseRemote -> GREEN LIGHT complete run`，乾淨結束。
- 該輪前段：`WhileForceBreak_Reboot` 3 次（16:30、16:36、16:56，selfPVP 之前／之中）、19:01:11 `secondary phase timed out`。這些各自的 item 見 [mumu-store-window](todo-mumu-store-window-covers-account2-startup-reboot.md)、[selfpvp-newui](done-selfpvp-private-room-newui-20261029.md)，這裡只列事實，不編因果。
- 11-06 08:30 那輪沒跑到 RunPool 結束（見 [battle-end-stall](todo-runpool-limit-battle-end-stall-after-energy-out-20261106.md)）。

### 不能說
- 不能說 `RunPoolNew`（10:25 已接進主流程）會比 88 分鐘短：兩帳號都有體力的完整路徑尚未實跑。

### 待裁示
- 無。

## 2026-11-06 18:10 使用者問「為什麼還沒跑完」(15:05 起跑那輪,仍在跑)
> 專案目標對應:追蹤每日收取鏈跑完(兩帳號確認領到)。這項是 RunPoolNew(limit,50) 階段「第一個停止前進的點」。

### 事實(log + 截圖)
- 15:05:20 起跑;selfPVP 5/5 於 16:06~16:08 達成;`RunSelfPVP COMPLETE` 在 17:06:40(`secondary phase timed out for ['account2','account1'] -> daily_reward NOT locked`);Reboot.bat 17:06:43;`RunPoolNew START` 17:12:11。
- account1:17:24:29 `BattleResult energy use out` → 17:24:56 `Finish -> win count: 99/50`、17:25:17 `WIN TARGET REACHED`(體力用完,正常收尾,約 4 秒內處理)。
- account2:17:23:59 起 log 只有 `account2 home` 每約 20 秒一次,**整段沒有 battle / Finish / WIN TARGET**。
- 截圖(account2 右側視窗)17:30(`173005_1780562135525.p.png`)、17:38(`173819_BackTitle_timeo.png`)、17:48(`174801_account1MRStuck.png`)、17:56(`175658_BackTitle_timeo.png`)**都是同一個對話框「雖結束了遊戲,但道具已正常獲得 … OK」**,畫面時鐘分別 05:30/05:38/05:48/05:56。
- 17:38:19 `account2 home timeout -> recover` → ExitAPP → 17:39:21 重開 account2、17:41:43 `OPEN 142s`;但 17:48 與 17:56 account2 畫面仍是該對話框。
- account1 在體力用完後走 friend_click→daily_get→daily_reward→mail_receive,`mail_receive` 17:33:54~17:48:01 重複 `unknown stage`/`home` 輪替;17:48:01 `mail_receive timeout -> STATUS_EXIT`;17:48:01 截圖 `174801_account1MRStuck.png` 左側 account1 為「橫向滑動來開封」卡包開封畫面(與 `todo-mail-receive-unswipeable-promo-pack.md` 同畫面)。
- 17:57:26 `find_games TIMEOUT: expected 2 but got 1` → `WhileForceBreak_Reboot #1` → Reboot.bat 17:57:29;18:02:52 EnterGame;18:07:59 `EnterGame OPEN 262s`;18:08 起 log 為 account1 `idle` / account2 `home` 約 24 秒一圈,**到 18:10 仍未進入對戰**。

### 不能說
- 不能說 account2 的對話框是「同一個一直沒關」還是「重開後又出現」(17:38 重開前後的畫面沒有逐張比對)。
- 不能說這個對話框就是 account2 沒對戰的原因(log 只顯示 `home`,沒有對戰嘗試;`home` 判定為何在此畫面成立未查)。
- 不能說 Reboot 後 18:08 的 `idle`/`home` 是否同樣被對話框卡住(尚未取該時段截圖;Detail 內 18:00 之後無 `home` 迴圈截圖)。
- 不能說 selfPVP 次要階段(約 58 分)與此對話框有關。

### 待裁示
- 「雖結束了遊戲,但道具已正常獲得」OK 對話框在 RunPoolNew 的處理(此前已裁示走 `/game-fix`:讓腳本按 OK)。
- 本輪要不要由使用者決定是否先終止目前仍在跑的 java(我未動;鎖檔 15:05 建立仍在)。

## 2026-11-16 階段 A 盤點備註（`/game-fix --all pokecard`）
- 上方 `待裁示` 兩項現況：①「雖結束了遊戲,但道具已正常獲得」OK 對話框——此前已裁示走 `/game-fix` 讓腳本按 OK（類別 ③ 已裁示可修）；`grep PokeCard.py` 沒有任何處理此對話框的註解或函式，最近一次記錄是 11-06 17:30～17:56 account2 截圖，之後有無再發生未查。②「要不要終止仍在跑的 java」——11-06 的情境，已過時，不適用。
- 本輪未動：實跑需要 `RemoteRun_lock.txt`，11-16 18:20 起由另一個 session 的 Nikke 單跑持有；且需先有該對話框的樣板圖。標「待實跑條件」。

## 更正（2026-11-16，`/game-fix --all pokecard` 階段 C）
- **上方「階段 A 盤點備註」第一點有誤，作廢**：我寫「`grep PokeCard.py` 沒有任何處理此對話框的註解或函式」「需先有樣板圖」是錯的。`BackTitle` 已有處理（`PokeCard.py` :418-419）：`1793960941610.png` 是對話框偵測圖、`1793960941611.png` 是 OK 鈕。
- 來源與 live 證據：11-06 實作、**11-09 12:35:24 live 命中**，記錄在 [done-selfpvp-private-room-newui-20261029.md](done-selfpvp-private-room-newui-20261029.md)（證據截圖 `items/evidence/backtitle_ok_dialog_pre_20261109.png`、`backtitle_ok_dialog_post_20261109.png`）。
- 結論：
  - `待裁示` ①（OK 對話框怎麼處理）→ **已有實作且 live 確認過一次，結案**，不需新增程式碼、不需新樣板圖。
  - `待裁示` ②（要不要終止仍在跑的 java）→ 11-06 的情境，已過時。
  - 本 item 不再是待實作的 code work；之後只要 log 再看到該對話框就以 11-09 那組證據對照。
- 不能說：11-06 17:30～17:56 那次 account2 卡住是不是同一種對話框／為何當時沒被 `BackTitle` 處理，沒有逐張比對（當時 handler 尚未實作，11-06 晚才加）。

## 2026-11-19 random 也要兩帳號同時跑（裁示結果）
- 事實：使用者 10:07 手動跑 random，主 log `PokeCard_2026-11-18_Log.txt` 只有 `RunPool account=account1 START`；`PokeCard.py:1768`（`else` 分支）仍是舊版 `RunPool(target="random", win_target=20)`，逐帳號依序。11-06 只把 `limit` 那條改接 `RunPoolNew`，`random` 當時是 `run_account1=False` 單帳號，未動（見上方 11-06 段）。10-13 random 依序跑 account1 約 3.7 小時＋account2 約 4 小時。
- 使用者裁示：**「改成同時跑（建議）」**（AskUserQuestion，2026-11-19）。
- 做法：`:1768` 改為 `RunPoolNew(target="random", win_target=20)`，舊行留成註解；`RunPool` 函式本體不動。
- 不能說：`RunPoolNew` 在 `random`（`PersonalEnterRandom` 滑動選目標）下兩帳號都能進戰鬥、`win_target=20` 各自獨立判定——只在 `limit` 驗過，random 沒實跑；10-17 的「同時跑時 enter battle 一直 loop」風險未排除。
- 已改（2026-11-19 10:17 後）：快照 `D:\GameKnownGood\PokeCard\2026-11-19_1017`（235 檔）；`PokeCard.py:1769` 改為 `RunPoolNew(target="random", win_target=20)`，舊行留註解於 :1768；`ast.parse` OK。使用者 10:07 起手動跑的那輪（java 8680）已載入舊程式，不受影響，**下一輪才生效**。
- 狀態：**未 live 驗證**（random 同時跑沒實跑過）。驗證判準：下一輪 log 出現 `RunPoolNew START target=random`、兩帳號狀態交錯、各自進戰鬥與 `Finish n/20`、`RunPoolNew COMPLETE target=random`，且無 Exception／`RebootRemote`／enter battle 重複 loop。

### 2026-11-19 random 同時跑 live 單跑結果（/game-fix 步驟 4–6）
- 做法：測試副本 `PokeCardRandTest.sikuli`（只把主流程強制走 random 分支、`RunPoolNew(target="random", win_target=1)`，其餘與正式腳本逐字相同），10:24:47 啟動，11:07:11 鎖刪除、java 結束。啟動前鎖空、無其他 java（10:24 一度被 Ankulua 排程佔 10 秒，等它放掉才跑）。
- 事實（log `PokeCard_2026-11-18_Log.txt` 10:25:04～11:07:11）：
  - 10:25:04 `RunPoolNew START target=random win_target=1`；`EnterGame` 兩視窗開完 10:29:53。
  - 10:34:46 起兩帳號 `enter` 交替輪詢（每 ~4 秒輪一個），10:37:37 起兩帳號同時 `battle`、交替輪詢到 10:43。**不是一次只開一個。**
  - account1：10:43:54 `win count: 1/1` → 10:44:53 `WIN TARGET REACHED` → 10:45:01 `ExitAPP finish`（先收，之後 `account1 idle` 每輪空過）。
  - account2：10:46:21、10:50:56、10:57:56 三場 `BattleResult: lose`（`Finish → 0/1`，隨機對戰只算勝場，屬預期）；11:06:35 `win count: 1/1` → 11:07:05 `WIN TARGET REACHED` → 11:07:09 `ExitAPP finish`、`All account idle, stop loop`、`RunPoolNew COMPLETE target=random`、鎖刪除。
  - 整輪 `Exception`＝0、`RebootRemote`＝0、`Failed`＝0。
- 另外觀察（與同時跑是否有關**未判定**，不編因果）：10:58:14～11:00:28 account2 回到 C1 隨機對戰列表後 `BattleRepeat wheel target` 連續 11 次 → `WheelToTarget hoverPic fail break` → `unknown stage` → 10:59:57 `BackTitle generic: back key (miss x3)` → 11:00:08 `home verify=0` → 11:00:13 `WheelToTarget clickCheck fail break` → 11:00:28 `detect Enter_battie_pool` 自行恢復，約 2.5 分鐘，之後 11:06 贏。截圖 `105956_BTbackpre`（C1 列表卷動途中）／`110008_BTbackpost`（按一次返回後回到「對戰」大廳）顯示 `BackTitle` 通用返回鍵路徑**有效**（這是 `_BTbackpre/_BTbackpost` #DBG 第一次拿到的有效畫面證據；#DBG 保留，等使用者收尾裁示）。`WheelToTarget hoverPic fail` 的成因沒查，只記事實，待排程輪累積。
- 結論（僅限本次單跑）：`RunPoolNew(random)` 兩帳號同時進場／同時對戰／各自達標／各自 `ExitAPP`／鎖釋放，**live 看到確認事件**。**不等於晉升達標**：win_target=1 只跑了短版，10-17 的「同時跑 enter battle 一直 loop」風險在本次沒出現，但 win_target=20 的長時間表現仍要看排程／手動實跑。
- 收尾：`dup-check` 不適用（沒新增函式或程式碼，只改一行呼叫）；正式腳本 `#TMP` 0 筆；測試資料夾已封存 `\<NAS-IP>\OldData\game-fix\pokecard\2026-11-19\PokeCardRandTest.sikuli`（192 檔／3486788 bytes 一致）＋ MANIFEST，本機已刪；本次未新增測試專用截圖（Detail 內該時段檔案皆為正式腳本既有標籤與保留中的 #DBG）；java 0、鎖無。

## 2026-11-20 `/game-log-review pokecard`：`RunPoolNew(random, win_target=20)` 首次完整長跑 live 結果
### 事實
- 11-19 18:06:22 起、00:11:00（11-20）結束，約 6 小時 05 分；兩帳號同時啟用、單執行緒交替；兩帳號皆 `win count: 20/20`；0 Exception、0 `RebootRemote`、0 `EnterGame fail`；wait-Failed 7 筆（精英樣板 6、`1782186057673.png` 23:28:02 1）；`BattleResult: lose` 18 次（不計勝場）；1 次 `BattleReturn timeout BackTitle`（23:27:36，走重試路徑後恢復）。
- 11-19 11:16–13:55 那輪（手動停掉，account1 8/20、account2 8/20）不算完成輪；10:25–11:07 單跑（win_target=1）也不計。
### 不能說
- 不能說「達標」：晉升判準是連續 2 次實際執行 win_target=20 乾淨完成，目前 1 次；「乾淨」在此指無 Exception／RebootRemote／EnterGame fail 且兩帳號完成，不代表沒有 wait-Failed。
- 不能說同時跑比先後跑快：沒有同口徑對照（舊 `RunPool` 無 20 場完整紀錄）。
### 待裁示
- 無（精英樣板失敗與 hoverPic／clickCheck 循環另見 [random-wheeltarget item](todo-runpool-random-wheeltarget-level-loop-borderline-match-20261113.md) 的 2026-11-20 節）。

## 2026-11-20 補（`/game-log-review pokecard` 第二輪）
### 事實
- Run C（11-19 log 檔，11:27:49→11-20 14:02:57，約 155 分）是 `RunPoolNew(random,20)` 的第二次長跑，但被 14:00 換日 `CheckDayChanged` 強制結束，結束時 account1 7/20、account2 5/20。**不是完成的執行，不計入晉升**；`random` 乾淨執行維持 1/2，不歸零（無 Exception／RebootRemote／EnterGame fail，只是被換日切斷）。細節見 [date-changed item](done-date-changed-popup-ok-not-handled-20261116.md) 與 [random-wheeltarget item](todo-runpool-random-wheeltarget-level-loop-borderline-match-20261113.md)。
- Run D（11-20 遊戲日，16:37:52→18:47:38，約 130 分，乾淨結束）：每日鏈 `SelfPVP` 5/5（17:27:35）、friend_click 約 34 分（28–37 分既有範圍）、daily_reward、mail_receive；18:45:23 起 `RunPoolNew(limit,50)`，18:47:36 `no limit event -> skip`，GREEN LIGHT。無 Exception／RebootRemote／EnterGame fail。
- 這一天走的是「daily_reward 未完成」分支（`RunSelfPVP(5)` → limit），不是 `RunPoolNew(random,20)`，所以 random 計數不變。
### 不能說
- 不能說 random 第二次乾淨執行已完成：Run C 被切斷。要等下一次沒被換日切到的完整執行。
- 不能說 limit 鏈驗證到有活動的正向路徑：當天沒有活動鈕。
### 待裁示
- 無。

## 已搬至（2026-12-05 領域規則掃描）

- agent/PROJECT.md §9

## 2026-12-15 /game-fix --all pokecard：結案（兩帳號同時跑已達目標）
- log 事實：`RunPoolNew(target="random", win_target=20)` 三次完整跑完，兩帳號皆 20/20，該檔 0 筆 `Exception`／`RebootRemote`／`EnterGame fail`：11-19 18:06→00:11、11-20 00:28→06:47、11-23 21:31→03:14（11-21 STATE 已記 random 2/2）。
- 不能說：限時活動日（`limit`）的同時跑正向路徑已驗證。這一列仍在 `STATE.md` 晉升追蹤表（`RunPoolNew`，0），舊 `RunPool` 移除／正名也隨該列處理。
