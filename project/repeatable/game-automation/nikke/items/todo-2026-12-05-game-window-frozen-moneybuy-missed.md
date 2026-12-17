# 2026-12-05 遊戲畫面停住不反應，每日／每週付費商店免費項目沒領

專案目標：維護 Nikke 24h 點擊腳本，記錄異常、查原因，再決定修／接受／延後。

## 事實
- 05:41:40 MoneyBuy Daily 開始；`054210`／`055354_MoneyBuyFlowFai`、`054643`／`055658_BackTitleHomeSt` 四張（05:42～05:56）遊戲視窗內容看起來相同（付費商店「限時禮包」STEP UP 頁），遠端工作列時鐘有走。
- 禮物分頁圖示在失敗截圖上比對 0.935（門檻 0.90），樣板找得到，點了畫面沒換。
- `MoneyBuy_Daily flow failed 3 tries`（05:53:37）；接著 Weekly 卡在 BackTitle，06:09:53 `BackTitle_WhileForceBreak`、06:13:20 重開遠端機；重開後 06:24:32 Monthly 正常偵測到分頁。
- 影響：本輪早班 Daily／Weekly 沒領；晚班（約 19:30 起）同一遊戲日會再跑一次，待晚上確認。

## 推測（未證實）
- 遊戲程式停住（點擊與返回都無效）。沒有逐像素比對，也沒有當機紀錄。

## 後續
- `MoneyBuyFlowNew`（3 次）、`PVPSpecialNew`（3 次）、`PVPchampionCheckNew`（5 次）的放棄出口是用次數規定，和 12-04 裁示（放棄要有「確實沒辦法完成」的證據，game-fix 規則 10）不一致，需改：以「畫面連續不變」這類證據決定重開遊戲後重做，而不是數次數就放棄。
- `StallWatchdogNew` 只在 log 靜默超過 900 秒時傾印，這次 log 持續在寫，沒有觸發。

## 處置（12-05 11:40～，使用者：「免費每日購買沒有買到」）
- `MoneyBuyFlowNew` 的 3 次上限改成失敗就重開遊戲再做（known-good：`D:\GameKnownGood\Nikke\2026-12-05_1143`）。
- 單跑 11:46～11:57：Daily 第一次失敗（`115125_MoneyBuyFlowFai`，畫面是大廳，入口那下點擊沒生效），走重開遊戲後 `Money Daily True`；Weekly、Monthly True。三張結果截圖（115600／115625／115650）免費項目皆 SOLD OUT，當日已領到。
- 該版缺口：入口點擊只放在 recover，`Shop` 步只會等 → 改由 `Shop` 步點入口。
- 重開路徑實跑走過一次（觸發原因是點擊沒生效，不是畫面凍結）。

## simply-check（12-05 12:0x）
- `simply-1 | no`：放棄出口（畫面 0.99 比對／停在商店外）沒有使用者原話或 SPEC 出處，是自訂條件；入口點擊在 recover 與 `Shop` 步重複。
- 12-05 已處理：放棄出口整段刪除（失敗就重開遊戲再做、留截圖）；`MoneyBuyFlowNewRecover` 刪除，recover 改用 `BackTitleNew`。編譯通過；實跑驗證結果記於下。

- 2026-12-05 18:00：最後版單跑**未執行**（15:25～18:00 等不到電腦閒置 5 分鐘的空檔）。改看晚班排程：當天免費項目已領完，只能驗到流程走完、沒有 `flow failed`，領取本身要到下個遊戲日早班。

- 2026-12-05 晚班（19:02～20:34 `Nikke_End`）：MoneyBuy Daily／Weekly／Monthly 三段走完，log 無 `flow failed`、無 `force`／`Reboot`。領取仍待下個遊戲日早班確認。
- 同一晚班：`MissionSpe_mission not run`（19:58:38，快速戰鬥按鈕未出現）；推測是 15:02～15:20 單跑已用掉當日 3 次，未用截圖確認。Balalink `like_done=True browse_done=True`（20:34:13）。

## 裁示 2026-12-05 21:32（/game-fix --all 階段 B）
使用者原話：「在找到正確解法之前先不要拿掉次數／拿掉次數前 item 不算完成」。
- 目前保留的次數出口（Nikke.py 行號為當日）：`PVPSpecialNew` range(3)、`PVPchampionCheckNew` range(5)、`GetDailyMissionNew` range(3)（提問時列出的三個）。
- 同型、提問時沒列出的：`BuyNormalRefreshNew` range(3)、`PersonalChallengeNew` range(3)、`PersonalChallengeFlowNew` range(3)、`common.StepsRun` 5 次。
- 本 item 保持未完成。要找的解法：能代表「確實沒辦法完成」的證據（12-04 裁示），讓放棄不靠次數，且不會讓整輪卡死（12-05 早班競技場入口樣板失效的情境）。尚未找到。

## 2026-12-12 /game-fix --all 查證
次數出口改用「確實無法完成」證據仍無可靠判準；本輪未改碼。

## 2026-12-14 /game-log-review（晚班）：日禮包分頁沒開一次，重開後有走到禮物分頁
- 21:38:22 `MoneyBuy_StartDaily` → 21:39:03 `MoneyBuy_Daily flow failed, restart game`（約 41 秒）。`Detail\213902_MoneyBuyFlowFai.png`：停在付費商店「限時禮包」（NT$ 付費品項）分頁，沒切到禮物分頁。
- 重開約 5.5 分鐘；21:44:44 `StartWeekly`、21:44:45 `detect GiftTab`。`StartDaily` 寫在重試迴圈外，重試不會再記一行；迴圈只有成功才離開，所以 Daily 重試走完了三步。
- 沒有誤買：失敗在切分頁那步，領取步沒執行。
- 不能說：第一次點禮物圖示為什麼沒切過去（沒有點擊前後的畫面）。
- 構想（未改碼）：切分頁步驟沒看到日分頁時，先在付費商店內再點一次禮物圖示，確認無效才走重開。
