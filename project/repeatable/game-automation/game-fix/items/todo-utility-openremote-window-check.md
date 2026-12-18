# utility-openremote-window-check（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/utility-openremote-window-check`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 個資已換成佔位符。

---

# utility OpenRemote：點圖示後確認 CRD 視窗有開

## 背景

- Item：`project/repeatable/game-automation/gf2/items/todo-utility-openremote-crd-window-not-appear-20261213.md`（使用者 2026-12-13：「遠端連線有問題紀錄一條 item 修 utility」）。
- 授權：使用者 2026-12-13 `/project-run 找一條 game-fix item 來處理`；依 skill `game-fix` 規則 6，走另建 `OpenRemoteNew`、live 驗過再接入。
- 症狀（GF2 單跑 12-13）：12:48:51、12:51:14 兩次 `OpenRemote ClickRemote` 後視窗沒開，各等到 `OpenRemote wait fail`；12:53:40 第三次成功。

## 已量到的事實

- `Detail\125105_RebootRemoteByC.png`、`125331_RebootRemoteByC.png`：樣板 `Enter_chrome_icon-1.png` 最佳匹配 0.994 @(221,1061)（下一名 0.674）＝工作列釘選圖示；畫面上沒有 CRD 視窗。點的位置是對的，視窗沒開的原因未知。
- 視窗開著（GF2 單跑 13:37、13:41 兩次唯讀量測）：可見最上層視窗標題是 `Chrome 遠端桌面`（chrome 行程）；13:36 前沒開時列表沒有它。
- 現行 `OpenRemote`（`libs/utility.sikuli/utility.py:46`）：迴圈 10 次，每次等清單 10 秒、找不到就點重新整理鈕；視窗沒開時重新整理鈕不存在，10 次全是空等。

## targets

1. `libs/utility.sikuli/utility.py`：新增 `CrdWindowState()`、`OpenRemoteNew()`（及其 state flow 步驟函式）；驗證通過後接入 `OpenRemote`。
2. `libs/utility.sikuli/crd-window.ps1`（新檔，UTF-8 BOM）：EnumWindows 找可見、標題含 `遠端桌面` 且不以 ` - Google Chrome` 結尾的視窗；exit 0＝有、exit 3＝沒有。
3. item 檔、`plans/utility-openremote-window-check/`。

不動：`common.py`、各遊戲腳本、`CloseRemote`／`RebootRemote*`。

## 設計

- `CrdWindowState()`：用 utility 已匯入的 `ProcessBuilder` 跑 `crd-window.ps1`，回 `"present"`（exit 0）、`"absent"`（exit 3）、`"unknown"`（其他或例外，寫一行 log）。只有 `"absent"` 才點工作列圖示（視窗開著時點釘選圖示會把它最小化）。
- `OpenRemoteNew()`：先 `CrdReloadToastNew()`（同現行），再 `common.run_flow(FLOW, lambda: None)`（規則 18）：
  1. `Window`：check＝`CrdWindowState()=="present"`；action＝點圖示（現行同一行）。
  2. `List`：check＝看得到主機圖 `Enter_chrome_BX303-1.png` 或已連線工具列 `1753932378459-1.png`；action＝現行的 10 次迴圈，唯一差別：清單 10 秒沒出現時，`absent` → 再點圖示，否則 → 點重新整理鈕（現行行為）。用完仍回 `False` 並寫 `OpenRemote wait fail`。
  3. `Connect`：check＝恆 False（一定執行）；action＝現行的點主機、放大、登入點擊、`DismissWin10EolNew()`，原樣搬入。
- 沿用現行的 10 次與 10 秒，不加新的次數、時間門檻。

## outcomes 與 verification

| # | outcome（kind） | verification |
|---|---|---|
| O1 | `crd-window.ps1` 能分辨有/沒有（measured） | 實機兩個狀態各跑一次：視窗開著 exit 0、關著 exit 3 |
| O2 | 視窗沒開時會再點圖示（observed） | 持鎖單跑測試腳本：先確認視窗關著，直接呼叫 `List` 步驟（略過第一次點擊，模擬點了沒開）；log 出現再點圖示、之後 `Click-ASUS-BX303U`，截圖看到遠端畫面 |
| O3 | 正常路徑不退步（observed） | 持鎖單跑 `OpenRemoteNew()`：視窗關著起跑一次、已開著起跑一次；兩次都回 True、後者不最小化視窗（跑完標題仍在且截圖看到遠端畫面） |
| O4 | 接入主流程（observed） | O1–O3 綠、`/initiative`＋`simply-check` 過後，`OpenRemote` 換成新版；最後交付版再單跑一次 `OpenRemote()` 成功 |
| O5 | 靜態檢查（measured） | 接入前跑 `flow-check.ps1`（對快照）與 `dup-check.ps1`，結果附上；本次新增程式碼無與別處重複區塊 |
| O6 | 記錄（recorded） | item 更新做法、實測結果、觀察期宣告行；不寫「已修復」超出 live 看到的範圍 |

## 執行順序與限制

1. 依 `skills/game-fix/references/sop-known-good-snapshot.md` 快照 `utility.py`。
2. 寫 ps1、做 O1。
3. 寫 `OpenRemoteNew`（不接入）。
4. 畫面與鎖空閒時（無 `RemoteRun_lock.txt`、無 `java -r`）跑 O2/O3；測試前確認使用者 IDE 沒開著要改的檔；每次單跑收尾 `CloseRemote`，有開遊戲才需 `ExitAPP`（本測試不開遊戲），之後放鎖。
5. 測試腳本與測試截圖跑完移除（規則 8）。

## 風險

- `utility.py` 四支腳本共用：語法錯會讓排程全掛 → 接入前用 SikuliX 實際 import 單跑過。
- `run_flow` 在冷啟動會多寫一行 `unknown stage` 類 log，屬預期。
- 每次 `OpenRemote` 多一到兩次 PowerShell 呼叫（約 1–2 秒）。
- `unknown` 時退回現行行為（只點重新整理）。

## Evidence

- O1（measured）：SikuliX 內呼叫 `CrdWindowState`：視窗開著 `present`、關著 `absent`（17:05–17:07 T0–T4）。
- O2（observed）：吞掉第一次圖示點擊 → 17:07:19 `OpenRemote window not open, click icon again` → 17:07:30 `Click-ASUS-BX303U`，list/connect=True、state=present。
- O3（observed）：關著／已開著／最小化三例 `r=True state=present`（17:06:03、17:06:19、17:06:52）。「被其他視窗蓋住」未單獨測。
- O4：未做。simply-check `simply-1 | no`（清單 10 次上限沒有裁示出處），待使用者裁示後才接入。
- O4（observed，2026-12-13 晚）：已接入（`OpenRemote` 轉呼叫 `OpenRemoteNew`，舊版 `OpenRemoteOld`）；15 分鐘出口依使用者裁示；最後交付版 22:00 單跑 `r=True state=present`。上一行「O4：未做」為接入前紀錄。
- O5（measured）：flow-check：`OpenRemoteNew` RunFlow=是，其餘為其步驟函式與偵測函式；dup-check 兩組＝`OpenRemote`／`_OpenRemoteConnectNew`（新舊並存）與改動前就有的 `RebootRemoteByChrome(New)`。
- O6（recorded）：item「2026-12-13 實作與實機結果」段。
- 與設計段的差異：FLOW 兩步（`RemoteList`、`RemoteConnect`，點圖示併入前者）；`crd-window.ps1` 為 ASCII、比對標題完全等於 `Chrome 遠端桌面` 且屬 chrome 行程（F3）。F5（改 CONTRACT 格式）未做。

## 修訂記錄

2026-12-13：使用者裁示 game-fix 只處理機制、遊戲內容由各遊戲專案處理（game-fix SKILL 規則 2）。本計畫**未核准、未執行、程式未改**，隨 item 交給 GF2。

### QA 計畫審核第 1 輪：CHANGES REQUIRED（GF2 接手時先處理）

- F1 視窗最小化／被蓋住時新版不再點圖示，會一直 wait fail：第一次點擊維持現行條件（畫面沒工具列就點）；視窗偵測只用在 10 次迴圈內決定再點或按重新整理。O3 加最小化、被蓋住兩例。
- F2 `unknown` 行為前後矛盾；`Window` action 須固定回 True。
- F3 「含 `遠端桌面`」會誤認本機 mstsc：只比對 chrome 行程＋`Chrome 遠端桌面`，排除條件刪掉。
- F4 步驟函式要放模組層級；O2 改成呼叫 `List` 再呼叫 `Connect`。
- F5 改成 CONTRACT.md 格式（Contract 區塊、audit／fix、audit_ref、completion）。
- F6 舊版函式改名保留到觀察期滿（規則 6、11）。
- F7 新舊版重複屬晉升前預期，O5 要寫明。
- F8 `wait fail` 加 CapturePic；保留 `ClickRemote`／`already open` log；再點圖示另寫一行。
- F9 ps1 用 `-NoProfile -ExecutionPolicy Bypass -File <絕對路徑>`，O1 從 SikuliX 內驗回傳值。
- F10 關 IDE 在改檔前；改完立即做語法確認；先跑 `/game-log-review`；單跑用 64 位元 java。
- F11 item 的 `RebootRemoteByChrome` 部分要寫 accept 或 defer 與理由。

2026-12-13 18:00 補記：清單重試的 10 次上限已依 game-fix 規則 10 拿掉（`_OpenRemoteListNew` 改成一直重新載入直到清單或已連線視窗出現），重測 6 種情境通過、simply-check `simply-1 | yes`。仍缺規則 10 要求的「卡住一定時間 → 關掉視窗重開」出口，時間長度待使用者裁示；裁示前不接入正式 `OpenRemote`。此行取代上面「10 次上限待裁示」的敘述。

2026-12-13 21:40 補記：使用者答 AskUserQuestion「打開遠端桌面時，如果電腦清單一直出不來…要卡多久後改成「把視窗關掉、重開一個」？」＝「15 分鐘（建議）」。已加進 `_OpenRemoteListNew`：累計卡 15 分鐘 → 截圖、記 `OpenRemote list stuck, close and reopen`、`CloseRemote()`、重新計時、重開。實跑（假時間＋假的清單不出現）L1 卡住重開／L2 已開／L3 最小化／L4 關閉 皆停在已連線桌面、無鎖殘留（21:37–21:40）。真的卡滿 15 分鐘未發生過。此行取代上面「時間長度待使用者裁示」。
- 2026-12-13 使用者裁示「加回來（建議）」：直接啟動後備（`_CrdLaunchNew`＋`crd-launch.ps1`）加回；LaunchTest 兩例 `r=True state=present`、無鎖殘留；simply-check `simply-1 | yes`。
