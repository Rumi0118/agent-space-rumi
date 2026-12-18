# `Enter_battle()` 零等待 pic_click 間歇失敗修復

**狀態**：已完成（O1+O2 GREEN，O3 real-run 驗證仍 RED）
**記錄日期**：2026-09-15

## 內容

`plans/pokecard-personalenterlimit-enterbattle-zerowait/`（QA計畫審核5輪核准，過程QA兩次抓到自己的分析錯誤——一次把型態計數搞混、一次把型態C的失敗機制誤判成3分鐘timeout而非真正的`hoverPic`2秒短等待）。

根因：`Enter_battle()`裡`common.pic_click()`的`sec`預設值是`0`，等於零等待即時檢查，實測78%（63/81，2026-09-15 16:49-17:42）間歇失敗，18次成功散布整個窗口——直接反證樣板圖過期假說，確認是零等待競態。同時發現`BackTitle()`313行有個提早短路，會跳過清彈窗邏輯，讓「畫面被彈窗遮蔽」這個假說也無法排除。

修復（commit`53290f0`，game-automation repo）：`Enter_battle()`新增`sec`/`clear_ad`/`stuck_capture_label`三個可選參數，預設值逐字等同修復前行為，其餘3個既有呼叫點零差異；`PersonalEnterLimit()`呼叫點傳入`sec=15`（引用函式內既有10/14秒常數）+`clear_ad=True`（兩個假說都處理，不偏廢任一）+ 截圖label。

**O3狀態**：2026-09-16真實排程執行後複查，`PersonalEnterLimit: GREEN LIGHT`從0次跳到12次（大幅改善下游），但`Enter_battle`本身post-fix失敗率仍高達71%（30/105，僅比基線78%略降），未達O3設定的≤40%(n≥10)門檻，**O3持續RED**——代表這個修法本身不足以解決問題，需要真正的畫面精準度排查（見`sikulix-maintain-method`方法論3方向），不是進一步調timeout。

**同一輪對話的post-execution QA也發現並更正一項錯誤**：F9原判定「既有`ELStuck`截圖機制0張新產出、根因未查」是錯的——用Detail log的`check`/`run`標記精確核對後確認是完全預期內的正常行為（型態A週期的action lambda根本沒被執行到），已更正為`disposition: N/A（查無異常）`。

完整Evidence見`plans/pokecard-personalenterlimit-enterbattle-zerowait/pokecard-personalenterlimit-enterbattle-zerowait.md`。

## 已搬至（2026-12-05 領域規則掃描）

- agent/PROJECT.md §12
