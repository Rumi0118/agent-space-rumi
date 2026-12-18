### O1 列舉表（checked: 24 ＝ N_R；<D>＝2026-10-14）

來源簡稱：L1–L6 ＝ `evidence/live_checks.txt` 內對應段落（`##### L1 …`、`##### L2 …`、`##### L3 …`、`##### L4 supplementary`、`##### L5 supplementary`、`##### L6 …`）。分類＝J1（現況式｜歷史｜規則｜常數）。disposition 依 J1' 機械套用，多主張行取最重者（fix ＞ defer ＞ accept）。

| # | SKILL 行 | 段落 | 原文片段 | 各主張：分類／判定（live 依據） | disposition |
|---|---|---|---|---|---|
| 1 | 35 | System Architecture（表） | `SikuliX/Ankulua intersection is only via RebootV4` | (i) 現況式「唯一交集是 RebootV4」→ **過期**：L5 顯示獨立 SKL `Ankulua.py` 第 69、72、145、148 行也用同兩張圖點 Ankulua 圖示／啟動鈕，且 `Invoke-Tick` 會 `Invoke-Bat "Ankulua"`（L4） | fix |
| 2 | 36 | System Architecture（表） | `24/7 resident scheduler watchdog; NIKKE/GF2 triggers unchanged; Ankulua/Bahamut click responsibility moved to independent SKLs` | (i)「24/7 resident」→ **過期**（L3 四面向均 0 筆）；(i)「NIKKE/GF2 triggers unchanged」→ **過期**（L4：`Invoke-Tick` 以 `Invoke-Bat` 觸發 Nikke、GF2，各有 finish-semaphore 判斷）；(i)「Ankulua/Bahamut click 責任移到獨立 SKL」→ 正確（L4、L5） | fix |
| 3 | 37 | System Architecture（表） | `Replaces RebootV4's "when to trigger" logic; WinForms tray resident, auto-ticks every 15 minutes` | (i)「auto-ticks every 15 minutes」→ **過期**（L1：`$IntervalMin = 5`、`$timer.Interval = $IntervalMin * 60 * 1000`）；(i)「tray resident」→ 正確（L6：`game-scheduler.ps1` 程序存在）；(i)「Replaces … when to trigger」→ 正確（觸發邏輯在 `Invoke-Tick`，L4；L3 未見 RebootV4 執行） | fix |
| 4 | 39 | System Architecture（流程段，混合行） | `Current flow (legacy): RebootV4 5-min loop → … → push-log.ps1 mirrors to DropboxRealSync + archives to NAS every 2 min.` | 行首標籤 `(legacy)`：「RebootV4 5-min loop → 條件呼叫 → 腳本自行截圖點擊 → log 寫 Dropbox/0AutoLog」(ii) 歷史 → accept 並原樣保留；末句 `push-log.ps1 mirrors to DropboxRealSync + archives to NAS every 2 min` 是對仍存在之 live 腳本的現在式主張 (i) → **過期**：L2 目的地 `$dst = R:\CloudData\…\0AutoLog`、`D:\DropboxRealSync` Test-Path False、頻率由工作排程器 `GameLogBridge_Push` 決定為 PT10M；NAS 封存為 `/MOV /MINAGE:1` 正確 | fix（只改末句） |
| 5 | 41 | System Architecture（流程段） | `game-scheduler.ps1 tray resident → auto-tick every 15 min → … → SKLs coexist safely via semaphore.` | (i)「every 15 min」→ **過期**（L1 `$IntervalMin = 5`）；(i)「tray resident」「invoke .bat（non-blocking）」→ 正確（L6；`Invoke-Bat` 用 `Start-Process -PassThru`、無 `-Wait`，L1）；(i)「coexist via semaphore」→ 正確（L1 Semaphore 註解） | fix |
| 6 | 49 | Active Scripts（表） | `RebootV4.py | — | Active (resident) | Main control flow; periodically restarts Nox; triggers game scripts conditionally` | 狀態欄 (i)「Active (resident)」→ **過期**（L3）；備註欄 (i)「periodically restarts Nox／triggers game scripts conditionally」→ 程式碼層正確（L3 g：`restartNox(` 呼叫在 RebootV4.py 245/268/275/290；L5：293–296 行有 `check_project_need_start` 觸發）；(i)「Main control flow」→ 是否為主控流程取決於是否在跑，**無法判定**（備註欄這一項 defer，不改） | fix（只改狀態欄） |
| 7 | 69 | SikuliX / Ankulua Intersection | `The only intersection: RebootV4.py uses SikuliX to click the Ankulua app icon…` | (i)「唯一交集是 RebootV4.py」→ **過期**（同第 1 列，L5） | fix |
| 8 | 72 | 同上（程式碼區塊註解） | `# Key image matches in RebootV4.py to launch Ankulua` | (iv) 常數：兩張圖名在 `RebootV4.py` 第 81、84、276、279 行仍在（L4）→ 仍成立（L5 另顯示 `Ankulua.py` 也有，不使本列註解為假） | accept |
| 9 | 79 | 同上 | `restartNox() lives in RebootV4.py … Nox restart capability is provided by the outer layer (currently RebootV4)` | (iv)「定義在 RebootV4.py」→ 正確（L3 f：第 105 行 `def restartNox`）；(i)「GF 的 Lua 腳本不含 restartNox()」→ 正確（L5：搜尋輸出空）；(i)「目前由 RebootV4 提供 Nox 重啟能力」→ **無法判定**（L3 g：`restartNox(` 呼叫者僅在 RebootV4.py 自身；`Ankulua.py` 另有自己的 `restartNox_inner`；沒有證據能直接支持或推翻「現在是否由 RebootV4 提供」，依 O1 規則預設 defer） | defer |
| 10 | 85 | Schedule Responsibility Split | `Previously RebootV4 handled both…` | (ii) 歷史（`Previously`） | accept |
| 11 | 89 | 同上（表，逐格） | `When to trigger | RebootV4 5-min loop | game-scheduler.ps1 (tray resident, every 15 min)` | 舊架構格 (ii) 歷史 → accept；新架構格 (i)「every 15 min」→ **過期**（L1 `$IntervalMin = 5`）；「tray resident」正確（L6） | fix（只改新架構格） |
| 12 | 90 | 同上（表，逐格） | `Ankulua clicks | RebootV4 embedded SikuliX call | Ankulua.sikuli independent SKL (acquire semaphore → execute → release)` | 舊格 (ii) 歷史 accept；新格 (i) → 正確（L4：`Ankulua.py` 第 109 行 `Semaphore(…,"wait")`、111 行 `"lock"`、160 行 `"release"`） | accept |
| 13 | 91 | 同上（表，逐格） | `Bahamut clicks | RebootV4 embedded | Bahamut.sikuli independent SKL (writes finish semaphore on completion)` | 舊格 (ii) 歷史 accept；新格 (i) → 正確（L4：`Bahamut.py` 第 75–77 行 finish_path `"lock"`、`savelog "Finish semaphore written"`） | accept |
| 14 | 92 | 同上（表，逐格） | `NIKKE / GF2 scheduling | RebootV4 embedded | Short-term unchanged; maintained as-is` | 舊格 (ii) 歷史 accept；新格 (i)「Short-term unchanged; maintained as-is」→ **過期**（L4：NIKKE／GF2 現由 `game-scheduler.ps1` 的 `Invoke-Tick` → `Invoke-Bat` 觸發；`$Bats` 含 Nikke、GF2） | fix（只改新架構格） |
| 15 | 95 | Schedule Responsibility Split（Not yet migrated） | `restartNox() … currently defined in RebootV4.py, not yet moved to game-scheduler. Until migration, Nox restart still depends on RebootV4.` | (iv)「定義在 RebootV4.py」正確（L3 f）；(i)「尚未搬到 game-scheduler」→ 正確（L4：`grep -c restartNox game-scheduler.ps1` ＝ 0）；(i)「Nox restart still depends on RebootV4」→ **無法判定**（同第 9 列） | defer |
| 16 | 106 | Semaphore role in the new architecture | `game-scheduler skips the current tick if the semaphore is busy; retries next tick.` | (i) 現況式 → **過期**：L1 `Test-GameRunning` 註解「scheduler 的唯一守門職責：同一個專案不要被重複啟動。等鎖由各遊戲腳本自己的 common.Semaphore(..., "wait") 負責，scheduler 不介入」；`grep PendingGame|Test-SemFree` ＝ rc=1（空）；CHANGELOG v1.4.0 Removed 清單；`Invoke-Bat` 只有 `skip: already running` 分支 | fix |
| 17 | 122 | Key Paths（表） | `Log mirror (DropboxRealSync) | <DROPBOX-REAL-ROOT>\Game\Ankulua\0AutoLog\` | (iv) 常數 → `Test-Path` False（L2）；live 來源 `push-log.ps1` `$dst = <NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`，`Test-Path` True（L2）→ **與 live 不同** | fix |
| 18 | 164 | Critical Rules → Semaphore Lock Mechanism | `…coexist safely with the resident RebootV4 system.` | (iii) 規則；前提「RebootV4 常駐」被 L3 推翻（鎖的規則本身不變）→ **前提過期** | fix |
| 19 | 166 | RebootV4 Is Not an Obstacle（標題） | `### RebootV4 Is Not an Obstacle` | (iii) 規則標題：「不要把 RebootV4 當障礙」在 RebootV4 若被啟動時仍成立，前提未被推翻 | accept |
| 20 | 168 | 同上 | `RebootV4 running 24/7 is the **normal state** … Detecting RebootV4 during agent work is expected behavior.` | (i)「24/7 normal state」→ **過期**（L3）；(iii)「偵測到 RebootV4 是預期行為」前提被推翻（本日未偵測到） | fix |
| 21 | 169 | 同上 | `Scheduling tasks: wait for game-scheduler.ps1 poll window (every 15 min); do not try to stop RebootV4` | (i)「every 15 min」→ **過期**（L1 `$IntervalMin = 5`）；(iii)「do not try to stop RebootV4」→ 規則仍有效 | fix（只改間隔） |
| 22 | 171 | 同上 | `Any screen-requiring operation: use semaphore mechanism to coexist with RebootV4` | (iii) 規則；前提「螢幕可能被其他自動化佔用」仍成立（各遊戲腳本皆用 `common.Semaphore`，L4；RebootV4 若被手動啟動也會佔用） | accept |
| 23 | 185 | Must Confirm Before Terminating Process | `…even if it matches the known RebootV4 restart artifact — always confirm with the user…` | (ii)「known RebootV4 restart artifact」是歷史案例描述；(iii) 規則（終止前須確認）仍有效 | accept |
| 24 | 229 | Reference Resources（表） | `Schedule split main plan | ~/.claude/plans/glittery-hopping-forest.md | RebootV4 schedule responsibility split architecture, 5 sub-task status` | (iv) 常數 → 檔案不存在（L5：`find` 在 `~/.claude` 與 workflow-backup maxdepth 4 搜尋輸出空；起草時 `ls` 亦「No such file」）。**無 live 來源能給新路徑** → J1'(iv) 的「新值必須來自 live」無法滿足，故改法限為「加註『（2026-10-14 實測：檔案不存在）』」，不寫新路徑 | fix（僅加註） |

**統計**：fix 15 列（35、36、37、39、41、49、69、89、92、106、122、164、168、169、229）；accept 7 列（72、85、90、91、166、171、185）；defer 2 列（79、95）；合計 24 ＝ checked。

### 範圍外 findings

| # | finding | 證據 | disposition |
|---|---|---|---|
| F-a | `llm-wiki/wiki/game-automation-system.md` 仍寫「排隊等待 no timeout／PendingGame／Test-SemFree」（行 449、452–453、461–463、484、539），與 live 不符：`game-scheduler.ps1` 已無 `PendingGame`／`Test-SemFree`（L1 grep rc=1），CHANGELOG v1.4.0 已移除 | L5 wiki grep 輸出；L1 | defer（J5：不改 wiki） |
| F-b | wiki／`agent/PROJECT.md` 寫「RebootV4 完全退役」。L3 只證明四面向未見 RebootV4 執行，檔案與 `restartNox` 定義仍在，無「無人呼叫」證據，**不支持「退役」** | L3 | defer（J5：不改；SKILL 依 J3 不採用「退役」字樣） |
| F-c | SKILL 行 109（`Main plan: ~/.claude/plans/glittery-hopping-forest.md`）與行 229 是同一個不存在的路徑；行 109 不含 R 命中關鍵字，不在本次稽核範圍 | L5 | defer（J7：未稽核；僅記錄） |

### J7 範圍聲明（誠實界定，非縮小）

本次只稽核由 R 命中的 24 行。**未稽核**：行 103–105（Semaphore role 段，R 未命中）、行 109（見 F-c）、行 126、129（路徑列）、行 162（Semaphore Lock Mechanism 段）、Key Paths 表其餘路徑、腳本清單與 Available Tools 表。**不得**據此說「SKILL 整份已核對」。
