# GFTitle／ExitGame 迴圈：10-23 13:41–20:33（約 7 小時）

## 2026-10-24 建立（review 10-23 09:39 → 10-24 01:42）

**事實**
- 10-23 13:41:32 Ankulua `Script Load`（Lua 未變）；之後到 20:33 主 log 反覆出現 `GFTitle Round N`／`GFTitle LV4`（20:30–20:31 約每 20–30 秒一輪，Round 18→21）、`GFHelpMode`／`CancelSet`；Detail 目錄 13:55–20:33 產生 `GFTitleGFExitGame_HHMM.png` 約 40 張（間隔約 10–13 分），20:23 另有 `ExitGameFail.png`。
- 截圖 `GFTitleGFExitGame_2116.png`（已開）：少女前線標題畫面（遊戲開始／切換帳號），無對話框、無更新提示。
- 同期排程器：09:51:54 暫停（Stop-GameScripts 殺 6 個程序）→ 16:14:06 再次 Stop-GameScripts（killed 0）、16:14:18 Scheduler resumed；20:23–20:37 又有一段暫停；20:38、20:41 Script Load。
- 20:35:28 起 Nox 程序（PID 14440）在跑。

**不能說**
- 不能說這段迴圈是 Nox 白畫面、遊戲更新或帳號問題；log 與截圖沒有顯示卡在標題的原因。
- 不能說與 `todo-nox-white-screen-exitgamefail-since-1003-1855` 同因（需另行對照）。
- 不能說是誰、為何暫停排程器。

**待裁示**
- 是否要查 13:41–20:33 每輪 GFTitle 之後為何沒進入遊戲（需看 Round 之間的逐行 log 與更多 ExitGame 截圖）。

## 2026-11-06 追加（run 12：11-03 與 11-05 的兩段長時間停擺）

**事實（第一個停止點）**
- 11-03：最後正常推進 15:25:05 `Wait_GetShareDFBPostCloseCheck`（前面 15:23 `CombatEnterFail`／`GFMoniQuickError`）。首張 `GFTitleGFExitGame` 15:49:32，之後每約 7 分鐘一圈，持續到 11-04 18:09 使用者 Script Load，約 27 小時。
- 11-05：最後正常推進 11:40:08 `Wait_GetShareDFBPostCloseCheck`（前面 11:34／11:38 `CombatMoniFail…`）。11:40:10 `ExitGame Start`，之後 `GFTitle Round 1–16` 反覆點 Login.png，11:45:54 `BackToTitle` 逾時；首張 ExitGame 截圖 12:26:08，之後每 13–24 分鐘一圈，持續到至少 20:02。Nox 在 23:49 重啟（原因未知）。
- 兩次停止前的 `GetShareDFBPostCloseCheck` 截圖（11-03 15:25、11-05 11:40）都是 Facebook「新貼文」頁，與正常回合（11-05 08:46）畫面相同，所以這張圖不能區分正常與異常。
- 11-05 12:26 `GFTitleGFExitGame_1226` 是純白畫面。
- 11-05 另有長 RemainCheck 停滯：01:45（126 分）、04:01（132 分）、04:58（53 分）。

**不能說**
- 不能說分享頁沒關乾淨造成後續登入失敗：兩次停擺前的截圖與正常回合相同。
- 不能說 ExitGame 後遊戲沒有重啟：重啟有執行，Login.png 被反覆點擊，但沒有進到主畫面的證據。
- 11-03 15:25 → 15:49、11-05 11:40 → 12:26 這兩段沒有截圖。

**待裁示**
- 是否在 ExitGame 之後、第一次登入前，以及 GFTitle 每 N 圈各補一張截圖，讓下次停擺時能看到停在哪一頁（改程式，要授權並走 `/game-fix`）。

**裁示結果（2026-11-06）**：使用者選「補截圖」——ExitGame 之後、第一次登入前、標題迴圈每幾圈各補一張。待裁示已裁示；下一步 defer 到 /game-fix，本 review 不改程式碼。


**改動記錄（2026-11-06，/game-fix，使用者授權只加截圖）**
- known-good 備份：`evidence\known-good-2026-11-06\`（兩個 Lua 改前原檔）。
- `GirlsFrontlineChangeTeam.lua` `GFChangeReset()`：`GFChangeChooseTeam(7)` 後、`GFChangeTeamPOS(5)` 前加 `Snapshot("ResetTeam7Before",false,true)`（只截圖，Detail 資料夾）。
- `GirlsFrontline.lua` `GFTitle()`：`GFExitGame()` 後加 `Snapshot("GFTitleAfterExit",false,true)`；`tmp = tmp + 1` 後加 `if tmp == 10 then Snapshot("GFTitleLoop10",false,true) end`（每圈最多 1 張，約每 6 分鐘）。
- 這三張是使用者要求長期保留的觀測截圖，不屬測試碼，不拆。
- **狀態：未實跑驗證**。Reset 與 ExitGame 迴圈只能由正式排程在 Nox 內觸發，本次沒有操作 Nox／排程器。待下次正式 Reset／ExitGame 後確認 Detail 出現 `ResetTeam7Before_HHMM`、`GFTitleAfterExit_HHMM`、`GFTitleLoop10_HHMM` 且 log 有對應 `Snapshot` 行，才能說截圖生效。


## 追加（2026-11-08 run 13：新截圖首批證據）
- 事實：`GFTitleAfterExit`／`GFTitleLoop10` 已在實跑產生（11-06 02:52 起 NAS、11-07 本機）。11-07 的 ExitGame Start 共 19 次（00:02、00:16、00:30、00:45、01:43、05:54–07:38 多次、09:53、10:10、11:14、11:29、14:52、15:18、16:11、16:23、16:32、16:51）。
- 事實：`GFTitleLoop10_0101.png`（01:01）畫面是少女前線標題頁，「遊戲開始」按鈕可見、右下角有載入圈；`GFTitleAfterExit_1453.png`（14:53）是 Nox 桌面（遊戲已關閉，ExitGame 後的預期畫面）；`AfterExit_0033／0048`、`Loop10_0037／0051` 檔案大小 2508 bytes，內容為空白／全黑。其餘 Loop10 約 340–500 KB 的檔案尚未逐張開。
- 事實：11-07 18:12 之後沒有再出現標題迴圈。
- 不能說：標題頁「遊戲開始」可見卻第 10 圈仍在迴圈，原因（登入按鈕沒被點到、載入卡住、公告蓋住）尚未判定；全黑截圖是 Nox 重啟中、截圖時機還是別的原因也不能說。
- 待裁示：是否再開 Loop10 其餘截圖逐張看（先接受目前證據、等下次停擺再看也可）。

## 裁示結果（2026-11-08）
- 其餘 Loop10 截圖：使用者選「等下次停擺再看」→ defer；上方待裁示已裁示。


## 追加（2026-11-12 run 14）
- 事實：11-08～11-12 的 ExitGame Start：11-08 ×13（03:01 03:35 07:55 10:00 12:32 12:52 14:29 15:27 16:09 16:26 23:15 23:26 23:41）、11-09 ×16、11-10 ×4、11-11 ×4（09:38 14:23 19:16 23:02）、11-12 ×1（00:34）。
- 事實：11-11 08:32 的 GFTitle Round 1–15 約 7 分 28 秒才回到可操作畫面（`BackToTitle, Use Time: 7min 28sec`），08:36:18 `GFTitleLoop10_0836` 截圖已產生。
- 不能說：這些 ExitGame 的成因；本輪沒有再開 Loop10 截圖（11-08 已裁示等下次停擺再看）。
- 待裁示：無。

## 2026-12-06 `/game-fix --all GF` 盤點結案。證據（全 log 09-30~12-06，本機＋NAS 共 68 天）：此症狀的特徵（單場／單輪長時間無進展、log 停寫）在 11-23 之後未再出現——逐日最長無 log 間隔只剩 12-02（630 分，另有 todo-nox-process-gone-script-not-reloaded-1202 追蹤）與 12-05（272 分，PC 睡眠 09:37→10:54）；`RemainCheck, Use Time` 自 11-20 起最大 13 分（本 item 當時 251 分）；Mission 52 每日 6 場正常。事件已結束；若未來同型再發，另開新 item。通用防護缺口由 todo-gftitle-no-escape-for-unknown-dialog 追蹤。 白屏型 GFTitle／ExitGame 迴圈由 todo-nox-white-screen-exitgamefail-since-1003-1855 追蹤。
