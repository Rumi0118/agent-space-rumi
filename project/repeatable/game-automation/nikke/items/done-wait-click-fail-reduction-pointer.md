# 系統性清零 `wait`-method `pic_click` 逾時失敗（跨腳本長期工程，本專案只讀不重複維護）

**狀態**：待辦（長期進行中，優先度最高，非一次性待辦）
**發現日期**：2026-09-09

## 內容

使用者要求系統性整理所有 `wait`-method `pic_click` 逾時失敗（這類方法用在確定連續步驟，失敗必為真問題，不像 `exist` 掃描噪音；**明文禁止改成 `exist` 規避偵測**），逐日累積追蹤、一個一個修到穩定。這是跨腳本工程（涵蓋 Nikke/GF2/PokeCard/Ankulua/Bahamut 全部 5 支腳本），**不是 Nikke 專屬**。

追蹤文件：`plans/game-wait-click-fail-reduction/game-wait-click-fail-reduction.md`（CONTRACT.md 格式，含 evidence）。**本專案（Nikke）自己不重複維護一份 wait-click 清單，直接去讀那份系統層文件**——2026-09-09 使用者表示 `TODO.md` 準備廢除之後，這類長期工程的待辦記在各專案自己的 STATE.md/items（見本頁），但清單本體仍以系統層那份 Contract 文件為準，不要在這裡另抄一份會漂移。

09-08 那輪資料：Nikke 佔 60 筆（23 個相異目標）為五支腳本中最多，最高頻是 `go_back()`（`Nikke.py:1146` 附近，sec=1，13 筆連續同一次卡住）。**09-16/09-17 兩天 log 快速掃描確認 `go_back()`（`1778037886190.png`）這個目標仍在發生（約 5 次）**——這是既有問題的重複出現，不是新 finding，不用另開項目，照系統層長期工程的排程走即可。09-08 之後掃描到的其他新現象（run 未正常結束、其他樣板圖的新線索）各自獨立記在 [[todo-2026-09-16-run-silent-termination]]／[[todo-2026-09-16-peoplecheck-fail-repeat]]／[[done-1780481669791-infinitepass-location-lead]]／[[done-1778550144057-context-mismatch]]（2026-09-20 依 `sikulix-maintain-method` 方法論5 從單一批次項目拆開，避免把不同症狀兜成一份清單）。

## 待辦

沒有 Nikke 專屬待辦——被動配合系統層工程的排程，該專案排到 Nikke 相關項目時才動手修。

## 2026-12-04 /game-fix --all nikke 現況
被動指標項，本輪沒有 Nikke 專屬待辦。

## 2026-12-12 /game-fix --all 查證
只是指向系統層計畫 plans/game-wait-click-fail-reduction 的指標，無 Nikke 待辦；該計畫在 game-sikulix-index 有登錄。
