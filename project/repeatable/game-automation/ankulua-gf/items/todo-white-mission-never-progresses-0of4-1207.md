# white 任務每次停在 step 1，今日計數恆為 0/4（2026-12-07 review）

## 事實
- 12-06：13 次 `Today white Fight` 全為 0/4；`White step: 1` 8 次、`PosiRunError` 10 次（例 23:15:03 → 23:15:05 `x -- Mission white`）。
- 12-07：9 次全 0/4；`White step: 1` 後約 3 秒即結束（例 23:00:39→23:00:42），`GirlsFrontlinePosiRunError.png` 23:00 有寫（當時 Snapshot 是假函式，圖不可用，見 done-testrun-residue-resynced-stubs-production-1207）。
- 每次約 6~18 分鐘（進關卡含 GunSell），沒有任何進度。
- 程式位置：`GirlsFrontlineMission.lua:545-547` step 1 `GFMissionPosiRun("white")` 失敗 → `Snapshot("PosiRunError")` → keyevent(4) → return。

## 待查
- 污染清除後的下一張真實 PosiRunError 圖，確認定位圖是否與現況畫面不符。

## 2026-12-08 收尾
- 本日白色任務只有狀態列 `Today white Fight: 0/4`（13:20:57），沒有進場紀錄、沒有 PosiRunError，仍未取得卡住當下的乾淨畫面。

## 2026-12-10 game-fix --all gf
- 現況：12-09 白色任務仍每輪 0/4，`White step: 1` 後約 8 秒 `PosiRunError`（20:15、20:35、20:54、21:19、22:10、22:53、23:49 各一次）。
- 取證落空：`0AutoLog\GirlsFrontlinePosiRunError.png` 每次覆蓋，現存那張是 12-10 01:05:47 的 81n 任務（地圖有顯示、`MissionStep` 之外的定位點不在畫面），不是白色任務。
- 改法：`GirlsFrontlineMission.lua` 全部 16 處 `Snapshot("PosiRunError",true,false)` 改成 `true,true`，之後每次失敗存 `GirlsFrontlinePosiRunError_HHMM.png`（用既有 `Snapshot` 的 Time 參數，無新機制）。
- 待：下一次白色任務失敗後看該圖，比對 `MissionWhiteCheck01~06` 為何都沒對上（`MissionWhiteCheck07.png` 在程式裡沒被引用）。此改動只增加取證，不影響流程；尚未看到新圖，不算修好。

### 2026-12-10 查到的成因線索（取代上面「待下次失敗」的說法）
- 舊 log（`\\192.168.14.14\OldData\00 Old Game Log\Record\GirlsFrontline_Nov_*.txt`）逐日統計 `PicFound: MissionWhiteCheck0x`：11-01～11-15 每天都由 `MissionWhiteCheck02.png` 命中；11-16 起（含 12-01～12-09）一次 `PicFound` 都沒有，只有 `PosiRunError`（11-15 起 11 次、11-16 9 次…）。
- 結論：約 11-15 之後白色任務地圖畫面與六張 `MissionWhiteCheck01~06` 都對不上，`GFMissionPosiRun("white")` 回 nil。`MissionWhiteCheck07.png`（03-04 的大圖）程式沒引用，也不是新圖。
- 還缺：白色任務地圖的真實畫面（舊 PosiRunError 圖被覆蓋）。取法：排程空檔單跑進白色任務地圖，截圖後以新畫面重做定位圖並重算 `PosiRun` 位移。已把 `PosiRunError` 改成帶時間，不再覆蓋。

## 2026-12-11 game-log-review gf（只記錄，未改碼）
- 取得白色任務地圖真圖：`0AutoLog\GirlsFrontlinePosiRunError_0009.png`（12-11 00:09:37，`White step: 1` 後 8 秒；帶時間版本生效）。畫面為計畫模式、`回合 00`、左上 指揮部、中間多個白圈與 3 座「廢棄建築」，敵方戰力標示 17766 / 23292 / 20880 / 26627 / 13671。
- 與 `GirlsFrontline\image\MissionWhiteCheck07.png`（03-04，程式未引用）比對：07 號圖含「指揮部」「17766」「23292」「廢棄建築」，與此畫面同一張地圖。判斷：11-15 起白色任務換成這張新地圖，`MissionWhiteCheck01~06` 都是舊地圖；07 號是為新地圖做的定位圖卻從未接進 `GFMissionPosiRun("white")` 的 `PicList`。信心：中高（圖面內容一致，尚未實跑驗證）。
- 12-10 全天每輪仍 0/4：20:26、20:56、21:46、22:09、22:33、23:10 各一次 `PosiRunError`，另 21:17、23:30 為 `MissionAutoGo Run Fail break`（White step: 0）；12-11 00:09、01:48 再兩次。
- 修法構想（走 /game-fix）：另建 `GFMissionPosiRunNew` 把 `MissionWhiteCheck07.png` 加進 PicList，並用上述真圖量出 9 個點相對 07 號命中位置的位移，沿用 01~06 既有算法；實跑到 `GFSpeMissionWhiteStep` 走過 step 1 才算驗證。simply-check 自檢：不加新門檻、不改逾時，只補一張既有定位圖＋位移。

## 2026-12-15 log-review gf（只記錄）
- 12-14 `Mission white` 跑 9 次、合計約 103 分（單次 7～33 分），`Today white Fight` 全天 14 次回報皆 0/4。是該日白工時間最大的單一項目。
- 12-14 22:51、23:10、23:34 三次同一型：`RemainCheck` 約 5 秒 → `Mission Get Round: 0` → `White step: 1` → `PosiRunError` → 返回。
- 12-15 到 10:58 尚未跑白色任務（`Today white Fight: 0/4` 三次）。
- 程式現況：`GirlsFrontlineMission.lua:397-402` 的 PicList 仍只有 `MissionWhiteCheck01~06`，12-11 的 07 號圖構想尚未接入。

## 2026-12-17 log-review gf（12-15～12-17，只記錄）
- 12-15（NAS 完整檔）：白色任務 15 次、約 147 分，全數 0/4。
- 12-16：**白色任務入口循環兩段共約 335 分**（12:43→15:13 的 150 分、15:54→18:59 的 185 分）。每圈是 `EnterWhite Title` → `NoMissionEnter` ×3～4 → `EnterWhite Mission.` → `RunFlow fail: entered` → `CombatEnterFail` 截圖，全天 59 圈；兩段最後都自行進入（18:59:33 `EnterWhite, Use Time: 177min 52sec`），再 `White step: 1` → `PosiRunError`，仍是 0/4。其餘 5 次白色任務各 9～16 分。
- 12-17：17 次、約 141 分（每次 6～12 分），`PosiRunError` 14 次，全天 0/4。
- 截圖 `EnterWhiteNoMissionEnter1`（12-17 19:50）：停在「裂變鏈接」章節選擇，難度「困難」，第一章塔林 10/11、第二章 9/12，沒有章節被點進去。與 11-20 同型畫面。
- 這是 12-16 當天最大時間損失（約 5.6 小時）。入口為何有時過、有時過不了，未判定。
- 三天合計白色任務耗時：147、394、141 分。程式未改（`GirlsFrontlineMission.lua` 最後修改 12-10）。
