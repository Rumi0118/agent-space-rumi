# todo — F11：09-30 GF2 執行近 4.7 小時完全零 log 輸出

狀態：部分結案（已排除 lock 競爭；卡點層級已定位，實際根因待畫面驗證，比照 F6/F10 擱置）
發現日期：2026-09-30 09:42，09:56 有完整後續證據補上
發現脈絡：執行 `gf2-livingroom-dispatch-confirm-guard` Contract 的 O2 前，依 `agent/AGENT.md` P1 檢查 GF2 是否在跑時意外發現。

## 觀察

```
Get-CimInstance Win32_Process -Filter "Name='java.exe' or Name='javaw.exe'"
```

確認 GF2 正在執行中：`-r ..\GF2.sikuli`，`CreationDate 2026-09-30 05:00:59`。查詢時間 09:42，已執行近 **4 小時 41 分**，遠超正常單輪耗時（`STATE.md` 記錄正常約 1 小時內，F6 reboot 迴圈事故約 2 小時以上）。

本機 `D:\Dropbox\ImageShare\Dropbox\Game\Ankulua\0AutoLog\GF2_2026-09-30_Log.txt` **完全不存在**——代表這次執行從啟動到現在，連一行主 log 都沒寫過。

## 跟既有已知現象的比較

- **比 F10（`items/done-f10-0913-hang-unresolved.md`，09-13 一輪卡死 54 分鐘）更嚴重**：F10 是 54 分鐘完全靜默，這次是 4.7 小時，時長差 5 倍以上，且 F10 當時根因未查明。
- **跟 F6（`items/done-f6-0827-reboot-loop-rootcause.md`，reboot 迴圈）不同**：F6 事故雖然耗時 2 小時以上，但期間主 log 有持續寫入（`BackTitle_WhileForceBreak_Reboot`→`RebootRemote` 反覆訊號），不是零輸出；這次是完全沒有任何 log 訊號，代表可能卡在比 F6 更早的階段（連第一個 `savelog` 呼叫都沒執行到），性質可能不同，不能直接套用 F6 的根因假設。

## 為何不現在介入

`agent/AGENT.md` 規則4：不用即時探測腳本連遠端驗證，正確方式是被動等真實排程跑完再查 log；且使用者已對 F6／需要畫面驗證的候選裁示「先擱置」。這次沒有畫面證據無法判斷是卡在哪個環節、是否需要人工介入（例如手動 kill 該輪重跑），貿然介入（kill process）本身也是有風險的操作，需要使用者裁示才能做。

## 對本輪 `/project-run`（`gf2-livingroom-dispatch-confirm-guard` Contract）的影響

依 `agent/AGENT.md` P1，GF2 執行中不得編輯 `GF2.py`。該 Contract 的 O2（`GF2.py:234` 修改）**暫緩**，待這次執行結束（P1 檢查通過）後再處理。O1（audit）已完成，O2/O3 維持 RED，如實記錄於 `plans/gf2-livingroom-dispatch-confirm-guard/gf2-livingroom-dispatch-confirm-guard.md`。

## 後續：與 Nikke session 交叉比對，完整時間軸還原（2026-09-30 09:56 補查）

使用者同時發現 Nikke 09-29 22:21:26 也有一輪完全靜默，懷疑兩者是否都跟共用的 `RemoteRun_lock.txt`（`Semaphore()`，`common.py:608-628`，Nikke/GF2/PokeCard/Ankulua/Bahamut 五支腳本共用同一把鎖）有關，雙方交叉核對後排除：

**排除 lock 是 F11 根因的直接證據**：`GF2_2026-09-30_Log.txt` 這次執行從頭到尾只有 6 行，且**第一行時間戳是 09:53:06**（不是 05:00:58 process 剛啟動的時候）：

```
09:53:06_RemoteRun_lock.txt wait.
09:53:07_Semaphore released. Proceeding with execution.
09:53:07_RemoteRun_lock.txt created.
09:53:07_GF2_Start. xxx...
09:53:07_LivingRoom_Start
09:53:27_OpenRemote ClickRemote
```

`Semaphore(file,"wait")`（`common.py:623-628`）本身若真的在等鎖，**每 60 秒會寫一行「Semaphore detected, waiting for it to be released...」**——這次完全沒有這行，且 wait→released 只間隔 1 秒（鎖當下是空的，沒有競爭）。代表：**GF2.py 這次執行從 05:00:58 啟動到 09:53:06 這 4 小時 52 分，Python 腳本本身的任何一行程式碼（包括第一個 `Semaphore` 呼叫）都還沒開始跑**——卡點確定在 SikuliX 自己的 JVM/engine 啟動階段，比搶鎖還早，跟 `RemoteRun_lock.txt` 無關。這也回頭印證了 09-30 稍早使用者貼的手動重跑 `runsikulix.cmd -r ..\GF2.sikuli` 卡在同一個「JVM 啟動」位置的觀察一致（兩次獨立卡在同一層）。

**新線索（尚未查明，比原本的「完全零log」更精確）**：09:53:07 拿到鎖進入 `LivingRoom_Start` 後，20 秒後（09:53:27）留下最後一筆 log `OpenRemote ClickRemote`，接著又完全靜默，直到 `game-scheduler` 於 09:55:57 偵測到 process 已結束（`GF2 finished (PID=13816)`）。代表卡了近 5 小時之後，腳本本身只正常跑了約 20 秒，然後在嘗試開啟/點擊遠端連線（`OpenRemote`）時又卡住並在約 2.5 分鐘後結束（正常結束或被中止未知，log 沒有 `GF2_End`/`Exception` 等收尾訊號）。`OpenRemote` 跟 F6（`items/done-f6-0827-reboot-loop-rootcause.md`）關注的 `RebootRemoteByChrome()`/遠端連線家族有關聯，但這次不是那個已知模式（沒有 `WhileForceBreak_Reboot` 訊號），可能是遠端連線/畫面本身在這整個時間窗都處於異常狀態（例如遠端桌面凍結），導致 SikuliX 引擎啟動慢、`OpenRemote` 也連不上——這只是合理推測，還沒有畫面證據。

## 誤判更正（2026-09-30，使用者當場糾正）

本輪investigation中途曾提出「PID 6052（閒置6天的空白SikuliX IDE）搶workspace/單例鎖」當作JVM啟動卡住的候選根因，**這是重複踩到已經結案的舊誤判**：同一個process（PID歷史上是6508→13268→現在6052，同一份長期開著的工具）在 [F5](done-f5-blank-sikulix-ide.md)（2026-08-28發現、09-08結案）已經跟使用者確認過是他自己拿來看code/截圖用、刻意開著的工具，disposition是「accept，不用裁示殺不殺」；風險只在「有人對同一份`.sikuli`打包部署」或「它搶走滑鼠鍵盤控制權」時才成立，不是「開著本身」。本次重新查到PID 6052時沒有先核對這份既有記錄就當成新線索推進，使用者當場指出並更正。**PID 6052 假說作廢，JVM 啟動卡住的根因回到未知。**

## 待使用者裁示

- lock 競爭已排除，PID 6052 假說已作廢（見上方更正），根因窄化到「SikuliX JVM 啟動階段異常慢／卡住」+「`OpenRemote` 附近再次卡住」兩段，但**目前沒有其他候選根因**，需要畫面證據才能繼續查——比照 F6，先擱置。
- 這次卡住的執行已經自己結束（09:55:57），暫不需要人工介入。
- 若之後还有類似的「長時間卡住」事件，是否要建立新的偵測機制（例如排程層 `game-scheduler.ps1` 增加「執行超過 N 小時仍無 log」的告警）？這個機制性建議超出 GF2 腳本層範圍，若要處理需另外跟 `../game-scheduler/` 專案協調。


## 裁示結果（2026-11-09）
- 使用者裁示：「標成『無再現，封存』（Recommended）」→ 不再主動查，若再發生重新開案。待裁示已裁示；狀態改為 closed（無再現，封存）。

## 狀態更新（2026-11-09）
依使用者裁示標為「無再現，封存」：近期 log 無再現，不再追蹤；若再發生再開新 item。

## 裁示結果（2026-11-11（/game-fix --all 階段 B））
使用者選「全部改成 done，並把舊證據封存到 OldData (Recommended)」：本 item 改名 done-、舊證據依規則 9 封存；再現則重新開案。

已搬至 `agent/AGENT.md` 硬性規則 11／12（2026-11-22 領域規則掃描）。
