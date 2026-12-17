# FLOW STATE 候選稽核 — 0 個候選（`Nikke.py` 58 個函式逐一判定）

**狀態**：稽核完成；0 個候選、`Nikke.py` 無任何改動（fix＝0）。這是被動記錄項，不需要主動排時間查。
**發現日期**：2026-10-11
**來源 Contract**：`plans/nikke-flow-state-candidate-audit/nikke-flow-state-candidate-audit.md`（證據在同資料夾 `evidence/`；函式表＝`evidence/o1-a-function-table.md`）

## 結論

- 依事先凍結的判準 C1–C6（連言），58 個 `^def` 中沒有任何函式同時成立；fix 0、defer 30、accept 28。
- 唯一通過 C4（靜態盲點序列規模）且不在「不做」清單的真候選是 `FrontlineBaseLevelUp`（6 步／Σ delay 84 秒），但 C2、C3、C6 不成立，所以 defer（見下）。
- 沒有程式碼改動、沒有 commit、沒有真實 run 驗證需求；本項不是修復。

## 候選排序（C4 靜態等待加總大者優先，同分取呼叫端多者）

| 排名 | 函式 | Σ delay | 呼叫端 | C5 | 去向 |
|---|---|---|---|---|---|
| 1 | `FrontlineBaseLevelUp` | 84 | 1 | 成立 | defer：C2／C3／C6 不成立 |
| 2 | `MissionSpe` | 80 | 1 | 不做清單 | defer（只記錄） |
| 3 | `FrontlineBaseGetHeartStep` | 60 | 1 | 不做清單 | defer（只記錄） |
| 4 | `PVPchampionCheck` | 30 | 2 | 不做清單 | defer（只記錄） |
| 4 | `SimulationRoomBattle` | 30 | 1 | 成立 | accept：C1／C3／C6 不成立；start 標記被註解；正式排程不可達 |

## defer 清單與解除條件（30 個函式，與 `evidence/o1-a-function-table.md` 逐列一致）

### FLOW 候選：`FrontlineBaseLevelUp`（1 個）

- 原因：C2 不成立（S4 toggle、S5「自動選擇」沒有點擊後專屬標記圖，需要新裁圖）；C3 不成立（6 步形式無法為 S4／S5 建立唯一 check，4 stage 形式需合併同頁步驟、頁面數等價無法證明）。C6(b)（toggle 重複點擊是否冪等、「開始增強」重入語意）在沒有增強頁截圖下無法驗證，不列為決定性理由；決定性理由只有 C2 與 C3。
- 解除條件：(1) 取得 S4、S5 點擊後的畫面截圖；(2) 新增「使用消耗道具」開關狀態圖（新裁圖須使用者同意）；(3) 使用者裁示「開始增強」的重入語意；(4) 另立 Contract。

### 不做清單（既有待裁示或已裁示；解除條件＝各自來源 todo 的裁示）

| 函式 | 來源 |
|---|---|
| `BackTitle` | [[todo-2026-10-06-backtitle-15min-timeout-after-infinitepass]]（停在諮詢頁行為待裁示） |
| `InfiniteEnter`、`InfinitePass` | [[todo-infinitepassgetcheck-undefined]]（F2，使用者 08-29 裁示先記錄不修）、[[done-1780481669791-infinitepass-location-lead]]、[[todo-2026-10-06-backtitle-15min-timeout-after-infinitepass]] |
| `FinishBattle`、`TribeTower` | [[done-2026-10-08-finishbattle-100-cap-0531-0542]] |
| `FrontlineBaseGetHeart`、`FrontlineBaseGetHeartStep`、`FrontlineBaseGetHeartPeopleAsk` | [[todo-frontlinebasegetheart-finish-never-increments-loop-exhausts-cap]]、[[done-f13-residual-followups]] |
| `FrontlineBaseRecycleRoomUpdateEnter`、`FrontlineBaseRecycleRoomUpdate`、`FrontlineBaseRecycleRoom` | [[done-f16-recover-path-passive-verification]]、`PROJECT.md` §9、`Nikke.py` 內 511–526 行註解（維持 `StepsRun`，兩個 stage 共用同一張圖） |
| `Buy`、`BuyCheck`、`BuyNormalStep`、`BuyNormal`、`BuyPVP`、`BuyDiamond`、`BuyJunk`、`MoneyBuy`、`MoneyBuyStep`、`CloseLevelUpBuy` | [[todo-buy-series-f12]]（不可逆購買） |
| `InterceptionBOSS`、`InterceptionBOSSin` | [[done-interceptionboss-fail-0831-f10]] |
| `PVPchampion`、`PVPchampionCheck` | [[todo-pvpchampion-fail-0831-f11]] |
| `BalalinkPostClick`、`Balalink` | [[todo-balalinkpostclick-f15-fix-triggered-still-failing-f17]] |
| `MissionSpeEnter`、`MissionSpe` | [[todo-missionspe-enddate-f6]]、[[todo-missionspe-dead-switch]]、[[done-missionspe-comment-typo-f9]]（限時活動，使用者 WIP） |

以上 FLOW 候選 1 個 ＋ 不做清單 29 個 ＝ defer 30 個。

## accept 清單（28 個；理由寫在函式表）

`IsTuesday`、`savelog`、`GetRewardClick`、`GetRewardOpen`、`GetRewardQuick`、`GetRewardDefense`、`FrontlineBaseEnterBase`、`FrontlineBaseMissionComplete`、`FrontlineBaseMissionSetOff`、`FrontlineBase`、`EnterArk`、`PVP`、`PVProokie`、`SimulationRoomBattle`、`SimulationRoom`、`SimulationRoomQuick`、`GetDailyMission`、`OpenBoxEnter`、`OpenBoxItem2`、`OpenBox2`、`PersonalChallenge`、`ChromeOpen`、`ChromeClose`、`is_valid_post_url`，以及遠端連線層 4 個（`LoginCheck`、`EnterGame`、`CloseRemoteChrome`、`ExitAPP`；Contract 不做清單，無待裁示 todo）。

## 稽核中的 finding（各自分開記錄，不合併因果）

1. `InfinitePassGetCheck` 在 `Nikke.py` L249 被呼叫但未定義 → defer，既有 [[todo-infinitepassgetcheck-undefined]]。
2. `SimulationRoom` 主流程 L1313 已註解、0 個活躍呼叫端，`SimulationRoomBattle` 在正式排程下不可達 → accept，只記錄。
3. `FrontlineBaseGetHeart` L501 `finish + 1` 為無作用運算式 → defer，既有 [[todo-frontlinebasegetheart-finish-never-increments-loop-exhausts-cap]]。
4. `FrontlineBaseLevelUp` 在 2026-10-01～10-11 的 log 有 4 個早晨窗口（10-02 05:37:19、10-04 06:15:26、10-06 05:43:09、10-07 05:50:07）各出現同一組 5 筆 `Failed:`（圖 1753454523555 → 1777959787193 → 1777959815126 → 1777960092026 → 1777960070810，約 15 秒間隔），其餘 15 個窗口 0 筆；失敗截圖皆為前哨基地的基地頁、看不到「進入」按鈕。**不推定因果**，也不延長 timeout；→ defer，見下方被動觀察欄。
5. `FrontlineBaseGetHeartStep`、`PVPchampionCheck`、`MissionSpe` 通過 C4 但屬不做清單，只能記錄 → defer。
6. 本機 10-11 04:41 的 captures（`044115_1753454523555.p.png`、`044142_1753454475275.p.png`）畫面停在好友對話框；這是 Contract 外的觀察，只記錄、不推定與任何函式的因果 → defer。
7. `FrontlineBaseRecycleRoomUpdateEnter` 現有 FLOW 的 3 個 stage 沒有 `check` 欄位（既有決定，屬不做清單）→ defer，見 [[done-f16-recover-path-passive-verification]]。
8. `SimulationRoomBattle` 自己的 start 標記在 L763 被註解 → accept，只記錄。

## 被動等待觀察欄

- 本次沒有 fix，所以沒有「下次真實 run 要核對的 log 標記」。
- 若之後有人要重啟 `FrontlineBaseLevelUp` 的 FLOW 化，先看：日誌中 `FrontlineBaseLevelUp_start` 之後同一窗口內 `Failed:` 的第一個圖是否仍為 `1753454523555.png`（「進入」），並取得該次失敗當下的截圖（現有 captures 皆為基地頁、無「進入」按鈕）。窗口一律用 `HH:MM:SS` 判定，不以行序（主 log 新行在上）。
- 以上只是觀察建議，不是因果推定。

## Contract 外觀察

- 本機 10-11 04:41 的 captures 停在好友對話框（見 finding 6）；是否為 Nikke 流程問題未知，未處理。

## 裁示結果（2026-11-06，/game-fix 檢查可收尾 item）
- 使用者原話：「理論上所有連續的 waitclick 都最好換成 STATE FLOW」。
- 意義：推翻「稽核 0 候選」的結論；原則改為連續 wait-click 序列皆為轉換候選。本 item 不結案。
- 這次沒有動任何程式碼；下一步需重新盤點連續 waitclick 的函式清單（排優先序、一次一個、走 `XxxNew` 並存，接主流程需許可，最小幅度）。待裁示：先轉哪幾個函式。

## 2026-12-04 /game-fix --all nikke 重新盤點（唯讀）
連續 `pic_click(..., "wait")` 的最長段數（中間只有 wait／print／savelog 視為連續）：
- 6：`FrontlineBaseLevelUp`（已有 FlowNew 版，舊函式保留中）
- 5：`FrontlineBaseGetHeartStep`、`InfiniteEnter`、`SimulationRoom`／`SimulationRoomBattle`（後兩者排程不可達）
- 4：`FrontlineBaseGetHeartEnterList`、`SimulationRoomQuick`（已有 QuickNew）
- 3：`BuyDiamond`、`MoneyBuyStep`（已有 FlowNew）、`MissionSpeMissionNew`、`FrontlineBaseRecycleRoomUpdate`、`PVPchampionCheck`（已有 New）
- 2：`PersonalChallenge`（已有 New）、`MissionSpeChallengeNew`、`GetDailyMission`（已有 New）、`BuyPVP`、`MissionSpe`、`BuyJunk`、`PVProokie`、`PVP`
先轉哪一個併入收尾提問。
- 「連續 wait-click 先轉哪些」不需裁示：11-06 使用者「理論上所有連續的 waitclick 都最好換成 STATE FLOW」，順序由 game-fix 自行排（12-04 simply-check 指出）。

## 2026-12-12 /game-fix --all 查證
本輪已把 MoneyBuy 晉升為 state flow 正式版。
