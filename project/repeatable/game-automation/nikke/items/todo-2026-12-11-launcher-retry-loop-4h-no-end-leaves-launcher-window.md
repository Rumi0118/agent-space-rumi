# Nikke 12-11 早輪卡在啟動器重試約 4.4 小時、沒有 End，遺留「正在運行」啟動器視窗蓋住遠端桌面（GF2 review 時發現，歸屬 Nikke）

## 現象（`Nikke_2026-12-11_Log.txt`、`game-scheduler_2026-12-11_Log.txt`）
- 04:13:54 `Nikke_Start`，之後 log 共 38 筆 `EnterGameLauncherNew_Retry`（最後見 08:35:39、08:37:56），全檔沒有 `LoginOk`、`ExitAPP_Start`、`Nikke_End`。
- 08:38:55 鎖被放掉、GF2 才取得鎖（GF2 自 05:04:48 起每分鐘 `Semaphore detected, waiting`，共等約 3.5 小時）；排程器 08:39:31 記 `Nikke finished (PID=14924)`。Nikke 為何結束（被停止或自行）log 上沒有線索。
- 08:39:35 與 08:45:40 GF2 的 `EnterGameNoIcon` 存證（`Detail\083935_EnterGameNoIcon.png`、`084540_EnterGameNoIcon.png`）都顯示：遠端桌面被 Nikke PC 啟動器視窗（按鈕「正在運行」）整個蓋住，GF2 找不到桌面捷徑。

## 影響
- GF2 早輪晚了約 3.5 小時才開始；之後因看不到捷徑走 `RebootRemote`，使用者手動執行時畫面長時間停在桌面（08:43:14 觸發 → 08:48:41 使用者按停止，約 5.5 分鐘仍未進遊戲）。

## 狀態
- 只記錄，未改碼（review 唯讀）。待 `/game-fix nikke`：查 04:13–08:38 為何 38 次啟動器重試都沒進遊戲，以及這段中止時啟動器視窗為何沒被收掉（相關：`done-2026-11-22-manual-run-no-exitapp-…`、`done-2026-11-05-nikke-pc-launcher-compr…`）。
- GF2 側的連帶症狀見 gf2 `todo-entergame-icon-not-found-rebootremote-nikke-window-1026.md` 的 2026-12-11 追加。

## 2026-12-13（GF2 /game-fix 轉記）
- 12:43 遠端桌面上妮姬視窗仍在前景，GF2 因此 `EnterGameNoIcon` → RebootRemote（畫面 `Ankulua/0AutoLog/Detail/124320_EnterGameNoIcon.png`）。當時前一段有妮姬單跑；是否該單跑沒收尾，由 Nikke 側判斷。
