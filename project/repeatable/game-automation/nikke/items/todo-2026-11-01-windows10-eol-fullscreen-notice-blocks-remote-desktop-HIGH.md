# 【高優先】遠端 PC 的「已終止支援 Windows 10」全螢幕通知蓋住畫面

> 2026-11-01 使用者指定高優先處理：讓這個通知不再出現。

## 事實
- 13:04:28（11-01）截圖 `130428_RebootRemoteByC.png`：遠端 PC（ASUS-BX303U）整個畫面被「已終止支援 Windows 10」全螢幕通知佔滿，按鈕只有「稍後提醒我」「深入了解」；文字稱擴充安全性更新可用到 2027 年 10 月 12 日。
- 同一時段 12:47–13:03 `RunCMD` 找不到搜尋框連失敗 13 次、之後走 RebootRemoteByChrome，經過見 [[done-2026-11-01-noon-game-splash-restart-runcmd-fail-x13-reboot]]。
- 這個通知是遠端 PC 上的 Windows 系統彈窗，腳本的點擊清單沒有它的處理（腳本找的是遊戲與搜尋框圖）。

## 不能說
- 通知從幾點開始出現、是否為 12:47 起 RunCMD 失敗的原因：13 次失敗期間沒有截圖，只有 13:04 這一張。
- 通知是否會每天或定時重複出現：只看到一次。
- 下列方法哪一個能讓它不再出現：都未在遠端 PC 實測。

## 處置限制
- 要消除它必須改遠端 PC 的 Windows 系統設定或登錄檔；這屬系統設定變更，Claude 不代做，也沒有直接操作遠端 PC 的通道。需使用者在遠端 PC 自己操作；做完後再回頭用 log／截圖確認它不再出現。

## 待裁示（候選方法，皆未驗證；由使用者在遠端 PC 擇一）
1. 先按「稍後提醒我」：只是延後，不能當成永久解。
2. 設定 → 系統 → 通知與動作：關閉「在更新後向我顯示 Windows 歡迎體驗…」與「取得 Windows 使用提示、秘訣和建議」（名稱依版本略有差異）。是否涵蓋這個通知未知。
3. 依畫面所述加入 Windows 10 擴充安全性更新（ESU，至 2027-10-12）：可能改變此通知的內容，是否使其消失未知。
4. 登錄檔或群組原則層級的關閉方式：可行性與 Windows 版本相關，需先查證後再給具體項目，不憑印象寫。
5. 腳本側保險：在 RunCMD 連續失敗時先截圖，下次就能確認是不是被通知蓋住（需使用者許可才改程式）。

## 完成判準
- 遠端 PC 實測：通知被關閉後，連續 ≥ 3 天的 log／截圖沒有再出現此畫面，才能寫成已解決。
## 裁示結果（2026-11-21 /game-fix --all 階段 B）
- 問題：這項要不要列「本輪不動」？使用者選「都要處理」＝本輪不得跳過。做法：先做我能做的部分（唯讀查證、取證、規劃），需使用者在遠端 PC 動手／提供資料／走 game-shared-change-guard 的部分寫進 `待裁示`，收尾集中問。

## 裁示結果（2026-11-22 /game-fix --all 階段 B）
- 使用者：「你都沒有積極處理，給我積極處理的方案」。不接受把候選方法丟給使用者自己挑。
- 方向（我能做的部分，階段 C 處理）：①腳本側：新函式偵測並按掉「稍後提醒我」（按鈕是對話框操作，不是改系統設定），並讓 RunCMD 連續失敗時留截圖；②根治（改遠端機系統設定）屬 Claude 不得代做的類別，我只給可直接貼上執行的具體命令，由使用者貼到遠端 CMD。

## 2026-11-24 game-fix 階段 C 處理（DismissWin10EolNew）
- 做法（腳本側，依 11-22 裁示方向①）：從 11-01 截圖 `130428_RebootRemoteByC.png`（OldData\00 Old Game Log\Record\Detail）裁出「稍後提醒我」按鈕為 `1794100000001.png`；Nikke.py 新增 `DismissWin10EolNew()`（有看到就點，沒有就無動作），接在 `EnterGame()` 的 `utility.OpenRemote()` 之後。
- live 驗證：11:53–11:57 單跑 `EnterGame()`→`ExitAPP()`，通知當時不在畫面，函式無動作、無 Failed、進遊戲正常、鎖釋放。**正向（真的出現通知時按得掉）未驗證**：需等通知再次出現，log 出現 `DismissWin10EolNew_click remind later` 才算確認；模板是由截圖裁出，未在遠端實機比對。
- 未做：RunCMD 失敗留截圖（utility.py 共用，另案）；根治（改遠端機設定）仍須使用者在遠端 CMD 執行，Claude 不代做。
- 觀察：等 log 出現 click remind later，之後連續 3 天無此畫面才算解決。

### 2026-11-24 更正（使用者：「所有遊戲都會遇到，應該放共用」；裁示：放 utility.py）
- 函式改放共用 `libs/utility.sikuli/utility.py` 的 `DismissWin10EolNew()`，在 `OpenRemote()` 結尾呼叫；模板 `1794100000001.png` 移到 `libs/utility.sikuli/`。Nikke.py 內的版本與呼叫已撤掉。NIKKE／GF2／PokeCard 都經 `OpenRemote()`，一併受益。
- 最終版 live：12:00–12:03 單跑 EnterGame→ExitAPP，無通知時無動作、無 Failed、鎖釋放。正向（通知真的出現時按掉）仍未驗證，需 log 出現 `DismissWin10EolNew click remind later`。
- 跨腳本影響：GF2／PokeCard 多一次 `exists` 找圖（sec=0），通知不在時不點擊。
- 快照：D:\GameKnownGood\Nikke\2026-11-24_1152（含 libs）。


## 2026-11-25 review
- 早班排程日 `DismissWin10EolNew` 在每次 `OpenRemote` 後都有執行（詳細 log `Not Found: …utility.sikuli\1794100000001.png`，例如 04:47:21、04:49:09），沒有報錯，也沒有拖住流程；通知沒出現，所以正向點擊路徑仍未驗證（要等 `DismissWin10EolNew click remind later`）。

## 2026-12-04 /game-fix --all nikke 現況
通知沒有再出現（沒有 `DismissWin10EolNew click remind later`）；正向點擊路徑仍等自然事件。

## 2026-12-12 /game-fix --all 查證
log 無法判斷是否又跳通知，本輪沒有新的回報；需在遠端 PC 上處理。
