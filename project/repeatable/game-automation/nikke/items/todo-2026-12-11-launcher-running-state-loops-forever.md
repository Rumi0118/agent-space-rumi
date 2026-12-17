# 2026-12-11 登入器按鈕顯示「正在運行」時 `EnterGameLauncherNew` 空轉

> 相關舊 item：`todo-2026-12-06-launcher-logging-in-state-falls-into-reboot-branch.md`（「正在登入遊戲…」）。這條是另一個狀態，分開記。

## 症狀
- 12-11 07:17 排程接手重開登入器後，`EnterGameLauncherNew` 一直 Retry → RemotePrepNew → RunCMD 登入器 → `unknown stage`（約每 2 分鐘一次，共 58 行），持鎖到 08:37 我手動停掉 java（pid 2552）。期間 GF2、Ankulua 全被擋在鎖外。
- 08:35 螢幕：NIKKE 登入器主按鈕寫「正在運行」（遊戲其實已在背景跑），工作列有兩個 Nikke 圖示。

## 成因（部分證實）
- `EnterGameLauncherNew()`（Nikke.py:160–218）的 `wait_ready` 只認 `startBtn`、「正在登入遊戲…」、升級鈕、登入、更新；沒有「正在運行」的處理，30 秒認不得就回 False，外層迴圈 Retry，永遠進不去。
- 為何遊戲還在背景：前一段（04:33 起，見 getrewardquick-endless-retry item）卡死沒收尾，遊戲一直開著。

## 修法方向（尚未寫碼）
- 偵測到登入器顯示遊戲已在背景運行（用既有流程能辨認的方式，不新增樣板圖）→ `LauncherCloseNew()`／`ExitAPP` 關登入器與遊戲 → 重開，走 state flow（規則 18），重試不跳過（規則 10）。
- 先查 `ExitAPP()` 在「圖示找不到或失敗 >10 次」會遠端重開機（`utility.RebootRemoteByChrome()`），確認這條與「正在運行」不衝突。

## 狀態
2026-12-11 09:20 記錄。未修。

## simply-check 12-11（子代理）
- 「新增樣板圖」無使用者原話，已刪；先以既有可辨認訊號處理。
- 「偵測到就關登入器／ExitAPP 重開」出處：使用者 12-11 原話「原本卡住一定時間不是會重開機然後繼續」＋AGENT.md L60（僅「正在登入遊戲」滿 15 分鐘關掉重開），套到「正在運行」需使用者確認或 live 證據。

## 2026-12-11 09:35 查證與 simply-check（第二次）
- 文件（OPERATION-DETAILS、AGENT.md、wiki、game-fix 參考）沒有「正在運行」的處理先例。
- 試寫「登入器重試連續 15 分鐘 → LauncherCloseNew」，simply-check `no`：AGENT 3l 只管「正在登入遊戲…」；OPERATION-DETAILS 12-04 記載曾加「超過 15 分鐘 ExitAPP 重開」當天拿掉（把開遊戲時間算進去、第一次暫時失敗就觸發並連帶重開遠端機）。已還原，live Nikke.py 與改前一致。
- 結論：這個狀態的門檻要使用者原話才有出處，等裁示（AskUserQuestion）。

## 2026-12-11 09:52 已改、單跑驗證
- 改法：`EnterGameLauncherNew` 外層 Retry 後呼叫 `LauncherCloseNew()`。細節與驗證 log 見 `runtime/OPERATION-DETAILS.md` 同日一節。
- 單跑：同畫面重現；log 看到 Retry → CloseNew_Fail → Retry → CloseNew_Done → StartNikkeLauncherEnter（復原路徑有走到）。
- 待觀察：第一次關閉為何失敗（登入器仍在）；排程實際遇到時再驗；觀察期依規則 11。

## 2026-12-14 /game-fix --all
- 12:34 `LauncherCloseNew_Fail` 是重複呼叫的假失敗：`wait_ready` 登入中滿 15 分鐘時自己關一次，`run_flow` 回 False 後外層迴圈又關一次，第二次桌面已乾淨（截圖 `123438_LauncherClosed`、`123447_LauncherClosed`）。
- 已刪內層那次呼叫（外層照常關閉重開，行為不變）。編譯通過；登入卡 15 分鐘的狀況無法人為重現，尚未在實跑看到。
