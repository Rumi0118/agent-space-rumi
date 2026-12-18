# F1 部署執行 + 發現並修復 F4（daily_reward誤鎖）+ 意外發現F7（home卡死）

**狀態**：已完成
**記錄日期**：2026-09-03（同日續）

## 內容

第一次獨立subagent審核F1修復，抓到F4（`RunSelfPVP`無條件鎖`daily_reward`）。使用者選Option B：加`secondary_timeout`欄位追蹤、`RunSelfPVP`改條件式鎖。第二次審核通過F4實作。使用者確認後執行部署：kill舊PID→清鎖→重啟，確認新PID啟動。

清鎖瞬間GF2（等最久）搶到鎖先跑——跟預測「PokeCard會優先拿回」不符，查證確認是semaphore `wait`本身就是所有等待者一起60秒poll的正常行為，不是bug，已寫進`agent/AGENT.md`規則7a。

約3小時後用真實log證實F1+F4都生效。同時發現daily_reward卡關的根本原因是樣板圖`1778643797854.png`持續Not Found（F6，獨立問題，記錄不處理）；使用者追問`RunPool(limit,50)`跑一小時是否正常，查證發現account1卡在home狀態連續73+分鐘、`BackTitle()`的`if not region:`分支沒有timeout機制（F7）。

使用者裁決：F4選Option B（不接受trade-off）；部署前後都要求先存文件；F7先記錄成獨立項目，本次不處理。
