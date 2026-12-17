# 2026-11-01 中午：Buy_BuyDiamond 後遊戲回到開機畫面 → RunCMD 連失敗 13 次 → StartNikkeLauncher_WhileForceBreak → RebootRemoteByChrome

## 事實
- 11:59:46 Start（11:07:41 起等鎖約 52 分）。12:02–12:45 功能正常推進到 `Buy_Start`（12:44:26）、`Buy_BuyDiamond skip`（12:45:50）。
- `124546_P(1753935268583.png`（12:45:46）：遠端遊戲視窗只顯示 MISSILIS INDUSTRY 開機畫面（灰底），不是商店畫面。
- 12:46:55 `EnterGame_StartNikkeLauncher` → 12:47:56 起每約 78 秒一次 `RunCMD Fail:…nikke_launcher_hmt.exe`（RunCMD 找不到搜尋框 `1734311968999.png`，等 60 秒失敗），共 13 次，至 13:03:38。
- 13:03:56 `StartNikkeLauncher_WhileForceBreak`；13:04:55 `EnterGame RebootRemote XXX`（`RebootRemoteByChrome`，sleep 300）。
- `130428_RebootRemoteByC.png`（13:04:28）：遠端桌面被 Windows「已終止支援 Windows 10」全螢幕通知蓋住（按鈕「稍後提醒我」「深入了解」）。
- 13:10:42 `ExitAPP_Start` → `ExitAPP_Fail` → `EnterGame RebootRemote Fail` → `BackTitle_WhileForceBreak`；`131041_BackTitleBreak.png` 是本機桌面，Nox 的 GF2 視窗在前景，Chrome 遠端桌面不在前景。
- 13:10:55 OpenRemote → 13:11:19 啟動 Launcher → 13:12:21 StartGame → 13:14:50 起功能恢復（Buy_BuyPVP…）。

## 不能說
- 遊戲為何在 12:45 回到開機畫面（閃退、被重啟或自己更新）：無證據。
- 12:47–13:03 RunCMD 找不到搜尋框，是否就是被 Windows 10 終止支援通知蓋住：只有 13:04:28 一張截圖看到通知，13 次失敗期間沒有任何截圖，不能確認通知從 12:47 就在。
- 遠端 PC 是否真的重開：同 [[todo-launcher-login-expired-reboot-loop-1027]]，無證據；13:10 恢復也可能是 OpenRemote 重新連上。

## 待裁示
- 這個 Windows 通知是否由使用者在遠端 PC 手動處理（「稍後提醒我」），避免再蓋住畫面。
- RunCMD 連續失敗時是否要在第 N 次後改走別的路徑（需使用者許可，不在此次動手）。
## 2026-12-04 結案（/game-fix --all）
- 單次事件，12:45 回開機畫面的原因無證據。Windows 10 通知部分併入 `todo-2026-11-01-windows10-eol-fullscreen-notice-blocks-remote-desktop-HIGH`；RunCMD 前置由 `utility.RemotePrepNew`（12-01 接入）處理。
