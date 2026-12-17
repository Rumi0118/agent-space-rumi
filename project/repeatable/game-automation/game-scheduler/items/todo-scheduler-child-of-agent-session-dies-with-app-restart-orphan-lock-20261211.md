# todo — 從 agent 對話啟動的排程器是 Claude 桌面程式的子行程，app 重啟時連同遊戲 java 一起被結束，留下孤兒鎖

建立：2026-12-11（`/game-fix --all gf2` 過程；使用者：「把問題記錄成 item 給 game-scheduler」）。狀態：已處理當次，防範做法待定。

## 事實（log 證據）
- 15:13 為了「啟用排程器」（暫停旗標只存在 `game-scheduler.ps1` 記憶體，只能由托盤選單切換），agent 用 `Start-Process` 重啟排程器（PID 14088）。該行程是 Claude 桌面程式 session 的子行程。
- 15:14 起該排程器觸發 GF2、Nikke、Ankulua；16:06:48 GF2 log 最後一行 `LivingRoom_Operations room end`。
- 16:07:18 `gs-watcher` log：`EXITED PID=14088 exitCode=(unknown)`，16:07:34 `ALERT: GS missing`。同時 16:07:21 起所有 `claude` 行程重新啟動、System 事件 `CoworkVMService` 重啟 → Claude 桌面程式重啟，帶走它的子行程。
- 之後無 `java.exe`、無排程器行程，`RemoteRun_lock.txt` 殘留（16:00:30），GF2 晚輪沒有 `ExitAPP` 就中斷。16:19 發現。

## 影響
- 16:07–16:19 約 12 分鐘沒有排程；GF2 晚輪中斷未完成；遠端機遊戲未收尾；孤兒鎖（相關規則：記憶「Orphan lock after killing java」、game-fix 規則 8(c)）。

## 已做
- 16:19 改用 `Invoke-CimMethod Win32_Process Create` 重啟排程器（PID 12932），行程不掛在 Claude 行程樹下。

## 待定（缺證據，不先寫解法）
- 防範方向：①agent 不再用 `Start-Process` 起排程器，只用 WMI 脫離啟動；②排程器是否提供不必重啟就能解除暫停的介面（如旗標檔），目前只有托盤選單。要不要做，待使用者裁示。
- 觀察：下次 Claude 桌面程式重啟時，若排程器是 WMI 啟動的，應仍存活（`gs-watcher` 無 `EXITED` 行）。

觀察檢查：起算=2026-12-11 天數=5 事件=GameScheduler started

## 16:20–16:25 後續（log）
- 16:20 新排程器（WMI 啟動，PID 12932）tick 正常觸發 GF2／Ankulua，沒有因孤兒鎖卡住；16:22:10 使用者在托盤按 Stop（`Stop-GameScripts: killed 6 process(es), semaphore cleared`），16:22:14 手動觸發 GF2，16:22:16 `Scheduler paused`。
- 16:24 起排程器為暫停（使用者自己的操作），GF2 單輪仍在跑（LivingRoom，`GF2Send` 已存在）。WMI 啟動的排程器在 app 重啟後是否存活，仍待下次 app 重啟驗證。

## /initiative 核對本 item 的推測（2026-12-11 16:30，使用者：「用 /initiative 檢查一下你的推測正不正確／並把結果存回 ITEM」）
| 推測 | 結果 | 證據 |
|---|---|---|
| 排程器是被 Claude 桌面程式重啟帶走 | **成立，且成因更精確**：不是一般「重啟」，是桌面程式的自動更新重啟 | Claude `Logs\main.log`：16:07:14 `[stealth-update] Triggering stealth update after idle timeout` → `Stopping 8 active session(s) on quit`；`gs-watcher` 16:07:18 `EXITED PID=14088`（晚 4 秒）；16:07:21 起所有 claude 行程重新啟動 |
| 排程器是這個對話的「子行程」 | 屬推論，沒有直接證據（事後無法查 14088 的父行程）；只有時間吻合與同批 java 一併消失 | 14088 由本對話 `Start-Process` 啟動；舊 PID 5540（12/5 啟動）未受 16:07 影響，因為它不是從對話啟動 |
| 新排程器（WMI）不掛在 Claude 行程樹下 | 成立 | PID 12932 的父行程 = `WmiPrvSE`（8664） |
| 排程器會自己清孤兒鎖 | 成立，且早於我預估的 16:24 | scheduler log 16:19:59 `Orphan lock cleared`，同一 tick 16:20:00 觸發 GF2／Nikke／Ankulua |
| 16:22 的 Stop／手動 GF2／暫停是使用者做的 | 成立（行程內只有托盤選單能觸發 Stop-GameScripts 以外的「Triggered GF2」＋「Scheduler paused」；`Stop-GameScripts` 另一處自動呼叫是 04:00 清理，時間不符） | `game-scheduler.ps1:557`（menuGF2）、`:560`（menuStop）、`:565`（menuPause） |

結論：
- 自動更新重啟是會再發生的事件（不只這次）；WMI 啟動的排程器能避開這一類，但「重啟時正在跑的 java 遊戲腳本（若也是從對話起的）」仍會斷。正式排程（排程器自己起的 java）是否被帶走，待下次自動更新驗證。
- 先前 item 寫的「Claude 桌面程式重啟」改讀為「Claude 桌面程式自動更新重啟（stealth-update）」。
- 防範方向（待使用者裁示，維持原樣）：agent 不從對話直接 `Start-Process` 起排程器，改 WMI 脫離啟動。
