# `pokecard-completion-screenshot-reliability` Contract：截圖時間點移到check確認完成時刻

**狀態**：已完成（O1+O2 GREEN，O3待真的觸發check-已為真路徑）
**記錄日期**：2026-09-14（續）

## 內容

使用者裁示「放不放寬標準都只是過程，實際上兩個帳號都確認收取成功才算完成」——明確不放寬`pokecard-daily-collection-verified`的驗收文字，依「一次處理一個問題」接續處理證據可靠性缺口：`daily_get()`/`mail_receive()`的完成截圖目前只在FLOW的action真的被觸發那條路徑才會拍，「check這次tick一進來就已為真、action完全沒被呼叫」這條路徑會讓截圖靜默消失。

QA計畫審核兩輪（第一輪抓到`daily_get()`原設計把新截圖掛在會點擊+等待3秒才回傳的`pic_click()`身上，重新引入`daily_reward()`已排除的同一種誤導性截圖風險；修正為改用零等待、不點擊的被動核對，第二輪APPROVED）。

O2修復：`daily_get()`移除action內舊`CapturePic`、改在trailing check的`pic_click()`前插入零等待被動核對觸發；`mail_receive()`移除action內舊`CapturePic`、改在`run_flow()`回傳True時觸發。`daily_reward()`維持不動（軟體旗標跟拍照是同一原子事件，不存在同樣缺口）（commit`ece2ec1`）。執行後審核兩輪（第一輪抓到`independent_review`欄位placeholder，補齊後又被抓到「那一輪其實是CHANGES REQUIRED」誤寫成直接APPROVED，第三輪明確APPROVED）。

## 已搬至（2026-12-05 領域規則掃描）

- agent/AGENT.md 規則 17
