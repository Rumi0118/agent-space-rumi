# Nikke：launcher 啟動較慢時，EnterGame 只多等 30 秒就判定失敗，走去「重開機」分支並白睡 5 分鐘（2026-12-06）

> 與同日 game-fix item `todo-single-run-toggle-left-in-production-file-evening-run-lost-20261206.md`（測試開關殘留）是兩個獨立症狀，不合併。
> 2026-12-06 20:30 使用者看了初版覺得「不對勁」，重新對照 log／樣板圖／截圖後改寫；初版有 3 處錯誤，見文末「更正」。

## 先講清楚：正常流程長怎樣（有證據）
- `RunCMD` 打 launcher 指令 → 遠端跳出 UAC，腳本點 `1722237985536.png`（內容是「是」）→ launcher 視窗出現，先顯示「正在登入遊戲…」轉圈 → 約 1 分鐘後出現「啟動遊戲」按鈕（`1722238042816.png`）→ 腳本印 `StartNikkeLauncherEnter`。
- 同一晚正常的幾輪：RunCMD→`StartNikkeLauncherEnter` 間隔 19:31:51→19:32:55（64 秒）、19:41:50→19:42:47（57 秒）、19:50:59→19:51:58（59 秒）、20:11:38→20:12:43（65 秒）。**「正在登入遊戲…」是每一輪都會經過的正常過渡畫面，不是新狀態。**

## 失敗那一輪（19:54:50 建鎖）的時間線
| 時間 | 事件 | 證據 |
|---|---|---|
| 19:55:41 | RunCMD 送出 launcher 指令 | Nikke log |
| 19:56:33 | 點到 UAC「是」（比正常慢：52 秒後才點到） | Detail log `Found: 1722237985536.png` |
| 19:57:03 | 等「啟動遊戲」30 秒（`exists("1722238042816.png",30)`，Nikke.py:167）沒等到 | Detail log 19:57:05 起接著試升級鈕、通知 X，都沒有 |
| 19:57:18 | 截圖：launcher 仍是「正在登入遊戲…」 | `Detail\195718_RebootRemoteByC.png` |
| 19:57:25～33 | 掉進最後的 `else`（Nikke.py:178～180）→ `RebootRemoteByChrome()`：第 1 步樣板圖有找到並點下去，第 2～5 步 4 張全找不到 | log `Failed 1767841317272 / 1767841352450 / 1767841373487 / 1767841388816` |
| 19:57:36 | 第 4、5 步沒確認，**但函式照樣 `CloseRemote()` 把 CRD 分頁關掉，然後 `sleep(300)`**（Utility.py `RebootRemoteByChrome` 的 else 之外的收尾） | 19:57:36 → 20:02:37 空白 5 分鐘；log `EnterGame RebootRemote step not confirmed` |
| 20:02:37～50 | 後面的 ExitAPP 找不到工作列遊戲圖示 → 又呼叫一次重開機 → 失敗 → 放鎖 | `ExitAPP_Fail`、`RebootRemote Fail` |

## 根因（原始碼實證）
1. launcher 這次啟動比平常慢（UAC 慢了約 50 秒才被點到），「啟動遊戲」按鈕還沒出現，腳本只多等 30 秒就判斷沒有 launcher。launcher 其實沒壞，繼續等應該 1 分鐘內就會出現按鈕。
2. 判斷「沒有按鈕」後，Nikke.py:178 的最後 `else` 直接走重開機。這是 game-fix 規則 10 禁止的「逾時改走別條路」；使用者 2026-10-03：「有問題是重開視窗，過久就重開機，不要直接跳到 STATUS_EXIT」。
3. `RebootRemoteByChrome()` 在第 4、5 步沒確認時，仍執行 `CloseRemote()` 與 `sleep(300)`：既沒真的重開機，還把 CRD 關掉、白白睡 5 分鐘。這與 12-06 早上 item `todo-2026-12-06-reboot-clicks-on-local-desktop.md`（重開機步驟點在錯誤畫面）是同一個函式的問題。

## 影響
- 該輪約 8 分鐘（19:54:50～20:02:50）沒有任何遊戲功能，且沒有真的重開機。

## 構想（先過 simply-check，每條要指到出處）
1. **轉成 state flow（規則 18；2026-12-01 使用者：「game-fix有要求要改成state flow，怎麼改game-fix你才會聽話」）**：另建 `EnterGameLauncherNew`（規則 6），`FLOW=[{name,check,action}]` 加 recover，用 `common.run_flow`。狀態：遠端就緒（含 `RemotePrepRecoverNew` 的前置與重連，見 `todo-2026-12-06-entergame-gray-crd-idle-loop.md`）→ UAC 出現 → 「正在登入遊戲…」等待 → 「啟動遊戲」出現；每個狀態的 recover＝回頭重跑 RunCMD／UAC；重開機（見 `todo-2026-12-06-reboot-clicks-on-local-desktop.md`）只在有「確實做不下去」證據時才進入。現行 `EnterGame` 這段（Nikke.py 約 146–180）是 while＋if/elif 單向判斷，沒有狀態可回頭，所以只能掉進最後的 `else` 重開機。`RebootRemoteByChromeNew`（utility.py 183）目前是 for 迴圈，非 `run_flow`，併入同一次改。
2. 單跑最後交付版本（規則 7）。

（2026-12-06 simply-check：原構想 1「回頭重跑 RunCMD／UAC」併入上面 state flow 的 recover；原構想 2「重開機步驟沒確認不 CloseRemote／sleep」無出處，已刪；「不靠加長 timeout」改引使用者 2026-09-17 原話「加了一大堆 TIMEOUT，那只是讓程式不要卡住，對於實際運作的精準度完全沒有幫助」，不再單列。）

## 待查（我自己補，不丟給使用者）
- UAC「是」為什麼這次慢 50 秒：比對 19:54 與其他輪 RunCMD→UAC 間隔（正常輪 19:31:51→?、19:41:50→?，可從 Detail log 查 `1722237985536` 的 Found 時間）。
- 步驟 2～5 樣板圖為何找不到：看 19:57:27～33 的 4 張 `*_1767841*.png` 截圖，確認 CRD 側邊面板是否有打開。

## 更正（初版錯誤）
1. 初版說「launcher 處於新狀態『正在登入遊戲…』程式不認得」→ 錯。那是每輪都會經過的正常過渡畫面，問題是等得不夠久就放棄。
2. 初版說「CRD 全螢幕看不到裝置清單，所以重開機 4 張圖全找不到」→ 錯。第 1 步樣板圖有找到，是第 2～5 步找不到，原因待查。
3. 初版說「沒有真的重開機」但漏講：函式仍把 CRD 分頁關掉並睡了 5 分鐘。

4. 2026-12-06 20:40 使用者指出「流程類不是說要用 STATE FLOW 處理嗎」。構想原本只寫「用 XxxNew 實作」，漏了規則 18（多步驟函式一律轉 state flow）；已補進構想第 1 條（simply-check 後重新編號）。

## 狀態
- 2026-12-06 記錄，尚未修。不標已修復。
- 2026-12-07 修法已接進主流程，觀察期開始（不標已修復）：新增 `EnterGameLauncherNew()`（Nikke.py，state flow：Launch=遠端就緒→RunCMD→UAC「是」；WaitReady=看到「正在登入遊戲…」(`LauncherLoggingIn.png`，從 12-06 失敗截圖 `Detail\195718_RebootRemoteByC.png` 裁出)就只等、出現升級／密碼欄／更新鈕就處理、出現「啟動遊戲」即完成；整輪失敗則 `common.run_flow` 的 recover 重連後從頭再來，不重開機；只有 `RemotePrepRecoverNew` 重連後仍操作不了才呼叫 `RebootRemoteByChromeNew`）。`EnterGame()` launcher 啟動段換成呼叫它，舊 while/重開機分支移除（known-good 快照 `D:\GameKnownGood\Nikke\2026-12-07_1015`）。
- 單跑驗證（複本資料夾 `NikkeSingleRun.sikuli`，不改正式檔）：①`EnterGameLauncherNew` 單獨：RunCMD 10:21:25 → `StartNikkeLauncherEnter` 10:22:34（69 秒，無重開機）→ ExitAPP → 放鎖；②接線後最終版 `EnterGame()`：RunCMD 10:25:47 → `StartNikkeLauncherEnter` 10:26:51 → `StartGame` 10:26:56 → ExitAPP 10:28:32 → 放鎖 10:28:42。dup-check 無本次新增的重複。複本已封存到 `\\192.168.14.14\OldData\game-fix-test-copies\NikkeSingleRun-20261207` 後刪除。
- 尚未觸發的路徑：launcher 登入中拖過 30 秒的情境（單跑兩次都在約 60 秒內完成，log 沒有分辨「登入中」命中次數）、`RemoteUnusable` 重開機、升級／更新／密碼欄。等排程 live 出現才算驗到。待查（UAC 約 50 秒慢、重開機步驟 2–5 點在遠端桌面而非 CRD 清單）仍列待查，後者由 `todo-2026-12-06-reboot-clicks-on-local-desktop.md` 處理。
- 2026-12-07 晚班（觀察期第 1 個排程日）：RunCMD 20:50:12 → `EnterGame_StartNikkeLauncherEnter` 20:51:18（66 秒），無 `RemoteUnusable`／`Retry`／重開機，整輪跑到 `Nikke_End` 22:23:21。早班是舊版，不計。

## 2026-12-08
- 早班（觀察第 2 個排程日）：04:18:41 `EnterGame_StartNikkeLauncherEnter`，無 Retry／重開機。
- 單跑時段 13:04～13:19：launcher 停在「正在登入遊戲…」約 15 分鐘沒變化。目前 `EnterGameLauncherNew` 看到登入中就只等，沒有離開卡住轉圈的路。人工按 X 關掉 launcher 後，下一圈 13:20:06 `EnterGameLauncherNew_Retry` 重開，13:21:47 進入啟動遊戲。
- 意義：「關掉 launcher 重開」能解這個卡住。要不要自動化、用什麼判定卡住，需使用者裁示（依據 2026-10-03「有問題是重開視窗，過久就重開機」）。
- 使用者裁示（AskUserQuestion）：「滿15分鐘就關掉重開（建議）」。15 分鐘沿用 BackTitle 既有的值；只關 launcher 再開，不重開機。
- 實作：`wait_ready` 記 `loginSince`，「正在登入遊戲…」持續滿 `15 * 60` 秒 → `LauncherCloseNew()` → 回傳 False，由 retry 迴圈用 RunCMD 重開；登入字樣消失就歸零。`LauncherCloseNew` 用 `ExitAPP` 同一套關法（工作列啟動器圖示右鍵→結束），`ExitAPP` 本身沒改。
- 單跑（複本，門檻調短）：點視窗 X 在登入中關不掉（直接 click、停留後按住兩種都試過），改用工作列結束；選項原本寫的「抓 X 鈕的圖」因此不用。
- 最後版實跑成功：15:07:33 `LauncherCloseNew_Start` → 15:07:45 `Done` → 15:07:46 `EnterGameLauncherNew_Retry` → 15:09:32 `StartNikkeLauncherEnter` → 15:09:36 `StartGame` → 15:11:09 ExitAPP → 15:11:18 放鎖。關閉前後截圖：登入中畫面 → launcher 與工作列圖示都消失。
- 沒驗到的部分：複本門檻設 0，真的等滿 15 分鐘、以及真正卡死的轉圈沒有重現。觀察中（規則 11），排程 log 出現 `LauncherCloseNew_Done` 且之後進得了遊戲才算驗到。
- 2026-12-08 simply-check（新開唯讀 subagent）：`simply-1 | yes`（`LauncherCloseNew` 與 `wait_ready` 的 15 分鐘處理，限制與機制都指得到出處）。

## 2026-12-09 首次實際觸發（探測單跑中）
- 09:25 起啟動器停在「正在登入遊戲…」；09:40:43 `LauncherCloseNew_Start`、09:40:53 `Done`（系統匣離開），09:40:54 `Retry` 重開；09:42:32 `StartNikkeLauncherEnter`、09:42:36 `StartGame`。沒有重開遠端機。

## 2026-12-10 再次觸發（/game-fix 單跑中）
- 13:42:46 RunCMD 開 launcher，13:43:40 起停在「正在登入遊戲…」；13:58:43 `LauncherCloseNew_Start` → 13:58:54 `Done` → 13:58:55 `EnterGameLauncherNew_Retry`，約 15 分鐘整，符合 12-08 裁示，沒重開遠端機。
- 12-04、12-08、12-09、12-10 都出現：此卡法每次約浪費 15 分鐘，頻率不低。Retry 之後是否順利進遊戲，見下一筆。

觀察檢查：起算=2026-12-07 天數=5 事件=StartNikkeLauncherEnter

## 2026-12-12 /game-fix --all：5/5 已滿，晉升延後
同一組函式之後又改過（12-11 的後續 item 仍在觀察），等後續 item 觀察滿 5 天一起正名。

## 2026-12-14 再次觸發（/game-fix 單跑中）
- 15:11:23 RunCMD 開 launcher，停在「正在登入遊戲…」；15:27:35 `EnterGameLauncherNew_Retry`（15 分鐘出口有走到），`LauncherCloseNew_Fail`：當時有遠端 client 連著本機、滑鼠被擋（game-scheduler `items/todo-crd-client-connected-blocks-local-clicks-20261214.md`），不是關閉步驟本身的問題。
- 15:43 連線中斷後，用同一組托盤＋Exit 樣板在登入中狀態右鍵關閉成功。
- 停在登入中的原因未查明（今天 13:44 那次約 2 分鐘進遊戲）。
- 15:50 單跑（最後版）：15:51:11 開 launcher 後又停在登入中；16:07:22 `LauncherCloseNew_Start` → 16:07:31 `Done` → 16:08:14 重開 → 16:09:16 `StartNikkeLauncherEnter` → 16:09:20 `StartGame`。`LauncherCloseNew_Done` 後進得了遊戲（單跑，非排程），沒重開遠端機。
