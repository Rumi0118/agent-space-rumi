# GetDailyMission 第一組成就點擊每次必失敗（死碼，約 19 秒／次）

## 症狀
`GetDailyMission` 的第一組（`1762249843561` + `1722408019183`）從至少 10-21 到 12-01 每次執行都 `[pic_click][wait] Failed`，白白等約 19 秒；第二組（`1722407987892`）才是實際有用的那一組。

## 證據（2026-12-01）
- 12-01 12:19 探測：`1762249843561` 相似度 0.607（Ark「!」橫幅現在顯示「即將開啟……」），`1722407987892` 0.959，`1722394610642`（信箱）0.950。
- 12-01 12:19:53 `Failed: P(1762249843561.png)`。

## 處理（2026-12-01，/game-fix --all）
- 另建 state flow 版 `GetDailyMissionNew`（Mail、Achievement 兩步，recover＝BackTitle＋EnterArk(True)，失敗重試 3 次、每次抓圖），拿掉死碼那組。
- 單跑 12:45–12:49：Mail 12:45:32 → Achievement 12:46:39 → ExitAPP 12:49:33 → 鎖 12:49:42 刪除；無 Failed、無 `flow failed`。
- 已接主流程（取代 `GetDailyMission()` 呼叫），舊函式保留。
- 觀察期自 12-01，需連續 5 個排程日 log 看到 `GetReward_GetMail` 與 `GetReward_GetAchievement` 且無 Failed／`flow failed`，才晉升（規則 11）。尚不能說已修復。

## 2026-12-04 觀察
12-02、12-03、12-04（早班）的 `GetReward_GetMail`／`GetReward_GetAchievement` 都有出現，兩行之間無 Failed、無 `flow failed`。觀察期 3/5。

## 2026-12-08 結案
- 12-01～12-08 每天 `GetMail`／`GetAchievement`，無 `flow failed`。
- 晉升（規則 11）2026-12-08：舊函式刪除、`New` 正名、log 字串跟著去掉 `New`；編譯通過，正名後尚未排程實跑。備份 `D:\GameKnownGood\Nikke\2026-12-08_1210`。
