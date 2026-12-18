# F6 — `MissionSpeEndDate` 到期後靜默跳過，無異常訊號

**狀態**：待辦（accept 的到期提醒動作，但到期後的實際後續狀態尚未查證）
**發現日期**：2026-08-29

## 內容（原 `RESUME.md` F6 逐字保留）

`Nikke.py:36`：`MissionSpeEndDate = 2026-09-11`，到期後 `MissionSpe()` 整段**靜默跳過、無 log 異常**——不會有任何錯誤訊號提醒你。

**disposition**：accept（到期前主動提醒；重抓圖走 `game-sikulix-nikke-limited-event-recapture`）

## 待查（本項尚未關閉的原因）

`MissionSpeEndDate = 2026-09-11` 已過期 6 天（今日 2026-09-17），**尚未查證**：
- 到期前有沒有走 `game-sikulix-nikke-limited-event-recapture` 換下一輪限時活動的樣板圖／`EndDate`？
- 目前 `MissionSpe()` 是不是正在「靜默跳過」狀態（= 這段功能實際上已經停擺，但因為設計上就是靜默、log 完全看不出來）？

下次動這個專案時應優先核對 `Nikke.py:36` 現在的 `MissionSpeEndDate` 值是否已更新。
