# utility：OpenRemote 點了圖示但遠端桌面視窗沒出現，只記 wait fail / RebootRemote Fail

- 狀態：`OpenRemoteNew` 已接入 `OpenRemote`（舊版改名 `OpenRemoteOld`），觀察中，不稱已修復
- 建立：2026-12-13
- 修改目標：`Sikulix-new\libs\utility.sikuli\utility.py`（`OpenRemote`、`RebootRemoteByChrome`；Nikke／GF2／PokeCard 共用）
- 使用者原話（2026-12-13）：「遠端連線有問題紀錄一條 item 修 utility」

## 現象（GF2 單跑，2026-12-13）

| 時間 | log |
|---|---|
| 12:43:46 | `EnterGame RebootRemote XXX…`（重開遠端機，之後 sleep 300） |
| 12:48:49 → 12:50:41 | `OpenRemote ClickRemote`（12:48:51 找到圖示並點）→ 清單／重新載入鈕都找不到 → `OpenRemote wait fail` |
| 12:51:12 | `EnterGame RebootRemote Fail` |
| 12:51:14 → 12:53:07 | 同上再一輪 `wait fail` |
| 12:53:38 | `EnterGame RebootRemote Fail` |
| 12:53:40 → 12:53:47 | 第三次點圖示成功，`Click-ASUS-BX303U` |
| 12:55:10 | `EnterGame_LoginOk` |

12:43:46 那次重開的起因不屬於 utility：agent 的 NIKKE 單跑（12:28–12:34）失敗後沒有 `ExitAPP` 就放鎖，NIKKE 視窗停在遠端機擋住 GF2 捷徑（`0AutoLog\Detail\124320_EnterGameNoIcon.png`）。

## 證據

- `0AutoLog\Detail\125105_RebootRemoteByC.png`、`125331_RebootRemoteByC.png`：兩次 `wait fail` 之後，本機是**空桌面，沒有 Chrome 遠端桌面視窗**。
- 因此這兩次 `wait fail` 是本機視窗沒出現，不是裝置清單顯示離線。
- 重開後恢復可用共多花約 5 分鐘（12:48:49 → 12:53:47）。

## 程式現況

- `OpenRemote`：點 `Enter_chrome_icon-1.png` 一次後，直接等裝置清單 10×約 11 秒；迴圈內只會按「重新載入」，不會確認視窗有開、也不會再點圖示。
- `RebootRemoteByChrome`：畫面上沒有遠端視窗時落到最後的 else，只記 `RebootRemote Fail`。

## 未確認（修之前要量）

- 前兩次點擊為什麼沒開出視窗（點到哪個圖示：桌面捷徑或工作列；重開期間 Chrome App 的狀態）。log 沒有記點擊座標。

## 修法方向（未實作）

- 點圖示後確認遠端桌面視窗出現，沒出現就再點圖示；出現後才進清單等待。

## 不屬於本 item

- 12:40:34–38 的 `step not confirmed step4=None step5=None`、`CloseRemote fail`：是 agent 在 NIKKE 除錯時關掉了 GF2 當下使用中的遠端桌面視窗造成的，不是 utility 的問題。

## 相關 item（症狀不同，未合併）

- nikke `todo-2026-12-03-openremote-return-ignored-in-entergame.md`（呼叫端忽略回傳值）
- gf2 `todo-crd-spinner-reload-toast-not-clicked-openremote-stall-1211.md`（視窗有開、轉圈）

## 2026-12-13 歸屬
- 自 `game-fix/items/` 移入：內容是遊戲端修改，由本專案處理（game-fix SKILL 規則 2）。
- 已量到：`Detail/125105`、`125331` 截圖樣板匹配工作列圖示 0.994＠(221,1061)，點的位置正確但視窗沒開（原因未知）；視窗開著時最上層標題為 `Chrome 遠端桌面`。
- 修法草案與 QA 審核意見（未核准、未改碼）：`plans/utility-openremote-window-check/utility-openremote-window-check.md`。

## 2026-12-13 實作與實機結果（尚未接入）

- 已寫、未接入：`utility.py` 的 `OpenRemoteNew`、`CrdWindowState`、`_CrdTabOpenNew`、`_OpenRemoteListNew`、`_OpenRemoteConnectNew`，加 `crd-window.ps1`。舊 `OpenRemote` 未動。
- 實機（17:05–17:07，最後版）：視窗關著／已開著／最小化／第一次點擊沒生效（測試中吞掉第一次圖示點擊）四例都回 True 並看到遠端畫面；`CrdWindowState` 開＝present、關＝absent；語法 SYNTAX_OK。
- 最小化一例第一版失敗（16:57:51 `wait fail`：還原出來是已連線畫面、清單迴圈只等清單），補「看得到連線工具列就算成功」後通過。
- simply-check：`simply-1 | no`。(2) 兩步併一步：已改、已重測。(1) 「清單等 10 次就回 False」沿用舊版手寫迴圈、沒有裁示出處，且牴觸 game-fix 規則 10：**待使用者裁示，裁示前不接入**。
- `RebootRemoteByChrome`（畫面沒有遠端視窗時只記 Fail）：本輪不改，新版 `OpenRemote` 接入後呼叫端拿得到已開的視窗；再發生才另處理（F11＝defer）。


2026-12-13 18:00 補記：清單重試的 10 次上限已依 game-fix 規則 10 拿掉（`_OpenRemoteListNew` 改成一直重新載入直到清單或已連線視窗出現），重測 6 種情境通過、simply-check `simply-1 | yes`。仍缺規則 10 要求的「卡住一定時間 → 關掉視窗重開」出口，時間長度待使用者裁示；裁示前不接入正式 `OpenRemote`。此行取代上面「10 次上限待裁示」的敘述。

2026-12-13 21:40 補記：使用者答 AskUserQuestion「打開遠端桌面時，如果電腦清單一直出不來…要卡多久後改成「把視窗關掉、重開一個」？」＝「15 分鐘（建議）」。已加進 `_OpenRemoteListNew`：累計卡 15 分鐘 → 截圖、記 `OpenRemote list stuck, close and reopen`、`CloseRemote()`、重新計時、重開。實跑（假時間＋假的清單不出現）L1 卡住重開／L2 已開／L3 最小化／L4 關閉 皆停在已連線桌面、無鎖殘留（21:37–21:40）。真的卡滿 15 分鐘未發生過。此行取代上面「時間長度待使用者裁示」。

## 2026-12-13 21:43–22:01 最後交付版單跑
- 21:43–21:46 單跑卡住：log 連續 12 次以上 `window not open, click icon again`，chrome.exe 行程 0、沒有視窗；圖示比對 0.997 位置正確，21:47 手動點同一圖示也沒開。直接啟動 Chrome 遠端桌面程式後視窗出現，之後點圖示又正常。點圖示為何失效：原因未知。我停掉自己的行程、刪自己留下的鎖（未開遊戲），Ankulua 21:49:48–21:50:08 照常跑完。
- 曾改成「視窗不存在就直接啟動程式」並實跑通過，simply-check 答 `no`（`_CrdLaunchNew`／`crd-launch.ps1` 無出處）→ 已刪回「再點一次圖示」，檔案封存 `OldData\...\gf2-test-20261213\crd-launch.ps1`。是否加回，待使用者裁示。
- 刪回後最後版單跑（22:00）：`r=True state=present`，結束後視窗關閉、自己的鎖已放。flow-check：`OpenRemoteNew` 用 run_flow；dup-check 2 組（新舊版並存 11 行、`RebootRemoteByChrome` 既有 7 行）。

觀察檢查：起算=2026-12-14 天數=5 事件=OpenRemote\sClickRemote

2026-12-13 使用者裁示（AskUserQuestion）：「要不要讓腳本在「視窗沒開」時改用直接啟動程式？」＝「加回來（建議）」。選項說明：視窗沒開就直接啟動程式，不再依賴點圖示；第一次仍照舊點圖示。
- 加回後實跑 LaunchTest（吞掉第一次點擊／一般開啟）兩例 `r=True state=present`、無鎖殘留；simply-check `simply-1 | yes`。
