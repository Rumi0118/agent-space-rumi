# game-scheduler 運作細節（常駐文件，不隨 item 封存）

> 用途：下次動手修／查 game-scheduler 前先讀的「運作細節」。
> 規則來源：`skills/game-fix` 規則 13。
> 出處簡寫：RESUME＝`runtime/RESUME.md`，LOG＝`runtime/PROCESS_LOG.md`，AGENT＝`agent/AGENT.md`。紅線（停 SikuliX 先問、NIKKE+PokeCard 同跑不清鎖、deploy 看到「=== 部署完成 ===」）已在 AGENT §3，這裡不重複。

## 觸發來源怎麼分辨（查「誰啟動的」）
- log 的 `Triggered X (PID=n)` 由 `Invoke-Bat` 寫入，來源只有兩個：`Invoke-Tick` 或 tray「立即執行」。`gs-start.ps1` 是獨立 process，只 `Write-Host`、不寫排程 log，可直接排除。（RESUME B5）
- `Invoke-Tick` 不會觸發 PokeCard；log 出現 `Triggered PokeCard` ＝ tray 手動點的。（RESUME B5）
- 同一遊戲的 `running` 後沒有 `finished` 就又出現 `Triggered`，疑似 tray 手動觸發（11-26 20:57→21:02 Nikke，未確認）。（LOG 11-26）
- 晚間重置 17:30 之後每天一次（2026-12-15 前為 18:30），log 看到該時段第一個 tick 兩次清完成記號＝正常。（LOG 11-26）

## 暫停／Stop 行為
- 暫停只擋 `Invoke-Tick`；tray「立即執行」刻意不受暫停限制；`$script:Paused` 不持久化，deploy／重啟後歸零（RESUME 08-29 段、B1）。
- 暫停擋不住「已啟動」的腳本與已在 wait 的 JVM，使用者已明確接受此副作用。（RESUME「semaphore 職責搬回腳本端」）
- B1（暫停後 GF2 仍跳出）根因未定，三個假設見 RESUME B1；v1.4.0 已移除 `$pendingTimer`，不要再引它。
- tray「停止」(`Stop-GameScripts`) log 為 `killed N process(es), semaphore cleared`；使用者操作的 Stop／暫停不當問題（LOG 11-26：11-25 有 3 次 Stop、2 次暫停）。

## 鎖檔／殘留 java 處理
- `Watch-RunningProcess` 清孤兒鎖的條件是「scheduler 追蹤的行程數＝0」；有遊戲（如 Nikke）持續存活時不會自動清，不是看鎖真正的主人。（RESUME B6）
- 清掉孤兒鎖前要先確認原持有者：原持有者之後走到 `finally: release()` 會刪掉別人新拿的鎖。（RESUME B6「更深層風險」）
- 2026-09-07 07:54 實例：孤兒鎖＋卡住 Nikke＋殘留 15 個 process，直接 tray Stop 全清有效，之後多輪乾淨完成；代價是被殺遊戲進度全失。（RESUME B6）
- 鎖建立用 `os.open(O_CREAT|O_EXCL)`（common.py `Semaphore("lock")`，09-06 修）；`wait` 無 timeout，殘留鎖會一直卡。（RESUME B5、「semaphore 職責搬回腳本端」）
- log 出現 `WARNING: orphan lock + untracked java.exe`（11-25 11:10–13:00 共 10 次，期間 Ankulua 照常跑完）：成因未查。（LOG 11-26）
- 凍結偵測只告警＋存截圖、不自動 kill；不要加時長門檻。（RESUME B4；原話見 SPEC §4）

## 驗證判準
- 判斷腳本在不在跑：java 的 `CreationDate`／鎖檔是否存在；不信 log 時間（可延遲 2+ 小時）。（AGENT §2）
- semaphore 運作正常的 log 證據：`queued`／`deferred`／`semaphore busy` 為 0 筆、`skip: already running` 有出現。（RESUME 現在的狀態）
- 部署：看到「=== 部署完成 ===」；`deploy` 會重啟 tray 並使 Paused 歸零，部署前確認沒有 java 腳本在跑（11-25 B8 當時 12:37 無腳本）。（RESUME B8、B9）
- 不在即時環境跑探測腳本（Detail 寫入不受 semaphore 保護）。（AGENT §3）

## 遠端重開機判讀（詳見 AGENT「遠端重開機：事實與設計」）
- 遠端 CRD 的 log「shutdown issued」不等於重開；鎖定畫面有工作列，不能當證據。（AGENT 同節）
- SikuliX 的 Win 鍵進本機不進 CRD；12-02 13:22 因此把本機強制重開。重開機一律只能動到遠端。（AGENT 同節）
- RemoteReboot 與排程器行程樹：從 Claude session 啟動的行程會在 Claude app 重啟時被砍；手動單跑用 WMI `Win32_Process.Create` 啟動。（AGENT「排程器啟動必須脫離 Claude 行程樹」）
- 單跑測試排隊會載入當下的程式碼；改完 `.py` 要重啟排隊中的測試才吃到新版（它只在等鎖、不握鎖時可安全砍）。
- Monitor 看最新行在最上的 log，要排除 04:00 舊的「Script done」，否則一開始就誤觸發。

## 環境注意
- 量 Dropbox 容量要量 `R:\CloudData\ImageShare\Dropbox`，量 `D:` 會量錯。（RESUME B9）
- 同步封存的 robocopy 必須帶 `/NJH /NJS /NFL /NDL`，否則 `game-sync_*.log` 一天數百 MB；v1.4.2 後約 125 KB／天。（RESUME B9、E2）
- 部署目錄是唯一實體，repo 的 `work-script/game-scheduler` 是 junction：禁 `git clean -x`、禁切到 `tmp-split`／`backup-pre-split-54db8c5`、移除 junction 只能 `cmd /c rmdir`。細節 RESUME B7b。
- 工具坑：用 sed 改 SKILL 文字時 `\0` 會弄壞行（11-26 曾壞三行）。（LOG 11-26）
- 時間記錄：game-scheduler 不建「改善效率」item，`/game-log-review` 的跑時間記在 LOG。（AGENT 末段）
- 修的當下排程已排好、預期必卡住的舊版輪次怎麼處理：見 game-fix `skills/game-fix` 規則 8(a) 與 `references/fix-flow-details.md`（2026-12-02）。


## 遠端開機紀錄
- `0AutoLog\RemoteBoot_BX303.log`；判讀方式見 AGENT「運作細節：遠端開機紀錄」。
