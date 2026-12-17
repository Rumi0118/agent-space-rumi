---
name: project-game-scheduler
description: "Game scheduler 長期專案——遊戲點擊自動化的「排程層」：game-scheduler.ps1 觸發規則、semaphore queue、log 同步/封存、tray 操作、改版部署流程。腳本層歷史與跨腳本協作流程見 llm-wiki game-automation-system.md ＋ commands/game-shared-change-guard.md（原 project-sikulix-game-automation 已於 2026-09-09 拆解）。"
metadata:
  type: project
---

# Game Scheduler（長期專案）

> **建立日期**：2026-08-28
> **狀態**：active，24hr 常駐運作中
> **維護目的**：協助修改與維護遊戲點擊自動化的**排程層**

---

## 1. 專案邊界（跟既有資產的分工）

這套系統的知識散在四個地方，**真相優先序由高到低**：

| 層級 | 資產 | 管什麼 | 可信度 |
|---|---|---|---|
| 0（真相基準） | `D:\Dropbox\ImageShare\Dropbox\Game\game-scheduler\SKILL.md` | 排程器**源碼本體**（純 ps1） | 唯一權威。文件與它不符 = 文件錯 |
| 1 | **本頁** `project/repeatable/game-automation/game-scheduler/agent/PROJECT.md` | 排程層規格：觸發、queue、同步封存、部署 | 以源碼校對過（2026-08-28） |
| 1 | `llm-wiki/wiki/game-automation-system.md` | **腳本層**：Nikke.py / GF2.py / PokeCard.py / common.py、歷史事故、遷移紀錄 | 2026-09-09 更新（原 `sikulix-game-automation` 專案骨架因無獨立治理目標拆解併入；注意 D3 待辦講的是另一件事——`game-sikulix-index`/`game-log-bridge` 的 log 流敘述過期，跟本次拆解無關，仍待處理） |
| 1 | `commands/game-shared-change-guard.md` | 改共用檔案前後的協作檢查、跨腳本因果推論與「已修好」驗證標準 | 2026-09-09 新建，取代原 `sikulix-game-automation/agent/AGENT.md` §2 硬性規則 |
| 3 | `skills/game-scheduler-index/`、`skills/game-sikulix-index/` | 動手前的快速索引 | **有 4 處與源碼不符**，見待辦 D1/D2 |

**規則**：排程層的事實以本頁為準；本頁與 SKILL.md 源碼不符時，改本頁不改源碼認知。

---

## 2. 排程器現況（2026-08-28 逐行核對源碼）

| 項目 | 實際行為 | 源碼位置 |
|---|---|---|
| 形態 | WinForms NotifyIcon tray app，開機啟動 | — |
| tick 間隔 | **5 分鐘**（`$IntervalMin = 5`） | `SKILL.md:60, 497-500` |
| 首次執行 | 啟動後 **30 秒**（`$initTimer` 一次性） | `SKILL.md:502-508` |
| 深夜保護 | 已取消（v1.5.0，2026-12-14）；下文提到的 `hour < 4` gate 是舊行為 | — |
| 持鎖上限 | Nikke 240 分、GF2 150 分，超過重開遠端筆電 | `AGENT.md`「持鎖上限」 |
| 暫停 | `$script:Paused` 純記憶體，重啟後歸 false | `SKILL.md:274, 291` |
| 呼叫方式 | `Start-Process cmd /c <game>.bat`，非阻塞 | `SKILL.md:198-226` |
| bat → SikuliX | **同步**（無 `start`），cmd lifetime = SikuliX lifetime | — |

### 觸發規則（源碼版，與 index SKILL 的舊表不同）

| 遊戲 | 判斷式 | semaphore 忙碌時 |
|---|---|---|
| Nikke | `-not (Test-Path (Get-FinishSemPath "Nikke" 4))` | 觸發後由腳本自己 wait 排隊（v1.4.0） |
| GF2 | `-not (Test-Path (Get-FinishSemPath "GF2" 5))` | 觸發後由腳本自己 wait 排隊（v1.4.0） |
| Bahamut | `-not (Test-Path (Get-FinishSemPath "Bahamut" 0))` | 觸發後由腳本自己 wait 排隊（v1.4.0） |
| Ankulua | `if (Test-SemFree)` —— 唯一保留前置判斷 | **skip**（每 5 分鐘還有機會） |
| PokeCard | `Invoke-Tick` 內完全沒有 → **manual only**（tray / gs-start.ps1） | 腳本自己 wait |

- **finish semaphore 路徑**：`{LogPath}\Detail\{proj}_{proj}_{yyyy-MM-dd}_Log.txt`（`Get-FinishSemPath`, `SKILL.md:84-88`）——**專案名重複兩次**是辨識關鍵。
- **reset_hour**：Nikke=4、GF2=5、Bahamut=0（`Get-GameDay` 在該時前算前一天）。
- **queue 機制**：單一 pending slot。同遊戲重複呼叫 → 靜默 no-op（不重設 `PendingQueuedAt`）；不同遊戲 → log `deferred`，不覆蓋 slot。`$pendingTimer` 每 2 秒輪詢，semaphore 一空就補觸發，**無 timeout**（`SKILL.md:510-516`）。
- **設計理由**：每日一次的任務超時取消 = 今天白費；Ankulua 一天 288 輪，跳過幾輪無所謂。**改 queue/skip 行為前先回來看這條**。

### semaphore 三原則（2026-08-29 決議；v1.4.0 已落地，2026-11-25 實證）

> 以下 queue／pendingTimer／PendingGame 敘述是 v1.4.0 之前的歷史背景；現行 scheduler 已無該層，腳本端自己 lock/wait。

使用者定調：semaphore 只用 `common.Semaphore` 這**一個 primitive** 表達，**不在 PowerShell 端另寫排隊邏輯**。

| 需求 | 實作 | 位置 |
|---|---|---|
| 1. 跑起來就佔用 | `common.Semaphore(RemoteRun_lock.txt, "lock")` | 各遊戲 .py |
| 2. 被佔用就視窗開著排隊 | `common.Semaphore(RemoteRun_lock.txt, "wait")`（60 秒輪詢，**這就是排隊**，不需要別的機制） | 各遊戲 .py |
| 3. 同一專案只跑一個 | 同一個 primitive、換檔名：`Run_<Project>_lock.txt` 的 `"exists"` → `exit(0)` | 各遊戲 .py |

> 使用者原話：「1 是 semaphore lock，2 是 semaphore wait，我不知道為什麼 agent 一直在創立新的判斷邏輯」。
> **改這一層之前先讀這條**：任何「補一個判斷式／補一個 timer／補一張狀態表」的念頭，先確認不是這三個 primitive 已經能表達的事。

#### 為什麼要改：2026-08-26 Nikke 連續跑兩次

根因**不是排程規則**，是「腳本沒上鎖，scheduler 就在 PowerShell 端補了一套替代品」：
`Test-SemFree` + `PendingGame` + `$pendingTimer`（每 2 秒）。pendingTimer 在 semaphore 一釋放
就把排隊中的遊戲拉起來，**不重新檢查觸發條件**，也繞過 `hour < 4` gate。

證據鏈（`game-scheduler_2026-08-26/27_Log.txt`）：

| 時間 | log | 說明 |
|---|---|---|
| 04:02:07 | `Triggered Nikke (PID=13128)` | 當日第 1 次（正常） |
| 21:02:09 | `Nikke evening reset: cleared done signal` | 晚上刪 finish sem（設計如此） |
| 21:07:08 | `Nikke queued` | semaphore 被 PokeCard 佔住 |
| 22:55:37 | `Triggered Nikke (PID=18100)` | 晚上補跑（預期內） |
| 22:57:09 | `Nikke queued` | **Nikke 自己在跑、finish sem 未寫，tick 又把它重新排進 pending** |
| 00:46:47 | `Detail\Nikke_Nikke_2026-08-26_Log.txt` 寫入 | 第 2 次跑完 |
| 00:46:50 | `Triggered Nikke (PID=11428)` | **3 秒後被 pendingTimer 拉起**，00:52:11 空轉結束 |

同一份 log 裡 GF2（06:17 → 06:22 queued → 07:16 再起）、PokeCard（09:27 → 09:30）是同一個 pattern，
**不是 NIKKE 專屬**。`hour < 4` gate 是意外的煞車：它讓重跑停在兩次；若在 23:30 跑完會有第三次。

#### 腳本層現況盤點（2026-08-29 檢查）

| 腳本 | wait | lock | release | 專案鎖 |
|---|---|---|---|---|
| `Nikke.py` | ✓ 1292 | ✓ 1294 | ✓ 1326 | ✗ |
| `PokeCard.py` | ✓ 1041 | ✓ 1042 | ✓ 1084 | ✗ |
| `RebootV4.py` | ✓ 107 | ✓ 109 | ✓ 140 | ✗ |
| `GF2.py` | ✗ | ✗ | ✗ | ✗ |
| `Ankulua.py` | ✗ | ✗ | ✗ | ✗ |
| `Bahamut.py` | ✗ | ✗ | ✗ | ✗ |

`GF2.py:32` 只定義了 `semaphore_file` 路徑、一次都沒呼叫；Ankulua / Bahamut 連定義都沒有。
**這就是 PowerShell 端當初要補替代品的原因**——腳本層沒鎖。

#### 改法（Python 補齊、PowerShell 只刪）

- Python：`GF2.py` / `Ankulua.py` / `Bahamut.py` 補 wait / lock / release；六支全部補專案鎖
- PowerShell：**只做刪除**——`Invoke-Bat` 的 `Test-SemFree` 擋門、`PendingGame`、`PendingQueuedAt`、
  `$pendingTimer`、`Watch-RunningProcess` 裡「process 退出就刪 semaphore」的補刀。
  那段補刀在多個視窗同時排隊時會刪掉**別人正在持有**的鎖。`Stop-GameScripts` 改為一併清 `Run_*_lock.txt`。

#### 還沒處理的邊界

- `Semaphore("wait")` 是 60 秒輪詢、**非原子**：兩個等待者可能同一輪看到鎖消失而同時 lock。既有行為，本輪不動。
- 強殺（Stop 按鈕、當機）會留下 `Run_<Project>_lock.txt` → 靠 `Stop-GameScripts` 清。
- **RebootV4 至今仍會自己** `os.system('start cmd /c Nikke.bat')`（`RebootV4.py` 約 296–302 行），
  是第二個啟動來源。專案鎖才擋得住這種雙啟動，scheduler 單邊防守擋不住。
  （注意：這與 PROJECT.md §7「2026-08-08 RebootV4 完全退役」的敘述不一致，源碼裡觸發碼仍在，待查。）

### 時間 >= 17:30 的實際行為（2026-12-15 起；2026-10-16 起為 18:30，原為 hour >= 21）

**不是**「第二輪重跑」，也**沒有** 600 分鐘 log 判斷。實際是（`SKILL.md` 搜 `EveningResetDate`；行號會隨改版漂移）：

```
每天首次 TimeOfDay>=17:30 的 tick → 刪掉 Nikke(reset 4) / GF2(reset 5) 的 finish sem
                          → 本機 + NAS 兩份同時刪（防 robocopy 把舊版拉回來）
                          → 下一輪 tick 因為 finish sem 不存在，自然重新觸發
```

`$script:EveningResetDate` 保證一天只做一次。

### 每 tick 都會跑（含暫停中）

`Invoke-SyncCleanup` → `Invoke-SyncAndArchive` → `Watch-RunningProcess` → 才判斷 `$Paused`。
→ **暫停後 log 仍出現「Nikke running」「SyncArchive job started」是正常，不是 bug。**

### 季末自動壓縮

每年 1/1、4/1、7/1、10/1 的第一次 tick 觸發 `Invoke-CompressGameLogs`（`$script:CompressRunDate` 去重）。
下一次：**2026-10-01**。

---

## 3. 關鍵路徑

| 用途 | 路徑 |
|---|---|
| 源碼（真相） | `D:\Dropbox\ImageShare\Dropbox\Game\game-scheduler\SKILL.md` |
| 部署後主程式 | 同目錄 `game-scheduler.ps1` |
| 部署腳本 | 同目錄 `deploy.ps1` |
| Agent 停 / 啟 | `gs-stop.ps1` / `gs-start.ps1 -Game <name>` |
| 外部監視 | `gs-watcher.ps1`（獨立存活，抓 exit code） |
| 備份 | `C:\ClaudeCode\workflow-backup\work-script\game-scheduler\` |
| SKL bat 目錄 | `D:\...\Sikulix-new\SKL\` |
| Log 根 | `D:\...\Game\Ankulua\0AutoLog\` |
| Semaphore | `0AutoLog\RemoteRun_lock.txt` |
| finish sem | `0AutoLog\Detail\` |
| NAS 鏡像 / 封存 | `R:\CloudData\ImageShare\Dropbox\Game\` ／ `\192.168.14.14\OldData\00 Old Game Log\Record` |
| 開機捷徑 | `%APPDATA%\...\Startup\GameScheduler.lnk`、`GameScheduler-Watcher.lnk` |

> `D:\Dropbox\...` 路徑名是歷史遺留，**這台機器沒裝 Dropbox 客戶端**，純本機資料夾。
> `D:\DropboxRealSync` 已於 2026-08-21 刪除，任何文件再提到它都是過期敘述。

---

## 4. 改版流程（不得跳步）

```
1. 編輯 SKILL.md（純 ps1，無 markdown 包裝）
2. 更新 CHANGELOG.md（版號 + 異動）
3. powershell -ExecutionPolicy Bypass -File "D:\Dropbox\ImageShare\Dropbox\Game\game-scheduler\deploy.ps1"
4. 確認輸出最後一行是「=== 部署完成 ===」
```

deploy.ps1 六步：SKILL.md → ps1（UTF-8 BOM）→ Parse 驗證 → 停舊 process → 啟動 → log 確認。
**沒看到「=== 部署完成 ===」= 未完成，不得宣告交付。**

**協作規則**：使用者明確要求功能變更時，deploy 是流程的一部分，**不需再確認**；只有未經同意主動部署才要問。

---

## 5. 排查順序（不可跳步）

收到「game-scheduler 有問題」時：

1. **SKILL.md 源碼** — 架構與設計注釋
2. **bat 檔** — SikuliX 同步/非同步（有無 `start`）
3. **common.py** — `Semaphore()` 實作與 poll 間隔（`wait` 每 60 秒、無 timeout）
4. **scheduler log** — 時序重建
5. **game script log**

**先讀 log 就下斷論會錯**（已有兩次前例）。

### Exit 診斷

| 情境 | log 特徵 |
|---|---|
| 使用者點「離開」 | `GameScheduler exiting (user request)` |
| Run() exception | `GameScheduler CRASHED: <msg>` |
| menu handler exception | `ERROR <名稱>: <msg>`（不傳播） |
| hard kill | **scheduler log 無記錄** → 改看 gs-watcher log 的 `EXITED PID=xxx exitCode=1` |

### `RemoteRun_lock.txt` 狀態診斷（2026-09-30 案例確立）

**問題情境**：某支腳本（例如 Nikke）log 顯示自己在時間點 T 把鎖刪除（`... deleted.`），但實際去查檔案系統，鎖檔在 T 之後仍然存在——容易誤判成「該腳本沒有真的釋放鎖」或「同步機制把舊鎖復活了」。

**正確排查順序**：`RemoteRun_lock.txt` 是 **Nikke／GF2／PokeCard／Ankulua／Bahamut 五支腳本共用**的同一把鎖——只查「你在懷疑的那一支」的 log 是不夠的，尤其容易漏掉 **Ankulua／Bahamut**（這兩支排程頻率遠高於其他三支，Ankulua 目前實測約**每 5 分鐘**一輪、單輪耗時常態僅 **14～16 秒**）：

1. 先鎖定「這支腳本說自己刪除鎖」的精確時間點 T（讀該腳本自己的主 log，找 `... lock.txt deleted.` 那一行的時間戳）。
2. **逐一檢查全部五支腳本的 log**（不是只查 T 所屬那支），搜尋 T 之後最近的 `lock.txt created.`——五支腳本各自的 log 檔名固定是 `<Script>_<date>_Log.txt`，都在同一個 `Ankulua\0AutoLog\` 資料夾下，直接 `grep`/`Select-String` 全部五份即可。
3. 找到「T 之後幾秒內、由另一支腳本建立」的 `created.` 記錄，就是解答——**該腳本本來就在排隊等鎖**（log 會有連續的 `Semaphore detected, waiting...` 輪詢紀錄），偵測到鎖釋放後立刻搶下,是正常排隊機制，不是 bug。

**已驗證案例**：2026-09-30 06:15:02 Nikke 釋放鎖 → 06:15:17（15 秒後）Ankulua（本來從 06:10:16 就在排隊）搶到鎖 → 06:15:31 Ankulua 自己的任務跑完再釋放。若只查 Nikke 自己的 log，會誤以為「刪除了但鎖還在」；查完 Ankulua 的 log 才知道是別的腳本立刻接手。

**同一輪查證額外發現、尚未深入的異常**（供下次排查參考，不在本次範圍內展開）：同一天 09:01:10 Ankulua 自己建立了鎖（`Script start` + `created.` + `Semaphore released`），但**這一輪沒有對應的 `Script done`/`deleted.`**——下一筆 `created.` 直接跳到 09:06:09（正常 5 分鐘週期），代表 09:01:10 這輪 Ankulua 自己也曾經沒有乾淨釋放鎖，最終應該是被 `Watch-RunningProcess` 的殘留鎖清理分支處理掉（未逐行證實，只是時序上唯一合理的解釋）。這個時間窗恰好落在 GF2 F11（09-30 05:00:59~09:55:57 卡死 4.7 小時）的中段，兩者是否有關聯尚未查證，先記錄時間點供 GF2 專案接續調查。

---

## 6. 待辦

**待辦與下一步一律看 `../runtime/RESUME.md`**，本頁不重複列，避免兩處漂移。
D1–D4 已於 2026-11-26/27 處理完（D4 的 2026-08-26 queue-fix CHANGELOG 條目因無可靠內容來源未補）；D5–D7 見 RESUME。
建立本專案時的完整校對 findings 見 `plans/game-scheduler-project-init/`。

---
## 7. 決策紀錄

| 日期 | 決策 |
|---|---|
| 2026-08-08 | semaphore 改雙層共管：Python 端 wait/lock/release 管正常生命週期，scheduler 補清殘留鎖。RebootV4 完全退役 |
| 2026-08-23 | Ankulua bat 用 `-WindowStyle Hidden`，其餘 Normal（方便確認誰在跑） |
| 2026-08-26 | Nikke/GF2/Bahamut 由 skip 改 **queue（no timeout）**；Ankulua 維持 skip（**已被 2026-08-29 決議與 v1.4.0 取代**） |
| 2026-08-28 | 本專案頁建立；排程層真相以本頁為準，腳本層留在 `sikulix-game-automation.md` |
| 2026-08-29 | **Ankulua 一律 Hidden，不改 Normal、不用再問**：Ankulua 觸發頻率遠高於其他遊戲，視窗跳出來會干擾使用者操作電腦。排隊等 semaphore 時看不到視窗是預期行為，不是 bug（同步記於 MEMORY `home/feedback_ankulua_hidden_window.md`） |
| 2026-08-29 | **semaphore 只用 `common.Semaphore` 一個 primitive**：lock=佔用、wait=排隊、`Run_<Project>_lock.txt` exists=同專案互斥。PowerShell 端的 `PendingGame` / `pendingTimer` 排隊機制廢除（見 §2 semaphore 三原則） |
| 2026-08-29 | 本輪**只做 semaphore 獨佔**；排程規則（早晚各一次、晚上時間可調）拆為獨立待辦，不混在一起做 |

---

## 8. 已知地雷

- **空白 SikuliX IDE 搶焦點**：`javaw.exe -jar sikulix.jar` 無 `-r` 參數 → 打包衝突（`being used by another process`）或點擊失準（`Mouse actions are blocked...`）。終止前**一律先問使用者**，即使已知重複發生。
- **NIKKE 與 PokeCard 同時跑時停 NIKKE**：**不可清 `RemoteRun_lock.txt`**，只 kill CommandLine 含 `Nikke.sikuli` 的 java PID；清鎖會讓 PokeCard 失去保護。
- **log 時間不可信**：本機讀到的 log 可能延遲 2+ 小時，`LastWriteTime` 反映 sync 時間。判斷腳本是否在跑用 **java process CreationDate** 或 **lock file 是否存在**。
- **Dropbox 實際同步根目錄是 NAS 的 `R:\CloudData\ImageShare\Dropbox`**，不是 D:（D: 是純本機，無 Dropbox client）。查容量要量 R:。
- **刪 Game 資料夾內檔案要 D:、R: 兩邊都刪**：SyncArchive 的 Pull（NAS→本機 `/E /XO`）會把只在 D: 刪掉的檔案拉回來（2026-08-28 的 2.3 GB 孤兒 `game-sync.log` 就是這樣復活）。
- **SyncArchive 的 robocopy 必須帶 `/NFL /NDL`**：其輸出寫在被 Dropbox 同步的 `0AutoLog\game-sync_*.log`，逐檔列印一天數百 MB（2026-11-24 修，v1.4.2）。新增 robocopy 時不可漏。
- **封存只有 SyncArchive 一套**（2026-11-27 B10 整併）：`push-log.ps1` 只剩 `/MIR` 到 R:，`GameLogBridge_Pull` 已停用。`/MINAGE:1` 不可拿掉。觀察中，見 RESUME B10。
- **PowerShell 中 `\d` regex** 會觸發 permission hook，改用 `[0-9]`。
- **Bash 工具跑含中文的 .ps1** 會讓 `$var` 被 POSIX sh 先解析成空字串，改用 PowerShell 工具呼叫。

## 9. 跨 session 協作模式（事故橫跨多個 project 時）

**首次實例**：2026-09-06 B5（Nikke/PokeCard 同時搶鎖），事故橫跨 `nikke`、`pokecard`、`game-scheduler` 三個 project，
沒有單一 session 掌握全貌。

**做法**

1. 發現問題／已掌握部分背景的 session，用 cross-session message 把「已知背景」「已排除的假設」「要查的方向」交給
   對應範圍的 project session——每個 session 只查自己專案範圍能回答的部分，不整包重查。
2. 交接時列出的「已排除假設」**仍要用自己專案的證據覆核一次**，不能單靠對方口頭確認就略過。
   B5 案例：對方 session 交接時說「已經跟 PokeCard session 對過，這次不是他們手動點 tray 觸發」，
   但本專案從 `game-scheduler.ps1` 源碼與當天 log 格式比對後，`[11:34:57] Triggered PokeCard` 這行的寫入路徑
   只可能來自 tray 手動點擊（`Invoke-Bat` 的 log 格式），`Invoke-Tick` 不會觸發 PokeCard、`gs-start.ps1` 也不寫這份 log。
   對方的「已排除」在本專案查完之前仍只是未覆核的假設，需要放回「待查」重新標記，而不是直接沿用。
3. 結論寫回**自己的** `project/repeatable/<domain>/<name>/`（不是共用一份文件），本專案的真相優先序（§1）不因為別的
   session 的結論而改變；有交集的事實（例如 semaphore primitive 本身的行為）才是雙方都要記的。
4. 查完後用 cross-session message 把「本專案範圍內的結論」回報給交辦的 session，讓對方彙整全貌。

**這次的分工結果**：真正根因不在 game-scheduler（此層已排除 auto-queue/pending bug），而在
`common.py` 的 `Semaphore("lock")` 競態（TOCTOU），修復落在腳本層，細節見 `runtime/RESUME.md` B5。

## Relationships

- [[Game Automation System]] — 腳本層背景與事故史（Nikke/GF2/PokeCard/common；wiki 頁，原 `project-sikulix-game-automation` 已拆解）
- [[Game Automation System]] — wiki 全系統敘事
- [[Claude Tool Rules]] — test-before-delivery、deploy 規則
- [[Todo Management System]] — 遊戲相關 TODO 用 `[遊戲點擊]` 標籤
