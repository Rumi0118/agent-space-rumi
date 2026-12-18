# 永遠持續改進：縮短每日一輪「從開始到結束」的總時間（一輪一輪改進）

> 建立：2026-11-16。使用者原話：「幫我記錄一個新的 item 做長期任務，不輕易完成，一輪一輪不斷做改進　主要目標是加快流程，減少從開始到結束花費的總時間　可以先把上面調查的結果都存到這個 item 當作參考資料」。

## 這個 item 的性質（先讀這段）

- **永遠持續改進；每次 `/game-fix --all`、`/game-log-review` 都必須推進一輪**（量測→找→記錄），沒推進就是漏做，不得歸為「等待中」或「無可修項目」。「不結案」只代表檔名不改 `done-`，不代表可以不做。
- **長期滾動任務，不是一次性修復。** 檔名維持 `todo-`，**不得**改成 `done-`、不得移到 archive、不得在 STATE.md 標完成，**除非使用者明確說可以收掉**（使用者要求「不輕易完成」）。某一輪改完只在下面「輪次紀錄」append 一節，item 本身繼續開著。
- 主目標：減少一輪從 `PokeCard start` 到 `GREEN LIGHT complete run` 的總分鐘數。
- 為什麼重要（事實）：PokeCard 這一輪持有 `RemoteRun_lock.txt` 整段時間，Ankulua／GF2／Nikke 都排在鎖後面（SKL 的 `common.Semaphore(..., "wait")` 無逾時）。所以整支腳本的時長，不只是每日任務那幾段，決定其他腳本被擋多久。

## 每一輪的做法（固定程序）

1. **量**：用 `items/evidence-total-runtime-baseline-20261116/parse_runs.ps1` 重跑，取最近的完整 run，與基線同口徑比較（只比 `full_run`）。
2. **找**：找出本輪可省的最大一塊（先看各段中位數與離散度，再回 log／截圖查那段到底在等什麼；沒證據不編因果）。
3. **提案**：寫進下面「輪次紀錄」該輪的 `待裁示`；需要改使用者程式碼、縮短等待、碰共用 `common.py`／scheduler 的，先問使用者。
4. **改**：走 game-fix 流程（known-good 快照 → 單跑到實跑成功 → 6A → ExitAPP → 拔測試碼 → 寫回記錄）。
5. **驗**：改動生效後，至少累積到下一次完整 run 的實測數字再寫「前後對照」；單次樣本只記「單次」，不寫「有效」。
6. **記**：結果 append 到「輪次紀錄」。這個 item 本身不改狀態。

## 護欄（每輪都要守）

- game-fix 規則 10：**逾時只能重試，不能跳過／放棄**。縮短總時間不得以「跳過沒做完的步驟」達成。
- 縮短任何等待時間，必須先有證據顯示該操作縮短後仍然安全（memory：「縮短等待要有證據」）；不盲目砍 `wait`／`sleep`。
- 最小幅度；不新增 fallback；沒有許可不改使用者的程式碼（規則 6）；沒有 live 看到成功不說「已修復」（規則 7）。
- 比較要同口徑：只拿 `full_run` 互比；中途被 Stop 或換日截斷的 run 不算。
- 效率改動不得拿「能不能完整收完兩帳號每日任務」換速度（專案目標是收完每日任務）。

## 指標定義（暫定，待使用者確認，見最下「待裁示」）

- 主要指標：`PokeCard start` → `GREEN LIGHT complete run` 的分鐘數（完整 run：分支 `daily_reward NOT done` → `RunSelfPVP(5)` → `RunPoolNew(limit,50)` → CloseRemote）。
- 次要指標：各階段分鐘數。階段切點取 log 中**該 run 第一次出現**的標記：
  - `start→fc`：`PokeCard start` → `Status: friend_click`（含 EnterGame 與 selfPVP 5 勝）
  - `friend_click`：`Status: friend_click` → `Status: daily_get`
  - `daily_get`：→ `Status: daily_reward`
  - `daily_reward`：→ `Status: mail_receive`
  - `mail_receive`：→ `RunSelfPVP COMPLETE`
  - `pool50`：`RunSelfPVP COMPLETE` → `GREEN LIGHT complete run`
- 跨午夜的時間差加 24 小時；run 歸在**開始日期**的 log 檔。

## 基線（2026-11-16 取樣；證據：`items/evidence-total-runtime-baseline-20261116/`）

資料來源：NAS 封存 log＋本機 `0AutoLog`，2026-10-20 起所有 `PokeCard start`。`full_run`＝分支 `SelfPVP+Pool50`、有 `RunSelfPVP COMPLETE` 與 `GREEN LIGHT complete run`、且該 run 內看到 `win count: 5/5`。n=20。單位：分鐘。

| 階段 | min | p25 | 中位數 | p75 | max |
|---|---|---|---|---|---|
| start→fc（EnterGame＋selfPVP 5 勝） | 34 | 42 | 50 | 61 | 105 |
| friend_click | 28 | 30 | 33 | 34 | 37 |
| daily_get | 1 | 2 | 2 | 3 | 3 |
| daily_reward | 3 | 3 | 5 | 8 | 10 |
| mail_receive | 2 | 6 | 10 | 16 | 47 |
| selfPVP 合計（start→COMPLETE） | 80 | 84 | 111 | 115 | 167 |
| pool50（RunPoolNew limit,50） | 2 | 15 | 47 | 96 | 190 |
| **總時間** | 82 | 129 | **153** | 210 | 301 |

（放寬成「任何有完成的 SelfPVP+Pool50 run」n=21：各階段中位數幾乎相同，pool50 54、總時間 153。）

逐筆（`full_run`，分鐘；欄＝start→fc／friend_click／daily_get／daily_reward／mail_receive／pool50／總時間）：

| run 開始 | start→fc | fc | dg | dr | mr | pool50 | 總 | 結束 |
|---|---|---|---|---|---|---|---|---|
| 10-20 15:12 | 42 | 30 | 3 | 4 | 5 | 45 | 129 | 17:21 |
| 10-21 17:32 | 34 | 37 | 2 | 3 | 5 | 129 | 210 | 21:02 |
| 10-22 14:13 | 47 | 33 | 3 | 4 | 8 | 47 | 142 | 16:35 |
| 10-23 16:14 | 48 | 28 | 3 | 5 | 19 | 96 | 198 | 19:32 |
| 10-24 15:58 | 45 | 28 | 3 | 3 | 5 | 68 | 153 | 18:31 |
| 10-25 15:40 | 60 | 33 | 3 | 4 | 7 | 15 | 121 | 17:42 |
| 10-26 14:37 | 36 | 32 | 3 | 3 | 16 | 15 | 106 | 16:23 |
| 10-27 14:08 | 38 | 30 | 3 | 5 | 6 | 15 | 98 | 15:46 |
| 10-28 14:41 | 68 | 29 | 3 | 5 | 6 | 24 | 135 | 16:56 |
| 11-02 14:52 | 61 | 33 | 2 | 9 | 10 | 54 | 169 | 17:41 |
| 11-04 23:04 | 50 | 35 | 3 | 5 | 20 | 155 | 268 | 03:32 |
| 11-05 16:14 | 105 | 36 | 2 | 10 | 14 | 93 | 260 | 20:34 |
| 11-07 15:06 | 93 | 35 | 2 | 7 | 14 | 122 | 273 | 19:39 |
| 11-08 18:25 | 56 | 33 | 2 | 10 | 14 | 108 | 223 | 22:09 |
| 11-09 15:40 | 73 | 33 | 2 | 9 | 16 | 70 | 204 | 19:04 |
| 11-10 08:31 | 72 | 33 | 1 | 3 | 2 | 190 | 301 | 13:32 |
| 11-11 16:09 | 50 | 34 | 3 | 5 | 20 | 42 | 153 | 18:42 |
| 11-12 14:33 | 50 | 34 | 2 | 9 | 47 | 7 | 148 | 17:01 |
| 11-13 23:55 | 35 | 34 | 2 | 3 | 6 | 2 | 82 | 01:17 |
| 11-15 15:27 | 58 | 33 | 2 | 8 | 42 | 2 | 145 | 17:52 |

## 事實（2026-11-16）

- 固定成本：`friend_click` 各 run 都是 28–37 分（中位 33、四分位距 4 分），變動很小；它是單一階段裡最穩定、也最長的固定塊。
- 變動最大的是 `pool50`（2–190 分，中位 47，四分位距 81 分）。20 筆的分佈：≤15 分 6 筆（2、2、7、15、15、15）、24–70 分 7 筆、≥93 分 7 筆；是寬分散，不是兩群。
- `start→fc`（EnterGame＋selfPVP 5 勝）34–105 分，中位 50。
- 10 月（10-20～10-28，n=9）與 11 月（11-02～11-15，n=11）中位數對照（描述用，兩段樣本都小）：

  | 階段 | 10 月 | 11 月 |
  |---|---|---|
  | start→fc | 45 | 58 |
  | daily_reward | 4 | 8 |
  | mail_receive | 6 | 14 |
  | pool50 | 45 | 70 |
  | 總時間 | 135 | 204 |

- `mail_receive` 期間 log 重複出現 `unknown stage` 屬正常（一般 run 10–32 行；11-12 為 71 行）。
- `mail_receive` 兩次極端值：11-12 的 47 分、11-15 的 42 分（11-12 有 3 次逾時重試，見 `todo-mail-receive-unswipeable-promo-pack.md`；11-15 沒有逐次對照）。
- 取樣口徑：只計完成的 run，被 Stop／換日／中途結束的 run 不在內，所以真實平均可能比上表更慢（存活者偏差）。同日有多個 `PokeCard start` 的情況很常見（手動與排程混合、測試單跑），已以 `full_run` 條件過濾。
- 進行中的 11-16 run（15:22:03 開始；17:32 取樣時未結束）：start→fc 59、friend_click 35、daily_get 2、daily_reward 8，`RunSelfPVP COMPLETE` 尚未出現。mail_receive 內有兩次復原重試（規則 10 的新行為）：account1 17:20:25 `mail_receive timeout -> recover and retry`（之後 `ExitAPP`、17:21:11 重新開、`EnterGame OPEN 136s`，17:23:27 回到 mail_receive）；account2 17:30:40 `mail_receive pack screen -> recover and retry`，17:31:08 `ExitAPP`、17:31:54 重新開。這輪結果以最終 log 為準，不在此預填。

## 不能說

- **不能說** `pool50` 為什麼分散：沒查過各 run 的 pool50 內容（勝場數、體力用盡時點、`Enter_battle FAIL` 次數、是否有 `RunPoolNew` 戰鬥結束停滯）。「體力是否已空」「對手／匹配等待」「戰鬥本身時長」哪個主導，都沒有證據。
- **不能說** `pool50` 時間是遊戲本身決定（戰鬥時長）還是腳本等待造成（逾時、空轉、`BackTitle` 重進）：沒拆解。
- **不能說** 11 月比 10 月慢的原因：只有描述性中位數，兩段樣本都小（9 與 11），也沒對照期間的程式碼與遊戲改版。不要推到單一改動。
- **不能說** `friend_click` 33 分是下限：沒查它內部每個動作的等待，也沒看它是等遊戲還是等腳本。有一個既有 item `todo-friendclick-slow-efficiency-measurement.md` 在量這件事，不併案。
- **不能說** 11-12／11-15 的 `mail_receive` 42–47 分是卡住還是正常：11-12 有逾時重試證據，11-15 沒逐次看過。
- **不能說** 這份統計代表所有每日任務窗口：存活者偏差（只算完成的）；11-16 的換日強制結束（`CheckDayChanged`）**沒有 live 驗證**，之後被它終止的 run 不會出現在 `full_run`，要另列。
- **不能說** 現在的總時間「已經最佳」或「還有很大空間」：沒有任何改動的前後對照。

## 候選方向（未驗證，不是決定；每項要有證據才能進入某一輪）

1. `pool50` 離散度：先拆解 2–190 分各 run 內部（每場時長、場數、體力用盡時點、停滯與逾時）。與既有 item `todo-runpool-limit-battle-end-stall-after-energy-out-20261106.md` 有交集，先查證再決定是否併入。
2. `start→fc`（34–105 分）：拆 EnterGame 與 selfPVP 5 勝各占多少；`todo-entergame-account2-first-launch-no-window-12min.md`、`todo-selfpvp-surrender-battle-end-stall-13min.md`、`done-selfpvp-private-room-newui-20261029.md` 是既有相關症狀。
3. `friend_click` 固定 33 分：看內部等待，見 `todo-friendclick-slow-efficiency-measurement.md`。
4. `mail_receive` 離群值（42–47 分）與包裹畫面：見 `todo-mail-receive-unswipeable-promo-pack.md`；規則 10 之後逾時改成重試，每次重試帶 `ExitAPP`＋`EnterGame`，11-16 account1 那次從逾時到回到 mail_receive 約 3 分（17:20:25→17:23:27；只有這一筆量到），這是新增的時間成本（11-16 run 已出現兩次）。
5. 所有「已知等待」的盤點：把腳本內每個 `sleep`／`wait`／逾時值列表，標明有沒有證據可縮（只列表，不改）。

## 輪次紀錄（append only；每輪一節，不改寫舊節）

### 第 0 輪：建立基線（2026-11-16）

- 做了什麼：寫 `parse_runs.ps1`（唯讀，ASCII-only），取 NAS＋本機 log，2026-10-20 起所有 `PokeCard start`，輸出 `runs_20261020_20261116.csv` 與 `parse_runs_output.txt`；統計見上方基線表。
- 沒改任何程式碼。沒有「前後對照」可言，這輪只是量。
- 結果：基線 `full_run` 中位總時間 153 分（p25 129、p75 210）；最大的固定塊是 `friend_click`（中位 33）與 `start→fc`（中位 50）；變動最大的是 `pool50`。

（第 1 輪起往下追加）

## 待裁示

- 指標：`pool50`（打牌池）算不算「要縮短的總時間」？選項：①算（總時間＝start→GREEN LIGHT，整輪）；②只算每日任務到 `RunSelfPVP COMPLETE`（start→COMPLETE，中位 111）。這決定第 1 輪先看哪一段。暫以①為主指標、②為次要指標，等使用者確認。
- 第 1 輪先攻哪個方向（候選 1～5）：建議先做**候選 1（pool50 拆解，只量不改）**，因為它變動最大又完全沒有證據；使用者要先看別的方向就以使用者為準。

## 相關檔案

- 證據：`items/evidence-total-runtime-baseline-20261116/`（`parse_runs.ps1`、`runs_20261020_20261116.csv`、`parse_runs_output.txt`）
- 相關 item：[[todo-friendclick-slow-efficiency-measurement]]、[[todo-mail-receive-unswipeable-promo-pack]]、[[todo-entergame-account2-first-launch-no-window-12min]]、[[todo-runpool-limit-battle-end-stall-after-energy-out-20261106]]、[[todo-selfpvp-surrender-battle-end-stall-13min]]、[[done-selfpvp-private-room-newui-20261029]]、[[done-date-changed-popup-ok-not-handled-20261116]]

## 裁示結果（2026-11-16，`/game-fix --all` 階段 B）

- 題目：「每日四項做完後的 50 勝（pool50，中位數約 47 分鐘，是最大的一段）」要不要算進縮短目標。
- 使用者選擇：**算進去，第一輪只量測 pool50 細項**（建議選項）。
- 據此：第一輪不改任何腳本行為，只在不新增動作的前提下把 pool50 內各步驟（進入限時對戰／選隊／戰鬥／等待／回首頁等）的耗時用既有 log 量出來，找出最值得縮的一段，結果記在本 item；缺資料時才用 `#DBG` 計時，且用完拿掉。
- 備註：pool50 只有「有限時活動」的日子才會跑 limit（見 `todo-personalenterlimit-crd-gone-runpool.md` 2026-11-16 裁示結果）；無活動日 pool50 會很短，量測時要分開統計。

## 2026-11-17 資料點（`/game-log-review pokecard`，第 0 輪續；只量不改）
### 事實
- 11-17 run：`PokeCard start.` 15:00:57 → `GREEN LIGHT complete run` 17:26:07，約 **145 分**（本輪完成 run 中接近基準中位 153 分）。
- 這輪的可歸因耗時（只列事實）：find_games 逾時 → `Reboot.bat` 重開約 **5.5 分**（15:16:42～15:22:11）；mail_receive 包裹畫面卡住 → `RecoverAndRetry` 整條重做約 **18 分**（17:07:48～17:23:09，見 [promo-pack](todo-mail-receive-unswipeable-promo-pack.md)）；`RunPoolNew` 因沒有限時活動只花 **2 分 38 秒**（基準 pool50 中位 47～70 分是有活動日的數字）。
- 11-13、11-15、11-16、11-17 `RunPoolNew` 都是沒有活動的短出口，所以這 4 天的總時間不含 pool50 的長尾，**不能和有活動日（11-07～11-12）直接比較**。
- 11-17 排程觸發時間是 15:00:41，不是 14:00 換日後立刻跑（scheduler 同時段 14:03～14:48 每 5 分鐘在觸發 Ankulua）。
### 不能說
- 不能說 15:00 才開跑的原因（排程器的啟動時段規則、鎖被佔用、還是前一個專案排隊）：沒查 game-scheduler 規則，只有 log 事實；這會影響「開始到結束」的定義，要不要列為指標外的等待時間，見下。
- 不能說 145 分是「改善」：沒有活動日少掉 pool50，沒有可比基準；11-16 換日強制結束（`CheckDayChanged`）仍未 live 驗證。
### 待裁示
- 無新增（第 1 輪方向沿用 11-16 裁示：先量 pool50 細項；需有活動日才能量，目前 4 天沒有）。

### 補充（2026-11-17 深夜，`/game-fix --all pokecard` 階段 C，唯讀查證）：11-17 為何 15:00:41 才開跑
- 事實：`game-scheduler.ps1:2` 註解「PokeCard 僅手動觸發」；全檔只有 :69（bat 路徑）與 :545（托盤選單「立即執行 PokeCard」）會呼叫 `Invoke-Bat "PokeCard"`，`Invoke-Tick` 內沒有 PokeCard 分支。`game-scheduler_2026-11-17_Log.txt`：`[15:00:41] Triggered PokeCard (PID=18088)` 落在 14:58:40 與 15:03:41 兩個 tick 之間，不是 tick 內觸發。
- 結論（中等把握）：這輪是人手觸發，開始時間取決於何時按下，不是排程延遲；不能把 14:00～15:00 算成「腳本等待」。計算「開始到結束」總時間時，起點應以 `PokeCard start.` 為準。
- 不能說：按下者是誰、為何選 15:00（只有 log 事實）；觸發秒數剛好 :41 與 tick 秒數相同，原因未查，不影響上述判斷。
- 待裁示：無。

## 2026-11-18 資料點（`/game-log-review pokecard`，第 0 輪續；只量不改）
### 事實
- 11-18 run：`PokeCard start.` 14:43:36 → `GREEN LIGHT complete run` 17:18:18，約 **155 分**（基準中位 153）。手動觸發（`game-scheduler_2026-11-18_Log.txt` 14:43:13 兩個 tick 之間；沿用 11-17 的判斷，未另查觸發者）。
- 這輪可歸因耗時（只列事實，各自獨立）：
  - 14:55–15:13：MuMu 商店分頁蓋住 account1，階梯無效 → `find_games TIMEOUT` 14:59:31 → `Reboot.bat` → 15:04:59 EnterGame → account1 約 15:13 恢復，約 **18 分**（見 [mumu-store](todo-mumu-store-window-covers-account2-startup-reboot.md)）。
  - 16:51:44／17:00:44 起包裹畫面 `recover and retry`，到 17:04:59 續跑，約 **13 分**（見 [promo-pack](todo-mail-receive-unswipeable-promo-pack.md)，連續第 2 日；11-17 約 18 分）。
  - 重開機後登入：`EnterGame OPEN` 159 秒與 155 秒（兩帳號各約 2.5 分，登入段本身，不含重開機）。
  - `RunPoolNew`：有限時活動（17:16:09 `limit event found`）但 17:16:42 RED LIGHT 即結束，到 COMPLETE 17:18:18，約 2 分；與 11-17 一樣**不含 pool50 長尾**，不能與 11-07～11-12 比較。
- 與基準比：兩個「事故」合計約 31 分（18＋13）落在 155 分之內；沒有事故的日子（扣掉這兩段）無法直接推算，因為 11-17、11-18 都沒有 pool50 長尾。
### 不能說
- 不能說 155 分「與基準一致」代表沒有改善空間：兩個事故吃掉約 31 分、同時少了 pool50，兩者方向相反，不能相抵。
- 不能說 31 分是上限：商店分頁／包裹畫面各只有 1～2 個樣本。
### 待裁示
- 無新增（沿用 11-16：第 1 輪先量 pool50 細項，仍缺有活動且 pool50 正常跑完的日子；11-18 有活動但 RED LIGHT 提早結束，未取得 pool50 樣本）。

## 使用者指示（2026-11-22，來自 /game-fix 規則審查）
- 事實：使用者原話：「像每日次數用完這個應該要加偵測 讓他偵測到沒有次數就不跑了 這個是減少時間消耗的 item 要做的事情」。
- 範圍：本 item 的候選項目——偵測「當日次數已用完」並直接不跑該功能，避免空轉耗時。尚未實作、尚未量測效益。
- 不能說：不能說已有這類偵測；實作前須先確認各功能「次數用完」畫面的證據。
- 待裁示：無。

## 第 1 輪：只量測，不改程式碼（2026-11-22，`/game-fix --all pokecard` 事後補做）

### 事實
- 補做原因：本輪收尾總表漏列本 item，使用者追問後才做；原因記錄見 `game-fix/items/todo-all-mode-skipped-efficiency-longterm-item-20261122.md`。
- 量測：`items/evidence-total-runtime-baseline-20261116/parse_runs.ps1 -From 2026-11-13`，`full_run`（含 `win count: 5/5`）n=9（11-13～11-22），單位分鐘。
  - 總時間：中位 142，範圍 82–155（基線 n=20 中位 153）。
  - `start→friend_click`：中位 58，範圍 35–76（基線中位 50）。
  - `friend_click`：33–35，中位 35（基線中位 33，仍是固定塊）。
  - `daily_get` 中位 2；`daily_reward` 中位 7。
  - `mail_receive`：中位 33，範圍 6–58（基線中位 10）。
  - `pool50`：2–5（這 9 筆都沒有限時活動日，沒有長尾樣本；仍無法拆解 pool50 細項）。
- 11-22 一輪（15:30:37–18:02:07，152 分）：`mail_receive` 58 分。17:02:07 起兩帳號各輪詢約 27 次 `unknown stage`，第一次 `timeout -> recover and retry` 在 17:13:06；之後兩帳號重試、`MailPackSwipeNew` 記 `pack text still=1`、`pack screen -> recover and retry`、`home timeout`，`Status: friend_click` 在 17:46:12。與既有 item [promo-pack](todo-mail-receive-unswipeable-promo-pack.md) 同一階段，沒有逐段對照，未確認同一原因。

### 不能說
- 不能說有任何效率改善：沒有改過行為，這是量測。
- 不能說 `mail_receive` 中位 10→33 是包裹畫面造成：基線與本次的取樣天數不同、沒有逐日對照。
- 不能說 `pool50` 不是大塊：這 9 筆沒有活動日，只代表無活動日很短。
- 不能說「次數用完偵測」有任何效益：尚未實作、尚未量測（使用者 11-22 指示仍待做）。

### 待裁示
- 無（沿用 11-16 裁示；第 2 輪方向以本輪量到的 `mail_receive`、`start→friend_click` 兩段哪個先查，留待下輪 `--all` 依證據決定）。

## 第 2 輪：查 `mail_receive` 變慢的停滯畫面，只量測、不改程式碼（2026-11-22，`/game-fix --all pokecard`）

### 事實
- 動機：第 1 輪量到 `mail_receive` 中位 33 分（基線 10）、11-22 單輪 58 分，是目前最大的可查變動段。
- 逐日 `mail_receive timeout` 次數（解析 `PokeCard_<日期>_Log.txt`，本機＋NAS；11-11～11-22 共 12 天都有 log）：11-11 2、11-12 3、11-13 0、11-14 0、11-15 2、11-16 2、11-17 0、11-18 0、11-19 1、11-20 1、11-21 2、11-22 3。**12 天中 8 天至少 1 次**；`SECONDARY_TIMEOUT = 14*60`（`PokeCard.py:124`），一次逾時就是最多 14 分鐘空轉。
- 這 12 天每天都有 `MRStuck` 截圖。逐張打開看到的停滯畫面有四種：
  1. 包裹「橫向滑動來開封」畫面（最常見）：促銷包裹 11-12（`162051_account1MRStuck`、`164255_account2MRStuck`，PROMO-A／B）、11-18（`165144_account1MRStuck`）、11-19（account1 PROMO-C）、11-20、11-22（`172231_account2PKPre1`）；**一般包裹（右上角標 C1／B3）11-11（`175541_account2MRStuck`，兩帳號都在 C1 包裹）、11-15（`171856_account2MRStuck`，兩帳號都在 B3 包裹）、11-17（`170748_account1MRStuck`，兩帳號都在 B3 包裹）**。
  2. ▶▶「長按」卡片展示畫面：11-19（`155105_account2MRStuck`，卡片「代歐奇希斯」＋▶▶，account1 同時在 PROMO-C 包裹畫面）、11-20（`182610_account2MRStuck`）、11-21（NAS `Record\Detail\170127_account1MRStuck.png`，account1 卡片「好啦魷」＋右下 ▶▶ 鈕，account2 在首頁）。
  3. 禮物盒清單空白、「領取」灰掉：11-22 account2，17:02:18／17:03:11／17:04:04 三次 `MRDbgPo` 都是同一畫面，直到 17:13:06 的 14 分鐘逾時復原才解開；復原後 17:22 才出現促銷包裹畫面。
  4. 兩帳號都在首頁（`MRStuck` 時刻）：11-16（`171617_account2MRStuck`）、11-22 17:13（`171306_account2MRStuck`）。另 11-22 17:38:51 `173851_account1MRStuck`：account1 是 Pokémon Pocket 標題畫面（「點擊畫面開始遊戲」）、account2 視窗全白，推測剛被 BackTitle 重啟，未證實。
- 11-22 17:02–17:13 約每 24–27 秒一次的 `unknown stage`：看 `common.py:733-775`，`run_flow` 所有 FLOW check 都不符時印 `unknown stage` 並呼叫 `recover()`（這裡是 `BackTitle(acc)`），再重新偵測。這是無法進入禮物盒時的正常迴圈，不是新的錯誤；耗時來自 14 分鐘才會逾時。
- `MailRevealDismissNew`（11-21 接入）11-22 live：account1 17:55–17:58 共 `try 1..5`，`still=0`，隨後 `mail_receive` 收完（共 18 筆 `try` log）。這是它第一次 live 確認，計數規則見 STATE.md 晉升追蹤。
- `MailPackSwipeNew` 11-19 起每天都有 `try`（7／7／4／14 筆），但 11-22 17:22:31–17:23:15 account2 仍是 `pack text still=1`，之後 `pack screen -> recover and retry`（17:27:04）。

### 不能說
- 不能說空白禮物盒清單的成因：沒有 log／畫面能分辨是遊戲端沒渲染、網路慢、還是腳本點擊時機。每天的 `MRStuck` 我至少各開了一張（11-11、11-12、11-15、11-16、11-17、11-18、11-19、11-20、11-21、11-22；11-13、11-14 沒有 `MRStuck`），空白清單只在 11-22 一天出現，頻率 1／10 天，樣本太少不能當結論。
- 不能說每天只卡一種：同一天兩帳號、或同一帳號不同時間可能不同畫面，我每天只看了一到兩張。
- 不能說「縮短逾時就會變快」：規則 10 要求逾時出口是復原重試而非跳過，縮短觸發時間改的是等待時間，要先有「該畫面等多久仍無法自己恢復」的證據（11-22 空白清單持續至少 11 分鐘，單一樣本）。
- 不能說任何效率已改善：本輪沒有改行為。
- 不能說「次數用完偵測」有證據：全部 `MRStuck`／`Detail` 截圖與這 12 天 log 都沒有看到「當日次數已用完」畫面。

### 候選方向（未驗證，不是決定）
- **主因候選（有證據支持）：包裹滑動開封畫面**。逐日看過的 `MRStuck` 截圖裡，10 天中有 8 天（11-11、11-12、11-15、11-17、11-18、11-19、11-20、11-22）出現包裹滑動畫面（含一般包裹 C1／B3 與促銷包裹）；11-16 是兩帳號首頁、11-21 是 ▶▶ 卡片展示。`MailPackSwipeNew` 11-19 起接入，是現有對策；11-19 有 1 成功／1 失敗，11-22 account2 仍 `pack text still=1` 後走 `pack screen -> recover and retry`。與既有 item [promo-pack](todo-mail-receive-unswipeable-promo-pack.md) 同一機制，下一步在該 item 查 `MailPackSwipeNew` 失敗時的畫面（缺的證據：失敗時畫面與樣板 `mail_pack_swipe_text.png` 的比對情況、一般包裹與促銷包裹的成功率差異）。
- 次要候選（只有 11-22 一天樣本）：「空白禮物盒清單持續不渲染」另寫 `XxxNew`，偵測到禮物盒開著但清單空且 `全部領取` 灰時，比 14 分鐘更早走既有復原（`BackTitle`）；出口仍是復原重試、不跳過（規則 10）。先補「頻率、一般等多久自己恢復」的證據才實作；進正式腳本前必須 live 單跑最終版（規則 6、7），之後走規則 11。

### 待裁示
- 無（沿用 11-16 裁示；是否動手實作候選方向，待下輪證據補齊後在 `--all` 階段 B 問）。

### 第 2 輪更正（2026-11-23 /game-log-review）：空白禮物盒清單已拆出獨立 item
- 上面「不能說」第一條寫的頻率「1／10 天」已過期：11-23 兩個帳號又各出現一次 14 分鐘逾時（account2 17:37:55→17:51:46、account1 約 17:42→17:56:07，`MRDbgPo` 截圖 `173806`／`174226`／`174345` 皆為空白清單、「領取」灰）。已知出現日＝11-22、11-23 連續兩天。
- 依規則 3（一個症狀一個 item）拆出 [todo-mail-receive-blank-gift-box-list-grey-claim-20261123.md](todo-mail-receive-blank-gift-box-list-grey-claim-20261123.md)；上面「次要候選」改在那邊追，本 item 只留指標，不再重複記事實。

### 第 2 輪補充（2026-11-23）：「次數用完」偵測的證據查證（只查證、未改程式碼）
- 事實：`PokeCard.py` `BattleResult`（:558–561）已有「體力用完」偵測：樣板 `1778146795009.png`（similar 0.90）命中 → log `BattleResult energy use out`、`win_count=99`、`win="useout"`，讓 `RunPool` 以「已打滿」結束，不再空轉。log 出現紀錄：11-12 兩次（NAS `PokeCard_2026-11-12_Log.txt`）；11-13～11-22 共 10 個有 log 的日子 0 次（11-21、11-22 本機 log 也是 0）。STATE.md :255 另記過 11-06 account2 `energy out 正常 Finish 99/50`。
- 對照：[runpool-limit-battle-end-stall](todo-runpool-limit-battle-end-stall-after-energy-out-20261106.md) 是體力用完「之後」停在 `battle_end` 的問題，與偵測本身是兩件事，不合併。
- 不能說：不能說使用者 11-22 說的「每日次數用完」就是這一個畫面——原話沒有指名是哪個功能（`RunPool` 限時活動體力、`RunSelfPVP` 每日勝場 `daily_win_count`、每日領取的「已兌換」等都可能）；不能說這個偵測省了多少時間（沒量過）；不能說其他功能有「次數用完」畫面（12 天 `MRStuck`／`Detail` 截圖都沒看到）。
- 候選方向（未實作）：先確認使用者指的是哪個功能；`RunPool` 限時活動已有偵測，缺口只可能是「開打前就知道今天已打滿」而不是「打完才偵測」。需要先量「已打滿的日子，進入戰鬥畫面前花了多久」才知道有沒有值得省的時間。
- 待裁示：「每日次數用完」指哪一個功能（走結尾 AskUserQuestion 單題問，附本節查證與建議）。

### 第 2 輪裁示與查證結果（2026-11-23，結尾 AskUserQuestion 單題）
- 使用者裁示（11-23）：「每日次數用完」指的是**限時活動體力**（選「限時活動體力（Recommended）」）。
- 事實（NAS `PokeCard_2026-11-12_Log.txt`，唯一一次體力用完的日子）：`RunPoolNew START target=limit win_target=50` 16:54:32；限時活動 FLOW 兩段：16:55:22–16:55:59、16:58:32–17:01:15（log 該段沒標帳號，只有 16:58:08 標 account1 enter）；兩帳號進戰鬥各一次，`BattleResult energy use out` 17:01:17／17:01:20，`WIN TARGET REACHED 99/50` 17:01:31／17:01:32，`RunPoolNew COMPLETE` 17:01:36。即**限時活動池從開始到偵測到體力用完共約 6 分 45 秒，偵測到後立刻收尾**，沒有繼續重複打。
- 事實：「恢復」鈕樣板（`1778146795009.png`）是進戰鬥之後才出現的畫面；要看到它，仍須先走完「進個人 → 活動按鈕 → 轉盤選目標 → 對戰」這一串，預先偵測沒有比這更早的畫面可用。
- 不能說：不能說開打前偵測能省多少時間——要省，必須在比「對戰按鈕之後」更早的畫面看得到體力是否為 0，目前 12 天截圖與 log 都沒有這種畫面。不能說這個偵測「沒有用」：它在 11-12 確實讓池在 7 分鐘內收尾，而不是照 `win_target=50` 硬打。
- 判斷（我的）：使用者要的「偵測到沒有次數就不跑了」**已經存在**，11-12 live 驗證過；沒有證據支持再加一層開打前偵測，故本輪不改程式碼。
- 待裁示：無。再看到體力用完的日子時，量「進池到 `energy use out`」是否仍約 7 分鐘；若遠大於此再找更早的畫面。

## 2026-11-24 基線：SelfPVP 五場所需時間（使用者要求存檔，供日後比對效率改善）
- 使用者原話（2026-11-24）：「有一個改善效率的 item　先把這些存進去　方便以後比對有沒有做到效率改善」。起因是使用者問「selfPVP 那五場會需要多少時間」。
- 本節只存事實，不是改善方案；日後任何縮短總時間的改動，用同一方法重量，與下表比。

### 量測方法（日後重量要照同一做法）
- 資料來源：`PokeCard_<日期>_Log.txt`（本機 0AutoLog 為 11-22 起；更早的在 NAS `\<NAS-IP>\OldData\00 Old Game Log\Record\`）。
- 起點＝`RunSelfPVP START win_target=5` 那行時間。
- 五場完成＝兩個帳號各自出現 `Finish -> win count: 5/5` 的時間（表中寫「帳號2／帳號1」）。
- 全程結束＝`RunSelfPVP COMPLETE` 那行時間（含 5/5 之後的收尾：領信件、每日任務等）。
- 單位：分鐘，四捨五入。

### 逐日資料
| 日期 | START | 5/5 完成（帳號2／帳號1） | START→5/5 | `RunSelfPVP COMPLETE` | START→COMPLETE |
|---|---|---|---|---|---|
| 11-11 | 16:09:28 | 16:58:51 / 16:59:12 | 50 | 18:00:50 | 111 |
| 11-12 | 14:33:21 | 15:22:26 / 15:22:31 | 49 | 16:54:32 | 141 |
| 11-15 | 15:27:26 | 16:25:11 / 16:25:30 | 58 | 17:50:38 | 143 |
| 11-16 | 15:22:03 | 16:20:15 / 16:22:43 | 61 | 17:41:28 | 139 |
| 11-17 | 15:00:57 | 16:14:42 / 16:14:46 | 74 | 17:23:27 | 142 |
| 11-18 | 14:43:36 | 15:59:09 / 15:59:30 | 76 | 17:13:19 | 150 |
| 11-19 | 14:08:13 | 14:55:50 / 14:56:10 | 48 | 16:23:44 | 135 |
| 11-20 | 16:37:53 | 17:28:14 / 17:28:34 | 51 | 18:45:23 | 128 |
| 11-21 | 15:05:31 | 16:08:37 / 16:08:42 | 63 | 17:20:46 | 135 |
| 11-22 | 15:30:37 | 16:18:03 / 16:18:22 | 48 | 17:59:50 | 149 |
| 11-23 | 16:03:10 | 16:58:12 / 17:00:33 | 57 | 18:19:41 | 137 |
| 11-24 | 14:11:35 | 15:02:44 / 15:02:38 | 51 | （撰寫時尚未結束） | — |

- 統計（11-11～11-23，n=11，不含 11-24）：START→5/5 中位數約 57 分，範圍 48–76；START→COMPLETE 範圍 111–150（11-12 起 128–150）。
- 加上 11-24 後 START→5/5 為 51 分，仍在上述範圍內。
- 11-23 單場間隔：帳號2 的 Finish 時間 16:23:53（1/5）、16:32:12、16:40:22、16:48:17、16:58:07，約每場 8 分；第一場勝利約在 START 後 20 分。
- 排除的日子：11-13 有三次 START（16:26、22:39、23:55）與重啟，COMPLETE 在 01:15，不是單次完整量測（最後一次 START 23:55:08 → 5/5 00:29:44 為 35 分，只是片段）；11-14 沒有 5/5 也沒有 COMPLETE。

### 不能說
- 不能說 5/5 之後那段（約 60–90 分）各占多少：它含領信件、每日任務等，還沒有拆開量過。
- 不能說這是「五場本身的最短時間」：START→5/5 內含啟動、進場、換帳號、等待等，沒有拆分。
- n=11，日期之間差異（48–76 分）的原因未查，不下因果結論。
- 不能用單日數字宣稱「改善了」；要比中位數與範圍，且至少要有同樣多日的樣本。

### 日後比對怎麼做
1. 用上述同樣的 log 關鍵字重量改動後的連續多日。
2. 比 START→5/5 的中位數與範圍、START→COMPLETE 的範圍。
3. 若改動只影響 5/5 之後的段落，只看 START→COMPLETE（或另量 5/5→COMPLETE）。

## 本專案唯一的效率主 item（2026-11-24 使用者：「那就把每個遊戲的改善專案都各自統整成一個如何？」）
- 本檔是此專案改善效率的主 item。`/game-log-review` 每次 review 的「跑的時間」記在下方「review 跑的時間」；`/game-fix` 最後結案報告的效率成效取自下方「結案成效」（規則來源見 `skills/game-fix/history/requirements-raw.md` 558）。
- 同主題的其他 item（內容不搬，只保留一份、由此處索引；那些 item 的成果與證據仍以原檔為準）：`todo-friendclick-slow-efficiency-measurement.md`（friend_click 效率量測與選項 A–D）、`done-friendclick-detect-list-end-20261204.md`（friend_click 偵測滑到底就跳出，2026-12-04 已規劃、未實作）

## review 跑的時間（每次 `/game-log-review` 記錄）
- 2026-11-25 `/game-log-review pokecard`（審 11-24 遊戲日）：skill 載入 00:18:26 → 最後一次寫檔約 00:36，**約 18 分鐘**（含 simply-check 子代理 ×3，其中前兩次判 no、修後第三次 yes；不含更早 session 的盤點）。方法：量 skill 載入時間戳（transcript）到最後一次寫檔的本機時間。
- 該次 review 補量的 11-24 數字：`RunSelfPVP COMPLETE` 18:58:03，START（14:11:35）→COMPLETE **約 286 分**（基線表範圍 111–150；超出主因之一見 [blank-list-misjudged](todo-mail-receive-blank-list-misjudged-while-list-loading-20261125.md)，未逐項扣除其他停滯）；START→5/5 約 51 分在基線內。基線表 11-24 列的 COMPLETE 欄原為空白，以此為準。
- 2026-11-26 `/game-log-review pokecard`（審 11-25、11-26 兩個遊戲日）：skill 載入約 21:14 → 最後一次寫檔 23:09:26，**約 115 分**（含新 item 的 simply-check 子代理 ×6，前 5 輪判 no、修後第 6 輪 yes；含更早 session 的盤點與 log 直查，沒有逐項扣除）。方法同上。
- 該次 review 補量的數字：11-25 SelfPVP 約 99 分；11-26 SelfPVP 約 102 分（手動跑 14:37:04→16:22:46，整輪約 106 分）——兩天都落在基線 111–150 以下（11-24 為 286）。11-26 包裹畫面復原：16:02:26 卡住 → 16:06:21 recover → EnterGame OPEN 148 s → mail_receive 16:19:09 收完（約 17 分，見 [promo-pack](todo-mail-receive-unswipeable-promo-pack.md) 2026-11-26 節）。11-26 08:28 那輪約 5 小時 32 分，EnterGame OPEN 394 s（該輪跑到 14:00 DayChanged 截斷，account1 17/20）。11-25 21:08 補打約 2 小時沒有任何一場（[新 item](todo-entergame-mumu-instances-stay-off-after-launch-cmd-20261125.md)，原因未查證）。

- 2026-11-27 `/game-log-review pokecard`（使用者問 MuMu 啟動方式與廣告分頁三種做法）：review 起點 00:25:30 → 最後一次寫檔約 02:28，**約 123 分**（含 simply-check 子代理 ×4 以上，第七～九次判 no 逐次修；含更早 context 的 log／截圖查證）。方法同上。本次沒有量到新的效率數字；三種做法的 `EnterGame OPEN` 秒數（148～394 s）見 [EnterGame item](todo-entergame-mumu-instances-stay-off-after-launch-cmd-20261125.md) 2026-11-27 節。

- 2026-11-28 `/game-log-review pokecard`（審 11-27、11-28 兩個遊戲日）：review 起點 22:18:07 → 最後一次寫檔 22:30:11，**約 12 分**（含更早 context 在起點後的 log／截圖唯讀查證與一次 context 壓縮；含 `PokeCardWheelCap.sikuli` 封存到 NAS 並刪除的收尾；本次沒有給修法或方案，所以沒有跑 simply-check 子代理）。方法：量 skill 載入時間戳（transcript）到最後一次寫檔的本機時間。
- 該次 review 補量的數字（兩輪都是手動觸發、`GREEN LIGHT`）：
  - 11-27 遊戲日（實跑 11-28 10:21:04→12:20:52）：START→COMPLETE **約 119.8 分**；START→5/5（11:08:09）約 47 分；friend_click 11:09:10→11:43:48 約 **34.6 分**；`daily_reward` 11:43:48 起 `DRv2 total_claims=6`／`4`；`mail_receive` 11:47:39→12:17:27，內含兩次復原（a2 pack screen＋`EnterGame OPEN 165s`、a1 `mail_receive timeout`＋`EnterGame OPEN 145s`）；`RunPoolNew(limit)` 12:17:27→12:20:52 無活動。
  - 11-28 遊戲日（14:55:14→16:51:40）：START→COMPLETE **約 116.4 分**；START→5/5（15:47:19）約 52 分；friend_click 15:47:31→約 16:20:39 約 **33 分**；`DRv2 total_claims=4` 兩帳號；`mail_receive` 內一次復原（a1 pack screen＋`EnterGame OPEN 139s`）；marker 16:47:55 建立。
  - 兩輪總時間都低於基線 full_run p25（129 分），也低於中位數 153；friend_click 兩次 33–35 分仍落在基線 28–37 分範圍。
  - 沒有新的效率損耗：兩輪的復原（含 `EnterGame OPEN` 139–165 秒）各自沒有拖過 p25；wait-Failed 的 `1794220000003` ×3 與開局 `1778133489782`／`1778060103485` 各 1 筆（15:11:25、15:44:57，後者等了約 26 秒）都沒有造成停滯。這些只是記錄，沒有任何代碼或等待被改。

- 2026-11-29 `/game-log-review pokecard`（審 11-29 遊戲日，並補看 11-28 log 檔內 09:03 起的手動 random 輪）：review 起點 21:49:18 → 最後一次寫檔約 21:58，**約 9 分**（起點前 context 已做的 log／截圖唯讀查證沒有計入；本次沒有給修法或方案，所以沒有跑 simply-check 子代理）。方法：量 skill 載入時間戳（transcript）到最後一次寫檔的本機時間。
- 該次 review 補量的數字：
  - 11-29 遊戲日（手動觸發，15:22:57→17:23:38，`GREEN LIGHT`）：START→COMPLETE **約 120.7 分**；START→5/5 約 50.2 分；friend_click 約 36 分（基線 28–37 分範圍內，偏上緣）；`EnterGame OPEN` 開局 243 s（15:27:31）。總時間低於基線 full_run p25（129 分），也低於中位數 153。
  - 兩個帳號的包裹都失敗並走復原（a2 17:00:04、a1 17:04:52），各多花一次 `EnterGame OPEN`（159 s、180 s）加上 `PACK_STUCK_SEC` 等待；包裹事件起點 16:55:48 → 兩帳號 `mail_receive` 收完 17:20:21，約 24.5 分（含兩次復原與兩次 `EnterGame OPEN`，沒有逐項扣除）。這是本日 mail_receive 階段最大的一筆可見耗時；不能說它可避免（見 [promo-pack](todo-mail-receive-unswipeable-promo-pack.md) 2026-11-29 節）。
  - 11-28 log 檔 09:03→13:59 手動 `RunPoolNew random 20`：約 297 分被 14:00 換日截斷，account1 17/20、account2 14/20，勝 31 敗 0；enter 階段約 21%（每帳號約 59–63 分）；`list end` 135 次。這輪不是排程輪，不納入基線 full_run 比對；只記下數字（約 297 分、31 勝，未扣除 `EnterGame` 與復原），不說每場平均。
  - wait-Failed `1794220000003` ×2、`1778060103485` ×1 都沒有造成停滯。這些只是記錄，沒有任何代碼或等待被改。

- 2026-12-01 `/game-log-review pokecard`（審 11-30 遊戲日）：review 起點 23:21:14 → 最後一次寫檔 23:31，**約 10 分**（含起點後的 log／截圖唯讀查證、一次 context 壓縮、規則 8 的 item 搬移；本次沒有給修法或方案，所以沒有跑 simply-check 子代理）。方法：量 skill 載入時間戳（transcript）到最後一次寫檔的本機時間。
- 該次 review 補量的數字：
  - 11-30 遊戲日（17:19:06→19:24:04，`GREEN LIGHT`）：START→COMPLETE **約 125 分**，低於基線 full_run p25（129），也低於中位數 153，但差距只有約 4 分；START→5/5 約 54–56.5 分。
  - friend_click 18:13:31→18:55:44 約 **42.2 分**，高於基線 28–37 分（前三輪 34.6／33／36）；原因未查證，見 [friendclick](todo-friendclick-slow-efficiency-measurement.md) 2026-12-01 節。
  - 開局 `EnterGame OPEN` 274 s（17:24:32）；帳號 1 包裹失敗復原一次 `EnterGame OPEN` 134 s（19:14:33），加上重啟後 friend_click／daily_get／mail_receive 重做約 3 分（19:18–19:21）。
  - wait-Failed `1794220000003` ×1（19:11:49）沒有造成停滯。這些只是記錄，沒有任何代碼或等待被改。

- 2026-12-02 `/game-log-review pokecard`（審 12-02 遊戲日）：review 起點 23:41:38 → 最後一次寫檔 00:25（12-03），**約 43 分**（含 `simply-check` 唯讀子代理、等待子代理結果與一次以上 context 壓縮）。方法：量 skill 載入時間戳（transcript）到最後一次寫檔的本機時間。
- 該次 review 補量的數字：
  - 12-02 遊戲日（手動觸發，17:44:07→19:58:52，`GREEN LIGHT`）：START→COMPLETE **約 135 分**（基線 full_run p25 129、中位數 153）；START→5/5 約 61.5 分（先前幾輪 47–56.5 分，占比沒算）；friend_click 18:46:28→19:24:05 約 37.6 分（基線 28–37 分），含 4 次 90 秒空等（360 秒）。
  - 開局 `EnterGame OPEN` 283 s（17:49:21）；「謝謝！」確認框造成兩帳號各重啟一次 `EnterGame OPEN` 143 s／148 s。
  - 這些只是記錄，沒有任何代碼或等待被改。

- 2026-12-03 `/game-log-review pokecard`（審 12-03 遊戲日）：review 起點 22:25:24 → 最後一次寫檔 23:12，**約 47 分**（22:38 寫完第一版約 13 分；之後使用者問晉升判準天數，補查各天 log、等 NAS 背景掃描與等使用者回覆都算在內；含 log／截圖唯讀查證與一次 context 壓縮；沒有給修法或方案，所以沒有跑 simply-check 子代理）。方法：量 skill 載入時間戳（transcript）到最後一次寫檔的本機時間。
- 該次 review 補量的數字：
  - 12-03 遊戲日（手動觸發，14:50:55→16:37:48，`GREEN LIGHT`）：START→COMPLETE **約 106.9 分**（基線 full_run p25 129、中位數 153；11-26 約 106 分，相近）；`RunSelfPVP` COMPLETE 16:34:29 約 103.6 分（基線 111–150）。
  - START→5/5 約 55.4 分；friend_click 約 35.5 分；`mail_receive` 約 78 秒；`daily_reward` 約 9 分（16:24:11→16:33:11）。
  - 開局 `EnterGame OPEN` 259 s（14:56:05）。當日沒有包裹、沒有復原重啟。
  - 這些只是記錄，沒有任何代碼或等待被改。

## 結案成效（每次 `/game-fix` 最後結案報告前整理：本次改動對上方時間記錄的實際影響，沒量到就寫沒量到）
- 2026-11-25 `/game-fix --all pokecard`（本輪只改 `_claim_all_mail_new` 的判定時機，item [blank-list-misjudged](todo-mail-receive-blank-list-misjudged-while-list-loading-20261125.md)）：
  - **針對的損耗**：11-24 account1 `mail_receive` 空白清單誤判，14 次 `blank list -> recover and retry` 連續重啟循環（15:51→18:27，約 156 分），是 11-24 SelfPVP START→COMPLETE 286 分（基線 111–150 分）超出的主因之一（上方 review 記錄，未逐項扣除其他停滯）。
  - **實際影響：沒量到。** 單跑（account1，11:27:26→11:32:21，約 5 分）只驗證正常路徑無回歸；清單載入慢的情況當次沒出現，新分支未 live 走到，所以「省下多少分鐘」沒有證據，不下結論。要量到：下個自然出現清單載入慢的排程日，看 log 無 `blank list` 且 `mail_receive` 單次耗時回到正常。
  - 另記：該次單跑 `EnterGame` 開局約 130 秒（OPEN 階段），單一樣本，不含於基線。
  - 本輪沒有新增等待、沒有縮短任何等待／逾時。
- 2026-12-03 `PinWindow` 晉升收尾（item [window-x-position-shift](done-account1-window-x-position-shift.md)）：只改函式名稱，對執行時間沒有影響；沒有量測；沒有新增或縮短任何等待／逾時。
- 2026-12-05 `/game-fix --all pokecard`：
  - `_process_friend_queue_new`（friend_click 滑到最右端就結束，item [detect-list-end](done-friendclick-detect-list-end-20261204.md)）：單跑拖曳 82 → 47 次（少 35 次 × 約 21 秒），**估**每輪省約 12 分鐘；排程輪尚未量到。比對方式：下一個排程日 friend_click 耗時對基線 28–37 分。
  - `EnterBattleSelfNew`（selfPVP 進場失敗等待，基線每天約 6～9 分）：已接入、單跑走到補點分支進場成功；省下多少**尚未量到**。
  - `RemoteListReconnectNew`：只影響停在 CRD 清單頁的復原情況，正常輪次時間不變；沒量到。
  - friend_click 的比對把原本迴圈尾的 `wait(2)` 移到拖曳後、截圖前，沒有縮短任何等待／逾時。

## 2026-12-02 佔鎖觀察（來自 /game-log-review GF2）
- PokeCard 17:44:06 取得 `RemoteRun_lock.txt`、19:58:55 放鎖（約 2 小時 15 分）；GF2 晚輪 18:39:30 觸發後等到 19:59:52。本次沒分析 PokeCard 內部各段耗時。

## 2026-12-05 量測：selfPVP 進場失敗等待

11-27～12-04 selfPVP `Enter_battle fail` 103 次、合計 3007 秒；正常排程每天 4～6 次 ×約 91 秒（約 6～9 分）。量測細節與修法見 `todo-enterbattle-fail-family-merged-20261110.md` 同日段落。

- 2026-12-05 `EnterBattleSelfNew` 已接入並單跑通過（兩帳號進到私人房；自然走到補點分支 2 例）。省下多少時間**尚未量到**，下一次每日流程看 selfPVP `Enter_battle fail` 次數是否下降。
- 12-05 11:31 測試副本又走到一次補點分支，進場成功（account2；非排程，細節在 enterbattle item）。
- 另一個觀察（未動手）：密碼按 OK → `pvp_private_room_header.png` 出現，11-20～12-04（Detail log）每次約 103～170 秒，常見 120～140 秒；每日 selfPVP 多次進房都付這段。那段時間畫面是什麼還沒看過。

## 已搬至（2026-12-05 領域規則掃描）

- agent/PROJECT.md §8

## 2026-12-05 排程輪（15:52:36 → 19:02:15，GREEN LIGHT）
- 總時間約 3 小時 10 分，遠高於基線。期間兩段停滯各自記在 item：16:24～16:54 遠端桌面視窗被蓋住、17:35～17:58 對戰狀態兩個錯誤框沒點掉。
- friend_click 約 20.6／22.2 分（先前 30.5～42.2），到底偵測接入後第一個樣本。
- selfPVP `Enter_battle fail` 仍 4 次，`EnterBattleSelfNew` 省下時間未量到。

## 2026-12-07 排程輪外的手動正式輪（17:39:40 → 19:56:38，GREEN LIGHT）／`/game-log-review pokecard` 本次執行
- **整輪 2 小時 16 分 58 秒**（12-05 約 3 小時 10 分）。用 12-06 改完後第一個完整輪的數字，單日單樣本，**不能說**是改善造成。
- 分段（主 log 時間戳）：
  - 17:39:41 `RunSelfPVP START` → 第一場 `battle self start` 18:34:02（54 分才開第一場）；5 勝完成 19:14:00（共 94 分 19 秒）。之後每場間隔 8.8～10 分（18:34→18:43→18:53→19:02→19:12），其中戰鬥本身約 2 分，其餘為進房、`Enter_battle` 等待與換局。
  - 損耗：`find_games TIMEOUT` 17:57:10 → 整機重開 → 18:21:03 兩視窗回來（約 24 分）；`Enter_battle fail` 5 次約 8 分（見 enterbattle item 同日段落）。
  - `friend_click`：19:15:15 → 19:37:19（約 22 分，兩帳號都 `list end at drag 21`）。**對基線**：12-05 為 20.6／22.2 分，沒有再縮短；對 11 月基線 28–37 分是已縮短。`_process_friend_queue_new` 的「list end」事件這輪出現 2 次。
  - 19:37:19 → 19:56:36（約 19 分）：後段（含 `RunPoolNew` 收尾與 `ExitAPP`）沒有逐段拆。
- 本輪的鎖占用：排程器 17:39:25 觸發的 Ankulua（PID=6828）在 SikuliX 端等鎖到 19:56 後（`Ankulua skip: already running`），GF 的 5 分鐘輪隔了約 2 小時 17 分；PokeCard 為手動觸發。與 12-02 觀察同型，未新增分析。
- 本次 `/game-log-review` 執行時間：約 20:50→20:58（讀 PokeCard／GF／排程器 log、5 張 Detail 截圖、寫 4 個 item 與 STATE）。
- 本輪沒有新增等待、沒有縮短任何等待／逾時（review 不改程式）。
## 2026-12-08 輪中損耗樣本

- account2 因其他裝置登入被踢出對戰後，到 `battle` 30 分鐘逾時才轉出：17:53:28→18:23:42 約 30 分鐘（其中被踢出畫面 17:55:50 之後約 28 分鐘沒有進度）。該輪尚未跑完，總時長待下次 review 記。

## 2026-12-08 整輪時間與 `/game-fix --all pokecard` 成效
- 12-08 排程輪 16:50:49→19:19:08，**2 小時 28 分 19 秒**（12-07 2:16:58、12-05 約 3:10）。上一節「總時長待下次 review 記」以此為準。
- 本輪四項改動對應的當日可避免損耗（樣本值，改動後**尚未量到效果**）：
  - 遠端不在畫面就送啟動指令（`LaunchAccountNew`）：約 17 分。
  - account2 重複登入框沒人按（`ERROR_DIALOG_PAIRS`）：約 30 分。
  - `Enter_battle fail` 後整個重開（`EnterRecoverNew`）：當日 fail 5 次；每次省多少要看 live log。
- 沒有新增或縮短任何逾時。

## 2026-12-11 `/game-log-review pokecard`（審 12-09、12-10 兩個遊戲日；唯讀）
- 本次 review 時間：約 08:50→09:00（讀兩日主 log、12-10 detail log、4 張截圖、寫 3 個 item；沒有給修法，沒跑 simply-check 子代理）。方法：量 skill 載入時間戳到最後一次寫檔。
- 整輪（皆排程、`GREEN`）：12-09 22:53:27→01:19:48 約 2h26m；12-10 23:36:36→02:06:10 約 2h30m；對照 12-08 的 2h28m19s，三日接近。
- 每輪損耗：兩輪都有一次 `find_games TIMEOUT`→整機重開（約 11～16 分，見 [mumu-store-window](todo-mumu-store-window-covers-account2-startup-reboot.md) 12-11 節）。`Enter_battle fail`、`RunCMD Fail`、重複登入 12-09／12-10 皆 0（12-08 為 5 次／約 17 分／約 30 分）。
- 沒有新增或縮短任何等待／逾時（review 不改程式）。

## 2026-12-12 `/game-log-review pokecard`（審 12-11 遊戲日；唯讀）
- 本次 review 時間：10:49→10:56（讀主 log、detail log、截圖、程式碼；寫 4 個 item＋STATE；沒跑 simply-check 子代理）。
- 整輪（排程，`GREEN`）：00:41:37→02:48:17＝2h06m40s（12-09 約 2h26m、12-10 約 2h30m）。
- 每輪損耗（估算）：`Enter_battle fail` 6 次 × 約 93 秒 ≈ 9 分；開包滑不開復原重開 2 次 ≈ 10 分。整機重開 0、`RunCMD Fail` 0、重複登入 0。
- 更正上一節（12-11 寫的那節）：「`Enter_battle fail` 12-09／12-10 皆 0」是錯的，detail log 為 12-09＝12、12-10＝10（當時沒有逐行數 detail log）。`RunCMD Fail`、重複登入為 0 仍正確。
- 沒有新增或縮短任何等待／逾時（review 不改程式）。

## 2026-12-14 `/game-log-review pokecard`（審 12-12、12-13、12-14 三個遊戲日；唯讀）
- 本次 review 時間：約 22:45→23:15（讀三日主 log、detail log、截圖、程式碼；離線樣板比對；寫 4 個 item＋STATE；中途一次對話壓縮；沒跑 simply-check 子代理）。
- 整輪（皆排程、`GREEN`）：12-12 15:54:05→17:42:44 約 1h49m；12-13 14:23:00→16:52:34 約 2h29m；12-14 17:49:59→19:33:30 約 1h43m（12-11 為 2h06m40s）。
- 損耗：
  - 12-13 按「對戰！」沒開打：約 54 分（15:05→15:59），另 14:52 那次約 8 分。見 [battle-start-click](todo-selfpvp-battle-start-click-not-registered-20261213.md)。
  - `Enter_battle fail` 9／9／8 次（估每次約 93 秒，沿用 12-11 估值，本次未重量）。
  - 好友卡片蓋住禮物盒 → 重啟：12-12、12-14 各一次，約 4–5 分。見 [thanks-dialog](todo-mail-receive-thanks-dialog-judged-as-mail-panel-20261202.md)。
- `RunCMD Fail` 0、重複登入 0、整機重開 0。開包滑不開 0 次（12-11 為 10）。
- 沒有新增或縮短任何等待／逾時（review 不改程式）。

## 2026-12-15 /game-fix --all pokecard 效率成效

| 改動 | 省下（依歷史 log 估） | live 狀態 |
|---|---|---|
| SelfPVP 開戰鍵沒點到（`PressBattleBothNew`） | 失敗日最多約 54 分 | 單跑通過、已接主流程，觀察中 |
| 好友名片彈窗擋住收信 | 每次約 4～5 分 | 分支尚未在 live 觸發 |
| SelfPVP 私人房停止空等（`EnterBattleSelfNew`） | 約 8～9 分／天 | live 確認 |
| 好友清單到底判斷（12-04 item 結案） | 約 11～13 分 | observation-check 5/5 |
| `EnterRecover` 分頁沒換頁保留畫面 | 未估 | 03:53:50 單跑看到 `keep page` |

- 另：促銷包裹滑開備援改成拉到包裝外（`MailPackSwipeWideNew`）。滑不開時至少多花 3 分鐘加一次重開重做；新版尚未遇到包裹，成效未量。

## 2026-12-15 `/game-log-review pokecard`（使用者回報「開啟遊戲視窗時有錯誤、Edge 被開出來」；唯讀）
- 本次 review 時間：約 17:26→17:50（讀主 log、兩張 `EnterLaunch` 截圖、`RunCMDNew`／`EnterGame` 原始碼；沒跑 simply-check 子代理）。
- 損耗：15:54:16→16:11:55 `EnterGame` 約 17 分 39 秒（account1 第一次啟動指令被打進搜尋框變成 Bing 網頁搜尋，等滿 600 秒才 `retry missing`，重送後成功）；正常 `OPEN` 為 144～329 秒。見 [entergame-first-launch-no-window](todo-entergame-account2-first-launch-no-window-12min.md) 第三個日期。
- log 沒有 `RunCMD Fail`，這段損耗在 `RunCMD Fail` 計數中看不到。
- 沒有新增或縮短任何等待／逾時（review 不改程式）。

## 2026-12-17 `/game-log-review pokecard`（審 12-16、12-17；唯讀）
- 本次 review 時間：約 22:04→22:10（讀兩天主 log、兩張 EBStuck 截圖、`Enter_battle`／`PersonalEnterLimitNew` 原始碼；沒跑 simply-check 子代理）。
- 損耗：12-17 `RunPool(limit)` 15:55:35→17:02:24 約 67 分（12-16 同段約 10 分）：`Enter_battle FAIL` 41 次（12-16 為 6）、中間遠端 `Reboot.bat` 約 5.5 分＋EnterGame 重開約 5 分；最後兩帳號都是 `no limit event -> skip`。12-17 另有 14:34→14:39 EnterGame 第二批啟動（`OPEN 285s`，約 5 分，原因未查）。
- 證據與構想記在 [todo-enterbattle-fail-family-merged-20261110.md](todo-enterbattle-fail-family-merged-20261110.md)「2026-12-17」段。
- `RunCMD Fail` 本次只做 pattern 掃描，未見；沒有新增或縮短任何等待／逾時（review 不改程式）。
