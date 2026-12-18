# TODO — friend_click() 效率差：10-07 量測與選項 A–D（A 已改碼未實跑驗證；B/C/D 與 F1 待裁示）（2026-10-08）

使用者 2026-10-08 反映：「friend_click() 的效率超級差／需要改進」。以下先記錄量測事實，再記錄選項與目前的處置狀態。

## 量測事實（10-07 全日 detail log，腳本重算）

輸入：`Ankulua\0AutoLog\Detail\PokeCard_2026-10-07_Log.txt`（27546 行，md5 `0c29d1e539e619ffe6164577935c8b80`）。腳本與輸出：[classify_friendclick_ticks.py](../../../../../plans/pokecard-friendclick-check-region-scope/evidence/classify_friendclick_ticks.py)、[baseline_1007_classify.txt](../../../../../plans/pokecard-friendclick-check-region-scope/evidence/baseline_1007_classify.txt)。輸出逐字如下（tick＝從一行 `accountN run. ####` 到下一行任一帳號的 run；欄位定義見 Contract O4）：

```
account1 friend_click ticks=32 zero_click_nonnav=0 zero_secs=0 zero_sig=0 nav_ticks=4 productive_ticks=28 overlap_q_ticks=0 overlap_q_zero=0 overlap_q_nav=0 overlap_q_productive=0
account2 friend_click ticks=61 zero_click_nonnav=27 zero_secs=855 zero_sig=27 nav_ticks=6 productive_ticks=28 overlap_q_ticks=29 overlap_q_zero=27 overlap_q_nav=2 overlap_q_productive=0
```

- account2 的 friend_click tick 共 61 個，其中「零點擊且無導航」27 個、合計 855 秒；account1 同口徑 0 個。
- 27 個零點擊 tick 全部符合同一個 log 型態（`current stage = ProcessFriendQueue`、無 `click_all` 行、有 `ProcessFriendQueue fail`、tick 長 31～33 秒），且全部落在 account1 位於佇列頁的重疊期間（`overlap_q_zero=27`）。
- 先前口頭量測的 851 秒是另一種切法；以腳本輸出 855 為準。

## 機制（程式碼＋log 對照；「account2 未在佇列頁」為推論）

`friend_click()` 的 FLOW 第 3 步 check 是 `common.pic_click("1780562428575.png", method="find_all", return_count=True) > 2`，沒有帶 `region`，是全螢幕搜尋；`_process_friend_queue` 內的 `click_all` 也沒帶 `region`。account1 在佇列頁時，account1 視窗的按鈕就能讓 account2 的 check 成立 → `detect_stage` 回傳 idx=2 → 跳過導航、直接跑 `_process_friend_queue`，在 `region.exists("1780562135525.png", 30)` 空等 30 秒後 `ProcessFriendQueue fail`，該 tick 零點擊。

證據強度：log 型態（30 秒 exists 失敗＋fail）支持；直接畫面證據只有 `Detail\095308_1780562135525.p.png`（account2 視窗在首頁，單一時間點）。「account2 當時確實不在佇列頁」沒有逐 tick 的畫面證據。

## 選項

| 選項 | 內容 | 狀態 |
|---|---|---|
| A | check 與 `click_all` 補 `region=region`，讓判斷與點擊只看自己帳號的視窗 | 使用者 2026-10-08 裁示「先做 A」；已改碼（見下），**尚未經真實 run 驗證** |
| B | `click_all` 內雙重 `sleep(delay)` | 未做，待裁示 |
| C | 導航的 90 秒 `find` 等待，以及「他人的收藏」點擊後沒有跳轉的情形 | 未做，待裁示 |
| D | `fc_dragged_total > 40` 的結束條件 | 未做，待裁示 |

## 選項 A 的處置

- Contract：[plans/pokecard-friendclick-check-region-scope](../../../../../plans/pokecard-friendclick-check-region-scope/pokecard-friendclick-check-region-scope.md)。QA 審核 5 輪（第 5 輪核准）。
- 改動：`PokeCard.py` 兩行補 `region=region`＋一行指標註解（共 5 個 diff 行）。遊戲 repo 不 commit——`friend_click()` 重寫版是使用者未 commit 的 WIP，改動無法單獨乾淨 commit。
- 驗證狀態：靜態驗證（O1 盤點、O2 diff／還原測試／語法）見 Contract Evidence；O4（真實 run 驗證）維持 RED，待下一次 PokeCard 排程 run 兩帳號同時在 friend_click 階段才能判定。

## 待裁示

- **F1**：`_process_friend_queue` 內的 `dragDrop(Pattern("1780562135525.png").targetOffset(...), ...)` 是不帶 region 的全域搜尋，同屬跨視窗類問題，超出選項 A 範圍，defer。
- 選項 B、C、D 是否做。
- `FRIEND_CLICK_TIMEOUT` 與 `reboot_count>3` 的去留（原本就在待裁示，本次未碰）。

## F2：修後 BackTitle 暴露增加（需留意）

修後 account2 在 account1 佇列期間所有 check 皆 False → idx=-1 → `unknown stage` → `BackTitle(acc)` recover → 從步驟 0 導航（與 10-07 10:16:06–10:16:16 的真實 log 一致）。`BackTitle` 不新增觸發條件，只是 account2 在此路徑被呼叫的次數增加。升級到 `RebootRemote()` 需三者同時成立：account2 視窗內無 HOME 標記、距 `status_time` 超過 `BACKTITLE_TIMEOUT`（15 分鐘）、`RunningCheck()` 失敗。新 run 的 log 若出現 `WhileForceBreak_Reboot`／`RebootRemote`，須通知使用者並如實記錄（AGENT.md P4）。

## 2026-10-09 觀察：首個載入新檔的 run（O4 仍 RED，單次樣本）

- 輸入：`Ankulua\0AutoLog\Detail\PokeCard_2026-10-09_Log.txt`（4074 行、md5 `ddccab03d2e0e30823f118756f83e257`），run 15:23:51–17:00:18，`GREEN LIGHT complete run`。這是 `PokeCard.py` 20:56 補 `region=region`（10-08）之後的第一個 run（10-08 的 14:00–20:08 run 在修改前啟動）。輸出存於 Contract 的 `evidence/O4_observation_1009.txt`（同一支 `classify_friendclick_ticks.py`、同口徑）。
- 數據（與 10-07 baseline 對照）：

| account2 | 10-07 baseline | 10-09 |
|---|---|---|
| friend_click ticks | 61 | 16 |
| 零點擊且無導航（zero） | 27 | 0 |
| zero_secs | 855 | 0 |
| nav_ticks | 6 | 2 |
| productive_ticks | 28 | 14 |
| overlap_q_ticks | 29 | 12 |
| overlap_q_zero | 27 | 0 |
| overlap_q_nav | 2 | 0 |
| overlap_q_productive | 0 | 12 |

- 事實：10-09 account2 在 account1 位於佇列頁的 12 個 tick 全部有點擊（productive），零點擊 tick 為 0；account1 同口徑 zero=0。
- **未達 Contract O4 條件**：O4 要求 `overlap_q_nav≥1`（account2 走自己的導航路徑被觀察到），10-09 為 0。也就是說「account1 在佇列頁、account2 check 為 False、改走導航」這條新路徑**沒有被這個 run 行使過**，12 個重疊 tick 都是 account2 自己也在佇列頁。零點擊症狀未出現，不能歸因於這次改動——單次 run、兩帳號進度恰好同步也能得到同樣結果。**O4 維持 RED，不寫已修復。**
- 另記（分開事實，不連成因果）：10-09 run 無 `Exception`、無 `RebootRemote`／`WhileForceBreak`，P4 通知義務（F2 accept 條件）無事件；friend_click 階段 `unknown stage` 17 次，全 run 81 次／BackTitle 行 29 次。10-07 全日為 145 次／59 行，但 10-07 含多輪且未切 friend_click 階段，**尚未建立同階段基準**，不判斷 F2「BackTitle 暴露增加」是否發生。
- 下一步（待排程 run，不另做動作）：繼續用同一支腳本累積 run；O4 要的是 `overlap_q_nav≥1` 且 zero 為 0 的 run。

## 2026-10-10 觀察：第 2 個載入新檔的 run（O4 仍 RED，累計 2 個 run）

- 輸入：`Detail\PokeCard_2026-10-10_Log.txt`（5927 行、md5 `28acd8f4ee3fb0ffbf07670b9b57e6a7`），run 15:02:11–17:27:07（friend_click 階段約 16:36–17:13），`GREEN LIGHT complete run`。輸出存 `evidence/O4_observation_1010.txt`。
- account2：`ticks=16 zero_click_nonnav=0 zero_secs=0 zero_sig=0 nav_ticks=2 productive_ticks=14 overlap_q_ticks=11 overlap_q_zero=0 overlap_q_nav=0 overlap_q_productive=11`；account1：`ticks=17 zero=0 nav_ticks=3 productive_ticks=14`。
- 與 10-09 同型：零點擊 tick 為 0，但 `overlap_q_nav=0`（11 個重疊 tick 全部 account2 自己也在佇列頁，productive）。**Contract 的 `overlap_q_nav≥1` 仍未滿足**；累計兩個 run 都沒行使到修改要處理的路徑，O4 維持 RED，不歸因。
- friend_click 階段 `unknown stage` 25 次、BackTitle 行 10 次（10-09 為 17／—）；兩個 run 各一個樣本，仍無 10-07 同階段基準，F2 不下結論。
- 本 run 出現 3 次 `WhileForceBreak_Reboot`（F2 的通知義務）：全部在 `RunSelfPVP` 階段（15:17:56、15:24:11、15:51:16），早於 friend_click、由「MuMu商店分頁蓋住遊戲視窗」引發，**與本次 `PokeCard.py` 修改無關的階段**，記錄見 [todo-mumu-store-window-covers-account2-startup-reboot.md](todo-mumu-store-window-covers-account2-startup-reboot.md) 的 2026-10-10 段。friend_click 階段本身沒有 `WhileForceBreak`／`RebootRemote`。

## 2026-10-12 觀察：第 3 個 run（O4 仍未達判準，純記錄）

- 輸入：`Detail\PokeCard_2026-10-11_Log.txt`（md5 `0b4353f5b84b2e479403442f88f03ed0`，內含 10-12 run 11:23:18–13:28:57）；輸出存 Contract `plans/pokecard-friendclick-check-region-scope/evidence/O4_observation_1012.txt`。
- account2：`ticks=15 zero_click_nonnav=0 overlap_q_ticks=9 overlap_q_nav=0 overlap_q_productive=9`；account1：`ticks=17 zero_click_nonnav=0 overlap_q_ticks=0`。與 10-10 同型：零點擊 tick 為 0，但 `overlap_q_nav=0`，O4 的 `overlap_q_nav` 條件仍無法由此樣本滿足（O4 狀態維持 RED，此處不改 Contract）。

## 2026-10-12 觀察：第 4 個 run（14:56:55–17:06:08，O4 仍未達判準，純記錄）

- 輸入：`Detail\PokeCard_2026-10-12_Log.txt`（md5 `44f8d48deb55fb0cbe9bb824a2d58279`，6740 行）；輸出存 `plans/pokecard-friendclick-check-region-scope/evidence/O4_observation_1012_run2.txt`。
- account2：`ticks=17 zero_click_nonnav=0 overlap_q_ticks=14 overlap_q_nav=0 overlap_q_productive=14`；account1：`ticks=16 zero_click_nonnav=1 zero_secs=12 overlap_q_ticks=0`（account1 首次出現 1 個零點擊無導航 tick，12 秒；沒有逐 tick 檢視，不下結論）。累計 4 個 run，`overlap_q_nav` 條件仍無法由樣本滿足，O4 維持 RED，Contract 不改。

## 2026-10-17 補記
- 10-17 手動 run 的對戰後每日任務區段（friend_click 約 33 分／帳號、兩帳號 tick 輪流、`ProcessFriendQueue fail` 28 次／`run` 30 次、固定 `wait` 21 秒／chunk）整理在 [todo-run-segment-c-post-battle-daily-tasks-20261017.md](todo-run-segment-c-post-battle-daily-tasks-20261017.md)；總覽見 [todo-run-time-breakdown-20261017-overview.md](todo-run-time-breakdown-20261017-overview.md)。選項 A–D 的狀態沒有變。

## 2026-11-01 22:22–22:51 friend_click 時間（game-log-review pokecard）
### 事實
- 22:22:48 首次 `Status: friend_click`，22:51:48 account1 轉 `daily_get`、22:52:14 account2 仍在 `friend_click`；兩帳號約每 1 分鐘交替一次 `friend_click`（22:24:33、22:25:38、22:27:30、22:28:31…），合計約 29–30 分鐘，與 11-01 17:24 那輪（約 35 分鐘）同量級。
### 不能說
- 沒逐項拆這 30 分鐘各步耗時；不能說跟 10-08 的選項 A–D 有關。
### 待裁示
- 無新增。

## 2026-11-06 /game-log-review pokecard：11-06 08:30 那輪 selfPVP 階段耗時

### 事實
- selfPVP 階段 08:30→09:17 共 47 分鐘；其中約 29 分鐘為 `ProcessFriendQueue` 輪詢（friend_click 階段）。
- DRv2（daily_reward v2）兩帳號 `total_claims=0`；**沒有**畫面或後續確認顯示實際領到，不能當成「已收取」。
- 之後 `Reboot.bat` 09:17:07→09:22:33（約 5 分鐘），09:22:37 `CloseRemote fail`（原因未查，與 10-19～10-22 同款記錄見 STATE）。

### 不能說
- 不能說 29 分鐘慢的原因；不能說 `total_claims=0` 是「沒東西可領」還是「沒領到」。
- 這輪稍後 `battle_end` 卡住（見 [runpool-limit-battle-end-stall](todo-runpool-limit-battle-end-stall-after-energy-out-20261106.md)）是獨立症狀，無已證因果。

### 待裁示
- 無（沿用本 item 既有待裁示）。


### 2026-11-08 /game-log-review 追加：11-08 那輪
- 事實：這輪 SelfPVP 階段 `friend_click` 從約 19:21:56 到約 19:54，約 30 分鐘（以 `Status: friend_click` 行首尾推算，未逐行確認中間是否被 Reboot 打斷）。RunPoolNew 階段能量用完之後的 `friend_click` 較短：account1 21:37:25 → 21:40:12 前換到 `daily_get`（約 3 分鐘）；account2 21:49:17 → 21:53:35 前後換到 `daily_get`（約 4 分鐘）。
- 不能說：兩個階段耗時差異的原因（SelfPVP 階段是兩帳號交錯、RunPoolNew 是並行版，是否相關沒證據）；不能說 30 分鐘是「慢」還是這個階段的正常值。
- 待裁示：無新增。

## 裁示結果(2026-11-10,/game-fix --all pokecard)
- 使用者選「這輪不處理 (Recommended)」→ 標為「效率類、之後再說」並移出本輪;不改程式碼;待裁示標為已裁示(延後)。


> 2026-11-24 使用者裁示每專案效率 item 統整成一個：本檔併入主 item `todo-longterm-total-runtime-reduction.md`，時間記錄與結案成效記在主 item；本檔內容保留作證據。

## 2026-12-01 資料點（`/game-log-review pokecard`，11-30 遊戲日；只記錄，不改程式碼）
### 事實
- 11-30 輪 friend_click：18:13:31（首次 `Status: friend_click`）→ 18:55:44（轉 `daily_get`），約 **42.2 分**；基線 28–37 分、11-27／11-28／11-29 三輪為 34.6／33／36 分。這是目前記錄中偏高的一次。
- 該區間 log 內可見的行（只計入現象，沒有逐行核對與耗時的關係）：`DismissWin10EolNew click remind later`、`BackTitle ad found` ×3、`BackTitle generic: back key (miss x4)`、多筆 `unknown stage`。
- 同一天稍晚帳號 1 因包裹復原重啟後，friend_click 又重做一次（約 19:18–19:21，約 3 分），不併入上面的 42.2 分。
- 11-30 整輪 START→COMPLETE 約 125 分，低於基線 p25（129），但接近。
### 不能說
- 不能說 42.2 分是上述任何一行造成的：只知道它們出現在同一時間窗；沒有量每一行各花多少秒。
- 不能說這是新的常態：n=1；前三輪都在基線內。
- 不能說與同日包裹失敗、`1794220000003` wait-Failed 有關：互相獨立的事件，沒有證據相連。
### 待裁示
- 無（累積樣本）。判準：下一次 friend_click 超過 37 分時，再把該窗內每個 `BackTitle`／`unknown stage` 的時間戳排出來量各占多少秒。

## 2026-12-02 資料點（`/game-log-review pokecard`；只記錄與提構想，沒改程式碼）
### 事實
- 12-02 輪 friend_click 18:46:28→19:24:05，約 37.6 分（超過上一段訂的 37 分判準，照判準量如下）。
- 該窗內 4 次 90 秒 `find` 空等（合計 360 秒）：18:47:09→18:48:39（a2，點 `1780562075422` 社群後等 `1780840242900`）、18:48:51→18:50:21（a2，同）、18:50:44→18:52:14（a2，點 `1780562096236` 他人的收藏後等 `1780562135525`）、18:53:01→18:54:31（a1，社群）。
- 截圖 `Detail\184839_1780840242900.p.png`、`185021_1780840242900.p.png`、`185214_1780562135525.p.png`、`185431_1780840242900.p.png`：90 秒後該帳號仍停在送出點擊的那一頁（前兩張與第四張是首頁，第三張是社群頁、「他人的收藏」還在）。
- `unknown stage`→復原共 5 段合計 90 秒（18:46:31 37 s 含廣告、18:48:46 4 s、18:50:28 4 s、18:52:19 41 s 含廣告、18:55:02 4 s）。19:22:36／19:23:00／19:23:49 的 `BackTitle ad found` 在這幾段之外。
- 空等之後的重試走得通：換另一帳號的回合 → 回來 `unknown stage` → `BackTitle` → 重點同一顆（例：18:50:33 點 → 18:50:36 找到）。
- 跨日（friend_click 分鐘／≥85 秒空檔次數／秒數／`BackTitle ad found`）：11-26 34.0／1／90／2；11-27 32.2／1／90／3；11-28 34.3／2／181／4；11-29 33.9／2／180／1；11-30 42.2／4／361／4；12-02 37.6／4／360／5。
- 12 個 log 日（11-20～11-30 NAS `Detail`＋12-02；含主窗外的重做）：社群點擊後找到 65 次、失敗 20 次，成功延遲 1–17 秒；他人的收藏點擊後找到 64 次、失敗 21 次，成功延遲 3–13 秒；失敗一律 90–91 秒。17 秒到 90 秒之間沒有任何一次成功。41 次失敗 × 90 秒 ≈ 61.5 分。

| 日 | 社群 成功/失敗/最長成功秒 | 他人的收藏 成功/失敗/最長成功秒 |
|---|---|---|
| 11-20 | 4/1/4 | 4/2/6 |
| 11-21 | 4/1/13 | 4/1/5 |
| 11-22 | 6/1/5 | 5/3/5 |
| 11-23 | 8/3/6 | 8/1/5 |
| 11-24 | 19/2/17 | 19/7/13 |
| 11-25 | 2/1/2 | 2/0/5 |
| 11-26 | 3/1/11 | 3/0/5 |
| 11-27 | 4/1/4 | 4/1/6 |
| 11-28 | 3/2/9 | 3/0/4 |
| 11-29 | 4/1/4 | 4/2/6 |
| 11-30 | 4/3/11 | 4/1/5 |
| 12-02 | 4/3/4 | 4/3/9 |

### 不能說
- 點擊為什麼沒作用：未查明。兩張樣板圖看起來都落在按鈕上，不能說是隨機點位點偏。
- 不能說 friend_click 超過基線全由空等造成。
- 90 秒當初怎麼定的：在 `plans/`、本專案文件裡沒找到出處。

### 點擊那一步查到哪裡（原因未查明，暫不改等待值）
- `common.pic_click` 沒指定 `method` 時走 `exist`：在命中範圍內隨機取一點點擊，`Found` 只寫在 `Detail` log。
- 18:47:09 a2 的點擊：前 5 秒的 `Detail\184704_BTbackpost.png`，a2 視窗還在載入（轉圈）。
- 18:53:01 a1 的點擊：前 6 秒的 `Detail\185255_BTbackpost.png`，a1 視窗首頁已畫完。
- 兩次點擊當下都沒有截圖，不能判定點擊送出時的畫面狀態。
- 下一步（要修走 `/game-fix`）：先看點擊那一步，讓點擊在前期就成功（使用者 2026-11-23，`requirements-raw.md:540`）。

## 2026-12-03 資料點（`/game-log-review pokecard`；只記錄，沒改程式碼）
### 事實
- 12-03 輪 friend_click 15:46:40→`daily_get` 16:22:11，約 35.5 分（基線 28–37 分內）。
- ≥85 秒空檔 2 次（合計 180 秒）：15:47:15→15:48:45、15:49:26→15:50:56，兩次都是點 `1780562075422`（社群）後 `Not Found 1780840242900`。該窗 `BackTitle ad found` 3 次。
- 跨日（分鐘／空檔次數／秒數／`BackTitle ad found`）接上：12-03 35.5／2／180／3。
- `ProcessFriendQueue fail` 28（12-02 30）、`EnterFriendListEntry fail` 2（15:48:47、15:50:58；12-02 3）。
### 不能說
- 點擊為什麼沒作用：仍未查明。

## simply-check 紀錄
- 2026-12-02 構想（`sec=90` 改 `sec=30`）：`simply-1 | no | evidence: todo-friendclick-slow-efficiency-measurement.md:169-175；PokeCard.py:1106-1115；10-23 原話逐字見 memory feedback_never_cut_delay_wait_sleep_for_speed.md:10，相近記錄見 gf2/items/todo-longterm-speedup-total-runtime.md:154；~/.claude/commands/initiative.md「在前期把流程做對」段；references/patterns-and-methods.md 方法論 3（09-17 原話）；requirements-raw.md:540 | deviation: 「sec=90 改成 sec=30」的 30 這個門檻指不出使用者原話或 SPEC 章節。10-23 原話只是有條件允許縮短（要確定不出錯），沒給數值；「同一行點擊本來就用 30」是程式碼慣例，成功最長 17 秒是量測資料，兩者都不是出處。另外，用調短 timeout 當修法，與之後記入 /initiative 的使用者要求相反（不要在等待時間和 timeout 上繞著處理，要在前期讓步驟更精準）。item 自己也寫「點擊為什麼沒作用：未查明」，所以這個改值可以刪掉，改成一句「點擊失效原因未查，暫不改等待值」的註記，或先查點擊那一步。`
- 2026-12-03 修正：改值構想已刪除，換成上面「原因未查明，暫不改等待值」的註記。

## 2026-12-05 資料點（到底偵測接入後第一個排程輪）
- friend_click 到 `daily_get`：account1 約 20.6 分、account2 約 22.2 分；11-24～12-04 為 30.5～42.2 分。省下來自拖曳次數減少，細節見 `done-friendclick-detect-list-end-20261204.md`。只有一個樣本；點擊失效問題與此無關、仍未查明。
