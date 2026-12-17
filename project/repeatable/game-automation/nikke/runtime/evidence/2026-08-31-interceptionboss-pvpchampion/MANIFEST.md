# Evidence — InterceptionBOSS() / PVPchampion() 2026-08-31

**封存日期**：2026-09-01 03:42（`push-log.ps1` 以 `/MOV /MINAGE:1` 搬檔，超過 1 天的 log 會被移到 NAS，
本機隨時可能消失，故先封存）。
**觸發**：使用者回報 F10（`InterceptionBOSS()` 三次都沒跑成功）/ F11（`PVPchampion()` 冠軍競技場應援沒成功），
只給函式名稱，細節待補。本封存只做「先搶救證據」，**未診斷根因**。

## 來源

- `Nikke_2026-08-31_Log.txt` ← `D:\Dropbox\ImageShare\Dropbox\Game\Ankulua\0AutoLog\Nikke_2026-08-31_Log.txt`（完整複製，425 行）
- `045625_PVPchampion_Fail.png` ← `Detail\045625_PVPchampion Fai.png`（04:56:25 擷取，空格結尾檔名改底線）
- `011052_PVPchampion_Fail.png` ← `Detail\011052_PVPchampion Fai.png`（01:10:52 擷取）

## 範圍說明（reset_hour=4，重要）

此檔名 `2026-08-31` 是**遊戲日**，實際涵蓋真實時間 **2026-08-31 04:00 → 2026-09-01 03:59**。
若使用者說的「8/31」是**日曆日**（00:00–23:59），前 4 小時（08-31 00:00–03:59）其實在
`Nikke_2026-08-30_Log.txt`——**該檔本機已不存在**（已被 `push-log.ps1` 搬到 NAS
`\\192.168.14.14\OldData\00 Old Game Log\Record`），需要時得去 NAS 找。

## 本檔內找到的內容（僅列出，未診斷）

**Nikke 這個遊戲日只成功跑完一輪**（`Nikke_Start` 出現 2 次，`Nikke_End` 只 1 次）：

| 開始時間 | 結果 |
|---|---|
| 04:02:16 | 未完成——遠端 launcher 反覆 `RunCMD Fail`，卡死至 06:38 後行程殭屍化（另案已處理，見 game-scheduler B4） |
| 00:27:21（09-01 凌晨，人工重觸發） | 完成，`Nikke_End` @ 02:22:03 |

### InterceptionBOSS

- 全檔只出現 **1 次**：`01:24:51_InterceptionBOSS_Tuesday Skip`
- 是 **skip**（依星期幾條件跳過），log 字面上不是「跑了但失敗」
- ⚠️ **與使用者說的「三次都沒跑成功」對不上**——本檔範圍內只看到 1 次呼叫。可能原因：
  1. 使用者指的「三次」包含 08-31 00:00–03:59（在已消失的 08-30 檔）或更早的日子
  2. `InterceptionBOSS()` 內部對「boss 目標」有多次嘗試但共用同一行 log，本檔看不出
  3. 使用者記憶的次數與此檔不符，需回頭確認
- 待查：`Nikke.py` 原始碼裡 `InterceptionBOSS()` 的邏輯（星期幾判斷條件、失敗時是否也會走到這行）

### PVPchampion

- 全檔出現 **2 次**，皆標記 `_Complete`：
  - `04:52:37_PVPchampion_Complete`（自動排程那輪，未跑完的 04:02 session 內）
  - `01:06:31_PVPchampion_Complete`（人工重觸發那輪）
- 但**兩次「Complete」之後幾分鐘都各自留下一張 `PVPchampion Fai` 截圖**（04:56:25、01:10:52）
  → log 寫 `_Complete` 不代表應援成功，實際有失敗分支在跑，只是沒有對應的文字 log
- 這點與使用者回報（應援沒成功）**方向一致**，但截圖尚未打開判讀，實際失敗原因未知

## 下一步（未做，待你决定要不要繼續）

- 打開兩張 `PVPchampion Fail` 截圖，看畫面卡在哪一步
- 查 `Nikke.py` 原始碼 `InterceptionBOSS()` / `PVPchampion()` 的實作，比對 log 字串來源
- 若要涵蓋日曆日 08-31 00:00–03:59，去 NAS 撈 `Nikke_2026-08-30_Log.txt`
