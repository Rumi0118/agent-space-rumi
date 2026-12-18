# 跨 14:00 換日時遊戲跳「日期已變更。將回到標題畫面。OK」，腳本沒處理，run 卡 23 分鐘後被手動 Stop（2026-11-16）

## 事實（2026-11-16）

- 這輪是 `RunPool(target="random", win_target=20, run_account1=False)`（PokeCard.py:1668）：只跑 account2，11-16 14:01:18 `win count: 8/20`。排程器 `11:20:09 Triggered PokeCard (PID=13428)`。
- 時間線（主 log 為新到舊；截圖在 `0AutoLog\Detail\`）：
  - 14:05:55 `BattleResult: lose`；`140557_account2BEDbg.png` 看到正常的「戰敗」結算畫面。
  - 14:06:07 `BattleReturn PassClick thanks`，之後 `Status: battle_end` 每約 8 秒重複一次。
  - `140935_account2BEDbg.png`（14:09:35）畫面已是彈窗「日期已變更。將回到標題畫面。」＋OK 鈕；可確認彈窗出現在 14:06～14:09 之間。
  - 14:18:15 `BattleReturn timeout BackTitle`；`141827_BackTitle_timeo.png` 彈窗仍在。
  - 14:18～14:32 `Status: home`／`account2 home` 每約 28 秒重複。14:28:40 排程器 `PokeCard screen unchanged for 3 ticks (~15min), possible freeze`，存 `PokeCard_stale-capture_20261116_142840.png`：彈窗仍在。
  - 14:32:21 排程器 `Stop-GameScripts: killed 4 process(es), semaphore cleared`（使用者按 Stop）。主 log 最後一行 14:32:11，沒有 `Exception`／`Traceback`／`Failed:`。
- 這輪沒跑完：account2 停在 8/20，沒有 `GREEN LIGHT`／結束標記。
- `grep` 原始碼與 pokecard 專案文件：沒有任何處理「日期已變更」彈窗的程式碼或 item。`reset_hour=14`（PokeCard.py:26）已知遊戲日 14:00 換日（PROCESS_LOG 10-14、11-03 紀錄）。

## 不能說

- 不能說每次跨 14:00 都會出現：尚未查其他跨 14:00 的 run（本機 11-15 檔、NAS 封存）有沒有同樣的彈窗。
- 不能說彈窗一定在 14:00 整點出現：只知道在 14:06～14:09 之間已在畫面上，之前是否被別的流程蓋掉不明。
- 不能說 `BackTitle` 的逾時升級（重開）會不會在 15 分鐘後自行救回：被 Stop 時只過了 14 分鐘。
- 不能說彈窗是 `battle_end` 12 分鐘空轉的原因還是結果：兩者時間重疊，沒有證據分先後因果；`todo-selfpvp-surrender-battle-end-stall-13min.md` 是另一個既有症狀，不併案。

## 待裁示

- 是否要新增「點 OK」的處理（需新樣板圖＋放進哪個函式／狀態）。這會改使用者的程式碼，規則 6 要許可。候選：只在 `handle_home`／`BackTitle` 偵測到此彈窗時點 OK（最小幅度），不新增 fallback。

## 我自己的後續（不是使用者待辦）

- 下次 `/game-log-review pokecard`：掃本機＋NAS 其他跨 14:00 的 run，確認是否重現；有重現再提升優先度。

## 裁示結果（2026-11-16）

- 使用者選「不處理」。待裁示已裁示；不改程式碼、不新增彈窗樣板圖。此症狀本輪不修，遇到由使用者手動 Stop／處理。
- 前面「我自己的後續」仍保留為純觀察（下次 log review 順便數有無重現），不再提修法。

## 裁示更正（2026-11-16，取代上面「不處理」）

- 使用者原話：「剛剛裁示幫我改一下　發現1400換日就強制結束exitapp()」。
- 做法：偵測到 14:00 換日（遊戲日邊界，`reset_hour=14`）就強制結束並 `ExitAPP()`，不點彈窗 OK。這是使用者明確裁示的「放棄出口」，屬 game-fix 規則 10 的例外（「使用者明確裁示該處可放棄」）。
- 授權：使用者許可修改 PokeCard.py 此處（規則 6）。

## 實作（2026-11-16，依上面「裁示更正」；**未 live 驗證**）

- 還原點：`D:\GameKnownGood\PokeCard-preedit\2026-11-16_rollover-exitapp\PokeCard.py`（編輯前版本，**不是 known-good**：它含 11-15 的 a/b/c 三項未 live 驗證改動，且今天沒有 `complete run` 證據可掛）。known-good 仍是 `D:\GameKnownGood\PokeCard\2026-11-15_2257\`。
- 改動（PokeCard.py，只動三處，皆 `# items/done-date-changed-popup-ok-not-handled-20261116（2026-11-16）：1400換日強制ExitAPP` 單行註解）：
  1. 模組層 `start_game_day`，主流程拿到鎖後重設一次（等鎖可能跨 14:00，以拿到鎖當下的遊戲日為準）。
  2. 新函式 `CheckDayChanged()`：`common.get_game_day(common.ResetHour)` 與 `start_game_day` 不同 → 寫 `DayChanged <舊> -> <新>: force ExitAPP and end script`；對 `enable` 且 `region` 不是 None 的帳號呼叫 `ExitAPP(acc)`；全部設 `enable=False`／`idle`；`raise SystemExit(0)`。
  3. `Game_run()` 的 `while True:` 一開頭呼叫 `CheckDayChanged()`。
- 設計理由：
  - 不點彈窗 OK、不新增樣板圖（使用者裁示）。換日判斷用 `common.ResetHour`（`init_paths` 的 `reset_hour=14`），沒有另寫死 14。
  - `SystemExit` 不是 `Exception`：穿過 main 的 `except Exception`（不污染成 `Exception Error`），只走 `finally` 釋放鎖。它同時跳過 `RunSelfPVP` 結尾的 `CheckDailyFinish('daily_reward',"lock")`，避免對**新遊戲日**誤鎖，也跳過 `RunPoolNew` 與 `CloseRemote`。排程器之後會為新遊戲日重新觸發。
  - `region` 為 None 的帳號不呼叫 `ExitAPP`：`pic_click(region=None)` 會退回全螢幕，可能點到另一個帳號的 MuMu 視窗。
  - 規則 10：這是使用者明確裁示「該處可放棄」的例外；不是逾時跳過，也不新增 fallback。
- 驗證（只有這些，**沒有 live**）：
  - Jython 全檔 `compile` OK；`grep #TMP` 無輸出；6A `dup-check -Function CheckDayChanged` 無重複片段；沒有新增 `CapturePic`。
  - 離線邏輯：從檔案抽出 `CheckDayChanged` 原始碼，配假的 `common`／`ExitAPP`：同日→不動作；換日→只對 enable＋有 region 的帳號呼叫 `ExitAPP`、全部 idle、`SystemExit(0)`；region 為 None→不呼叫 `ExitAPP`。
  - SikuliX 1.1.0 `-r` 空殼腳本：`raise SystemExit(0)` 穿過 `except Exception`、`finally` 有執行、exit code 0、無 traceback。
- **不能說**：
  - 真正跨 14:00 時 `ExitAPP` 能不能在彈窗蓋住遊戲時關掉 MuMu 視窗（它點的是視窗外框的關閉鈕，彈窗在遊戲畫面內，理論上不相干，但沒實測）。
  - 偵測延遲：只在 `Game_run` 迴圈每圈開頭檢查，若某個 handler 內部長時間等待，偵測會延後到它回來為止；沒有量過最長間隔。
  - `ExitAPP(strict=False)` 若找不到關閉鈕會怎樣（沿用既有行為，沒改）。
- 鎖：強制結束後 `finally` 釋放 `RemoteRun_lock.txt`；`ExitAPP` 迴圈本身沒有上限，若關閉鈕一直找得到，鎖會被佔到使用者介入（既有行為，非本次新增）。
- 實跑做不到的原因：實作當下（15:2x）`RemoteRun_lock.txt` 由排程器 15:21:49 為新遊戲日啟動的 PokeCard run（PID 6860）持有，Ankulua 排隊中；換日要到 2026-11-17 14:00 才會自然發生。我沒有碰那個行程，也沒有造 `#TMP` 去改時間。這輪在飛的 run 已於啟動時載入舊版腳本，不受影響；改動從下一次啟動生效。

## 2026-11-20 補：首次 live 看到換日中途強制結束（`/game-log-review pokecard` 第二輪）
### 事實
- Run C（11-19 log 檔，`RunPoolNew(random,20)` 進行中）：14:02:57 `DayChanged 2026-11-19 -> 2026-11-20: force ExitAPP and end script`；兩次 `ExitAPP` 結束 14:03:04；`RemoteRun_lock.txt` 14:03:04 刪除。
- 切斷時兩帳號對戰進度 account1 7/20、account2 5/20，視為未完成的執行。
- 偵測發生在 14:00 之後約 2 分 57 秒：切斷前一段是 14:01:31 起 `WheelToTarget hoverPic fail` → `unknown stage` → `BackTitle generic`（home verify=0）→ `clickCheck fail` → 14:02:50 `WheelToTarget finish` → 14:02:52 account1 開戰 → 14:02:57 DayChanged。
- 這是 `CheckDayChanged` 的第一次 live 驗證：強制結束路徑有走、鎖有釋放。
### 不能說
- 不能說偵測延遲可接受：只有一個樣本，延遲 2 分 57 秒是因為同一圈內正在做 WheelToTarget 復原，`CheckDayChanged` 只在 `Game_run` 每圈開頭檢查；沒量過其他 handler 最長會拖多久。
- 不能說遊戲內「日期變更彈窗」的 OK 沒被卡住：這次切斷點在對戰間隙，沒有截圖看到彈窗。
- 不能說這次切斷造成什麼損失：沒有證據顯示換日前多做幾場會有影響。
### 待裁示
- 這是 [目標：兩個帳號每日任務收完] 的換日邊界：切斷本身是設計行為，已有一次 live 通過。候選：(a) 接受現況（切斷有效、鎖有釋放）；(b) 之後看 `Game_run` 圈內的最長 handler 等待，再決定偵測要不要放進 `WheelToTarget`／`BackTitle` 的迴圈裡（會動使用者既有函式，需另裁示，不建議現在做）。

### 裁示結果（2026-11-20 第二輪，`/game-log-review pokecard` 結尾詢問）
- 問題：換日切斷偵測比 14:00 晚 2 分 57 秒，可否接受。使用者選「**接受現況（建議）**」→ 決定：accept，不改程式碼；之後累積更多換日樣本再看。`待裁示` 標為已裁示。

## 2026-11-27 補：累積樣本（game-fix --all pokecard 階段 C；對應 11-20 使用者「接受現況，之後累積更多換日樣本再看」）
來源：NAS `\<NAS-IP>\OldData\00 Old Game Log\Record\PokeCard_2026-11-2x_Log.txt`（grep `DayChanged`）。11-21、11-22、11-25 沒有 run 剛好跨 14:00，無樣本；11-27 14:00 當下沒有 PokeCard run（今天本機 log 14:00 前後無紀錄），無樣本。
| 日期 | DayChanged 偵測時間 | 偵測距 14:00 | 切斷時狀態 | 收尾 |
|---|---|---|---|---|
| 11-20 | 14:02:57 | 2 分 57 秒 | RunPoolNew random，account1 7/20、account2 5/20；同圈在做 WheelToTarget 復原 | 兩次 ExitAPP 14:03:04、鎖刪除（前一節） |
| 11-23 | 14:01:01 | 1 分 01 秒 | `win count: 5/20` 剛結算 | 兩帳號 `ExitAPP closeMUMU`（14:01:03、14:01:05）、鎖 14:01:05 刪除 |
| 11-24 | 14:00:09 | 9 秒 | `win count: 1/1` 剛結算 | 兩帳號 `ExitAPP closeMUMU`（14:00:11、14:00:14）、鎖 14:00:14 刪除 |
| 11-26 | 14:00:25 | 25 秒 | `WheelToTarget list end without target` | 兩帳號 `ExitAPP closeMUMU`（14:00:28、14:00:29）、鎖 14:00:29 刪除 |
- 4/4 次都：寫出 `DayChanged <舊> -> <新>: force ExitAPP and end script`、兩帳號都跑完 `ExitAPP`（`closeMUMU`）、鎖在偵測後 4～7 秒內刪除；之後排程器重新啟動新遊戲日（11-24 14:11:35、11-26 14:37:04 `PokeCard start`）。
- 偵測延遲：9 秒～2 分 57 秒，只有 11-20 那次因為正在做 WheelToTarget 復原拖到近 3 分鐘；其餘 3 次都在 1 分鐘內。
- 狀態：使用者 11-20 裁示「接受現況」仍有效；這 3 個新樣本沒有出現需要改動的現象，不需裁示、不動程式碼。
- 不能說：彈窗「日期已變更…OK」有沒有擋住關閉流程——4 次切斷的 log 都沒有截圖證據看到彈窗，但 `ExitAPP closeMUMU` 都完成。

## 重新判定（2026-12-05，`/game-fix --all pokecard`）→ 結案

- 11-16 裁示的做法（14:00 換日強制 `ExitAPP`）已上線；11-20、11-23、11-24、11-26 四個日期 live 都寫出 `DayChanged`、兩帳號 `ExitAPP`、鎖刪除（上節表）。
- 11-20 使用者裁示「接受現況（建議）」；沒有待裁示、沒有未做事項。
- 不能說：遊戲內「日期已變更」彈窗有沒有擋住關閉流程（4 次都沒有截圖看到彈窗；4 次 `ExitAPP` 都完成）。

## 已搬至（2026-12-05 領域規則掃描）

- agent/AGENT.md 規則 15；agent/PROJECT.md §8
