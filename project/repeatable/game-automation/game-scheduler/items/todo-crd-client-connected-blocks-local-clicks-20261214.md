# 遠端連進腳本主機時，所有腳本的滑鼠點擊都會失效（2026-12-14）

## 事件（nikke `/game-fix` 單跑中，使用者回報「現在卡在 launcher」）
- 15:17:41 Application log `chromoting` id=1：有 client 連進 Rumi_v4（本機）。`remoting_desktop.exe` 15:17:42 啟動，15:33 查到它是前景視窗。
- 15:27:46 `LauncherCloseNew_Fail`。
- 15:31–15:32 單跑 SikuliX 右鍵：`RobotDesktop: checkMousePosition ... Mouse actions are blocked`，游標停在 (100,100)；樣板有比對到（TRAY S:0.96）。`SetCursorPos` 回傳 False。
- 15:43:03 `chromoting` id=2 client 中斷；15:43:15 `SetCursorPos` 恢復成功；15:43 同一支腳本右鍵＋Exit 成功。

## 結論
- 有 CRD client 連著本機期間，本機腳本點不到（中斷後 12 秒內恢復）。畫面擷取與樣板比對不受影響，所以腳本會「看得到、點不到」，走進各自的失敗分支（NIKKE 有重開遠端機的分支）。
- 未查證：使用者在遠端連線中點別的視窗讓前景移開，是否就能恢復。

## 待處理
- 影響所有腳本（共用畫面）。要不要讓腳本在點擊被擋時只等待、不走失敗／重開分支，由本專案評估；動 `common.py` 需使用者裁示。
