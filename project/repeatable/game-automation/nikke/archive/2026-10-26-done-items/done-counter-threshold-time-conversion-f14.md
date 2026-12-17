# F14 殘留 — 計數器門檻換算成真實時間過長，要不要改時間制

**狀態**：fix（已修復並 commit＋push，2026-09-28；**2026-09-29 這兩天仍未觸發，無法驗證**，見文末）
**發現日期**：2026-09-07

## 2026-09-29 驗證結果（`plans/nikke-log-review-round2-efficiency` Contract O1）

用 `game-log-query.ps1 -Action search -Pattern "over time|GetRewardOpenFail"` 核對 09-28／09-29 兩天原始 log，兩天都是 0 筆命中——`EnterGame()` 的 126 分鐘 timeout 分支（`savelog(...,'Start Game','over time')`）跟 `GetRewardOpen()` 的 5 分鐘 timeout 分支（`CapturePic(...+"_GetRewardOpenFail")`）這兩天都沒有被觸發。這兩個分支本來就只在異常情況（卡住超過原本 360/10 次計數器對應的真實時間）才會走到，這兩天正常結束，走不到很合理。**這兩天無法驗證這個修復的行為是否符合預期**，維持「已實作並部署，等真的卡住時查 log」的狀態，不代表有任何問題。

## 2026-09-28 修復

`EnterGame()`（第二個 while 迴圈）的 `tmp>360` 跟 `GetRewardOpen()` 的 `tmp>10` 都改成比照 F13 已驗證的 `time.time()` 時間制寫法。**刻意不縮短總等待時間**，只是把「靠迴圈次數累加、換算出來的真實秒數會隨每輪耗時飄動」改成「直接量測經過秒數」：`EnterGame()` timeout 設 126 分鐘（沿用先前實測換算值，不是新裁量）、`GetRewardOpen()` 設 5 分鐘（約等於原本 10 輪 × 最多 28 秒/輪的量級）。`EnterGame()` 迴圈中途偵測到有進度時重設 `start_time`（對應原本重設 `tmp=0` 的語意）。

commit `88845a0`（`game-automation` repo，已 push origin+nas，跟 F15 同一個 commit 一起送出）。

**尚未驗證**：照 `commands/game-shared-change-guard.md` §C，這兩個逾時分支本來就只在異常情況才會觸發，還沒有真實案例走到過這條新程式碼，只能說「已實作並部署，等下次真的卡住觸發這兩個逾時分支時查 log 確認行為符合預期」。

## 內容

`EnterGame()` 的 `tmp>360`、`GetRewardOpen()` 的 `tmp>10` 這兩個計數器換算成真實等待時間都過長（分別約 126 分鐘／隨 `BackTitle` 耗時而定），跟 [[done-frontlinebase-getheart-hang-fix-f13]] 是同一類陷阱（「計數器保護在真實世界跟沒保護差不多」）。9/6 那次靠運氣在 15 小時內自己恢復（見 [[done-client-load-failure-incident-f14]]），不確定下次是否一樣幸運。

## 待使用者決定

要不要主動比照 F13 全部改成時間制（`time.time()` 判斷經過秒數，而非累加計數器次數）？
