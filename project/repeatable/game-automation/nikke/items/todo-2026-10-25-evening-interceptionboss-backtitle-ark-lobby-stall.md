# 2026-10-25 晚：InterceptionBOSS 停在方舟大廳、BackTitle 不離開（第一停止點）＋BuyDiamond→BuyJunk 無 log 間隔

優先級：**高**（2026-10-26 使用者指定：對應的新函式已建好、尚未收尾）；函式：`ArkLobbyProbeNew／BackTitleTraceNew（未接線診斷）`

**優先度**：高（2026-10-26 使用者裁示：新函式已建、尚未收尾）

來源：2026-10-25 晚間 run（主 log `Nikke_2026-10-25_Log.txt`，新→舊排列）。Contract：`plans/(done)nikke-20261025-evening-stall/(done)nikke-20261025-evening-stall.md`。
範圍裁示（使用者）：主要問題是 20:21 的第一個停止點；19:00–20:21 窗內空轉次要且分開記；其後 BackTitle 逾時→ExitAPP→Reboot 救援循環不是修的對象。

## F1 2026-10-25 晚：第一停止點（20:20:49 InterceptionBOSS）

### 事實
- L134 `20:20:00 InterceptionBOSS_Start`、L133 `20:20:35 switch to:module`、L132 `20:20:49 Failed: 1778831422925.png`、L131 `20:21:05 check fail skip`；之後 L130 `20:36:38 ExitAPP_Start`。20:21:05～20:36:38 無任何 log 行（約 15.5 分鐘）。
- 截圖 `202049_1778831422925.p.png`（20:20）與 `203637_BackTitleBreak.png`（20:36）已開檔：兩張都是方舟大廳（左下有返回／首頁鈕），除時鐘外相同；沒進攔截戰。
- 原始碼：InterceptionBOSS（Nikke.py 1146）→ EnterArk（781）→ 點 1754626286606 → InterceptionBOSSin（1106–1144）。BackTitle（148–192）15 分鐘逾時；離開條件須同時 `exists("1773153628191.png")` 與 `exists(Pattern("1722240300991.png").targetOffset(-328,61))`，否則 `EnterGame()` 加約 20 個 `pic_click(...,"exist")`；BackTitle 內去重共 22 張圖，其中沒有已知的方舟大廳首頁鈕。逾時印 `BackTitle_WhileForceBreak`、`CapturePic _BackTitleBreak`、`ExitAPP()`。
- 這是該輪最後一個正常推進點；其後為救援循環（每圈約 20 多分鐘），不逐時段列舉。

### 不能說
- 不能說遊戲畫面凍結：沒有證據（兩張截圖只證明畫面相同，沒有證明沒有回應）。
- 不能說點 1754626286606 為何沒進攔截戰、不能說 1778831422925.png 為何比對不到。
- 不能說 BackTitle 為何沒有從方舟大廳回首頁：22 張圖是否有任何一張在方舟大廳 `exists` 為真，尚未實測（Contract O3）。
- 不能說與既有 [[todo-2026-10-22-backtitle-timeout-after-pvprookie-defeat-screen]]、[[todo-2026-10-06-backtitle-15min-timeout-after-infinitepass]]、[[todo-interceptionboss-daily-lock-0of3]] 同因：觸發點不同。

### 待裁示
1. 是否授權在方舟大廳以新診斷函式（另建、不改 BackTitle）實測 22 張圖的 `exists`（需 RemoteRun_lock 空閒、SikuliX IDE 關閉）。
2. 診斷結果出來後，是否另建新的「離開方舟大廳」函式並接進主流程（接線須使用者許可）。

## F5 2026-10-25 晚：BuyDiamond→BuyJunk skip 無 log 2.9 分鐘（窗內空轉，次要）

### 事實
- L139 `20:12:20 Buy_BuyDiamond`、L138 `20:15:14 Buy_BuyJunk skip`，間隔約 2.9 分鐘無 log。
- 無截圖（`exist` 探測沒有截圖），沒有畫面證據。
- 原始碼：BuyPVP（306）skip 路徑（`exists("1753858151233.png",14)` 為真）不印 log 即進 `BackTitle()`（326）；BuyDiamond（328）尾端另有 3 次等待＋GetRewardClick＋BackTitle。間隔的確切分配未查明。

### 不能說
- 不能說這 2.9 分鐘花在哪一步；不能說有異常（可能是正常等待加 BackTitle 時間）。

### 待裁示
- 是否在 BuyPVP skip 路徑補一行 savelog（屬動既有函式本體，須許可；或另建新函式取代）。

## 與其他發現的連結（同一晚窗內空轉，各自記在既有 item）
- F2 GetHeart 24 次 PeopleCheck fail：[[todo-frontlinebasegetheart-finish-never-increments-loop-exhausts-cap]]
- F3 RecycleRoom 開頭 Failed ×5：[[todo-2026-10-20-recycleroom-1753454920453-failed-x10]]
- F4 PVPchampion 錨點 4 次 Failed：[[todo-pvpchampion-fail-0831-f11]]

## 補充（範圍外，僅一行）
- 2026-10-25 23:43 查驗時，排程 Nikke run 最後一行 log 為 23:33:18 `TribeTower_Enter: 0`，無 Nikke_End，GF2 持有 RemoteRun_lock；是否為另一次停住未查。

## F1 診斷實測（2026-10-26 00:52）
### 事實
- 新函式 `ArkLobbyProbeNew`（只 exists、不點擊）在方舟大廳對 BackTitle 22 張圖：命中 3、none 19。命中：首頁鈕 1722240531432（0.936）、返回鈕 1722240545412（0.964）、X 1734404597138（0.833，BackTitle 門檻 0.90 下不會點）。離開條件 1773153628191、1722240300991 皆 none（符合方舟大廳不是標題畫面）。
- 即現況下 BackTitle L182/L183 在方舟大廳應能比對到首頁／返回鈕。
### 不能說
- 不能說 10-25 當時為何 15 分鐘沒離開：同圖當時是否比對得到、點擊是否生效、遠端是否無回應，皆無證據（本次也未記錄命中座標與點擊後結果）。
- 不能說「圖片比不到」是成因（現況被否定）。
### 待裁示
1. 是否再做一次「方舟大廳實際跑 BackTitle 一輪、記錄每步點擊與畫面變化」的新診斷函式；2. 與遠端桌面連線不穩（單跑中 00:25–00:46 曾轉圈）是否關聯，需另查。
## F1 追蹤實測（2026-10-26 02:03，BackTitleTraceNew）
### 事實
- 01:54 重跑 exists 診斷結果與前次相同（命中座標：首頁鈕 @322,913、返回鈕 @251,914）。
- 02:03 在方舟大廳單跑 BackTitle 一圈的逐步記錄：loop1 只有首頁鈕 1722240531432 被點（0.94），loop2 離開條件兩張皆為真並點擊離開，全程約 1 分鐘。
### 不能說
- 不能說 10-25 當時為何 15 分鐘沒離開：現況無法重現；遊戲／遠端當時是否無回應無證據。
### 待裁示
1. 無修法可做（沒有可重現的缺陷）；是否把 F1 降為「觀察中」，若再次出現（BackTitleBreak 截圖停在方舟大廳）再用 BackTitleTraceNew 當下追蹤。2. `ArkLobbyProbeNew`／`BackTitleTraceNew` 兩個診斷函式是否保留於 Nikke.py（未接線）。其內 `CapturePic`（`_ArkLobbyProbe`、`_BTTrace…`）保留理由：函式未接線、僅單跑診斷時才執行；若移除函式則一併移除。BackTitleTraceNew 為近似複製（缺登入獎勵分支與露西分支的後續點擊），原 BackTitle 本體未直接實跑。00:23 該次單跑因遠端連不上走了 BackTitle 逾時＋Reboot.bat／RebootRemote 救援，非乾淨單跑。
## 狀態
- 未驗證、未處理；本 item 無任何修復或實跑成功記錄。

## 2026-10-26 診斷函式已移除
### 事實
- ArkLobbyProbeNew、BackTitleTraceNew 依使用者指示已從 Nikke.py 移除；10-26 單跑結果（方舟大廳 22 張 hit 3、2 圈離開）仍保留在上文與 STATE。
### 不能說
- 10-25 當時卡 15 分鐘的原因仍未查明；再要追蹤需重新建診斷（須使用者允許）。
### 待裁示
- 無。

## 2026-11-09 /game-log-review nikke 追加（只交叉參照）
- 11-08 晚 `23:28–23:55` GetHeart 停滯後 BackTitle 落在休息區的型態與本 item 相似，完整事實記在 `todo-frontlinebasegetheart-finish-never-increments-loop-exhausts-cap.md`（2026-11-09 追加）。兩者是否同因：**不能說**。待裁示：無。

## 2026-11-20 /game-fix --all 逐條複查（本條＝10-25 InterceptionBOSS 方舟大廳停住）
### 事實
- 掃 NAS 10-26～11-18 與本機 11-19、11-20：`1778831422925.png` Failed 只在 10-25（原事件）與 11-07 21:33:44 各 1 次；11-19、11-20 為 0。
- 11-07 那次：21:33:18 `1754626286606` Failed → 21:33:29 `switch to:module` → 21:33:44 `1778831422925` Failed → 21:33:58 `check fail skip`，之後 21:34:00 `TribeTower_Start` 正常往下走，**沒有**接 15 分鐘 BackTitle 停住（該日 BackTitle_WhileForceBreak 在 11-07 僅 1 次，時間點與此無關，未逐筆對）。
- 11-12～11-20 InterceptionBOSS 皆 `battle 1～5 result:True` 或 `DailyDone Skip`，無 `check fail skip`／`not enter`。11-19、11-20 早班 `battle 1~5 result:True`。
- 原始碼（Nikke.py `InterceptionBOSS`，約 1146 起）：`EnterArk()` → `pic_click("1754626286606", wait 14s)` → `InterceptionBOSSin()`；為假時 `write_log('InterceptionBOSS not enter')`，`CheckDailyFinish(...,"lock")`（進不去也記完成），接 `BackTitle()`。`check fail skip` 印在 1249 行（屬 `InterceptionBOSSin` 內）。

### 不能說
- 不能說 10-25 那次 15 分鐘停住的成因：仍無證據（診斷函式已移除，現況不可重現）。
- 不能說已修復：沒有改任何程式，單純是近 25 天沒再出現「停在方舟大廳＋BackTitle 15 分鐘」這個組合。
- 11-07 的入口失敗是否與 10-25 同因：不能說（兩次都是 `1754626286606` 沒點到，但 11-07 沒有後續停住）。

### 規則 10 檢查（timeout 出口）
- `InterceptionBOSS` 進入失敗（`InterceptionBOSSin` 假）時「記完成後離開」＝放棄式出口，當天不再重試攔截戰（11-10 為避免 0/3 死鎖而加，見 [[todo-interceptionboss-daily-lock-0of3]]）。屬違反規則 10 的跳過式出口，但那是使用者既有程式碼、已有該 item 的裁示脈絡，本次只記錄，不改。

### 處置
- 不封存、不改碼、未實跑（沒有可重現的缺陷，無需實跑）。狀態＝觀察中；若再出現 `BackTitleBreak` 截圖停在方舟大廳才重開。
### 待裁示
- 收尾時合併問：(1) 本 item 是否降為「觀察中」並移出本輪（建議）；(2) `InterceptionBOSS` 進入失敗的「記完成就放棄」要不要改成復原後重試（規則 10；牽涉每日 0/3 鎖的既有裁示）。

## 裁示結果（2026-11-21）
- 使用者選「降為觀察中，放棄出口先不動」：本 item 降為觀察中、移出本輪；`InterceptionBOSS` 進入失敗「記完成就放棄」出口（違反規則 10）暫不改。再出現 BackTitleBreak 截圖停在方舟大廳才重開。上方 11-20 節的 `待裁示` 已裁示。

## 裁示結果（2026-11-21 /game-fix --all 階段 B，第二次盤點；上一節「降為觀察中」僅當時那一輪）
- 問題：InterceptionBOSS「進不去就記完成」放棄出口，這一輪要不要改成復原重試？
- 使用者原話：「攔截戰每個禮拜二重置會需要手動打贏一場，後面才有辦法快速戰鬥，幫我看一下這邊怎麼規劃」
- 據此：不是選「改」或「不動」，而是要我查週二重置後「需先手動打贏一場才能快速戰鬥」對現行流程的影響（進入失敗／0 場可快打時的行為），並規劃處理方式。結果記在 [[todo-interceptionboss-daily-lock-0of3]]，本輪處理。

## 2026-12-04 /game-fix --all nikke 現況
攔截戰改走 `InterceptionBOSSNew`（12-04 接線，進入失敗不再記完成），等 12-05 早班 log 確認；本 item 的停滯畫面近日未再出現。

## 2026-12-12 裁示
使用者對「結掉或繼續掛著」答：「繼續掛著」（等復發取證；本輪不改）。
