# Nikke 晚班 run 中途無聲中斷（無 End、無 ExitAPP、鎖被釋放）

**狀態**：已查明原因＝使用者手動 Stop（見文末補查結果），非腳本問題，可結案
**事實**
- 11-25 晚班：19:33:10 Start（前一輪 19:00 起在 semaphore 等 33 分鐘）→ 正常跑到 20:49:07 `FrontlineBaseLevelUp_start` → **之後 log 完全空白**，直到 21:00:48 出現新的 `Semaphore released`＋`Nikke_Start`。中間沒有 `ExitAPP_Start`、沒有 `Nikke_End`、沒有 Exception 行。
- 21:00:48 的新 Start 又在 21:03:10 `RebootRemote step not confirmed` 後無下文；21:08:02 PokeCard 取得鎖（log：`RemoteRun_lock.txt wait.`→`created.`）。同樣沒有 Nikke 的 End／ExitAPP。
- 00:00:05 第三個 Start，跑完到 03:16:09 `Nikke_End`（3h16m）。
- 當天 game-scheduler log 已不在本機（只有 11-26、11-27 兩份），無法對照是 scheduler 清鎖還是 java 自己死掉。
**規則 14 相關**：兩次中斷都沒有 `ExitAPP`，卻有新 run 接手並放鎖——遊戲可能留在遠端機上沒收尾（21:00 那次 log 顯示遊戲不在前景才走到 launcher，間接說明上一輪沒有正常收尾）。
**不能說**
- 為什麼 20:49 後停了：沒有證據（java 崩潰／被殺／卡死都有可能）。
- 21:00 的 launcher 失敗是否與 20:49 的中斷有關：不知道。
**下一步（走 /game-fix 之前先補資訊）**
1. 找 11-25 晚班 20:49–21:00 的 scheduler／java 行程紀錄（NAS 歸檔的 game-scheduler log）判斷是誰結束了行程。
2. 下次再出現時，立刻看 `FrontlineBaseLevelUp` 當下的畫面與 java 清單。

## 2026-11-27 補查結果（資訊已補足：NAS 歸檔有 11-25 scheduler log）
- `\192.168.14.14\OldData\00 Old Game Log\Record\game-scheduler_2026-11-25_Log.txt`：20:51:34 `Stop-GameScripts: killed 4 process(es), semaphore cleared`（前面 20:51:40 `Scheduler paused`）；20:59:57 `Scheduler resumed`；21:00:21 scheduler 重新 `Triggered Nikke`（PID=23808）；21:06:01 又一次 `Stop-GameScripts: killed 2 process(es)`＋`Scheduler paused`；21:07:24 `GameScheduler started`，21:07:59 `Triggered Nikke`、21:07:43 `Triggered PokeCard`。
- 結論（有證據）：兩次「無聲中斷」是 tray 的 Stop／重啟操作殺掉行程（使用者自己的操作，依使用者 11-01／11-02 原話不需確認），**不是腳本自己死掉**。所以這不是腳本 bug，本 item 不用修程式。
- 殘留事實：Stop 殺行程時沒有 ExitAPP，所以遠端機上的 Nikke 沒收尾；21:00:21 重新觸發後 `EnterGame` 走 launcher 是這個狀態的後果之一（未證實，僅時間序吻合）。這與 `feedback_manual_run_must_exitapp`、規則 14 同一族，不在腳本範圍。
- 狀態更新：**可結案（原因＝使用者手動 Stop，非腳本問題）**；效率 item 的 11-25 晚班時間記錄要註明「含手動 Stop 與重啟」。

## 2026-11-28 /game-log-review 追加（同型再現，只記錄）
- game-scheduler log：18:34:36 `Nikke evening reset: cleared done signal` → **18:39:37 `Triggered Nikke (PID=17992)`** → 之後**沒有任何 17992 的 running／finished 紀錄**，Nikke 主 log 18:30–19:30 完全沒有行（沒 `Nikke_Start`、沒鎖）。
- 19:29:37 排程器再觸發一次（PID=22460），19:30:04 才開始 `lock wait`（GF2 19:25:04 取得鎖，20:13:42 放），20:15:08 取得鎖、22:00:56 `Nikke_End`。
- 不能說：17992 為何無聲消失（沒查該時段 java／CRD 狀態，log 內無證據）。已知：從觸發到補觸發中間 50 分鐘沒有任何 Nikke 輸出。
- 另：排程器 09:01–09:26、13:31、15:10–15:34 多次 `WARNING: orphan lock + untracked java.exe`（PokeCard 14:55:14–16:51:40 持鎖時段內，15:xx 這批可能是正常持鎖；09:xx 是 11-28 單跑測試，13:31 未查）。

## 2026-11-29 review 對照
- 11-29 同一流程：18:34:38 evening reset → 18:39:38 `Triggered Nikke (PID=14804)` → **18:40:14 Nikke 主 log 就有 `lock.txt wait`**（GF2 18:41:15–19:29:55 持鎖）→ 19:30:19 取得鎖開始。排程器 18:44～19:04 持續記 `Nikke running (PID=14804)`。
- 對照 11-28：18:39:37 觸發 PID 17992 後沒有 running 紀錄、主 log 無 wait 行 → 11-28 那次確實異常（程序沒起來或啟動即死），11-29 同一時段是正常等鎖。
