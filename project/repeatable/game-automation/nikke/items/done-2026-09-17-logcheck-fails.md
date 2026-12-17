# 2026-09-17 這幾天 log fail 快速掃描（尚未深查根因）

**狀態**：待辦（open，快速掃描留紀錄，非逐行根因調查）
**發現日期**：2026-09-17

## 內容

使用者要求「檢查一下 nikke 這幾天的 log 把 fail 的部分記錄起來」。只是快速掃過 `Ankulua\0AutoLog` 現存的 Nikke log（Dropbox 上只留 09-16、09-17 兩天，更早的已依三層封存規則轉進 NAS，這輪沒查）用 `game-log-query.ps1` 的 `summary`/`list-runs`/`show-run`/`hotspots` 撈出來的原始現象，**沒有像 F 系列一樣逐行推根因**，先條列記錄，等使用者要不要排進去查。

1. **09-16 23:07:57 這輪 run 疑似被靜默中止，沒有 `Nikke_End`，也沒有 Exception/Traceback**：卡在 `FrontlineBaseRecycleRoom` 流程反覆 `pic_click(wait)` Failed（00:05~01:33 約 1.5hr，`1753454920453.png` 14 次、`1753454523555.png` 10 次、`1753454475275.png` 4 次、`1753454853886.png` 3 次、`1753454862074.png` 2 次、`1722241833191.png` 2 次），log 最後一行停在 `01:33:06_detect Enter_recycle_room` 後就沒有任何新行，09-17 04:05:50 才重新開一輪乾淨跑完。**跟 [[done-client-load-failure-incident-f14]]（8/31 截入失敗卡死）不同的是這次連 `BackTitle`/`RebootRemote` 這類自動重試訊號都沒看到**——比較像行程本身被終止（排程層 kill？watchdog 重啟？），而不是卡在畫面裡動彈不得。待查：01:33 之後是誰/什麼機制終止了這個行程；這幾張 `1753454xxxxxx.png` 回收室/升級分頁樣板圖已經在 `plans/game-wait-click-fail-reduction/`（見 [[todo-wait-click-fail-reduction-pointer]]）09-08 那輪被標記「這條流程本身失敗率偏高」，這次是同一根因的新一輪佐證，不是新問題，但這次額外多了「run 沒有正常結束」這個新現象，那份系統層追蹤沒有涵蓋 run 層級的異常結束，只算單筆 Failed 次數。
2. **`FrontlineBase_PeopleCheck fail` 連續重試兩輪，靠 `WhileForceBreak` 兜底才跳出**：09-16 23:19:17~23:22:00（15 次）、23:25:20~23:28:00（12 次），`GetHeartStep`→`PeopleCheck fail` 反覆直到強制跳出，沒有卡死，但頻率偏高，值得懷疑判斷用的樣板圖或流程跟目前畫面對不上。
3. **`1780481669791.png` 的 wait-Failed 兩天都重現，且都緊接著同一個後續動作**：09-16 06:06:20 前一次、09-17 05:41:41 前一次，Failed 之後下一行都是 `Infinite Enter`。這張圖在系統層追蹤（`plans/game-wait-click-fail-reduction/evidence/2026-09-08-waitclick-fail-catalog.md` 第 40 行）09-08 那輪就出現過，但當時標「呼叫位置：待查」——這次多出的線索是「緊接 `Infinite Enter`」，很可能屬於 `InfinitePass()` 相關函式，可以回頭補進那份系統層文件的待查欄位。
4. **`1778550144057.png` wait-Failed 4 次（09-16 2 次＋09-17 2 次）**，都出現在上一項 `1780481669791.png` Failed 之後沒多久。系統層追蹤已知這張圖是 `Balalink()`（`Nikke.py:1247`/`1250`）用的，但這次觀察到的情境是接在 Infinite 流程附近，跟 catalog 記錄的 Balalink 情境對不上——不確定是同一張圖被多處共用、還是這次判讀有誤，需要對照 `Nikke.py` 原始碼確認呼叫點。
5. **`1778037886190.png` wait-Failed 這兩天又出現（約 5 次）**：這是既有 [[todo-wait-click-fail-reduction-pointer]] 系統層追蹤已記錄在案的問題（`go_back()`，`Nikke.py:1146`，`sec=1`），這裡只是提醒它還在發生，**不算新 finding，不用重複處理**，照系統層長期工程的排程走。
6. 這輪查的 2 天內**沒有出現任何 `Exception`/`Traceback`/`no attribute`/`Error:` 字樣的真正例外**（`game-log-query.ps1 -Action summary` 兩天都回報 `Real errors: 0`），所有 fail 都是 pic_click 層級的 Failed/Not Found 或流程自訂的 `_fail` 訊息，不是腳本崩潰。

## 未完成 / 交棒

- 01:33 之後那個 run 為什麼沒有任何後續 log（含 `RebootRemote`/`ExitAPP` 這類已知重試訊號）就中止，原因未查
- `1780481669791.png` 的呼叫位置線索（疑似 `InfinitePass()` 附近）沒有回頭去對照 `Nikke.py` 原始碼確認，也沒有回填進系統層那份 catalog（那份文件不在本專案範圍，需要使用者或該專案的 session 決定要不要採用這條線索）
- `1778550144057.png` 這次觀察到的情境（接在 Infinite 流程附近）跟 catalog 記錄的 Balalink 呼叫點對不上，沒有查證是同圖多處共用還是誤判
- 這輪只看了 Dropbox 上現存的 2 天，沒有往回查 NAS 封存的更早幾天

## 方法備註

這次刻意沒有比照 F 系列做逐行根因推導（使用者只要求「記錄 fail」，不是要求修復），避免把一次快速掃描包裝成看起來已經查證過的 Finding——條列項目裡明確標注哪些是已知問題的重複出現、哪些是待查的新線索，不要讓下一個 session 誤以為這些都已經有結論。

## 2026-12-04 結案（/game-fix --all）
- 這是 09-17 對兩天 log 的快速掃描紀錄；之後由例行 `/game-log-review` 逐日覆蓋。交棒事項未逐一查證，結案不代表已解決。
