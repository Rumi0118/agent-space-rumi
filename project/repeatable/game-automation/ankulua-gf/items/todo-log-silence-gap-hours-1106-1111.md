# todo-log-silence-gap-hours-1106-1111：腳本 log 連續數小時零行（重複發生）

目標對應：追蹤 log 異常（腳本「活著卻沒有任何 log」的靜默窗），逐項查成因並決定修、接受或延後。

## 事實（2026-11-12 run 14）
- 三段靜默窗（主 log 與 Detail 皆零行，且該時段沒有任何截圖檔）：
  1. 11-06 17:55:58（`GFMissionTeamIn`，Team9 白色任務）→ 23:13:30 `Script Load`，約 5 小時 17 分。
  2. 11-09 18:19:36（白色任務 RemainCheck 中的 `GFHelpMode End`）→ 22:59:15 `Script Load`，約 4 小時 40 分。
  3. 11-10 14:19:07（`WaitClickRandom: CombatMoniQuickAdd.png`，該圖在 14:18:43 起已連續重複 6 次，前面是 CombatMoni 的 `Wait_CombatMoni367` 截圖）→ 11-11 08:31:48 `Script Load`，約 18 小時 12 分。
- 三段結束時都是 `Script Load`（腳本重新載入）；`Script Load` 之前一行都沒有寫。
- 11-11 08:53 的 NAS 截圖 `085303_account1PwMisma.png` 是整台遊戲 PC 桌面，視窗內有 GF 的「強化&開發」畫面（資源與強化頁正常），同時有一個 cmd 視窗顯示 `2026/11/11 8:31:38 PokeCard.bat start`；`084706_BackTitle_timeo.png` 的 Nox 內容是 PokeCard。這幾張檔名屬 PokeCard，不能當 GF 的證據；只能說 11-11 08:31:38 有 PokeCard 啟動、08:31:48 GF `Script Load`，兩者相隔 10 秒。
- 11-08 使用者決定的 heartbeat log 尚未實作（Lua 內搜尋不到 heartbeat；`GFMissionLongClickFail` 仍是不帶時間的單一檔名，見 `GirlsFrontlineMissionFunction.lua:346`）。

## 不能說
- 靜默的原因（腳本凍結、Nox／遊戲停住、寫檔中斷、Dropbox 同步問題、排程器行為）。
- 11-11 08:31:38 PokeCard 啟動與 GF 重新載入是否有關。
- 三段靜默是否同一成因。

## 待裁示
- 無新增；沿用 11-08 裁示「加 heartbeat log」，等 `/game-fix` 實作後才有新證據。

## 2026-11-18 第 16 輪補記：第四段靜默（短，約 7 分鐘）

### 事實
- 主 log 最後正常行 09:46:22 `FriendHelp, Use Time: 1min 21sec`（`Wait_BattleFriendHelpSelectCheck.png_0945` 截圖 09:46:02：選擇梯隊畫面正常，支援 0/2，今日已用 1/20）→ 下一行為 09:53:37 `Script Load`。中間約 7 分 15 秒主 log 零行。
- Ankulua 記錄檔：09:48:53 `Ankulua_Nox.exe process not found, restarting Nox`，09:49:03 `restartNox_Closed Nox.exe and MultiPlayerManager.exe`，09:49:33 `Started Nox`；09:53:02 `pic_click Failed: 1737126850565.png`（截圖 `095302_1737126850565.p.png`）；09:53:20 `clickAnkulua Desktop ankulua icon found, click`；09:53:37 GF `Script Load`。
- 09:53:02 截圖：桌面上開著工作管理員（CPU 72%、記憶體 66%、NoxVMHandle Frontend 34.4% CPU），Nox 視窗時鐘 9:53，Android 彈出「「桌面」沒有回應」對話框（關閉應用程式／等候）。
- 排程器：09:48:42 觸發 Ankulua（PID 4740），09:53:42 完成、再觸發；09:58:43 警告 `orphan lock + untracked java.exe. Use Stop button.`，09:58:44 再觸發（PID 14944）；09:59:20 起 Ankulua 記錄檔每分鐘 `Semaphore detected, waiting`，至少持續到 10:09。
- 與前三段不同：本段只有約 7 分鐘（前三段 4～18 小時），且有 Ankulua 記錄檔可對時間；結束同樣是 `Script Load`。

### 不能說
- 09:46:22 到 09:48:53 之間 Nox 何時、為何消失（崩潰、被關、被別的流程關）；log 沒寫。
- 誰在 09:48:53 前讓 GF 腳本停止寫 log（腳本卡住或 Nox 先死都符合現有證據）。
- 09:53 的「桌面沒有回應」是 Nox 重啟後的開機狀態，還是與 09:46 的停止有關。
- 本段與前三段（11-06／11-09／11-10）是否同一成因。

### 待裁示
- 無新增；heartbeat log（11-08 裁示）與帶時間戳的截圖仍待 `/game-fix` 實作，實作後才能回答「Nox 什麼時候死、腳本最後在做什麼」。

### 同輪另記（不併入上面）
- 10:18:39 `Wait_CombatMoni367.png_1018` 截圖為 EP.A 戰役歸檔，A-4「自律作戰進行中」剩餘 01:23:01、完成次數 2/3；10:20:12 `CombatMoniFailCombatMoni` 隨後出現。只記畫面事實，未判定該失敗是否與自律作戰進行中有關。

## 2026-12-03 第 29 輪補記：靜默約 1 小時 50 分

### 事實
- GF log 最後一行 12-03 08:35:07 `Snapshot: Wait_GetShareDFBPostClose.png_0835`（截圖為正常的「分享」對話框）→ 下一行 10:25:07 `Script Load`。
- `Ankulua_2026-12-03_Log`：07:19:52 之後下一次 `Script start` 是 08:59:59；之後約每 5 分鐘一次，10:24:47 記到 `Desktop ankulua icon found, click`。
- 排程器：08:14:30 觸發 Ankulua（PID 10832）與 GF2（PID 5372），Ankulua 該次 09:04:30 才記 finished；10:09:30 `WARNING: orphan lock + untracked java.exe`。

### 不能說
- 腳本為何停止寫 log；10:24 之前桌面／Nox 是什麼狀態。

## 2026-12-08 實作 heartbeat（game-fix --all gf）
- `GirlsFrontline.lua` 包住 `exists`：腳本還在找圖時每 5 分鐘寫一行 Detail log `heartbeat`，不改邏輯。下次 `Script Load` 起生效；尚未在 log 看到實例。
- 截圖帶時間戳部分見 team-not-deployed item。

## 2026-12-08 收尾
- 正式排程已看到 heartbeat 行（10:32:49～14:52:00 共 41 行），取代先前「尚未在 log 看到實例」。靜默長段的實例本日未發生。
