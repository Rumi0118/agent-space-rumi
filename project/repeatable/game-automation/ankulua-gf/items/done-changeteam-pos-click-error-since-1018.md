# ChangeTeamPOSClickError／ChangeQuickError 自 10-18 起出現（10-10~10-17 為 0）

## 2026-10-20 首次記錄（game-log-review 第三輪，10-20 09:37 → 22:59）

事實：
- 每日 `Snapshot: ChangeTeamPOSClickError`／`ChangeQuickError` 次數（10-10~10-17 NAS Detail、10-18~10-20 本機／NAS）：10-10~10-17 全為 0／0；10-18 10／2；10-20 24／6。
- 10-18 首筆 13:49:46，緊接在 `GFChange3Fail_1348`（Alert）與 `Team1.png` 之後（見 todo-change3fail-chain-precedes-leader-empty.md）。
- 10-20 每次白圖／66 流程前固定出現「`WaitClickRandom: Team2.png` → `ChangeTeamPOSClickError` ×4（間隔約 25 秒）→ `ChangeQuickError`」：11:15（66）、12:41、14:11、19:31、20:51、21:54（白）。
- 程式：`GirlsFrontlineChangeTeam.lua:193` `GFChangeTeamPOS` 點完位置後等不到 `RetireOnlyShow.png` 就印 `ChangeTeamPOSClickError`；`:230/:298` 為 `ChangeQuickError`（tmp>5／tmp>3）。
- 截圖 `GirlsFrontlineChangeTeamPOSClickError.png`（21:55:17，最後一筆）：梯隊編成畫面，第 2 隊五名成員全部顯示「後勤中」。只有這一張（檔名固定會被覆蓋），其他時間點無畫面證據。

不能說：
- 不能說後勤中就是 4 次失敗的原因（只看過最後一筆）；不能說與 10-18 的 Team1 那筆同源；不能說與 10-18 隊伍重新編號有關。
- 前後流程仍走完（白圖 Result 90 後繼續），影響程度未量化。

待裁示：
- 是否要保留每次失敗的截圖（目前固定檔名覆蓋）以便比對各次；是否調查 Team2 全員後勤的來源。（候選：先只加唯讀 log 檢查，不改流程。）


## 2026-10-22 追加：10-21、10-22 計數

### 事實
- ChangeTeamPOSClickError：10-21 共 20 次；10-22（至 00:24）0 次。10-21 另有 10:21–10:22 Mission 52 後 ×4 連續 POSClickError → `ChangeQuickError`（10:22:45）。
- 10-21 的 `ChangeQuickError` 前仍為 `WaitClickRandom: Team2.png` 之後出現（與 10-18、10-20 模式相同）。

### 不能說
- 不能說與 Team2 全員後勤中有因果關係（只在 10-20 一張截圖看到）。

### 待裁示
- 無。


## 2026-10-22 追加：使用者告知後勤編制（更正）

### 事實
- 使用者 2026-10-22 告知：目前後勤隊是 1、2、3、4 隊。
- 因此 10-20 截圖「Team 2 全員後勤中」是目前編制下的預期狀態，不是異常；本檔先前「Team2 全員後勤中」只能當作畫面事實，不能當作錯誤線索。
- 未解的事實不變：`WaitClickRandom: Team2.png` 之後仍出現 POSClickError ×4 → ChangeQuickError（10-18 起、10-21 共 20 次），此模式在 10-17 前為 0。

### 不能說
- 不能說 Team2 在後勤就是 POSClickError 的成因，也不能說無關：尚未核對 ChangeTeam 在目前編制下為何仍要點 Team2（`GirlsFrontlineChangeTeam.lua:193、:230、:298` 附近），也不知 10-17 前後勤編制是否不同。

### 待裁示
- 是否要我唯讀核對 ChangeTeam 對 Team2 的呼叫條件，並請你確認 10-17 前後勤編制為何（需要你的記憶，log 查不到）。

## 2026-10-22 追加：Team2 / POSClickError / ChangeQuickError 的呼叫來源（唯讀追程式碼）

### 事實
- 使用者預期：white、66 都不需要 Team2、也不需要 ChangeQuick。程式碼核對：
  - `GFMissionAutoGo66`（GirlsFrontlineMission.lua:491–509）不呼叫 `GFChangeQuick`；`GFChangeQuick` 只在 52（:462）和 81n（:519）呼叫。white 的 Step 函式也沒有呼叫它（Grep 只有這兩處）。
  - log 中的 `ChangeQuickError` 不是 `GFChangeQuick` 印的，來自 `GFCheckGunGet` 的 `GirlsFrontlineChangeTeam.lua:298`（tmp>3 時 Snapshot "ChangeQuickError"）。
- 實際呼叫鏈（對照 10-21 10:19–10:23 log）：`GFGunSell("RetireAll.png")` 結束 → `GirlsFrontlineFactory.lua:402`（`TYPE=="RetireAll.png" and MasterMode`）→ `GFCheckGunGet` → `GFChangeChooseTeam(STeam)`（點 Team2.png）→ `GFChangeTeamPOS(5)` → 等 `RetireOnlyShow.png` 失敗 → `ChangeTeamPOSClickError`（:193）。迴圈 tmp>3 共 4 次後印 `ChangeQuickError`。
- `GFSpeMissionWhite` 開頭第一行就是 `GFGunSell("RetireAll.png")`（Mission.lua:737），`Factory.lua:438` 的 `GFGunSell` 也在 `MasterMode` 下執行。所以 Team2 出現在 white／66 前，是 GunSell 尾端的 `GFCheckGunGet`，不是 white／66 流程本身。
- 對照 10-17 Detail（NAS）：同一路徑也點 Team2，並且成功：`WaitClickRandom: Team2.png` → `ChangeTeamPOS Click: 5` → `WaitClickRandom: RetireOnlyShow.png`；當日 Team2 點擊 14 次。10-18 起同一路徑變成 `RetireOnlyShow.png` 等不到。
- 目前 `STeam` 實際值是 2（從 log 的 Team2 點擊反推；Set 檔未找到，spinner 預設代碼為 "4"）。

### 不能說
- 不能說「後勤隊改為 1～4 隊」就是 10-18 起失敗的原因；使用者尚未說明 10-17 前後勤編制，只知道目前 Team2 在後勤。
- 不能說這個 `GFCheckGunGet` 在目前編制下還有用處（它的用途是確認拿到槍並截圖，非 white／66 所需）。

### 待裁示
- 是否讓 `GFCheckGunGet` 不要用 STeam=2（例如改設定值 STeam 為非後勤隊；這是使用者端 UI 設定，不必改 Lua），或是否要改程式碼（需明確授權）。
- 請確認 10-17 以前後勤編制是否不同、STeam 是否曾經是別隊。

## 2026-10-22 追加：使用者把 STeam 改成 8

### 事實
- 使用者 2026-10-22 表示已把 STeam 改成 Team 8（使用者端設定，未改 Lua）。
- 設定值由 `GirlsFrontlineInitial.lua:251` 的 `DataFile("Set_r","STeam",...)` 在腳本載入時讀取；尚未看到載入後的 log，改動是否生效沒有資料。
- Team8 同時是 Mission 52 的 subteam（`GFMissionAutorun` 的 `GFMissionAutoGo52e(7,8)`）。`GFCheckGunGet` 只做 `GFChangeChooseTeam` → `GFChangeTeamPOS(5)` → 查看槍列表（`GFGFChangeInTypeCheck`、OrderBy）→ Back，路徑上沒有點 `ChangeTeamCheck.png`。

### 不能說
- 不能說這樣改就解決（未跑過）。
- 不能說 Team8 不會影響 52 的編成（只讀了這條路徑的程式碼，未跑過）。

### 待驗證（重載腳本後看 log）
- 下一次 GunSell 後出現 `WaitClickRandom: Team8.png` → `ChangeTeamPOS Click: 5` → `WaitClickRandom: RetireOnlyShow.png`，且沒有 `ChangeTeamPOSClickError`／`ChangeQuickError`。
- 之後 Mission 52 的 Team8 編成（`GunChangeTeam8Leader.png` 分數）與改動前相比沒有變化。

### 待裁示
- 無。

## 2026-10-22 追加：STeam=8 之後尚未驗證

### 事實
- 10-22 全天 `ChangeTeamPOSClickError`＝0、`ChangeQuickError`＝0，但 10-22 log 內 `GunSell` 行為 0 筆（`GFCheckGunGet` 未執行），所以 STeam=8 的路徑還沒被跑到，不是已驗證沒問題。
- 07:26:07 的 `WaitClickRandom: Team2.png` 是 CombatSupport（Backup 任務 `Team :2 Run Mission`）的選隊，與 GFCheckGunGet 無關。
- `Keep\GirlsFrontlineSTeam.txt` 內容為 2、修改時間 2021-09-02；該檔是否為腳本實際讀取的 STeam 來源未確認（腳本在 Nox 內讀 /sdcard 路徑）。

### 不能說
- 不能說 STeam 已是 8 或已生效。

### 待驗證
- 下一次 GunSell 後，log 出現 `WaitClickRandom: Team8.png` → `ChangeTeamPOS Click: 5` → `RetireOnlyShow.png`，且無 POSClickError／ChangeQuickError。

### 待裁示
- 無。

## 2026-10-23 追加（review 10-22 12:54 → 10-23 09:39）：STeam=8 後的 GunSell 鏈

**事實**
- 讀 Detail 主 log：`WaitClickRandom: Team8.png` 出現 5 次（10-22 14:25、15:50、16:49、19:08；10-23 08:20），每次都接 `ChangeTeamPOS Click: 5`、`RetireOnlyShow.png`；本窗內 `ChangeTeamPOSClickError` 0、`ChangeQuickError` 0。
- 同窗 `WaitClickRandom: Team2.png` 3 次（10-22 13:25、10-23 03:30、09:34），時間點都在 `Mission Enter: Backup … Team :2 Run Mission: 1`（備援任務 Team2），不是 GunSell 鏈。
- 10-22 07:xx 以前的錯誤計數見本檔先前各節；STeam=8 之前的錯誤是每日數次，現在窗內 0。

**不能說**
- 5 次鏈全部成功，只是觀察到的次數，不能寫成「已修好」；不能說 18 號以來的點擊錯誤成因就是 Team2 被占用／STeam 值。需要再多幾天 GunSell 後仍為 0 才有說服力。

**待裁示**
- 無（持續觀察；之後每輪看 `WaitClickRandom: Team8.png` 後是否仍接 `RetireOnlyShow.png`）。


## 2026-12-06 `/game-fix --all GF` 盤點結案。證據（全 log 09-30~12-06 逐日計數）：`ChangeTeamPOSClickError`／`ChangeQuickError` 最後出現 10-21；`GunChangeTeam2Leader` 最後出現 10-19；之後 46 天以上為 0。換隊失敗的剩餘症狀（`GFChange3Fail`，最近 12-03）由 todo-change3fail-chain-precedes-leader-empty 追蹤。
