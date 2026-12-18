# TODO — 投降流程後 `battle_end` 空轉13分鐘，畫面實際上對戰仍在進行（2026-10-02發現）

## 現況

10-02 RunSelfPVP 第4勝→第5勝之間花了約35分鐘（17:05:12 → 17:40:41），其中 account2 在 `battle_end` 狀態空轉了約13分鐘：

```
17:08:55–17:10:26  battle self BattleSurrender 反覆（兩帳號交錯），中間 17:10:12 Failed: 1778133489782.png、17:10:18 BattleResult surrender not found
17:10:31  BattleResult surrender
17:10:54  Battle close / BattleResult: lose
17:10:58–17:23:55  Status: battle_end / account2 battle end ×88次輪詢（每8-10秒）
17:23:55  BattleReturn timeout BackTitle
17:24:06  Status: home（account2 home 反覆）
17:25:50  BattleResult surrender   ← 又一次
17:26:38  Battle defeated → BattleResult: lose
17:27:00–17:29:16  BattleReturn PassClick thanks ×多次、BackTitle ad found
```

## 截圖證據（已開檔核對）

- `171012_1778133489782.p.png`（17:10:12，投降動作失敗當下）：兩帳號都在對戰中，Time Limit 76，一個「你是先攻」、一個「你是後攻」——此時剛開局，還在投降重試階段。
- `172406_BackTitle_timeo.png`（17:24:06，`BattleReturn timeout BackTitle` 觸發當下）：**兩個視窗仍在對戰中**——左邊顯示「結束回合」按鈕、右邊顯示「對手正在操作……」、回合時鐘 13:51/13:33。也就是說 17:10:54 log 寫的 `Battle close`/`BattleResult: lose` 與 `battle_end` 狀態之後，遊戲內的對戰其實**還在進行**，空轉13分鐘期間畫面是一場進行中的對戰，不是結算畫面。

## 待查證（尚未確認，不是結論）

1. 17:10:31 的 `BattleResult surrender` 與 17:10:54 的 `Battle close` 為何沒有真的結束這場對戰——是投降確認點擊沒生效、還是點到別的東西（17:10:18 `surrender not found`、17:10:12 `Failed: 1778133489782.png` 是相鄰的失敗訊號，但沒有直接證據說明它們與後續空轉的因果）。
2. `battle_end` 狀態的判定依據是什麼——為何對戰畫面仍在時會被判為 `battle_end`（可能是 BattleResult 旗標被設定後狀態機就不再回頭核對畫面）。需要讀 `handle_battle_end` 與 `BattleReturn` 的程式碼。
3. 這是單次樣本（10-02 第一次觀察到），不確定與 [todo-selfpvp-win-holo-reveal-not-recognized.md](todo-selfpvp-win-holo-reveal-not-recognized.md)（卡在勝利畫面）是不是同一族——畫面不同（那個是勝利+稀有卡展示，這個是對戰進行中），依方法論5不合併。

## 影響

這輪 RunSelfPVP 總長約2小時13分（16:28→18:41），這段空轉+後續 home 循環佔 17:10→17:30 約20分鐘；第5勝最終在 17:40:41 達成。

## 待裁示

純記錄，未修復。需要讀 `BattleReturn`/`handle_battle_end` 程式碼並核對 `1778133489782.png` 是什麼，才能判斷是精準度還是流程問題（方法論3，不預設是 timeout）。

## 2026-10-07 重演（累計2次，使用者 17:13 反映「運作很卡／對戰沒有走投降的流程」）

主 log（15:19:38 起那輪 `RunSelfPVP(5)`）：

```
17:04:49  battle self start
17:04:50–17:06:07  battle self BattleSurrender ×11，每次 detail 都是 Not Found 1778133451268.png → "BattleResult fail, battle not found"（capture 170450–170606_battle_not_foun.png ×11）
17:06:14  battle self BattleSurrender → Found 1778133451268 → wait Found 1778133489782 → Found P(1778138448632) → 17:06:20 "BattleResult surrender"
17:06:20–17:06:41  region.exists(1778060669371.png, 20) 20 秒沒等到結算畫面（Not Found 17:06:42）
17:06:44  Found 1778061107345.png → "Battle close" → "BattleResult: lose"（account2 轉 battle_end）
17:06:48 起  account2 "battle end" 每約 8–10 秒一輪，至 17:17 仍在；account1 "battle self wait another BattleSurrender" 同步空轉
```

截圖證據（已開檔核對）：
- `170450_battle_not_foun.png`（17:04:51）、`170606_battle_not_foun.png`（17:06:07）：前者兩邊都是「正在尋找對戰對手……」，後者左邊灰屏載入、右邊 VS 轉場。也就是前 11 次投降失敗發生在開戰後的配對/載入轉場期間（約 80 秒），不是投降鈕辨識問題；這段是否該算失敗重試，本次不下結論。
- 現場螢幕 17:13:30、17:16:20（scratchpad `screen_1007_1714.png`、`now_b.png`）：兩個視窗**都是進行中的對戰**——一邊有「結束回合」鈕、Time Limit 倒數，另一邊「對手正在操作……」。17:06:44 記錄的 `lose` 之後遊戲內對戰並沒有結束，與 10-02 的 `172406_BackTitle_timeo.png` 同型態。

程式碼對照（PokeCard.py，只讀，未改）：
- `BattleResult()` 末段：`pic_click("1778061107345.png")` 命中就印 `Battle close` 並設 `win="lose"`，沒有再核對對戰是否真的結束；`handle_battle()` 收到 `lose` 就轉 `STATUS_BATTLE_END`。
- `handle_battle_end()` 只呼叫 `BattleReturn()`（`PassClick` + 找 `1779454087100.png`／`1780300945077.png` 回大廳標記），不會再投降，所以 account2 在進行中的對戰裡不會再走投降。
- 狀態轉 `battle_end` 時沒有重設 `status_time`，`Battle_Return_TIMEOUT`（15 分鐘）從 17:04:49 開戰起算 → 預期 17:19:49 觸發 `BattleReturn timeout BackTitle`（10-02 那次 17:08:55 起算 → 17:23:55 觸發，一致）。這是程式碼推算，等實際發生才算驗證。

待查證仍同上；新增一點：`1778061107345.png` 是什麼畫面的按鈕、為何在投降確認後 20 秒內沒出現 defeated 畫面就能被它命中，尚未開圖核對（方法論3：先確認是精準度問題還是流程問題，不預設加 timeout）。同一時間窗的其他症狀（15:19→15:58 啟動階段 `RunCMD Fail` ×4、`EnterGame fail`、retry）另行記錄，不併入本項。

## 2026-10-07 根因查證與修改（工作區已改，未 commit）

使用者裁示：「account2 已被判定輸掉、不再有投降選項／這邊應該要修改邏輯／讓他偵測到失敗再退出／而不是點完投降沒確認就退出」。

**開圖核對**：`1778061107345.png` 是圓形「X」關閉鈕（通用關閉鈕，`PassClick` 也用它），不是結算畫面；`1778060669371.png` 是「戰敗……」橫幅；`1778138448632.png` 是紅字「投降」確認鈕。→ 前文待查證的「`1778061107345.png` 是什麼」已解：`BattleResult()` 末段 `Battle close` 分支是點掉對戰中的某個選單／對話框的 X，卻無條件 `win = "lose"`。

**跨日 log 核對**（本機 10-06～10-07 + NAS 09-30～10-05，共 8 份主 log，10-05 無 `Battle close`）：每份有 `Battle close` 的日子各 1 次。
- 投降之後出現（10-01 15:32:03、10-02 17:10:54、10-03 16:33:13、10-04 15:22:49、10-07 17:06:44）：**5 次，每一次之後都被 `BattleReturn timeout BackTitle` 拉走**（10-01 15:44:57、10-02 17:23:55、10-03 16:42:16、10-04 15:32:11；10-07 該輪於 17:19:53 停止，未見該行），空轉約 9–13 分鐘。所以本 item 累計實為 **5 次**（原記 2 次）。其中 10-04 那次沒有 `BattleResult surrender` 行（投降確認根本沒成功）。
- 非投降路徑（09-30 19:34:44、10-06 11:24:43）：出現在 `BattleResult battle start` 之後、`target` 非 self_pvp（win_target 20）的一般對戰，約 6–7 秒就 `Finish`。→ X 這條在非 self_pvp 有另一種用途，不能全域移除。
- 同日投降真的生效時都走 `Battle defeated`（10-01～10-04 各 5–6 次），表示戰敗橫幅可被辨識，不是精準度問題（方法論 3）。

**修改**（`PokeCard.py` `BattleResult()` 末段，+3 −1 行，沒新增函式、沒動常數）：X 仍會被點（讓選單關閉，下個 tick 的 `BattleSurrender` 才能重新點選單），但 `win = "lose"` 只在 `acc["target"] != "self_pvp"` 時設。self_pvp 因此只在 `戰敗`／`平手`／`勝利` 畫面被偵測到才轉 `STATUS_BATTLE_END`；否則維持 `STATUS_BATTLE`，由 `handle_battle` 重新 `BattleSurrender`，最長受 `BATTLE_FORCE_TIMEOUT`（30 分鐘）→ `STATUS_HOME` 約束。

**離線驗證**（Jython stub，真實 `BattleResult`／`handle_battle`，只 stub 影像比對，兩帳號各跑一次；腳本在本 session scratchpad `harness_close.py`）：修改後 14 組全 PASS（self_pvp 只有 X → 不設結果、維持 BATTLE 且每 tick 重投降；戰敗／平手／勝利 ± X 照常；pool/limit/random 只有 X → 仍 `lose`；30 分鐘出口仍 → HOME）。同一組測試對修改前備份 FAIL 8 項（B1、H1、H2＝本次要修的行為；B5＝self_pvp 同畫面有「勝利」又有 X 時，舊版會被 X 覆寫成 `lose`，新版維持 `win`，兩者都進 `BATTLE_END`，差別只在 log）。

**未驗證／限制**：
- 沒有實跑：現場那輪 17:19:53 已停止（無 `PokeCard_End`、semaphore 已釋放，誰停的未知），下一輪 RunSelfPVP 遇到同型態才算驗證。
- 「X 到底關掉了什麼」（投降確認後 20 秒內沒出現戰敗畫面，畫面上有 X 的是哪個視窗）仍沒有直接畫面證據；程式碼只是不再把它當結束訊號。若投降鈕在選單內被擋住，重試會反覆失敗直到 30 分鐘出口，這是已知的上限，不是新增缺陷。
- 前 11 次 `battle not found`（配對／載入轉場期間）屬另一現象，本次不處理。
- 註解指標暫指向本 item；若要走正式 Contract（`/project-run`），需把註解改指 `plans/<name>`。
- 未 commit、未 push。工作區 PokeCard.py 仍含使用者既有 WIP，commit 需 HEAD 快照隔離（方法論 6）。

## 2026-10-07 修改後的實跑觀察（RunSelfPVP 18:20:39 起那輪，截至 19:32 進行中）

- 第 1 場（18:56:56 開戰）：`BattleResult surrender` 18:58:35 → `Battle win` 18:59:11（1/5）→ `Battle defeated` 18:59:18 → `Finish` 18:59:57／19:01:03。走正常戰敗畫面路徑，沒有 `Battle close`。
- 第 2 場（19:22:19 開戰）：`BattleResult surrender` 19:23:45 → `Battle win` 19:24:20（2/5）→ `Battle defeated` 19:24:28 → `Finish` 19:25:05／19:25:42。同樣走正常路徑，沒有 `Battle close`。
- 第 3 場 19:29:32 開戰，19:30:50 出現 `BattleResult surrender not found`（開戰後 1 分多，尚在載入轉場期間的既有現象，見上文「前 11 次 battle not found」）；本記錄當下結果未出。
- 結論：到目前為止，異常的 `Battle close` 分支**還沒在修改後的版本出現過**，所以這次修改**尚未被實跑驗證**，不能寫「已修復」。仍待：下次出現 `Battle close` 時，確認其後是否繼續 `battle self BattleSurrender`、並在 ≤30 分鐘由 `battle timeout -> STATUS_HOME` 或戰敗畫面收尾。
- 未 commit、未 push（同上節）。

## 2026-10-07 20:03 起 FLOW 版本的觀察（`/game-log-review`）

- 20:03:11 重啟後（`BattleSurrender` 已改 FLOW、`BattleResult` 末段 `Battle close` 只在非 self_pvp 設 `lose`）：本日 run B、run C 合計 0 次 `Battle close`。因此 `Battle close` 分支在修改後版本**仍沒被實跑碰到**，「尚未實跑驗證」這條不變。
- 對戰結束仍走 `Battle defeated`／`Battle win`（3 場，3/5→5/5）。
- 另見 [todo-selfpvp-surrender-menu-left-open-stall.md](todo-selfpvp-surrender-menu-left-open-stall.md) 的 FLOW 實跑觀察。


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。


## 已搬至（2026-12-05 領域規則掃描）

- agent/PROJECT.md §7

## 2026-12-15 /game-fix --all pokecard（依 11-10 裁示：查原始碼與 10-30 以後 log）
- `BattleResult surrender not found` 最後 11-02。最後發生日 11-02。
- 沒有近期發生證據 → 本輪只記最後發生日，不新增機制。
