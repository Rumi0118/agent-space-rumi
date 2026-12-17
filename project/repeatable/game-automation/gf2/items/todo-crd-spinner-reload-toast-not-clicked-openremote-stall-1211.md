# CRD 網頁轉圈＋「作業時間過長…重新載入」小視窗沒人點，BackTitle 空等 15 分鐘＋再 7 分鐘（12-11 12:32）

建立：2026-12-11（`/game-fix --all gf2`）。狀態：處理中。使用者 12-11 問：「CRD 的『重新載入』我記得在原本的 utility openremote 裡面是會去點擊的，是不是又被改壞拿掉了」。與 `todo-crd-gray-blank-screen-after-openremote-backtitle-stall-1123.md`（全灰畫面）分開記：畫面不同，不合併成同一因果。

## 調查結果：沒有被改壞拿掉，是點的那張圖對不到這個小視窗
- `libs/utility.sikuli/utility.py` `OpenRemote()`（約 46–87 行）仍有點重新載入：裝置清單找不到 `Enter_chrome_BX303-1.png` 時，迴圈最多 10 次，每次 `exists(...,10)` 等 10 秒，失敗就 `common.pic_click(img("1756267837785-1.png"),0)`。
- `1756267837785-1.png` 是**藍字白底的「重新載入」連結**（裝置清單頁用的）。12-11 卡住的畫面是頁面轉圈＋左下角**深灰色小視窗（toast）**「作業時間過長。你可以繼續等待，或是重新載入這個網頁。」，按鈕是**淺藍字、深灰底**（截圖 `Detail\123501_BackTitleStuck2.png`，按鈕約 (487,991)）。底色與字色不同，樣板對不到，10 次點擊全部落空。
- git 歷史（utility.py）只有 d25a2dc（07-27 改 for 迴圈加 return）、f90ac3e、860286f（移除不相關 import），沒有刪過重新載入的點擊。CHANGELOG 07-27 已註明「清單有時要按重新載入才會刷新」。

## 時間線（12-11 單跑，GF2 主 log）
- 12:32:13 `OpenRemote ClickRemote` → 10 圈 × (10 秒＋點擊) ≈ 2 分鐘 → 12:34:16 `OpenRemote wait fail`（`return False`）。
- `EnterGame()` 呼叫 `utility.OpenRemote()` **不檢查回傳值**，接著 `exists(1734311968999.png)` 找不到啟動器圖示，整段跳過，進到後面 `BackTitle()` 迴圈。
- 12:35 `BackTitleStuck2` 截圖同為轉圈畫面；12:47:31 `BackTitle` 15 分鐘逾時 → `EnterGame RebootRemote Fail`、`BackTitle_WhileForceBreak_Reboot`（重開遠端救援在這個頁面上也失敗）；之後 7 分鐘無動靜。
- 12:54:17 由我手動點頁面「重新載入」→ 裝置清單回來 → 12:54:42 `OpenRemote Click-ASUS-BX303U` → 之後正常（13:02 LoginOk）。總共空耗約 22 分鐘。
- 同日 11:32:25 `OpenRemote ClickRemote` → 11:34:25 `OpenRemote wait fail`，但 11:34:26 起啟動器正常出現並登入（那次遠端分頁已連上，清單找不到不影響）。所以 `wait fail` 本身不等於卡死，卡死是「連 wait fail 之後也沒有任何東西能讓畫面前進」。

## 不能說
- 不能說這個小視窗每次都會出現、也不能說成因（CRD 網頁服務端逾時？網路？）——只有 12-11 這一例有截圖證據。
- 全灰畫面（11-23 item）是否同一機制：畫面不同，沒有證據。

## 處理方向（依規則 6：另建 XxxNew；每個條件要有出處，規則 15）
1. 新增樣板圖 `CrdReloadToast.png`：從 `123501_BackTitleStuck2.png` 擷取 toast 上的「重新載入」按鈕（深灰底淺藍字）。出處＝使用者 12-11 要求「避免以後卡在這裡」＋上面截圖。
2. 新函式 `CrdReloadToastNew()`（utility.py，仿既有 `CrdOfflineRetryNew`、`DismissWin10EolNew` 寫法）：畫面有該按鈕就點、記 log `CrdReloadToastNew click reload`。
3. 接入點：`OpenRemote()` 的等待迴圈內（與既有點「重新載入」並列），以及 `BackTitle()` 的每圈檢查（因為 12-11 卡住時人在 BackTitle 迴圈裡，`OpenRemote()` 沒再被呼叫）。接入前要過 /initiative 與 simply-check。
4. `EnterGame` 對 `OpenRemote()` 回傳 False：現況直接略過；**不加新逾時／跳出條件**（規則 10），只確認 BackTitle 迴圈會因 (3) 恢復。
5. live 驗證要看到**實際走到復原分支**（規則 7）：需要等該畫面再次出現；不能人為製造時，驗證方式＝離線以該截圖對樣板比對命中（作為「樣板有效」證據），並在 log 觀察期等實際 `CrdReloadToastNew click reload` 事件。

## 觀察檢查
觀察檢查：起算=2026-12-12 天數=2 事件=CrdReloadToastNew_click

## 進度
- 2026-12-11：調查完成（上述）。尚未改程式。
- 2026-12-11 13:35：已實作。新增 `libs/utility.sikuli/CrdReloadToast.png`（取自 `123501_BackTitleStuck2.png` 的 toast 按鈕）與 `utility.CrdReloadToastNew()`，在 `OpenRemote()` 最前面呼叫（分頁已開時不會進等待迴圈，BackTitle 每圈經 `EnterGameNew2→OpenRemote` 都會檢查）。回歸單跑：流程正常到 `RunTest_Done`、ExitAPP、鎖已放；`T_toast=False`（目前無該畫面）。**未驗證：點擊分支**，要等實際再出現並看到 `CrdReloadToastNew click reload`（觀察檢查行已宣告）。

## 2026-12-11 /game-fix --all 追加
- 離線比對（SikuliX Finder 對 12-11 Detail 的 6 張 `BackTitleStuck2` 截圖）：樣板 `CrdReloadToast.png` 對來源圖 123501 得 1.000，其餘 5 張最高 0.617（皆非小視窗畫面）→ 預設門檻 0.7 不會誤點。
- `CrdReloadToastNew()` 已在 `OpenRemote()` 開頭呼叫；接入後多輪單跑（含 14:16、14:35 的 RebootRemote 後重連）OpenRemote 皆正常，但**點擊分支尚未 live 驗證**，待下次小視窗自然出現（預期 log：`CrdReloadToastNew click reload`）。狀態：觀察中，不稱已修復。
- 另見 `todo-crd-gray-blank-screen-…-1123.md` 12-11 追加：12-11 02:56 截圖是另一種提示（工作階段已結束／重新連線），OpenRemote 下一步點裝置後正常接上，暫不處理。
觀察檢查：起算=2026-12-11 天數=5 事件=OpenRemote_Click-ASUS

## 2026-12-13 /game-fix --all gf2
- 12-12、12-13 log 無 `CrdReloadToastNew_click`（樣板仍未在自然轉圈畫面命中過），觀察未滿。12-13 早輪的灰畫面是另一個症狀，記在 crd-gray item。
