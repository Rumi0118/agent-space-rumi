# RESUME — 最權威進度／下一步

> **這份是進度的唯一權威**。與其他檔案衝突時以本頁為準。
> 每個 session 結束前必須更新。

**最後更新**：2026-11-28 ｜ 由 session `game-scheduler`（/game-fix --all：04:00 清理 v1.4.3）更新

## 一頁總覽（2026-11-25 整理）

| 類別 | 項目 | 狀態 |
|---|---|---|
| 已完成 | B8 晚間重跑改 18:30；B9 game-sync log 暴增（v1.4.2 已部署，刪約 5.4 GB） | ✅ |
| 進行中 | **B10 兩套封存整合成一個**（SPEC §5） | ✅ 2026-11-27 已執行（push-log 只剩 /MIR、Pull 停用、SyncArchive 未改）；⏳ 觀察中 |
| 已驗證 | E2 game-sync log 全天增量、昨日 log 是否封存（2026-11-26 查，通過） | ✅ |
| 已完成 | B10 改動清單使用者點頭（2026-11-27「動手，照這份清單」） | ✅ |
| 已查 | E3：R: Detail 只有 639 檔，「檔案太多」推測不成立（NAS OldData Detail 檔數未量）；E6：Game 內無 Pull 復活殘留 | ✅ |
| 文件過期 | E5＝D1–D3（SKILL 過期內容）已改；D4 CHANGELOG 已還原 | ✅ |
| 舊進度（下方「現在的狀態」「S1」等） | semaphore 搬回腳本端的 Phase 1／2 已實作並部署 v1.4.0，下方 S1 的「未開始」敘述是舊的，細節見「semaphore 職責搬回腳本端」段 | ⚠️ 待對齊 |
| 已實作待觀察 | **每日 04:00 清理 v1.4.3**（11-29 04:04 live 觸發成功；RemoteReboot 內 step not confirmed，見 item `todo-remotereboot-0400-step-not-confirmed-1129`）（停 java、放鎖、RemoteReboot 重開遠端筆電；2026-11-28 已部署，RemoteReboot 單跑通過，細節見 `agent/AGENT.md`）；⏳ 等下次 04:00 看 log | ⏳ |
| 已實作待觀察 | 晚間 reset 標記寫磁碟（v1.4.3，2026-11-28 15:09 部署；使用者裁示）；⏳ 等今晚 18:30 live 驗證 | ⏳ |
| 已查（非 scheduler 缺陷） | 2026-11-27 孤兒鎖擋 04:00 排程：源頭是 game-fix 單跑測試（Nikke MissionSpe、GF2 TestWaterNew5）沒收尾，細節見 `agent/AGENT.md` 「孤兒鎖警告怎麼判讀」 | ✅ |

SPEC.md 已通過 simply-check（2026-11-25），只收使用者原話規則；現況以源碼 SKILL.md 與 `agent/PROJECT.md` 為準。

**舊記錄（2026-09-10）**：Q1–Q5 已結案；one-shot 專案 `20260826-game-scheduler-semaphore-design` 已核對並刪除（詳見 `PROCESS_LOG.md`）。Q6 已於 2026-11-25 結案。

**✅ 凍結已解除**：B6（PokeCard 孤兒鎖卡住 Ankulua）已於 2026-09-07 07:54:36 解決——使用者（或有人）
直接點了 tray「⏹ 停止執行中腳本」，`Stop-GameScripts: killed 15 process(es), semaphore cleared` 一次
清掉所有殘留 process 與孤兒鎖，比本專案原本列的三選一（Q5）更直接。之後 09-07～09-08 全天多輪
Nikke/GF2/PokeCard/Ankulua/Bahamut 交替觸發均乾淨完成，**O_EXCL 原子鎖修法在真實多輪次下確認有效**，
未再復發搶鎖或孤兒鎖。Q5 視為已解決（見下方），不再是待決事項。

---

## 現在的狀態（2026-11-25 整理）

- ✅ semaphore 三原則已落地：腳本端 `Semaphore` lock/wait（Phase 1）與 scheduler 去 queue 層（Phase 2，v1.4.0）；2026-11-25 實證：`game-scheduler_2026-11-24/25_Log.txt` 中 `queued/deferred/semaphore busy` 為 0 筆、`skip: already running` 有出現、GF2 當日 log 存在。原 S1 改動清單與 Phase 2 原始規劃已過期，見下方「semaphore 職責搬回腳本端」段（Phase 1 表中 GF2「未驗證」是 8 月舊記錄，已被後續實跑取代）。
- ✅ 晚間重跑：已改 18:30（B8）；原 S2 「晚上時間可調」已由 B8 與 SPEC §2 承接。
- ✅ Dropbox 容量：B9 已修；Photos、Q6 已結案（Q8）。
- ✅ **B10 兩套封存整合**：2026-11-27 已執行；⏳ 觀察（門檻使用者未訂，暫以一個完整排程日；11-28 檔案滿一天後才能驗昨日封存）。
- ✅ E2 已驗證；D1–D4 已改；D5＝PokeCard.bat `pause`（PROCESS_LOG F7）；D6／D7 無定義於任何文件，不追。
- ✅ 每日 04:00 清理（v1.4.3）已部署，等下次 04:00 live 驗證。

## 下一步（依優先序）

### 1. 驗證 04:00 清理（隔日看 `game-scheduler_<日期>_Log.txt` 有 `Daily 04:00 cleanup`、`Detailgame-scheduler_cleanup_<日期>.txt` 存在、`RemoteReboot_<日期>_Log.txt` 完整、其後正式輪正常）　`S`
### 2. B10 觀察：昨日 log 已移到 NAS、R: 無昨日檔、`push-log_run.log` 無「找不到來源檔」　`S`
### 3. 驗證晚間 reset 標記（18:30 後 log 一次 evening reset、標記檔存在）　`S`
### 4. D5　`S`　PokeCard.bat `pause`


## 進行中：B10 — 把兩套封存整合成一個（2026-11-25 使用者指示）

> 使用者原話：「把兩個封存整合成一個項目，要照 SPEC 要求處理」。規格＝`SPEC.md` §5（整併方向待使用者確認）。查證依據見 E1。

**狀態**：✅ 2026-11-27 已執行（改動清單使用者點頭），⏳ 觀察中。以下步驟 1–5、7 已完成，6 為觀察。

**設計**（使用者 2026-11-25 已選「照建議」）

| 功能 | 單一負責人 |
|---|---|
| F1 推 log、F2 清 R: 舊檔 | `push-log.ps1` 的 `/MIR` 那一步（唯一會清頂層與 Keep；今日 log 離家可看依賴它） |
| F3 拉 Game、F4 推 Game、F5 封存、F6 log | scheduler `Invoke-SyncAndArchive` |
| 退役 | `GameLogBridge_Pull`（F3 重複）；push-log 兩個 `/MOV /MINAGE:1` 封存步驟（F5 重複） |

**步驟**（一步一動作）

1. ~~使用者確認整併方向~~ 已完成（2026-11-25 照建議）。
2. 依 SPEC §5 與使用者確認的方向，寫出改動清單（SKILL.md 哪幾行、哪個排程）。
3. 改 `SKILL.md`（Invoke-SyncAndArchive）→ 更新 `CHANGELOG.md` → 執行 `deploy.ps1`，確認最後一行「=== 部署完成 ===」。
4. 改 `push-log.ps1`（移除 `/MOV` 封存步驟，保留 `/MIR`），更新 `work-script/dropbox-game-bridge/CHANGELOG.md`。
5. `Disable-ScheduledTask GameLogBridge_Pull`，並在 CHANGELOG 登記。
6. 觀察（期間與門檻使用者未訂，待裁示）：`push-log_run.log` 無新增「刪除來源檔案找不到」、`game-sync_*.log` 不再暴增、NAS OldData 有昨日檔案、R: 無昨日檔案、今日 log 仍在 R:。
7. 同步文件：PROJECT.md §8、`skills/game-log-bridge`、`skills/game-scheduler-index`、`llm-wiki/wiki/game-automation-system.md`。

**驗收**：兩個封存整合成一個、且經使用者確認；Q7 關閉；E1 標完成。
**風險**：F2 漏掉會讓 R: 重新堆積（Dropbox 再滿）。

---

## 進行中：B7 — game-scheduler.ps1 repo 版與部署版分岔（2026-09-30 發現）

**發現**：同一台機器上有兩份內容不同的 `game-scheduler.ps1`。2026-09-30 的實測（sha256／mtime／CHANGELOG 版號）：

| 位置 | mtime | 版本 | 設計 | 角色 |
|---|---|---|---|---|
| `D:\Dropbox\ImageShare\Dropbox\Game\game-scheduler\game-scheduler.ps1`（＝同目錄 `SKILL.md` + UTF-8 BOM，逐位元組相同） | 2026-08-30 | **v1.4.0** | scheduler + script 雙層鎖；`Test-GameRunning` 防重複啟動；`Watch-RunningProcess` 只在「無追蹤行程＋無 SikuliX java＋鎖仍在」時補清殘鎖 | **tray app 實際在跑的部署版（真相）** |
| `workflow-backup\work-script\game-scheduler\game-scheduler.ps1` | 2026-08-23 | v1.3.5／1.3.6 | scheduler 獨佔鎖（`Test-SemFree`、行程結束即刪鎖） | **較舊的備份，從未隨 v1.4.0 同步回 repo** |

**更正一個先前的說法**：曾有人（含本 session 早先的對話）把 repo 版描述成「較新的 v1.3.5 重構、從未部署」。
實測方向相反——repo 版是**較舊**的，v1.4.0 已部署但**沒有鏡像回 repo**。live 資料優先於文件敘述。
連帶：任何引用「行程結束即由 scheduler 刪鎖」的說法，引的都是已過時的 repo 版；正確行為是「腳本自己 `finally` release 為主，
scheduler 只補殘留鎖」。（例：09-30 05:00:58 GF2 鎖被排程清掉，屬殘留鎖補清分支，方向沒錯，引用段落要改指 v1.4.0。）

**使用者裁示（2026-09-30）**：只保留一份。→ 真相 = Dropbox 目錄 `SKILL.md`（`deploy.ps1` 由它產出 ps1）；repo 內
`work-script/game-scheduler/` 改成與部署版一致的鏡像，不再允許獨立演化。執行 Contract：`plans/game-scheduler-version-divergence-sync/`。

**完成（2026-09-30）**：鏡像 commit `b23ea54`——repo 的 `game-scheduler.ps1`／`CHANGELOG.md`／`README.md` 已與部署版位元組一致
（`gs-start.ps1`／`gs-stop.ps1` 原本就相同）；部署側 6 檔未動。證據見 `plans/game-scheduler-version-divergence-sync/`。
（同日稍後，使用者追加裁示「改成 JUNCTION，只留一個物理檔案」，上述鏡像流程已被下方 `### B7b` 取代——現在 repo 路徑就是部署目錄本身，無須再複製。）

**後續（defer，不在本次範圍）**：
- （已由 B7b 解決）原「鏡像仍是兩處物理副本、可能再度分岔」——junction 之後只剩唯一實體。
- 部署目錄有 repo 未追蹤的檔：`deploy.ps1`、`gs-watcher.ps1`、`SKILL.md`、`KNOWLEDGE.md`、`PURPOSE.md` 等，repo 目前無備份。
- agent/PROJECT.md §2 觸發規則表仍寫「queue（no timeout）」，v1.4.0（08-30）已移除 queue 層，該節已過時。
- `runtime/PROCESS_LOG.md` 補記本次 B7：該檔有他 session（Nikke 鎖診斷）未 commit 的內容，為免夾帶，等對方 commit 後再補。
- 三份歷史 wiki 快照仍寫「deploy.ps1 本機備份在 `work-script\game-scheduler\deploy.ps1`」，實際 repo 沒有該檔（與上面第 2 項同源），不改歷史快照：
  `llm-wiki/inbox/session-20260827-2058-memory-full-archive.md`、
  `llm-wiki/sources/2026-08-20-001-memory-import/feedback_game_scheduler_deploy_missing.md`、
  `llm-wiki/sources/2026-08-26-082-memory-home-feedback-game-scheduler-deploy-missing/memory-home-feedback_game_scheduler_deploy_missing.md`。
- 兩份已退役檔內同樣的 repo 備份敘述，退役檔不改：
  `work-script/_retired/memory-manager-2026-08-13/_staging/body_game_scheduler_deploy_v2.md`、
  `work-script/_retired/memory-manager-2026-08-13/_staging/body_game_scheduler_reference_v2.md`。

### B7b — repo 路徑改 junction，只留一個物理檔案（2026-09-30 完成）

**現況**：`C:\ClaudeCode\workflow-backup\work-script\game-scheduler` 是 **junction**，指向 `D:\Dropbox\ImageShare\Dropbox\Game\game-scheduler`
——**唯一實體**在部署目錄；repo 路徑下看到的同名檔與部署檔是同一個 File ID。執行 Contract：`plans/game-scheduler-junction-single-copy/`
（`.gitignore` commit 先於 junction；證據在 `evidence/`）。tray app、`deploy.ps1`、行程路徑完全不變，行程（PID 9984／6220）未受影響。

**git 現在怎麼運作**（本 repo `core.symlinks=false`，git 把 junction 當一般目錄走進去）：
- 追蹤的仍是原本 5 個檔（`game-scheduler.ps1`、`CHANGELOG.md`、`README.md`、`gs-start.ps1`、`gs-stop.ps1`）；部署目錄其餘 11 項由 `.gitignore` 的 `work-script/game-scheduler/*` 擋住（含 2.3GB `game-sync.log`）。
- 這 5 檔設了 **skip-worktree** 當護欄（本機 index 設定）：擋得住 `git restore`／`git checkout -- <檔>`／`git stash`／同 commit 的 `git reset --hard`。
- 因為 skip-worktree，`git status` **看不到**這 5 檔與 HEAD 的差異（備份可能悄悄落後）。

**日後 commit 這 5 檔的流程**：`git update-index --no-skip-worktree <檔>` → `git add <檔>` → `git commit` → `git update-index --skip-worktree <檔>`。
（想確認備份有沒有落後，同樣先 `--no-skip-worktree`、看 `git status`、再設回去。）

**殘餘風險與禁令**（使用者選定「繼續追蹤＋護欄」方案下仍存在）：
- **擋不住**：切 branch、`reset --hard` 到內容不同的 commit 都會用 HEAD 內容**覆寫執行中的部署檔**。本 repo 的 `tmp-split`、`backup-pre-split-54db8c5` 兩個 branch 在這 3 個檔（CHANGELOG／README／ps1）與 main 內容不同——**不要 `git checkout`／`git switch` 到它們**。
- **禁用 `git clean -x`（含 `-fdx`）**：會刪部署目錄內被 ignore 的檔（`game-sync.log`、`archive/` 等）。`git clean -fd`（不帶 `-x`）不會碰被 ignore 的檔。
- **autocrlf**：`core.autocrlf=true`，git 一旦寫入部署目錄就依設定改換行（blob 為 LF；部署端 ps1／CHANGELOG／README 為 CRLF，gs-start／gs-stop 為 LF），會改變部署檔位元組。
- 移除 junction 只能用 `cmd /c rmdir`；PowerShell 5.1 的 `Remove-Item -LiteralPath <junction>` 會拋 NullReferenceException 且不移除（安全失敗）。任何對 junction 路徑下的**遞迴刪除都會傷到部署目錄，禁止**。
- Dropbox 註記：部署目錄位於 Dropbox 資料夾內（本機無客戶端）；日後若裝了客戶端，git 對它的寫入會觸發同步。

**per-clone 限制**：junction 與 skip-worktree 都只存在**本機**。他機（NAS／GitHub 的其他 clone）拿到的是一般實體目錄與一般檔，沒有護欄。
他機改了這 5 檔並 push 後，本機 `git pull`（merge／rebase）會因 skip-worktree 而**報錯中止**，不會安靜覆寫：
處理 = `git update-index --no-skip-worktree` 5 檔 → pull → 確認部署檔內容（pull 會依 autocrlf 寫入部署目錄）→ 重設 skip-worktree。

**回滾**（已在 scratch 走過，見 evidence/rollback-scratch-test.txt）：先 `git update-index --no-skip-worktree` 5 檔；確認 `(Get-Item work-script\game-scheduler).LinkType` 為 `Junction` 才 `cmd /c rmdir work-script\game-scheduler`；
確認該路徑已不存在才 `git checkout -- work-script/game-scheduler`（依 autocrlf 寫成 CRLF，與部署端換行可能不同）；任何前置檢查失敗即中止，不得繼續 checkout。

**新增 defer（B7b）**：
- `agent/PROJECT.md §3` 關鍵路徑表的「備份」列仍寫備份在 `work-script\game-scheduler\`，現在該路徑就是部署目錄本身；該檔有他 session 未 commit 的修改，本次未動。
- `skills/game-scheduler-index/SKILL.md` 第 58 行「備份目錄」同上，屬 targets 外，本次未動。
- 併行計畫：`plans/game-scheduler-freeze-detection/`（GF2 卡死偵測）預定改 `game-scheduler.ps1` 並重新部署——它原本假設 repo 版與部署版是兩份要各自 diff；現在是同一個檔，且 git 端要先 `--no-skip-worktree` 才看得到差異。已通知該 session。

## 進行中：semaphore 職責搬回腳本端（2026-08-29）

**使用者的架構決斷**：scheduler 端的 queue／等鎖層是多餘的——每支腳本開頭本來就該自己
`Semaphore("wait")`，開起來就在那邊等。scheduler 只需要「不要重複讓同一個專案跑起來」。

三個副作用使用者已明確接受（在我介入以前就是這樣運作，不視為問題）：
暫停擋不住已啟動的腳本（前景有視窗，人工可辨識）／多支腳本同時 wait 會有多個 JVM／
`wait` 無 timeout 遇殘留鎖會卡住。

### Phase 1 — 補回 running-lock（**已實作，驗證未完**）

| 腳本 | semaphore_file | wait / lock / finally release | Jython 語法 | 實跑 |
|---|---|---|---|---|
| `GF2.py` | L33 | L718 / L720 / L743-745 | ✅ | ⬜ **未驗證** |
| `Bahamut.py` | L20 | L50 / L52 / L87-89 | ✅ | ✅ 23:52，76 秒 |
| `Ankulua.py` | L20 | L109 / L111 / L158-160 | ✅ | ✅ 23:51，12 秒 |

- Contract 與完整 evidence：`plans/game-script-semaphore-restore/`
- **GF2 未實跑 → Contract O2 尚未 GREEN**。關閉方式：恢復排程讓它自然觸發、或手動跑 GF2.bat、
  或等 08-30 reset_hour=5 的例行觸發。要看的 log：`wait.` → `created.` → `GF2_Start.` → `deleted.`
- 改動前原檔備份在 scratchpad `pre-semaphore-backup/`（session 級，不持久）

**新技巧**：SikuliX 腳本可用自帶 Jython 做純語法檢查，不必實跑：

    java -cp "...\SKL\sikulix.jar" org.python.util.jython -c "compile(open(r'<script>').read(),'x','exec')"

### Phase 2 — 刪 scheduler 的 queue 層（**已實作並部署 v1.4.0，整合驗證待 04:00**）

2026-08-30 00:20 部署完成（PID=18348），deploy.ps1 六步全過、Parse 0 errors。

**移除**：`Test-SemFree`、`$PendingGame`、`$PendingQueuedAt`、`$pendingTimer`（含 menuExit 的 .Stop()）、
`Invoke-Bat` 的 queued/deferred 分支、tray 的「排隊」顯示、`Invoke-Tick` 裡 Ankulua 的 `Test-SemFree` 前置判斷。

**新增** `Test-GameRunning($name)`：比對行程命令列的 `<name>.sikuli` / `<name>.bat`。
用行程而非內部狀態，所以 gs-start.ps1、手動雙擊 bat 啟動的也偵測得到。
`Invoke-Bat` 開頭改為已在跑就 log `<name> skip: already running` 並 return。

**改為多槽追蹤**：`$RunningProcess`/`$RunningGame`（單一槽）→ `$RunningProcs`（hashtable）。

**⚠️ 關鍵改動**：`Watch-RunningProcess` **不再於行程結束時刪 semaphore**。腳本自己的 finally 會 release；
scheduler 若也刪，會誤刪剛接手的下一支腳本剛建立的鎖。殘留鎖清理只在
「無追蹤中行程 + 無任何 SikuliX java + 鎖仍存在」時執行——這是 wait 無 timeout 的唯一補償，**保留不可刪**。

**已驗證**
- Parse：0 errors；舊符號殘留掃描：`Test-SemFree`/`PendingGame`/`PendingQueuedAt`/`pendingTimer`/`RunningGame` 全部 0
- `Test-GameRunning` 實測（00:22 真實啟動 Ankulua）：啟動前 False → t+3s True → 跨專案不誤判（GF2 同時為 False）
  → 「啟動到可偵測之間有空窗」的疑慮排除
- Ankulua 在新版下實跑：00:22:44 wait → created → Start → 00:22:56 done → deleted，semaphore FREE

**待驗證（04:00 後）**：整合行為。深夜保護 `hour < 4` 讓 00:21 那輪 tick 直接 skip，
所以 Nikke/GF2/Bahamut 的觸發、多支同時 launch 後自行排隊、`skip: already running` 都還沒被真實跑過。
04:02 那輪應可一次看到全部。要查的 log：不該再出現 `queued` / `deferred` / `semaphore busy`。

**⚠️ scheduler 目前為「啟用」狀態**：deploy 重啟讓 `$Paused` 歸零（原本 08-29 23:16 是暫停中）。

### Phase 2 原始規劃（保留備查）

待刪：`$PendingGame`、`$PendingQueuedAt`、`$pendingTimer`、`Invoke-Bat` 的 deferred 分支、`Test-SemFree`。
待補：per-project 的「是否已在跑」判斷（現在 `$script:RunningProcess` 只追蹤一支）。
**不能一起刪**：`Watch-RunningProcess` / `Stop-GameScripts` 的殘留鎖清理——那是 `wait` 無 timeout 的唯一補償。

前置條件：Phase 1 的 GF2 實跑驗證通過。

### B3 — CapturePic 路徑拼接缺分隔符（out-of-scope，已登記）

`Bahamut.py:26` / `Ankulua.py:26` 用 `str(common.LogPath) + "Detail\\"` 拼接，`common.LogPath`
結尾沒有分隔符 → 拼出 `...\0AutoLogDetail\...` → `Permission denied`。
2026-08-29 07:50、23:53、23:54 各重現一次。與 wiki 記載的 Nikke 2026-07-28
「CapturePic 檔名畸形、根因未查證」是同一類。修法：改用 `os.path.join`。

---
## 待處理問題（已記錄，未調查）

### B1 — 暫停排程後 GF2 仍被觸發　`2026-08-29 晚上九點過後`

**使用者回報（原話）**：「在晚上九點過後，我已經按暫停排程了，GF2 還是跳了出來」

- 狀態：**僅記錄，尚未調查**。使用者指定之後再處理。
- **證據已封存**：`runtime/evidence/2026-08-29-b1-pause-gf2/`（12 個檔案，962 KB，2026-08-29 23:32 快照，
  含 MANIFEST.md 記載來源與刻意未複製的項目）。**已封存但尚未分析。**
- 仍未取得的證據：GF2 當時的 CMD 視窗 / PID、事件當下 tray 是否顯示「▶ 繼續排程」（僅使用者記憶可佐證）。
- ⚠️ 證據時效：`push-log.ps1` 以 `/MOV /MINAGE:1` 搬檔，超過 1 天的 log 會被移到 NAS
  `\\192.168.14.14\OldData\00 Old Game Log\Record`，本機可能已不在。調查時先確認 log 位置。

**根因已確認**（2026-08-29 查證完畢，證據見下方時序）

`$pendingTimer`（`SKILL.md:510-516`）的 handler 是：

```
if ($null -eq $script:PendingGame) { return }
if (Test-SemFree) { Invoke-Bat $script:PendingGame }
```

**沒有檢查 `$script:Paused`**。若 GF2 在按下暫停之前就已排入 pending slot，暫停只擋得住 `Invoke-Tick` 的觸發（`SKILL.md:291` 的 early return），擋不住 pendingTimer 每 2 秒的補觸發。

**證據時序**（`evidence/2026-08-29-b1-pause-gf2/game-scheduler_2026-08-29_Log.txt`）

    [21:02:15] GF2 evening reset: cleared done signal (local+NAS)
    [21:07:14] GF2 queued: waiting for semaphore...
    [21:07-23:12] Nikke deferred: GF2 already pending   ← 每輪，共兩小時
    [23:16:29] Scheduler paused                          ← 使用者按暫停
    [23:17:21] Nikke finished (PID=12700)                ← semaphore 釋放
    [23:17:22] Triggered GF2 (PID=7448)                  ← 暫停後 53 秒，GF2 跳出來
    [23:22:15] GF2 finished (PID=7448)

「Nikke finished」與「Triggered GF2」相差 1 秒 = `$pendingTimer` 2 秒輪詢的間隔。
三個曾列為待排除的可能全部排除：不是 Watch-RunningProcess 的正常 log（真的有觸發 PID）、
不是手動點擊（log 有 queued 記錄）、不是 scheduler 重啟（paused 記錄連續）。

**修復路徑**：Phase 2 會整個刪掉 `$pendingTimer`，B1 隨之消失，不需要單獨修。
**需要排除的其他可能**（調查時逐一確認，勿跳步）

1. 是否其實沒被觸發，只是 `Watch-RunningProcess` 在暫停中仍會 log「GF2 running」（wiki 已記載的正常現象）——但使用者說「跳了出來」，指向真的有 CMD 視窗。
2. 是否為手動點了 tray「▶ 立即執行 GF2」（該路徑刻意不受暫停限制）。
3. 是否 scheduler 曾重啟——`$script:Paused` 不持久化，重啟後歸 `false`。

### B5 — Nikke 與 PokeCard 同時搶到鎖、同時操作 CRD　`2026-09-06`　**根因已查明並已修（非本專案這邊修的）**

**使用者回報（經由另一 session 轉交）**：11:34:57 `game-scheduler_2026-09-06_Log.txt` 顯示 `Triggered PokeCard (PID=4320)`，
此時 Nikke（PID=8448，04:01 起跑）已連續跑 7.5 小時仍在跑，兩者往後每輪 tick 同時顯示 running，
直到 12:36:33 PokeCard finished 為止（約 1 小時重疊）。

**本專案這邊排除的假設**：不是 game-scheduler 的 auto-queue/pending 機制造成的。

- 目前運行中的 `game-scheduler.ps1`（PID 10224，9/1 14:51 啟動）與現在的 `SKILL.md` 源碼逐行比對一致，
  兩者 mtime/length 相同（2026-08-30 01:09:19）——即 v1.4.0，**pendingTimer/PendingGame/Test-SemFree
  已於部署時整個移除**，啟動時間點也晚於移除，不可能是舊版殘留行為。
- `Invoke-Tick` 完全不觸發 PokeCard（PokeCard 不在 Tick 的四支遊戲清單中，見 `SKILL.md:286-298`）。
- `[11:34:57] Triggered PokeCard (PID=4320)` 這行是 `Invoke-Bat` 內 `Write-SchedLog` 寫的（`SKILL.md:212`），
  這個 log 格式只有兩個呼叫來源：`Invoke-Tick`（已排除）或 tray 選單 `$menuPokeCard.add_Click`。
  `gs-start.ps1`（agent 用的另一個啟動介面）是獨立 process，只 `Write-Host` 不寫這份 log，格式也對不上，
  **可排除是 gs-start.ps1 觸發的**。
- 結論：這次 PokeCard 的啟動來源幾乎確定是 tray「▶ 立即執行 PokeCard」被手動點擊
  （PokeCard 本來就是 manual-only 設計，見 `PROJECT.md` §2 觸發規則表）。**待使用者確認**當時是否手動點過。

**真正根因（在 common.py，不在 game-scheduler.ps1）**：

`D:\Dropbox\ImageShare\Dropbox\Game\Sikulix.dota.v1.4\Sikulix-new\libs\common.py` 的 `Semaphore("lock")`
舊版是 `open(file,'w')` 盲寫，跟 `Semaphore("wait")` 判斷「檔案不存在」之間有時間差——
兩支腳本的 60 秒輪詢可能在同一輪都通過「不存在」檢查、都寫入，各自誤判自己獨佔了鎖。
這正是 Nikke 跟 PokeCard 這次同時操作 CRD 的機制：Nikke 卡在某個狀態時鎖曾經釋放又被兩邊同時搶到。

**已修**（發現時已是修好的狀態，`common.py` mtime 2026-09-06 13:38，非本 session 動的手）：
`Semaphore("lock")` 改用 `os.open(file, O_CREAT|O_EXCL|O_WRONLY)` 原子建立，建立失敗（`EEXIST`）才視為
「被別人搶先」退回輪詢重試；其餘 `OSError`（權限/磁碟等）不再被吞掉，會冒出來（`common.py:567-586`）。
程式碼註解直接寫著「2026-09-06 事故：Nikke 與 PokeCard 同時搶到鎖、同時操作 CRD」與「獨立 review 2026-09-06 抓到的問題」，
應為 Nikke 那邊（或另一個 review session）已經處理完畢。

**待查（未在本 session 內確認，交給下一手或使用者）**

1. ~~使用者當時是否手動點了 tray「立即執行 PokeCard」？~~ **改列為次要**——見下方「11:49-11:50 鎖消失懸案」，觸發本身已不是這次追查的重點。
2. `common.py` 改完是否需要重新打包成 `.sikuli`/`.skl` 才會被實際執行到？（本專案不熟腳本打包流程，屬 `game-sikulix-skl-deploy` SKILL／`llm-wiki/wiki/game-automation-system.md` 範疇）
3. ~~要不要在 scheduler 層加跨遊戲防呆~~ → 見 Q4，**已結案：不加**。

#### 11:49-11:50 鎖消失懸案（2026-09-06 深入追查，三 session 交叉驗證，**根因未查明，已窮盡目前工具能查的範圍**）

**具體現象**：PokeCard 從 11:35:12 開始 `wait()`，一路 poll 到 11:50:24 才成功 `created.`；但 Nikke 自己的 log 顯示它在 08:46:05 `created.` 之後，**全天整份 log 沒有任何一行 `deleted.`**——照 `Nikke.py` 結構（wait/lock 只在最前面呼叫一次，release 只在最後 finally），Nikke 自己認為它從 08:46 到現在都還握著鎖。兩者對不起來：鎖必定在 **11:49:23~11:50:24 這 61 秒內**消失過（PokeCard 自己 poll 出來的精確窗口），但沒有經過任何已知會留紀錄的路徑。

**逐一排除、全部有證據佐證，不是猜的**：

| 可能路徑 | 排除依據 |
|---|---|
| Nikke.py 自己 `release()` | Nikke 外層 process（PID 8448）從 04:01:32 觸發後到 16:31+ 連續存活無中斷（中央 scheduler log 逐筆核對），根本還沒走到 `finally` |
| `Stop-GameScripts`（tray 停止鍵） | 中央 log 全天無此紀錄 |
| `Watch-RunningProcess` 孤兒鎖清理 | 中央 log 全天無 `Orphan lock cleared` |
| Robocopy 同步 | 源碼 `/XF "RemoteRun_lock.txt"` 明確排除 |
| Nikke.py 三支殘留測試腳本（NikkeCheck/NikkeArkCap/NikkeMoneyTest）+ `PokeCard_probe.py` | PokeCard session 查證：前三支從無執行紀錄；probe 腳本只有 `init_paths`，無 `Semaphore` 呼叫 |
| PokeCard session 本次操作 | 否認，且有證據：檔案 `CreationTime`＝`LastWriteTime`＝11:50:24，自己拿到鎖後至今沒被動過；其 subagent 測試 `O_EXCL` 行為的邏輯（連續兩次呼叫，第一次成功、第二次才失敗）反推必然用的是隔離測試檔，不是正式路徑 |
| Nikke session 本次操作 | 否認，全程只做過 `Test-Path`/`Get-Item` 唯讀檢查；唯一一次想 kill Nikke process 的指令被 auto-mode 擋下未執行 |
| 使用者本機互動終端機 | 本 session 查證：`ConsoleHost_history.txt` 搜尋 `RemoteRun_lock` 零筆命中 |
| `claudecode-5e`（這台機器上另一個活躍 session） | **無法查證**——`ListAgents` 看得到這個名字，但 `list_sessions`／`send_message` 都找不到對應 session，訊息傳不過去 |

**PokeCard 側額外揭露（與此懸案無關，僅記錄）**：PokeCard 承認今天早上~08:43 曾對正式路徑做過一次刪除（已跟使用者揭露過），但時間點與 11:49-11:50 無關，不是這次的解釋。

**剩下沒排除、但本 session 工具搆不到的可能**：
1. 有人透過遠端桌面畫面上的檔案總管（GUI 操作，不會留在 PowerShell 歷史裡）手動刪過
2. `claudecode-5e` 動過手，但問不到

**唯一還沒試過、證據力更強的一條路**：NTFS USN Journal（`fsutil usn readjournal D: csv`）不靠任何 script 自己寫的 log，理論上能直接看到「11:49-11:50 之間有沒有真的發生 `FILE_DELETE`」。**本 session 沒有系統管理員權限，查詢被拒絕存取**；已給使用者一行可直接貼上執行的指令，使用者尚未執行/回覆。這一步需要使用者用系統管理員權限的 PowerShell 才能跑。

**現狀判定**：三個 session 交叉查證後，已經把所有「會留下記錄」的路徑都排除了，找不到是誰/什麼讓鎖消失的。**建議**：除非使用者願意跑 USN Journal 查詢，否則這題先如實記錄成「根因不明，已窮盡現有工具」，不要再逼結論。O_EXCL 原子鎖修法本身已經消除了 TOCTOU race，往前看足以防止同類問題再發生，即使這次具體怎麼發生沒有 100% 重建。

### B6 — PokeCard 自己的孤兒鎖，現正卡住 Ankulua/GF2/Bahamut（2026-09-06 12:36:33 起，**進行中，尚未處理**）

**Cause**：PokeCard（PID=4320）`[12:36:33] PokeCard finished` 後**也沒有走到 `finally: release()`**——它 11:50:24 拿到的鎖至今沒被釋放。

**Impact**：`Watch-RunningProcess` 的孤兒鎖清理條件是 `$script:RunningProcs.Count -eq 0`（scheduler 自己追蹤中的行程全部結束）。Nikke（PID=8448）從 04:01 到現在持續存活，這個條件永遠不成立，**scheduler 自己的孤兒鎖清理不會自動觸發**——這是一個目前才顯現的設計缺口：清理邏輯看的是「有沒有任何遊戲在跑」，不是「這把鎖真正的主人是誰」。
Ankulua 這次被觸發的 process 從 **11:51:48 起卡進 `wait()`**，持續 poll 到現在（已知最後查證時間 17:48+，仍在卡），因為這個 process 本身還活著（只是卡住不動），之後每輪 tick 的 `Test-GameRunning("Ankulua")` 都判定「已在跑」而跳過重新啟動——GF2/Bahamut 同理受阻（`GF2/Bahamut skip: done today` 是因為今天已有 finish sem，不是被鎖卡住，但下一輪需要重觸發時一樣會卡住）。

**更深層風險**：Nikke 內部仍以為自己在 08:46:05 拿到的鎖還握在手上（wait/lock 只在最前面呼叫一次，release 只在最後 finally）。但實體檔案已經在 11:50:24 被 PokeCard 蓋過去、現在又孤兒著。**如果現在直接清掉這把孤兒鎖讓 Ankulua 接手，等 Nikke 未來某個時間點終於執行到它的 `finally: release()`，它會刪掉「當時真正持有鎖的那個人」的鎖**——同樣的問題會用不同受害者重演一次。

**狀態**：**已解決（2026-09-07 07:54:36）**。實際發生的不是本專案列的三選一之一，而是第四種、更直接的做法：
tray「⏹ 停止執行中腳本」（`Stop-GameScripts`）一次強殺全部 15 個殘留 process（含卡住的 Nikke、孤兒的
PokeCard 鎖）並清 semaphore。代價正如預期——Nikke 當時的進度全部遺失，但之後 09-07 重新觸發（11:16、
21:26）跟 09-08（06:21）都乾淨完成，沒有再卡住。PokeCard 09-07 也手動觸發兩次（11:43→13:36、
16:07→17:26），全部正常結束，證實 O_EXCL 修法在多輪次交替下確實有效。
**教訓**：本專案原本設計的三選一分析（kill Nikke／只清鎖／先查證）都預設要「精準處理」，但實務上
使用者直接用既有的 Stop-GameScripts 全清機制解決，更簡單粗暴但同樣有效——不是每次都需要精細方案。

### B4 — scheduler 缺乏 stale-process 逾時機制　`2026-09-01`

**背景**：2026-08-31 04:00:53 觸發的 Nikke（`cmd /c Nikke.bat`, PID 3656）在 06:38:16 後 SikuliX/java
行程消失，但 cmd 殼沒退出。`Test-GameRunning` 只用 CommandLine 比對是否有存活行程，`Watch-RunningProcess`
只檢查 `.HasExited`，兩者都沒有「跑太久」判斷——導致 scheduler 從 08-31 04:05 到 09-01 靠人工介入
（`Stop-Process`）為止，連續 239+ 次 `Nikke skip: already running`，Nikke 整整卡住近 22 小時且系統無告警。

**提案（原始，已被使用者否決）**：`Watch-RunningProcess`（`game-scheduler.ps1:152`）對 `$script:RunningProcs` 中跑超過門檻
（建議 3 小時，可設定）的行程，自動判定 hang 並記警告 log；要不要連帶自動 kill，或只告警交人工判斷，
待設計時再定奪。

**2026-09-30 已設計並實作，收尾**：使用者否決「執行時長門檻」（"我不要用這種時間性的偵測，怎麼設定都有機會搞錯"），改用「畫面凍結偵測」——`Watch-RunningProcess` 每個 tick 對追蹤中的遊戲拍一張本機畫面縮圖，跟上一次比對，連續 3 次（可調）幾乎一模一樣才判定疑似凍結，寫 WARNING log＋tray tooltip 附加標記＋首次判定時存一張診斷截圖，不自動 kill/重跑。完整設計與執行紀錄見 `plans/game-scheduler-freeze-detection/game-scheduler-freeze-detection.md`（O1/O2 GREEN，O3 部分完成，(c) 待下次真實卡住事故驗證）。已透過 `SKILL.md`→`deploy.ps1` 標準流程部署，新 tray PID 12760。

- 狀態：**已設計並實作（2026-09-30）**，O3(c) 真實驗證維持 RED，誠實記錄待下次真實事故。
- Q3（下方）已回答，移至已結案。

---
## 需要使用者決定的事

| # | 問題 | 卡住什麼 |
|---|---|---|
| ~~Q1~~ | ~~plans/game-scheduler-project-init/ 要不要進版控~~ | **已作廢 2026-11-25**：使用者 2026-10-23 裁示不談 git、remotes 已移除，不再是待決項 |
| Q2 | D4 的 CHANGELOG 亂碼要修到什麼程度？（從 git 歷史還原 vs 只補新條目、舊的標記為損毀） | D4 |　→ 已裁示：能還原就還原（2026-11-26 已做）
| ~~Q3~~ | ~~B4 stale-process 逾時門檻設多久？偵測到後只告警還是自動 kill？~~ | **已結案 2026-09-30**：使用者否決時長門檻，改用畫面凍結偵測（連續3次tick畫面不變）；只告警＋存截圖，不自動 kill，呼應 Q4 的「不要再疊機制」立場。見 B4 更新內容與 `plans/game-scheduler-freeze-detection/` |
| ~~Q4~~ | ~~B5 修復後要不要在 scheduler 層再加跨遊戲防呆~~ | **已結案 2026-09-06：不加**。使用者原話「不要再疊機制」，重申 2026-08-29 決策——semaphore 只用 common.Semaphore 一個 primitive 表達，scheduler 層不重複判斷。common.py 的原子鎖修法已涵蓋全部五支遊戲共用的 `RemoteRun_lock.txt`，單點修復即完成，不需要第二層防線。 |
| ~~Q5~~ | ~~B6 怎麼處理~~ | **已解決 2026-09-07 07:54:36**：使用者直接用 tray「⏹ 停止執行中腳本」全清（見 B6），不是本專案列的三選一，不需要再決定 |
| ~~Q6~~ | ~~11:49-11:50 鎖消失懸案要不要用 USN Journal 查~~ | **已結案 2026-11-25**：使用者「不查了，結案」（根因未明，見 B5 附錄） |
| ~~Q7~~ | ~~三機制整併方向~~ | **已裁示 2026-11-25：照建議**——SyncArchive 當唯一封存者；push-log 只留 `/MIR` 清 R: 舊檔那一步；`GameLogBridge_Pull` 停掉；push-log 兩個 `/MOV` 封存步驟移除。**執行前先列改動清單給使用者點頭**（見 B10） |
| ~~Q8~~ | ~~Photos 5.29 GB 要不要處理~~ | **已結案 2026-11-25**：以 /initiative 實查 R: 現況，Photos 只剩 0.59 GB（641 檔），R: 全部合計約 3.3 GB，見 E4。不需處理 |

## 明確不做的事

- **本輪不碰排程規則**（S2）——使用者明確要求「先單純處理 semaphore 就好」，兩件事不可混做。
- 不在 PowerShell 端新增任何排隊／判斷邏輯。要表達的三件事 `common.Semaphore` 都已具備。
- Ankulua 不改成 Normal 視窗（頻率高會干擾使用，見 §7 決策）。
- 未經使用者 go 不改任何 `.py` / `SKILL.md`，不跑 `deploy.ps1`。

### 歷史（2026-08-28 那輪的範圍限制，已失效）

- ~~不主動改 `game-scheduler.ps1` / `SKILL.md` 源碼——使用者本輪指定「只建專案不修」。~~
- ~~不跑 `deploy.ps1`。~~

## 完成：B8 — 晚間第二輪重跑時間 21:00 改 18:30（2026-10-16）

**使用者原話**：「每天九點會 reset 讓 nikke 和 GF2 重跑第二輪，但因為九點開始跑一直到12點這樣佔住螢幕會造成我都沒辦法使用電腦，我希望之後把它改成六點半就開始跑，因為平常六點半左右開始會是通勤和吃飯的時間」。

- 改 `SKILL.md` `Invoke-Tick`：`$hour -ge 21` → `(Get-Date).TimeOfDay -ge [TimeSpan]::FromMinutes(18*60+30)`；`deploy.ps1` 跑完（「=== 部署完成 ===」，排程器 PID 2420）。部署時 12:37、無 java 腳本在跑。
- 同步文件：deployed `README.md`／`CHANGELOG.md`（v1.4.1）／`KNOWLEDGE.md`、`agent/PROJECT.md`「時間 >= 18:30 的實際行為」、`skills/game-scheduler-index/SKILL.md` 觸發規則表標題、`llm-wiki/wiki/game-automation-system.md`。
- 上方 B1／舊段落與各遊戲 `runtime/PROCESS_LOG.md`、`STATE.md` 內的「21:xx evening reset」是當時歷史紀錄，**刻意不改**；2026-10-16 之後的 evening reset 預期落在 18:30 之後的第一個 tick。
- 重啟排程器使 `$script:EveningResetDate` 歸零 → 當天若已過 18:30，重啟後會再重置一次（部署當天 12:37 部署，不受影響）。
- 驗證狀態：**已實測通過（2026-10-16）**——scheduler log `18:32:35` Nikke/GF2 `evening reset: cleared done signal (local+NAS)`，`18:37:34` Triggered Nikke（PID 19848）、`18:37:35` Triggered GF2（PID 13852）。

## 完成：B9 — game-sync log 暴增吃滿 Dropbox（2026-11-24 發現並修復）

**起因**：使用者回報 Dropbox 已用 10.79 / 12.35 GB，要求檢查是否 game log 造成。

**關鍵事實**：Dropbox 實際同步根目錄是 NAS 的 `R:\CloudData\ImageShare\Dropbox`（由 NAS 端 Dropbox client 上傳）；`D:\Dropbox\ImageShare\Dropbox\...` 是純本機資料夾，沒有 Dropbox client。量測要量 R:，量 D: 會量錯。R: 合計 = 10.79 GB，與 Dropbox 顯示吻合。

**佔用分佈（R:，2026-11-24）**：Photos 5.29 GB（與 game 無關）、Game 5.01 GB（其中 `game-scheduler\game-sync.log` 2.26 GB、`Ankulua\0AutoLog\Detail` 1.72 GB（正常，每天約 900 MB、保留 1 天）、`game-sync_*.log` 0.4＋0.3 GB）。

**根因（兩個）**：
1. `Invoke-SyncAndArchive` 的 5 條 robocopy 沒有 `/NFL /NDL`，把每個檔案逐行寫進 `0AutoLog\game-sync_YYYY-MM-DD.log`，一天 260–413 MB（約 465 萬行），而該資料夾本身就被 Dropbox 同步。
2. 孤兒 `game-scheduler\game-sync.log`（2316 MB，最後寫入 2026-08-15）：8/28 只刪了 D: 那份，R: 那份還在，Pull 步驟（NAS→本機 `/E /XO`）又把它拉回 D:。

**修復**：
- `SKILL.md`（`Invoke-SyncAndArchive`）5 條 robocopy 加 `/NJH /NJS /NFL /NDL`；`CHANGELOG.md` v1.4.2；`deploy.ps1` 通過（「=== 部署完成 ===」，新 tray PID 23352）。
- 刪除 4 個檔案，D: 與 R: 兩邊都確認已不存在：`game-scheduler\game-sync.log`（2316 MB×2）、`0AutoLog\game-sync_2026-11-23.log`（413 MB×2）。預計釋出約 5.4 GB（D:/R: 兩份加總）。
- 驗證：修復後觀察一個完整 tick 週期，`game-sync_2026-11-24.log` 只增加 1,256 bytes（修復前每天數百 MB）。**只觀察了一輪**，24 小時行為見 E2。

**被撤回的誤判**：曾判斷「NAS 封存卡住、有 5 個 robocopy 殘留」。後續寫入探測（1.7 s）與 Detail 內容顯示封存正常運作；重疊只是 push-log 單次執行時間超過 10 分鐘間隔。沒有 kill 任何 process。

### 後續待處理（E 項）

| # | 項目 | 狀態 |
|---|---|---|
| E1 | **三機制職責對照**（見 Q7）。歷史：scheduler v1.3.0（2026-08-07）加 GameSync＋LogArchive，CHANGELOG 寫明意圖取代 `GameLogBridge_Push/Pull` 兩個工作排程，但兩個排程至今仍 Ready、每 10 分執行，無人正式退役；8/20–21 又有人維護 push-log 並註記 MIR「不可移除」。① D:0AutoLog→R:（含**清掉已封存檔**）：push-log `/MIR` 獨有；SyncArchive Push 只 `/E /XO`，只對 Detail 做 `/PURGE`，頂層與 Keep 的舊檔不會從 R: 移除（Dropbox 配額）。② R:→D: 拉 Game：pull-scripts ⊂ SyncArchive Pull（後者多含 0AutoLog），完全重複。③ D:→R: 推整個 Game（腳本等）：只有 SyncArchive 有。④ ≥1 天封存到 NAS OldData：兩者都做，SyncArchive 用 copy＋.NET 刪（程式註解：`/MOV` 遇目的地已有同檔不刪來源），push-log 用 `/MOV`。**衝突實證**（push-log_run.log，78,059 行／1,685 筆錯誤）：835 筆「刪除來源檔案：找不到檔案」、221 筆「刪除其他檔案：找不到」、555 筆 error 32（檔案被遊戲佔用，無害）。前兩者推論來自 SyncArchive 先處理同批檔案，未逐筆比對時間戳。 | 方向已定（Q7），待 B10 執行 |
| E2 | **24 小時驗證**：確認 `game-sync_2026-11-25.log` 全天仍 < 數 MB；`game-sync_2026-11-24.log`（365 MB）滿 1 天後被封存到 NAS 並從 D:/R: 消失 | 待驗證（2026-11-26 查） |
| E3 | **push-log 單次執行過慢**：NAS `/MOV` Detail 步驟每次數分鐘，列 NAS Detail 資料夾 >120 s。NAS Detail 檔案數**未量測**，「檔案數很大」只是推測。2026-11-24 14:18–15:04 有 5 個 push-log 實例同時存在（重疊） | 未調查 |
| E4 | Photos 於 2026-11-25 實量為 0.59 GB（2026-11-24 記錄為 5.29 GB，與現況不符，以現況為準；中間差額來源未查，可能是使用者自行清理）。R: 合計：Game 1.34、Work 1.34、Photos 0.59 GB ≈ 3.3 GB。待使用者看 Dropbox 網頁確認用量已降、並檢查伺服器端「已刪除檔案／版本歷史」是否仍佔配額（本 session 無法觀察） | 待使用者看網頁 |
| ~~E5~~ | 已併入 D1–D3（見「下一步」第 3 項） | 併入 |
| E6 | Pull 步驟 `/XO` 會把「只在 D: 刪掉、NAS 還在」的檔案拉回來；今後刪 Game 資料夾內檔案必須 D:、R: 兩邊都刪（已記入 `agent/PROJECT.md` §8）。其他資料夾是否已有類似殘留未盤點 | 未盤點 |
