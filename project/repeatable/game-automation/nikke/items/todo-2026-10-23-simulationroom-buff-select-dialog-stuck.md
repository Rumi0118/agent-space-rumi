# 2026-10-23 SimulationRoomQuick 卡在「請選擇增益效果 1/3」彈窗

**優先度**：高（2026-10-26 使用者裁示：新函式已建、尚未收尾）

## 事實
- 10-23 兩輪都卡在同一處：
  - 04:06 那輪：05:25 `SimulationRoomQuick_Start` → 05:37 `FinishBattle_WhileForceBreak`（12 分）→ 05:52 ExitAPP（BackTitle 15 分上限）。
  - 10:44 那輪（我 09:4x 結束舊行程後排程重啟，載入的是已還原 10-22 兩段改動的 Nikke.py）：12:40 `SimulationRoomQuick_Start` → 12:56 `FinishBattle_WhileForceBreak`（16 分）→ 13:13 `ExitAPP_Start`（BackTitle 15 分上限）。
- 截圖 `Detail\124152_1749690751102.p.png`（wait Failed 當下）與 `125652_FinishBattleCap.png`（FinishBattle 撞 100 圈上限）畫面相同：模擬室 **「請選擇增益效果 1/3」** 彈窗（SR 治癒噴霧彈藥／SR 自動對焦眼球／SSR 重啟載體），按鈕 `不選擇`／`確認`／`跳過增益效果選擇`。
- 原始碼 `SimulationRoomQuick`（Nikke.py:748 前）依序 wait 點 `1749690751102.png` 之後才進 `FinishBattle("1722242925650.png")`，沒有處理這個彈窗的步驟；FinishBattle 迴圈內也沒有對應樣板。
- NAS 歷史：`FinishBattle_WhileForceBreak` 10-05=5、10-08=2、10-14=1、10-20=5、10-23=2，其餘日 0。這不是只有 10-22 之後才有。

## 不能說
- 還沒查為什麼只有部分日子出現這個彈窗（遊戲端出現條件未知）。
- 還沒開 10-05／10-20 的截圖確認當時是否同一個彈窗。
- 還沒判定 10-22 的兩段改動與此無關以外的任何因果（至少 12:40 那輪已是還原後版本，仍卡住）。

## 待裁示
- 是否新增處理此彈窗的步驟（例如點 `跳過增益效果選擇` 或 `不選擇`）；依 AGENT 規則 10，只能先另建 `XxxNew` 並存函式測試，需使用者許可。
- `RemoteRun_lock.txt`（10:44:46 建立）仍在；Ankulua log 最後在 09:51 仍在 Semaphore 等待。

## 其他
- 10-23 已把 Nikke.py 還原到 GetHeart state flow（10-21）版（拿掉 CloseRemoteChrome 迴圈上限與 InterceptionBOSS 當日鎖）；改前備份在 `D:\GameKnownGood\Nikke\pre-revert-2026-10-23\Nikke.py`。`common.py` 22 日未被改（9/28 以後無變動）。

## 2026-10-23 13:42 新函式 SimulationRoomQuickNew 單跑測試（NikkeSimRoomNewTest.sikuli）
### 事實
- 13:19 第一次啟動：OpenRemote wait fail，BackTitle 重複 RunCMD Fail（使用者當時在用電腦，遠端畫面不可用），未進入新函式，已手動結束行程與 lock。
- 13:42 第二次啟動（使用者說可以跑）：13:46:08 進 SimulationRoomQuickNew_Start → 13:46:20 unknown stage（recover 後）→ 13:46:52 detect Confirm → 13:48:22 `SimulationRoomQuickNew_Result True` → 13:49:26 Test_End、lock 已刪。全程約 2.5 分，無 `SkipBuff still shown`，Detail 無新截圖。
### 不能說
- 這一次沒有證據顯示「請選擇增益效果」彈窗出現過（沒有該彈窗的截圖／log），所以**不能說新函式已能處理彈窗**；只能說：該日、該狀態下新 state flow 走完一輪成功。
- 0 個 Failed 行不代表每步都驗過，未逐步看畫面。
### 待裁示
- 是否再跑幾輪等彈窗出現時驗證 SkipBuff 步驟；是否同意把 SimulationRoomQuick 換成 SimulationRoomQuickNew（需使用者許可）。
- 測試資料夾 NikkeSimRoomNewTest.sikuli 暫留，待上一項定案後刪除。

優先級：**高**（2026-10-26 使用者指定：對應的新函式已建好、尚未收尾）；函式：`SimulationRoomQuickNew*`

## 2026-10-23 使用者裁示：主流程改用 SimulationRoomQuickNew，觀察數日
- Nikke.py 主流程呼叫處（原 `SimulationRoomQuick()`，約 :1443）改為 `SimulationRoomQuickNew()`；舊函式 `SimulationRoomQuick` 保留不刪，可隨時改回。
- 觀察重點：每日 log 的 `SimulationRoomQuickNew_Result`、`SkipBuff still shown`、`BIOS update reset`、`_SimNewSkipBuffStuck` 截圖、`FinishBattle_WhileForceBreak` 是否仍出現。
- 測試資料夾 NikkeSimRoomNewTest.sikuli 仍留著，觀察期結束再刪。

## 2026-10-23 20:21 主流程第一次跑 SimulationRoomQuickNew：Result False（卡在 PickC）
### 事實
- 20:21:51 Start → 20:22:02 unknown stage（9 步 check 全不成立）→ recover（EnterArk＋點 1754626255897）→ 20:22:36 仍 unknown，從步驟 0 跑。
- 20:22:50 Start 點到 1722245109236；20:22:54 Pick5 找到 5 圖並點；20:22:57 PickC 找到 C 圖(1762249493677)並點；20:23:04 `PickC fail` → `Result False`。即：點完 C 後 5 秒內沒出現 `1749690751102.png`（快速）。
- 無截圖：新函式只在 SkipBuff 失敗時才 CapturePic，PickC 失敗沒留畫面，所以不知道當時畫面是什麼。
- 與 12:41 舊版失敗同一個點：當時也是 `1749690751102.png` wait Failed（截圖為增益效果彈窗）。
- Result False 之後 BackTitle 照原設計執行；Detail log 最後到 20:23:44 都是 BackTitle 的 Not Found。
### 不能說
- 不能說是增益效果彈窗：沒有 20:23 的截圖。
- 不能說是 5 秒太短：未驗證。
### 待裁示
- 在 Quick／PickC 等每個失敗路徑加 CapturePic，下次才有畫面證據（只動新函式）。

## 2026-10-23 新函式補失敗截圖（使用者同意）
- `SimulationRoomQuickNew*` 各步 `return exists(...)` 改成 `SimulationRoomQuickNewSeen(圖,秒數,步驟名)`：沒出現時 savelog `<步驟> fail` 並 CapturePic `HHMMSS_SimNew<步驟>Fail`；Start 的 BIOS 路徑也截圖 `_SimNewStartBIOS`。只動新函式，行為（回傳值、等待秒數）不變。
- 尚未實跑；下次主流程跑到時才有驗證。


## 2026-10-23 追加（/game-log-review nikke：主流程換成 SimulationRoomQuickNew 後的兩輪結果）
**事實**
- 19:34 run（主流程首輪用 New）：20:23:04 `PickC` 失敗回 False（當時無截圖）。20:23:45 scheduler log `Stop-GameScripts: killed 9 process(es), semaphore cleared`、20:23:47 `Scheduler paused` → 該 run 是被 Stop 結束的，不是自己掛掉；誰按的 Stop 本 log 看不出。20:37:39 `Scheduler resumed`，20:41:43 觸發 Nikke(16920) 之後在主 log 等 `RemoteRun_lock`，直到 22:53:49 又一次 `Stop-GameScripts killed 9`（22:51 scheduler 有 Nikke／PokeCard／Ankulua `screen unchanged for 7 ticks` 警告），22:54:27 重新觸發。等鎖約 2h12m，持有者未查。
- 22:54 run：`SimulationRoomQuickNew_Result True`（23:42:46～23:45:26），通過 SkipBuff，Detail 無 `_SimNew*Fail` 截圖、無 `SkipBuff still shown`、無 `FinishBattle_WhileForceBreak`。`Nikke_End 00:34:45`（本日唯一乾淨 End）。
- 失敗路徑截圖（`SimulationRoomQuickNewSeen`）是 20:23 之後才加，尚未被真實排程跑過。
**不能說**
- 「增益效果彈窗卡住」是否已被處理：22:54 run 沒有證據顯示彈窗出現過，True 只代表流程走完，**不能說已處理**。
- 20:23 PickC 失敗成因未判定（無截圖）。
- 等鎖 2h12m 的持有者與 22:51 三個腳本同時 `screen unchanged` 的成因未判定。
**待裁示**
- 觀察期要看幾天／幾次才決定舊 `SimulationRoomQuick` 去留與測試資料夾 `NikkeSimRoomNewTest.sikuli` 何時刪除。

## 2026-11-20 /game-fix --all 逐條複查（本條＝10-23 增益效果彈窗）
### 事實
- 樣板圖（打開確認）：`1749690867047.png`＝「跳過增益效果選擇」按鈕；`1749690839314.png`＝藍色「確認」；`1722242925650.png`＝「進入戰鬥」。SimNew 流程：Quick →（確認）→ Confirm 步驟的 check＝跳過鈕出現 → SkipBuff 點跳過、等跳過鈕消失（`detect_stage` 由後往前找第一個 check 成立的步驟，check＝該步驟的「完成後畫面」，`common.py:733`）。
- 主流程現況：`Nikke.py:2079` 舊 `SimulationRoomQuick()` 已是註解，只呼叫 `SimulationRoomQuickNew`。
- 本機＋NAS 10-24～11-20 逐日掃（Nikke 主 log）：舊函式特徵 `SimulationRoomQuick_Start`／`FinishBattle_WhileForceBreak` 只在 **10-24 21:45～22:02** 出現 1 次（之後 0）；`SimulationRoomQuickNew_Result True` 在 10-24～11-19 每個有跑的班次幾乎都出現（10-24 3、10-25 起每日 1～3，11-08 全日 0 True／5 False 屬另一症狀，見 `todo-simulationroomquicknew-result-false-then-backtitle-timeout-1104`）。
- **新函式的 `SkipBuff still shown` 出現過 1 次：2026-11-04 19:41:31**（19:40:21 Start → 19:40:35 `unknown stage` → recover（EnterArk＋點模擬室入口）→ 19:41:09 `detect Confirm` → 19:41:31 `SkipBuff still shown` → `Result False` → 19:56 ExitAPP）。截圖 `Detail\194131_SimNewSkipBuffS.png`（已複製到 `items/evidence/1104_194131_SimNewSkipBuffStuck.png`）：仍是「請選擇增益效果 1/3」彈窗（LV.2、5/8、選項 R 治癒噴霧彈藥／R 衝擊引流器／SR 衝擊引流器），「跳過增益效果選擇」鈕仍在畫面。該段 log 沒有 `Failed: 1749690867047.png`，代表跳過鈕有被找到並點擊，但彈窗 11 秒內沒關。
- 同一個「增益效果彈窗」另有 10-23 兩次（舊函式無此步驟）、10-23 20:23 新函式 `PickC fail`（無截圖）。
### 不能說
- 不能說跳過點擊為什麼無效：沒有點擊當下或點擊後 1 秒的畫面；也不能說是彈窗動畫未完成、焦點、還是需二次確認——都沒證據。
- 11-04 那次是從「recover 後直接站在彈窗」進入（不是 Quick→確認→跳過 的正常路徑），這個差異與無效點擊是否相關，未證實。
- 不能把舊函式 10-23／10-24 的卡死直接等同於 11-04（舊函式沒有跳過步驟，成因不同）。
- 本條原症狀（流程沒有處理彈窗）在 10-24 後的排程輪沒再重現，但「沒再重現」≠「已修復」：11-04 那次說明彈窗路徑仍有未處理的情況。
### 待裁示
- **規則 10 違規（本函式內）**：`SimulationRoomQuickNewSkipBuff` 跳過鈕點完 11 秒不消失就 `return False`，`run_flow` 隨即 `Result False`、`BackTitle()`，本輪模擬室不再重試（11-04 即如此；11-20 早班 `Start fail` 同一出口）。依規則 10 應改成「復原後再試一次」。這會改變模擬室失敗後的流程與耗時（失敗後多一次完整重試、BackTitle 15 分鐘升級路徑不變），**是使用者要裁示的修法取捨**，依規則 12 留到收尾集中問。
- 彈窗點擊無效的成因：先不加診斷碼（稀有，約 1／45 班次，現有 10 秒截圖已留底）；若使用者要查，再加點擊後 1 秒的 `#DBG` 截圖。
### 本條處置
- 本輪沒改任何程式碼、沒跑實機（單跑拿不到「站在彈窗」的起點狀態；且不為此改動主流程）。
- 狀態：**保留未結**（原症狀由 SimNew 取代、但 11-04 殘留 1 次＋規則 10 修法待裁示）。

## 裁示結果（2026-11-21 /game-fix --all 階段 B）
- 問題：增益效果彈窗跳過鈕點完 11 秒沒消失就 `return False`（違反規則 10），要不要改成重試？
- 使用者原話：「這個跳過沒打被我當成是超頻模擬室重製的提醒，沒打我就會發現它重置了。有沒有符合規則又可以做到提醒的方法」
- 據此：不是單純改重試；需設計「符合規則 10（有復原重試、有終點升級）＋仍能讓使用者知道模擬室重置」的方案。方案與依據記在本 item 後續節，本輪處理。上方該項 `待裁示` 已裁示（方向）。

## 2026-11-21 /game-fix --all 階段 C：符合規則 10 又能提醒「模擬室重製」的方案
### 事實（回原始碼 Nikke.py:1099、1122、1150）
- 兩個不同出口：①`SimulationRoomQuickNewStart` 看到 `1774354692715.png`（BIOS update＝超頻模擬室重製）→ 印 `BIOS update reset`＋截圖 `_SimNewStartBIOS`、回 False；②`SimulationRoomQuickNewSkipBuff` 跳過鈕 11 秒沒消失 → `SkipBuff still shown` 回 False。
- 使用者的使用方式：該輪沒打，他看 log 就知道超頻模擬室重製了。這個「提醒」實際對應出口①（重製是客觀狀態，不是逾時）；出口②是逾時，與重製無關。
### 規劃
- 出口①（重製）：條件客觀上做不到，規則 10 例外，**可放棄**，但要能一眼認出：新增專用標籤 `SimulationRoomQuickNew RESET_REMINDER`（沿用現有截圖）。不重試。
- 出口②（逾時）：違規，改為「復原後重試一次」：`SkipBuff` 失敗 → `SimulationRoomQuickNewRecover()` → 重跑 FLOW 一次；仍失敗才 `Result False` → `BackTitle()`（既有 15 分鐘升級→ExitAPP→重開）。擬最多重試 1 次。lock 佔用最壞增加約 1 次完整流程（約 2～3 分）加 BackTitle 既有上限（15 分）。
### 不能說
- 重試路徑要「站在彈窗且點跳過無效」才會走到（約 1/45 班次），單跑拿不到，live 驗證只能等自然事件；本輪只能驗正常路徑沒被改壞。
### 待裁示
- 是否照上述修改（動 `SimulationRoomQuickNew`，主流程在用）。是否要主動通知管道（同 interceptionboss item）。

## 2026-12-04 /game-fix 階段 C：逾時出口加重試包裝
- 新增 `SimulationRoomQuickRetryNew()`：`SimulationRoomQuickNew()` 回 False 就印 `SimulationRoomQuickNew_retry` 後再跑一次（SkipBuff 逾時＝復原後再試一次，規則 10）。BIOS 重置出口維持現行自動確認＋`BIOS update reset` 記錄。
- 重試分支只能等自然事件（歷史 11-20、11-27、12-01 各一次 Result False）。

## 2026-12-04 包裝接入
- 單跑（11:01～11:23 那次）：`SimulationRoomQuickRetryNew` 第一次 `Result True`、未走重試。
- 單跑後已接進主流程（`SimulationRoomQuickNew()` 呼叫改為 `SimulationRoomQuickRetryNew()`），編譯通過；接線後未再整段重跑。重試分支仍只能等自然事件。

## 2026-12-08 晉升
- 12-04～12-08 連續 5 個排程日 `Result True`。
- 晉升（規則 11）2026-12-08：舊函式刪除、`New` 正名、log 字串跟著去掉 `New`；編譯通過，正名後尚未排程實跑。備份 `D:\GameKnownGood\Nikke\2026-12-08_1210`。
- item 保留：重試分支仍未在自然事件看到。

## 2026-12-12 /game-fix --all 查證
12-05～12-12 無 Result False／WhileForceBreak；重試分支仍未在自然事件出現。
