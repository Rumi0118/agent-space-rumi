# 11-03 晚班首輪：EnterGame_StartGame 後約 100 分鐘無 log，畫面被 Edge（Bing 搜尋 MuMu 路徑）蓋住

> 2026-11-06 /game-log-review nikke 建立。

## 事實（2026-11-06 /game-log-review）
- 11-03 晚班第 1 輪：19:54:16 `EnterGame_StartGame` 是最後一個正常推進點，之後主 log 約 100 分鐘沒有任何新行；scheduler 回報 screen unchanged N ticks。
- 21:38:33 scheduler `Stop-GameScripts`（killed 11，semaphore cleared），誰按的 log 不記錄。22:36 重跑乾淨結束。
- 截圖 `Nikke_stale-capture_20261103_201202.png`（20:12）：遠端桌面上一個 Edge 視窗，Bing 搜尋 MuMu 模擬器安裝路徑，並蓋著 Edge「設為預設瀏覽器」對話框。
## 不能說
- 不能說這個 Edge 視窗就是卡死原因：只有 20:12 一張截圖，沒有 19:54–20:12 之間與之後的畫面。
- 不能說誰開的 Edge／誰搜尋 MuMu 路徑：來源未知（可能是人手在遠端筆電操作、或其他程式）。與 11-05 launcher 入侵事件（[[done-2026-11-05-nikke-pc-launcher-compromise-k2f-ioc-check]]）是否有關：無證據，不能連結。
- 不能說 StartGame 之後遊戲有沒有進入：log 空白期無資料。
## 待裁示
- 是否請使用者回想 11-03 晚間是否有人在遠端筆電上操作過瀏覽器／搜尋 MuMu；若沒有，這是未知來源的畫面異常，要不要把它併入 launcher 入侵檢查的待辦。

## 裁示結果（2026-11-06）
- 使用者原話：「是 pokecard 在 runcmd() 沒打好字串就會跑出來」。即 Edge／Bing 搜尋 MuMu 路徑是 PokeCard 的 `RunCMD()` 字串沒打進 CMD 視窗、被 Windows 當搜尋詞開出來的，不是人手操作，也與 launcher 入侵事件無關（使用者說明，我們沒另行用 log 證實）。
- 決定：記為已知現象（PokeCard `RunCMD` 打字失敗的副作用，見 game-sikulix-index「RunCMD 依賴 CMD 視窗」），不併入入侵檢查。`待裁示` 已裁示。
- 未解：Edge 視窗蓋住畫面後，Nikke 為何沒有任何 log 約 100 分鐘（為什麼沒有走到逾時救援），仍沒有證據；PokeCard 當時為何在 Nikke 跑著時送 RunCMD（鎖的交疊）也未查。

## 裁示結果（2026-11-06，/game-fix 檢查可收尾 item）
- 使用者原話：「留著，繼續查靜默」。決定：Edge 部分維持已結（PokeCard RunCMD）；本 item 保持開啟，繼續查 Nikke 在 19:54:16 `EnterGame_StartGame` 後約 100 分鐘無 log 的原因。


## 2026-12-04 /game-fix 查證
- NAS `Record\Detail` 只有兩個停滯堆疊檔（`004745_StallDump.txt`、`004845_StallDump.txt`），內容是 2026-10-27 00:47 停滯偵測自身的測試（主執行緒停在 `NikkeStallWatchdogTest.py`），不是真實停滯；本機 `Detail` 沒有。
- 結論：停滯偵測上線後尚未抓到任何真實的靜默停滯，成因仍未知；item 維持開著（使用者：「留著，繼續查靜默」）。下次發生時看 `Detail\HHMMSS_StallDump.txt`（`stall_sec` 為 900 者）。

## 2026-12-12 /game-fix --all 查證
12-05～12-12 停滯偵測無 StallDump 紀錄，靜默停滯未再抓到。
