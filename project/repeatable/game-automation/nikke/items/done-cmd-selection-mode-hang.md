# Nikke 排程 run 卡住：SikuliX cmd 視窗進入「選取」模式（2026-10-22）

## 事實
- 2026-10-22 12:56 使用者回報 Nikke 跑一跑卡住。主 log `Nikke_2026-10-22_Log.txt` 最後一行 11:19:32 `Buy_BuyPVP`，Detail log 最後 11:20:53，之後約 1 小時 37 分沒有任何輸出；scheduler log 每 5 分鐘 `Nikke skip: already running`（PID 12752 是 cmd）；Ankulua 因 semaphore 被占用而每分鐘印 `Semaphore detected, waiting`。
- 卡住期間 java 程序（PID 11504）CPU 時間 10 秒內不增加（3069.34 → 3069.34），`Responding=True`。
- 本機螢幕截圖：SikuliX 的 cmd 視窗標題為「選取 C:\Windows\system32\cmd.exe」（Windows 主控台選取模式）。
- 對該視窗送一個 Esc 後，標題恢復為 `C:\Windows\system32\cmd.exe`，CPU 時間重新增加（3074.02 → 3080.59），主 log 12:58:20 出現 `Buy_BuyJunk skip`，腳本繼續跑。

## 不能說
- 不能說是誰、何時點到該視窗（沒有證據）；不能說卡住就是從 11:20:53 開始的選取（只知道輸出停在那時）。
- 不能說這是 10-21 或更早其他卡住事件的成因。
- 不能說單次 Esc 後後續整輪會正常跑完（尚未觀察到 End）。

## 待裁示
- 是否關閉執行 SikuliX 的 cmd 主控台「快速編輯模式」（QuickEdit），避免日後點到視窗就停住；屬使用者機器設定，未改。
- 是否讓 game-scheduler 在「已 running 但主 log 超過 N 分鐘無新行」時告警；未實作。

## 2026-10-22 追加（`/game-log-review nikke`）
事實：Esc 後該輪續跑，`14:23:48 Nikke_End`、`14:23:49 RemoteRun_lock.txt deleted`，Exception 0。暫停期間主 log 空白 11:20:53→12:58:15（5842 秒，hotspots 排第一）。
不能說：QuickEdit 是否已關閉未確認；不能說同類停頓不會再發生。
待裁示：同上（QuickEdit／排程器「N 分鐘無新 log」警示）。

## 裁示結果（2026-11-21 /game-fix --all 階段 B）
- 問題：這項要不要列「本輪不動」？使用者選「都要處理」＝本輪不得跳過。做法：先做我能做的部分（唯讀查證、取證、規劃），需使用者在遠端 PC 動手／提供資料／走 game-shared-change-guard 的部分寫進 `待裁示`，收尾集中問。

## 2026-12-04 /game-fix --all
- 排程啟動的 Nikke cmd 視窗為最小化啟動（game-scheduler.ps1:233），點不到就不會進選取模式；停滯另有 StallWatchdogNew。系統 QuickEdit（HKCU\Console=1）不改。手動前景啟動仍可能發生。結案。


- 2026-12-04：領域規則已搬至 `agent/AGENT.md` 規則 3g。
