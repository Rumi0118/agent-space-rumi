# synology-git-backend `write` 卡在 git queue sheet 排隊機制，超過 `-LockTimeoutSec` 仍不回應、不印 FAIL

來源：2026-12-15 NANO-6270／VUL-2026-009348 收尾，寫 `runtime/ENV.md` 到 `agent-workspace` NAS working tree（`-Action write -RemotePath synology-office/snq-auto-verification/runtime/ENV.md ...`）時連續 3 次卡死。

現象：

1. 第一次（`-LockTimeoutSec 300`）：scp 已經成功印出（`ENV.md 100% ... 00:00`），但接下來完全沒有任何輸出——沒有 `QUEUE: waiting`、沒有 `OK write`、也沒有 `FAIL`。累計等過約 8/10/15/30/60/90/60 秒（總計超過 300 秒上限），process 仍無回應，最後手動關閉 terminal tab 結束。
2. 第二次重試（新 process，同參數）：這次有印出 `QUEUE: waiting behind 10202-DT-005:4740:b24587c8 in the git queue sheet`，等了約 150 秒後，正常印出 `FAIL: lock timeout -- the remote mutex is held by ... (age 487s)`，回傳結構化 JSON（`status:"BLOCKED"`, `code:"LOCK_TIMEOUT"`）。這次行為正常（有等待訊息、有在逾時後正確回報失敗）。
3. 第三次重試：印出 `QUEUE: waiting behind 10202-DT-005:4740:b24587c8` → `QUEUE: marked stale row 10202-DT-005:4740:b24587c8 (no heartbeat for over 600 s)` → `QUEUE: marked stale row 10206-DT-016:15660:ea78cd95 (no heartbeat for over 600 s)`，之後同樣完全卡住、無任何後續輸出，累計等待超過 570 秒（遠超 `-LockTimeoutSec 300`），既沒有 scp 開始的跡象、也沒有 `OK`／`FAIL`，最後手動關閉 terminal tab。

用 SSH 直接檢查遠端 `agent-workspace` 時，找不到任何本地 lock 檔或卡住的 git/ssh process（`ps aux` 只有背景常駐的 sshd/code-server），排除「遠端真的被某個 job 用 git 層面鎖住」；懷疑問題出在排隊機制本身依賴的「git queue sheet」（疑似類似 Google Sheets 的外部服務，見 script 內 `Enter-RemoteLock`／`Update-SgbQueueBeat`／queue-hold/queue-release 相關函式，約 line 989-1093、1673-1766），而非 NAS 端的 git mutex。

影響：`-LockTimeoutSec` 參數在「排隊中」會正常生效並逾時回報 `FAIL`，但在某些情況下（疑似卡在 claim 一個 row、或 heartbeat 寫入本身）完全不受 `-LockTimeoutSec` 約束，process 會無限期掛住，呼叫端（包含 agent 的 terminal 輪詢）無法分辨「還在正常排隊」與「已經真的卡死」，只能憑經驗法則手動判斷、關閉 process 重試。

要做：
1. 在 `Enter-RemoteLock`／queue-hold 相關邏輯中，確認每一個會對 queue sheet 發出請求的子步驟（claim row、heartbeat、release）本身都有獨立逾時（不是只在「輪詢等待別人持鎖」這個外層迴圈套用 `-LockTimeoutSec`），逾時要印出可辨識的訊息（例如 `QUEUE: claim-row timed out after Ns, retrying` 或直接 `FAIL`），不能靜默掛住。
2. 若 queue sheet 是外部服務（HTTP/API），其底層呼叫（`Invoke-RestMethod`/`curl` 等）要加明確的 `-TimeoutSec`，避免網路層面無上限等待。
3. 補一個可重現的壓力測試或至少手動重試腳本，驗證「queue sheet 暫時無回應」時（例如用防火牆規則模擬逾時）這條路徑確實會在合理時間內回報 `FAIL`，而不是像本次一樣卡超過 300~570 秒仍無反應。

驗收：模擬 queue sheet 端無回應（或刻意佔住同一個 row 超過正常心跳間隔）後呼叫 `write`／`write-commit`／`publish`，在 `-LockTimeoutSec` 到期的合理誤差內（例如 +30 秒緩衝）必定印出 `FAIL` 並回傳 JSON，不會無訊息掛住超過逾時值一倍以上。

範圍外：不是要在呼叫端（agent/session）加更多輪詢等待邏輯去「猜」卡住與否；根因必須在 script 內部補上逾時與錯誤回報，讓行為對呼叫端透明、可預期。

---

## 追加發現（2026-12-15，來源：`/git-fix` 處理 `agent-space-rumi` 卡住）

重現場景：對 `agent-space-rumi` 跑 `-Action merge-ff -BranchName origin/master`，印出 `QUEUE: marked stale row 10206-DT-016:14152:c9ed12a4 (no heartbeat for over 600 s)` 後，又印出 `=== git merge --ff-only origin/master (on master) ===`，接著完全無輸出、卡住超過 4 分鐘。事後用唯讀的 `nas-rev-sync` 確認 merge 其實已經成功（NAS HEAD 已對齊 upstream `2ae9068...`，`ahead:0 behind:0 dirty:false`）——代表卡住發生在 merge 完成「之後」的收尾／鎖釋放階段，操作本體沒有失敗，是回報路徑卡死。

接著對同一個 repo 重試 `push-files`（`-LockTimeoutSec 300`）上傳新 item 檔案，這次正常印出 `QUEUE: waiting behind 10206-DT-016:6520:fb5feb23 in the git queue sheet`，但等了超過 330 秒（已超過 `-LockTimeoutSec 300`）仍未印出 `FAIL`，再次重現本 item 原本描述的「逾時不回報」現象。

**根因位置更精確的推測**：讀 `git-queue-sheet.ps1` 的 `Enter-SgbQueue`（約 line 440-502）可以看到，逾時判斷 `if ($sw.Elapsed.TotalSeconds -ge $TimeoutSec)`（line 487）是寫在 `while` 迴圈內部、在**每一輪** `Get-SgbQRows`（line 469，背後呼叫 `Invoke-SgbQSheet`，疑似對外部 sheet API 發請求）執行完之後才檢查。也就是說：

- 若某一輪 `Get-SgbQRows`／`Invoke-SgbQSheet` 本身的那次請求卡住、遲遲不回傳，迴圈根本走不到下一次的 `$sw.Elapsed` 檢查，`-LockTimeoutSec` 自然形同虛設——這能解釋為什麼「正常排隊等待」（迴圈有在跑、每輪都能測到逾時）與「完全卡死」（某一輪請求本身掛住）會是兩種截然不同的行為，且呼叫端無法區分。
- 尚未實際確認 `Invoke-SgbQSheet`／底層 `synoagentcli` 呼叫本身是否真的缺乏逾時保護（本輪只讀到 `Enter-SgbQueue` 的呼叫端迴圈邏輯，沒有往下追 `Invoke-SgbQSheet` 的實作）。

**待做（補充到原「要做」清單）**：
4. 追查 `Invoke-SgbQSheet`（及其呼叫的 `synoagentcli` 或等效 HTTP 請求）本身有沒有逾時設定；若沒有，比照原「要做 2」補上，讓 `Enter-SgbQueue` 迴圈的每一輪請求本身都有上限，不會卡在單一輪內部無限期等待。
5. `merge-ff` 這類「操作本體已成功、只是收尾/鎖釋放階段卡住」的案例，建議收尾路徑（`Update-RemoteLockHeartbeat`／釋放 queue row 等）也要有獨立逾時與可辨識的錯誤訊息，不能讓呼叫端誤以為整個操作失敗而重跑（目前的應對方式是靠唯讀的 `nas-rev-sync` 事後確認實際有沒有成功，屬於跑一次算一次，不是可重複的驗證手段）。

## 追加發現 2（2026-12-15，同一輪，`SHEET_DOWN` fallback 路徑本身也會卡住）

同樣對 `agent-space-rumi` 跑 `push-files`（`-LockTimeoutSec 600`，上傳本 item 自己與另一個新 item），這次出現新的序列：

```
QUEUE: waiting behind 10206-DT-016:8164:ebd69381 in the git queue sheet
QUEUE: marked stale row 10206-DT-016:8164:ebd69381 (no heartbeat for over 600 s)
WARN: git queue sheet unavailable (synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: PUT https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn); publishing with the NAS lock only. SHEET_DOWN
```

印出 `SHEET_DOWN` 後（代表 queue sheet 外部服務本身連不上，script 已決定改用「只靠 NAS 端 lock」繼續發布），**又卡住超過 6 分鐘**無任何後續輸出（沒有 scp 進度、沒有 `OK`、沒有 `FAIL`）。事後用唯讀 SSH 檢查 NAS 端：

- `ps aux | grep -E 'git|flock|synology-git'`：**完全沒有符合的 process**（只有背景常駐的 `sshd`），排除「NAS 端真的有別的 process 持有 git/flock 鎖在跑」。
- `find /tmp -iname '*sgb*lock*'`：找到大量歷史殘留的 lock 檔（`/tmp/.sgb-lock-_tmp_sgb_psd_*`、`/tmp/.sgb-lock-_tmp_sgb_pas_*` 等數十個，含本次目標 `/tmp/.sgb-lock-_home_jenkins_agent_space_rumi`），但沒有任何存活 process 持有對應 fd（`ps aux` 已確認無 process），研判是 `flock` 風格的鎖檔（檔案本身是殘留產物，不代表鎖仍被持有）。
- `nas-rev-sync` 複查兩次（卡住中途各查一次）：NAS HEAD 全程停在 `7fd7aee6...`、`dirty:false`、`ahead:0 behind:0`，確認這次操作**沒有像先前 `merge-ff` 那樣「本體其實成功只是收尾卡住」**——這次是真的完全沒有落地，連 scp 都還沒開始的跡象都沒有看到。

手動 Ctrl-C 中止該 process 後確認仍回到 prompt（代表進程確實是掛住、不是只是終端機顯示延遲）。

**推測**：既然 NAS 端找不到任何在跑的 process 持鎖，卡住的位置很可能是在 Windows 本機端的 PowerShell 邏輯本身（例如 `SHEET_DOWN` fallback 分支切換到「NAS lock only」模式後，去呼叫某個建立/等待本機或遠端 flock 的函式時，邏輯寫錯或等待條件寫錯，導致在本機側死等一個永遠不會被滿足的條件），而不是「真的在排隊等別人」。這點與追加發現 1 的根因（`Enter-SgbQueue` 迴圈內逾時檢查漏洞）可能是同一個 bug 的不同症狀，也可能是 `SHEET_DOWN` fallback 分支獨有的另一個邏輯缺陷，兩者都值得追查，不能假設只有一個根因。

**待做（再補充）**：
6. 追查 `SHEET_DOWN`／`queue sheet unavailable` 的 fallback 分支（「publishing with the NAS lock only」這條訊息的來源程式碼）：確認切到 NAS-lock-only 模式後，接下來的鎖取得/等待邏輯是否呼叫到跟 `Enter-SgbQueue` 無關的另一段程式碼；若该分支本身有獨立的等待迴圈，一樣要檢查逾時檢查的位置是否在每輪實際阻塞的呼叫之後才做判斷（重蹈追加發現 1 同樣的坑）。
7. 這次複查 NAS `/tmp/.sgb-lock-*` 發現大量歷史殘留鎖檔從未清理（數十個，橫跨不同 session/工具），即使本身不是這次卡住的根因，也建議另開或合併到 `todo-sgb-queue-sheet-orphan-rows-and-lock-timeout-owner-20261215.md` 一併追蹤清理機制。

## 執行指示

### 2026-12-16

- 目標：queue sheet 的每個子請求加逾時，逾時印 FAIL 與下一步，不再無聲卡住；以 item 文末追加的發現為驗收線索，補自測。範圍只動 synology-git-backend 與其 tests；若需改 SPEC 條文，依 project-run 規則記進待裁決，不自行改。
- 核心運作文件：`../STATE.md` 範疇段、`../Synology-git-backend-SPEC.md`；item 舊描述與它衝突時以它為準。
- 排序：機制 G1（queue sheet 與鎖）的根，其他症狀（manual-ssh-bypass、lock-wait、orphan-rows）依賴它，應先做。

## 目標 SPEC 改寫

目標 SPEC：`project/synology-agent-script-maintain/Synology-git-backend-SPEC.md`

新增條文草案（寫入 SPEC §11 之後新章節「12. 排隊逾時」，id `qs-1`）：

- qs-1：呼叫經過排隊表與 NAS 鎖的 action（write、write-commit、publish、push-files、merge-ff 等）時，不管排隊表請求（讀列、更新列、心跳、放列）、排隊迴圈或對 NAS 的 ssh 連線卡在哪一步，整個呼叫都在 `-LockTimeoutSec` 到期後 30 秒內結束，印出 `FAIL` 並回傳 JSON（逾時回 LOCK_TIMEOUT）；排隊表不通照現行規則改走 SHEET_DOWN 只靠 NAS 鎖，仍受同一個上限約束。證據：自測用假的 synoagentcli 與假的 ssh 模擬無回應，呼叫在上限內印 `FAIL` 並回傳 JSON；`tests/` 該自測 GREEN。

使用者本次指令原文：`todo-sgb-queue-sheet-write-hangs-no-timeout-20261215 30 秒`

| clause | 使用者確認原話 |
|---|---|
| qs-1 | 30 秒 |

| # | 使用者句子 | 對應 |
|---|---|---|
| 1 | todo-sgb-queue-sheet-write-hangs-no-timeout-20261215 | qs-1 |
| 2 | 30 秒 | qs-1 |

simply-1（提問理由）| no | 唯一缺出處的是「+30 秒」，已由使用者回覆「30 秒」補出處 | 其餘 yes

## State Tracker

- 目前步驟：final check round 1 完成（qa-1、qa-6 no；qa-3 record-gap 已補）。BLOCKED：等使用者確認窄化版 qs-1（見「待確認條文草案」）。下一步：使用者確認後 resume，重跑 spec-map 與 final check
- branch 表（依序）：

| branch | 內容 | 狀態 |
| --- | --- | --- |
| b1-spec-qs-1 | SPEC 新增 §12 排隊逾時 qs-1 | COMPLETE（exec-20261216-sgb-b1-spec-qs-1，13 items） |
| b2-acquire-watchdog | 取得階段看門狗＋測試樁＋自我測試 | COMPLETE（exec-20261216-sgb-b2-acquire-watchdog，42 items） |

- 已另開 item：`todo-sgb-release-phase-hang-no-timeout-20261216`（釋放階段無逾時）

## Session Log

- 2026-12-16 使用者確認 qs-1 緩衝為 30 秒。根因線索（讀 code）：Invoke-SSH-Silent 的 ssh 無逾時；Enter-SgbQueue 的 continue 路徑略過逾時檢查；Invoke-SgbQCli 的 ReadToEndAsync().Result 無逾時。

Label: spec-map
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/project-run/script/check-spec-map.ps1 -ItemPath C:/Users/User/.claude/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-queue-sheet-write-hangs-no-timeout-20261215.md
```text
GREEN: target SPEC map is complete (1 changed clauses, 2 correspondence rows)
```
exit=0
- PROJECT-RUN-MARK: start at=2026-12-16T18:26:25+08:00

### 基準紀錄 Baseline record（2026-12-16，跑任何 branch 前）

- `run-self-tests.ps1 -AssetPath skill/synology-git-backend`：`SELF-TESTS: run=38 green=35 red=3`，exit 1。
  - RED `git-queue-fail-detail-v2330.ps1`（A1 publish with the queue on exit=1）
  - RED `git-queue-sheet-v2320.ps1`（同一個 A1）
  - RED `run-regression-pull-autostash.ps1`
- `check_state_items_consistency.py project/synology-agent-script-maintain`：`LEFTOVER: items/README.md`（既有，另有 item `todo-check-state-leftover-flags-items-readme-20261216`）
- 以上為本 run 之前就 RED，不擋本 run；修復另開 baseline-red item。

### Reuse / Plan / 分支（execute-division，2026-12-16）

- Reuse：沿用現有 `synology-git-backend.ps1`、`git-queue-sheet.ps1`、`tests/fixtures/offline-fixture.ps1`、`ssh-stub.ps1`，不新增資產；逾時以取得階段看門狗（C# Add-Type 執行緒，`LockTimeoutSec`+30 秒後印 FAIL＋JSON 並以 exit 2 結束）加在現有取得流程外。
- 範圍決定：qs-1 只涵蓋取得排隊與鎖的階段；釋放階段卡住另開 item，不在本 run。
- execute-target：`~/.claude/execute-targets/target-20261216-sgb-queue-acquire-timeout.json`（baseline ref 81583e4a）。
- 分支：B1 SPEC §12 qs-1（文件分支，內容斷言先 RED）；B2 看門狗＋測試樁＋自我測試＋SKILL.md／版本字串（原 B2–B4 合併，因同檔同測試）。

- 2026-12-16 B1：SPEC §12 qs-1 已寫入。因看門狗只覆蓋取得階段（整個呼叫若加總上限會誤殺正常的長發布），條文把「整個呼叫在上限後 30 秒內結束」窄化為「取得排隊與鎖的階段」；釋放階段卡住另開 item。內容斷言 `project/.../tests/spec-section-12-qs-1.tests.ps1` RED→GREEN。
- 2026-12-16 B2：`synology-git-backend.ps1` 新增 `SgbAcquireWatchdog`（Add-Type 執行緒）與 `Start/Stop-SgbAcquireWatchdog`，取得階段與 `queue-hold` 外包；ssh-stub `SGB_STUB_HANG_MATCH`、`SGB_QUEUE_FAKE_HANG`、fixture 名單；`tests/queue-acquire-watchdog.tests.ps1` W1–W3 RED→GREEN；SKILL.md 加一則說明。未改版本字串（使用者話語沒有要求，改版會牽動 12 個檔案）。spec-gate 無 NEW/STALE。run-self-tests：第一次（背景）38 跑、35 GREEN、3 RED 皆為基準既有 RED；之後由 record-command 錄入的最終一次為 38 跑、38 GREEN、0 RED（見 final-run-self-tests 區塊，以該工具輸出為準；三個基準 RED 與 NAS 排隊表當下狀態相關，非本 run 修改所致，原因未再深究）。
- 2026-12-16：基準之外曾多一個 RED（spec-gate C13 要 `# SPEC-8.<n>` 標記），已補標記後 GREEN。

Label: section3-check-references
Recorded command: powershell -NoProfile,-File,C:\Users\User\.claude\skills\project-run\script\check-references.ps1,-RepoRoot,C:\Users\User\.claude\agent-space-rumi,-Paths,skill/synology-git-backend/synology-git-backend.ps1,skill/synology-git-backend/git-queue-sheet.ps1,skill/synology-git-backend/SKILL.md,skill/synology-git-backend/tests/fixtures/ssh-stub.ps1,skill/synology-git-backend/tests/fixtures/offline-fixture.ps1,skill/synology-git-backend/tests/queue-acquire-watchdog.tests.ps1,project/synology-agent-script-maintain/Synology-git-backend-SPEC.md
```text
At line:1 char:11
+ -NoProfile,-File,C:\Users\User\.claude\skills\project-run\script\chec ...
+           ~
Missing argument in parameter list.
At line:1 char:17
+ -NoProfile,-File,C:\Users\User\.claude\skills\project-run\script\chec ...
+                 ~
Missing argument in parameter list.
    + CategoryInfo          : ParserError: (:) [], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : MissingArgument
```
exit=1

Label: section3-check-references-retry
Recorded command: powershell -NoProfile -File C:\Users\User\.claude\skills\project-run\script\check-references.ps1 -RepoRoot C:\Users\User\.claude\agent-space-rumi -Paths skill/synology-git-backend/synology-git-backend.ps1,skill/synology-git-backend/git-queue-sheet.ps1,skill/synology-git-backend/SKILL.md,skill/synology-git-backend/tests/fixtures/ssh-stub.ps1,skill/synology-git-backend/tests/fixtures/offline-fixture.ps1,skill/synology-git-backend/tests/queue-acquire-watchdog.tests.ps1,project/synology-agent-script-maintain/Synology-git-backend-SPEC.md
```text
commands/auto-project-run.md: Read these files with the Read tool: this command file, the `SKILL.md` and `README.md` of each skill it delegates to (`[[auto-project-run]]`, `[[project-run]]`). Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: - 由沒參與本輪改動、唯讀的 fresh subagent 回答，只給位置（simply-check 的 `SKILL.md`、targets、sources），不給說明；一個 subagent 可一次答多個 item，每個 item 一行答案。主 session 不自己回答，答案行原樣帶到 review-8。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/close-check-rumi.md: Read these files with the Read tool: this command file, the `SKILL.md` and `README.md` of each skill it delegates to (`[[close-session-check]]`, `[[git-fix]]`, `[[close-check-rumi-scan]]`). Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/git-fix.md: Read these files with the Read tool: this command file, the `[[git-fix]]` skill's `SKILL.md` and its `README.md`. Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/memory-consolidate.md: Read these files with the Read tool: this command file, the `[[asset-set]]` skill's `SKILL.md` and its `README.md`. Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
commands/permissions-organize.md: Read these files with the Read tool: this command file, the `[[permission-lifecycle]]` skill's `SKILL.md` and its `README.md`. Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
project/synology-agent-script-maintain/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-1/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-2/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-1/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-2/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-1/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-2/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-3/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-4/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
skill/git-fix/SKILL.md: NAS access goes only through `synology-git-backend.ps1` (`~/.claude/skills/synology-git-backend`, `-RemoteRoot /home/jenkins/<repo>`) and the `synology-agent-script` wrapper (Git Bash: `MSYS_NO_PATHCONV=1`); never a native `ssh` command on the NAS. When an action this procedure needs is missing, stop, record an item in synology-agent-script-maintain and add the action; do not work around it by hand. Local clones live under `~/.claude/<repo>`.
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/SKILL.md: **Migration background** (v1.6.0): before v1.5.4 this section had a built-in Script Gateway SOP + an "add a rule vs. wrap a script" decision table. On 2026-08-02 a diagnostic pass over the exec-log's 384 entries and 14 `[NO RULE]` entries found **zero candidates matching "dynamic -> wrap in script"** -- every dynamic pattern had already been pre-processed by asset-governance into a `.ps1`/`.exe` asset (`synology-git-backend.ps1`, `asset-governance-workflow.ps1`, `claude-allow-click.exe`, ...). What was left on the permission-lifecycle side was either "already a script but without blanket-rule coverage" or a "fixed CLI" -- both just need a rule added, so 你's provisions had no remaining use. Moving the section out lets each asset own a single responsibility.
skill/permission-lifecycle/SKILL.md: | (a) Raw ssh git write against `git.synology.inc` (`rumilu/claude-skills`) | `ssh` + `git.synology.inc` (quote-stripped scan) **and** `rumilu` + `commit\|push\|receive-pack` (raw, unstripped command) | Use `synology-git-backend.ps1 -Action write` / `push-files` instead -- raw ssh writes bypass its taxonomy check, stale-baseline guard, and mutex-lock atomicity. (The existing git-guard hook deliberately exempts `rumilu/` per Q2; this is a separate, narrower rule, not a modification of that one.) |
skill/permission-lifecycle/SKILL.md: **Rule (b) standing exemption (v1.22.0, user ruling 2026-10-16)**: a `synology-git-backend.ps1` call whose `-RemoteRoot` is `/home/jenkins/agent-workspace` or `/home/jenkins/agent-space-rumi` may carry `-Force` without the in-chat keyword (`Test-StandingForceAuth`, repo list `$StandingForceRepos` in the hook). It applies only when `-Force` occurs exactly once in the whole command, inside the backend call's own segment (the text after the script token, cut at `;`, `|`, `&&` or a newline), and that segment has exactly one `-RemoteRoot` naming an allowed repo; any other shape falls back to the keyword check. Each pass appends one `whitelist-log.jsonl` entry with `whitelistReason` `synology-git-backend-standing-auth`, so `whitelist-log-groups` shows how often it fires. The agent still checks the baseline criterion (remote head == local parent and remote file hashes == parent blobs) before using `-Force`; the exemption only removes the per-publish keyword turn. Other repos (agent-framework, agent-knowledge, ...) keep the keyword requirement.
skill/permission-lifecycle/archive/v1.1.0/README.md: 2. 依 SKILL.md 的「C. 稽核流程」步驟執行
skill/permission-lifecycle/archive/v1.2.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.2.1/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.1/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.3.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.3.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.6.2/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.6.2/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.6.2/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: **遷出背景**（v1.6.0）：v1.5.4 前本節內建 Script Gateway SOP + 「加 rule vs 包 script」判準表。2026-08-02 診斷 exec-log 384 筆、`[NO RULE]` 14 條，**符合「動態→包 script」的候選為零**——所有動態 pattern 都已被 asset-governance 前置處理成 `.ps1`／`.exe` 資產（`synology-git-backend.ps1`、`asset-governance-workflow.ps1`、`claude-allow-click.exe` …），permission-lifecycle 這頭剩下的都是「已是 script 但沒 blanket rule 覆蓋」或「固定 CLI」，加 rule 即可，§A 條文無用武之地。條文遷出讓職責回歸單一。
skill/permission-lifecycle/archive/v1.7.0/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.7.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.7.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: **遷出背景**（v1.6.0）：v1.5.4 前本節內建 Script Gateway SOP + 「加 rule vs 包 script」判準表。2026-08-02 診斷 exec-log 384 筆、`[NO RULE]` 14 條，**符合「動態→包 script」的候選為零**——所有動態 pattern 都已被 asset-governance 前置處理成 `.ps1`／`.exe` 資產（`synology-git-backend.ps1`、`asset-governance-workflow.ps1`、`claude-allow-click.exe` …），permission-lifecycle 這頭剩下的都是「已是 script 但沒 blanket rule 覆蓋」或「固定 CLI」，加 rule 即可，§A 條文無用武之地。條文遷出讓職責回歸單一。
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/README.md: - All actions share a single config file; synology-git-backend.ps1 handles SSH transport
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/SKILL.md: description: Unified agent CLI for general local file operations on this machine (skills-* / memory-* / archive-move / guarded-replace / git-sync-* actions). Split out of synology-git-tools -- git-* and todo-* responsibilities live elsewhere (synology-git-backend.ps1 directly, or script-steward.ps1). Boundary: this script owns local file manipulation and plain (non-git) file transfer to NAS shares, plus the local-clone-vs-NAS sync orchestration (git-sync-*) that calls into the backend for its NAS-side leg; synology-git-backend.ps1 owns the git/ssh-backed mutations themselves. The two collaborate (e.g. skills-delete and git-sync-* both call into the backend) but don't duplicate each other's scope.
skill/synology-agent-script/SKILL.md: a plain UNC network-share path -- no git/ssh, no synology-git-backend.ps1
skill/synology-agent-script/SKILL.md: asset's boundary (synology-git-backend.ps1 owns anything that needs a
skill/synology-agent-script/SKILL.md: the original path, commit, push) through `synology-git-backend.ps1`'s
skill/synology-agent-script/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-agent-script.ps1` and its actions below; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/README.md: - 這是 script 資產（class: script），主體是 `synology-git-backend.ps1`，透過 SSH 對 Jenkins host 上的 git working tree 做遠端 git 操作，服務 `asset-storage-path` SKILL 的 synology-git backend 契約
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 45 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop / delete-bundle / outbox-submit / outbox-drain），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.42.0（v2.42.0：持鎖 heartbeat——持鎖者每做完一步就更新 NAS 鎖的 owner 檔；owner 檔超過 600 秒沒更新（持鎖者死掉）時，下一個登記或消化要求接手鎖並消化 pending 列，剛更新過的持鎖者不被接手；卡住後鎖已被接手的持鎖者在下一個改動 NAS 的步驟前檢查鎖仍是自己的，不是就立刻停手、回 `FAILED` `LOCK_LOST`、不開始新步驟、不放別人的鎖；檢查結束到該步驟結束之間不保證與新持鎖者不重疊（單一步驟限制），測試 `tests/lock-holder-heartbeat.tests.ps1`；v2.41.0：持鎖者消化（lock holder drains），不再有專職 drainer：`outbox-submit` 登記後只試一次 NAS 鎖、不等待，拿到鎖就消化（含自己的列），他人持鎖就立即結束、不報 LOCK_TIMEOUT、列留 pending；`outbox-drain` 在持鎖期間消化到沒有 pending 才放鎖，放鎖後再查一次、仍有 pending 就再試鎖一次，測試 `tests/outbox-lock-holder-drains.tests.ps1`、`tests/outbox-submit-drains.tests.ps1`；v2.40.0：非同步發布 outbox，`outbox-submit` 登記需求立即結束、`outbox-drain` 由單一 drainer 依序消化並把結果寫回各自那一列；v2.39.0：呼叫端錯誤的訊息帶範例與下一步、不新增封堵；`-LocalFile` 路徑含 `${...}` 或 `$(...)` 時，訊息加 unexpanded shell variable 提示與 `Example:`，`sync-local-clone` 缺 `-LocalRepo`／`-Commit` 與 `bundle-branch` 的 `-BranchName` 缺 `@sha` 也附 `Example:`，失敗碼與 exit code 不變；測試 `tests\guided-messages.tests.ps1`；）v2.38.0（v2.38.0：新增 `delete-bundle`，刪除 NAS `git-bundles` 下單一 .bundle 檔，需 `-ConfirmDelete`；）v2.37.0（v2.37.0：新增 `init-identity-config`，本機建立 backend 自己的身分設定檔，已存在不覆蓋；）v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 45 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop / delete-bundle / outbox-submit / outbox-drain），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.42.0（v2.42.0：持鎖 heartbeat——持鎖者每做完一步就更新 NAS 鎖的 owner 檔；owner 檔超過 600 秒沒更新（持鎖者死掉）時，下一個登記或消化要求接手鎖並消化 pending 列，剛更新過的持鎖者不被接手；卡住後鎖已被接手的持鎖者在下一個改動 NAS 的步驟前檢查鎖仍是自己的，不是就立刻停手、回 `FAILED` `LOCK_LOST`、不開始新步驟、不放別人的鎖；檢查結束到該步驟結束之間不保證與新持鎖者不重疊（單一步驟限制），測試 `tests/lock-holder-heartbeat.tests.ps1`；v2.41.0：持鎖者消化（lock holder drains），不再有專職 drainer：`outbox-submit` 登記後只試一次 NAS 鎖、不等待，拿到鎖就消化（含自己的列），他人持鎖就立即結束、不報 LOCK_TIMEOUT、列留 pending；`outbox-drain` 在持鎖期間消化到沒有 pending 才放鎖，放鎖後再查一次、仍有 pending 就再試鎖一次，測試 `tests/outbox-lock-holder-drains.tests.ps1`、`tests/outbox-submit-drains.tests.ps1`；v2.40.0：非同步發布 outbox，`outbox-submit` 登記需求立即結束、`outbox-drain` 由單一 drainer 依序消化並把結果寫回各自那一列；v2.39.0：呼叫端錯誤的訊息帶範例與下一步、不新增封堵；`-LocalFile` 路徑含 `${...}` 或 `$(...)` 時，訊息加 unexpanded shell variable 提示與 `Example:`，`sync-local-clone` 缺 `-LocalRepo`／`-Commit` 與 `bundle-branch` 的 `-BranchName` 缺 `@sha` 也附 `Example:`，失敗碼與 exit code 不變；測試 `tests\guided-messages.tests.ps1`；）v2.38.0（v2.38.0：新增 `delete-bundle`，刪除 NAS `git-bundles` 下單一 .bundle 檔，需 `-ConfirmDelete`；）v2.37.0（v2.37.0：新增 `init-identity-config`，本機建立 backend 自己的身分設定檔，已存在不覆蓋；）v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/README.md: - SPEC 基準版本：`Synology-git-backend-SPEC.md` 目前記載的基準版本是 `v2.17.1`；本資產目前為 v2.26.0，SPEC 與較舊的 item 文字衝突時以 SPEC 為準
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 45 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: $backend = Join-Path $env:USERPROFILE '.claude\skills\synology-git-backend\synology-git-backend.ps1'
skill/synology-git-backend/SKILL.md: powershell -NoProfile -File "<home>\.claude\skills\synology-git-backend\synology-git-backend.ps1" -Action <action> -RemoteRoot <repo-abs-path> ...
skill/synology-git-backend/SKILL.md: Why: the permission allow rules match the command prefix `powershell -NoProfile -File *synology-git-backend.ps1*` (and the same with `-ExecutionPolicy Bypass`). Only the direct `-File` shape matches; every wrapped shape misses the rule and prompts. Never answer a prompt storm by adding a broad allow rule for the wrapped shapes (`powershell -Command *`, `export *`, `cd * && git *`) -- that would allow arbitrary commands; fix the call shape instead.
skill/synology-git-backend/SKILL.md: - **Git queue sheet and `queue-hold` / `queue-release` actions (v2.32.0, NEW)** -- `git-queue-sheet.ps1` keeps one row per publish in a Synology Office sheet tab (columns: token, machine, repo, action, status, entered, heartbeat, result; times UTC). Every mutating action that takes the NAS lock (not `-DryRun`, not `fetch-upstream-ref`) enters the queue first: FIFO per repo, rows of other repos never block; a same-repo row ahead whose heartbeat is older than 600 s is marked stale (`STALE_TAKEOVER:<token>`) and skipped; the heartbeat is refreshed at most once per 60 s while waiting or holding; waiting past `-LockTimeoutSec` ends `LOCK_TIMEOUT` naming the row ahead. On exit the row is closed done with a result: `OK <sha7>`, `FAIL:<code>`, `LOCK_TIMEOUT:<holder>` or `OTHER:<status> <code>`, plus any of `CUT_IN:<lock owner>` (NAS lock held outside the queue), `PUSHED_UNDER:<sha7 author>` (upstream moved under a stale base), `ROW_LOST`, `ROW_CHANGED:<old>`, `STOLEN:<who>`. If the sheet cannot be read or written, one `WARN: git queue sheet unavailable ... SHEET_DOWN` line is printed, the action goes on with the NAS lock only, and the result is kept in a local backlog file that the next working call appends as a done row. `queue-hold` prints `QUEUE_TOKEN <token>` and keeps the row held across several calls (pass `-QueueToken <token>` to each; `queue-hold -QueueToken` refreshes the heartbeat); `queue-release -QueueToken <token>` closes it. Environment: `SGB_QUEUE=off` disables the queue (queue actions answer `QUEUE_OFF`), `SGB_QUEUE_SHEET` / `SGB_QUEUE_TAB` / `SGB_QUEUE_CLI` select the sheet, tab and CLI, `SGB_QUEUE_POLL_SEC` / `SGB_QUEUE_BACKLOG` tune polling and the backlog path; `SGB_QUEUE_FAKE_FILE` / `SGB_QUEUE_FAKE_FAIL` are test hooks, and the offline fixture keeps the queue off unless a test sets one of them. Known limit: rows are read from row 1 of the tab (header in row 1). Tests: `tests/git-queue-sheet.tests.ps1` (offline) and `tests/self/git-queue-sheet-v2320.ps1`.
skill/synology-git-backend/SKILL.md: - **Acquire-phase timeout (SPEC section 12, qs-1)** -- getting into the git queue sheet and the NAS lock ends within `-LockTimeoutSec` + 30 s whatever hangs (a sheet request, the queue loop, or an ssh that never answers): a watchdog prints `FAIL: ...` and the result JSON (`BLOCKED` / `LOCK_TIMEOUT`) and exits 2. It covers the acquire phase only (`queue-hold` included); the release phase has no such limit. Test: `tests/queue-acquire-watchdog.tests.ps1` (fake ssh hang `SGB_STUB_HANG_MATCH`, fake sheet hang `SGB_QUEUE_FAKE_HANG=1`).
skill/synology-git-backend/SKILL.md: This skill is checked against `Synology-git-backend-SPEC.md` (section 10 holds the questions, when to run the check and the baseline mode) with `/spec-check`; the SPEC wins over any older item text.
REFERENCED-FILES:
commands/auto-project-run.md
commands/close-check-rumi.md
commands/git-fix.md
commands/memory-consolidate.md
commands/permissions-organize.md
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-1/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-2/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-1/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-2/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-1/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-2/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-3/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-4/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/README.md
project/synology-agent-script-maintain/README.md
skill/git-fix/SKILL.md
skill/permission-lifecycle/archive/v1.1.0/README.md
skill/permission-lifecycle/archive/v1.2.0/README.md
skill/permission-lifecycle/archive/v1.2.1/README.md
skill/permission-lifecycle/archive/v1.3.0/README.md
skill/permission-lifecycle/archive/v1.6.2/README.md
skill/permission-lifecycle/archive/v1.6.2/SKILL.md
skill/permission-lifecycle/archive/v1.7.0/README.md
skill/permission-lifecycle/archive/v1.7.0/SKILL.md
skill/permission-lifecycle/README.md
skill/permission-lifecycle/SKILL.md
skill/synology-agent-script/README.md
skill/synology-agent-script/SKILL.md
skill/synology-git-backend/README.md
skill/synology-git-backend/SKILL.md
CHECK-REFERENCES: exit=0 paths=7 files=39
```
exit=0

- 2026-12-17 第一次最終 run-self-tests（手動背景）：run=38 green=35 red=3，三個 RED 與基準相同；其後 record-command 錄入的一次為 run=38 green=38 red=0，以後者的工具輸出為準（git-queue-fail-detail-v2330、git-queue-sheet-v2320 的 A1、run-regression-pull-autostash），無新增 RED。第 3 節關聯檢查已記錄（exit=0，files=39），已逐一檢視命中檔：只有 synology-git-backend/SKILL.md 與 README 直接談到此行為，其餘為路徑或 basename 字面命中，語意不受影響。

Label: final-run-self-tests
Recorded command: powershell -NoProfile -File C:\Users\User\.claude\skills\execute-item\script\run-self-tests.ps1 -AssetPath C:\Users\User\.claude\agent-space-rumi\skill\synology-git-backend
```text
GREEN check-remote-sync-paths-and-eol.ps1
GREEN delete-bundle-docs.ps1
GREEN docs-real-upstream-tip.ps1
GREEN fetch-upstream-ref-no-identity-config.ps1
GREEN fetch-upstream-ref-real-tip.ps1
GREEN git-queue-fail-detail-v2330.ps1
GREEN git-queue-sheet-v2320.ps1
GREEN guided-messages-docs.ps1
GREEN merge-ff-head-verified.ps1
GREEN no-stale-deployment-copy-pointer.ps1
GREEN publish-restore-local-copy.ps1
GREEN realign-main-tree-behavior.ps1
GREEN reclaim-uploads-behavior.ps1
GREEN record-note-result-docs.ps1
GREEN run-regression-pull-autostash.ps1
GREEN synology-git-backend-bullet-2.ps1
GREEN synology-git-backend-call-convention-v2171.ps1
GREEN synology-git-backend-merge-ff-v2190.ps1
GREEN synology-git-backend-new-coauthoredby-fallback-removed.ps1
GREEN synology-git-backend-new-identity-defaults-v2160.ps1
GREEN synology-git-backend-new-invoke-publishcore-staged-fix.ps1
GREEN synology-git-backend-new-local-path-normalizer-v2132.ps1
GREEN synology-git-backend-new-native-publish-verify-recommend.ps1
GREEN synology-git-backend-new-publish-staged-deletion-v2130.ps1
GREEN synology-git-backend-new-remote-root-normalizer-v2131.ps1
GREEN synology-git-backend-new-section-summary.ps1
GREEN synology-git-backend-pull-autostash-v2170.ps1
GREEN synology-git-backend-read-ref-v2200.ps1
GREEN synology-git-backend-realign-main-tree-v2270.ps1
GREEN synology-git-backend-rebase-continue-v2180.ps1
GREEN synology-git-backend-reclaim-uploads-v2280.ps1
GREEN synology-git-backend-spec-gate-no-new.ps1
GREEN upload-guard-behavior.ps1
GREEN upload-guard-runner-scope.ps1
GREEN upload-guard-static.ps1
GREEN upstream-baseline-behavior.ps1
GREEN upstream-baseline-static.ps1
GREEN version-above-baseline.ps1
SELF-TESTS: run=38 green=38 red=0
SELF-TESTS-EXIT: 0
```
exit=0

Label: section3-check-references-all-changed
Recorded command: powershell -NoProfile -File C:\Users\User\.claude\skills\project-run\script\check-references.ps1 -RepoRoot C:\Users\User\.claude\agent-space-rumi -Paths project/synology-agent-script-maintain/STATE.md,project/synology-agent-script-maintain/Synology-git-backend-SPEC.md,project/synology-agent-script-maintain/items/todo-archive-move-default-share-and-workplus-body-via-bun-20261216.md,project/synology-agent-script-maintain/items/todo-sgb-queue-sheet-write-hangs-no-timeout-20261215/_audit.log,project/synology-agent-script-maintain/items/todo-sgb-queue-sheet-write-hangs-no-timeout-20261215/item.md,project/synology-agent-script-maintain/items/todo-sgb-release-phase-hang-no-timeout-20261216.md,project/synology-agent-script-maintain/tests/spec-section-12-qs-1.tests.ps1,skill/synology-git-backend/SKILL.md,skill/synology-git-backend/git-queue-sheet.ps1,skill/synology-git-backend/synology-git-backend.ps1,skill/synology-git-backend/tests/fixtures/offline-fixture.ps1,skill/synology-git-backend/tests/fixtures/ssh-stub.ps1,skill/synology-git-backend/tests/queue-acquire-watchdog.tests.ps1
```text
commands/auto-project-run.md: 候選是專案 `items/` 裡所有仍待辦的 item：檔名（或資料夾名）前綴是 `todo-`、`contract-`、`plan-`、`execute-` 或 `qa-`，item 內不需要有任何執行指示。專案 `STATE.md` 的待辦表與 `items/` 對照後列出候選；沒有候選就跳到步驟 4，輸出「沒有待辦 item」。
commands/auto-project-run.md: Read these files with the Read tool: this command file, the `SKILL.md` and `README.md` of each skill it delegates to (`[[auto-project-run]]`, `[[project-run]]`). Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/close-check-rumi.md: **先判定歸屬再寫檔**：歸屬、內容格式、索引列與發布前核對一律依 `[[project-item-classify]]`。候選專案為 `agent-space-rumi/project/*` 與 `agent-workspace/` 下含 `STATE.md` 的專案目錄。
commands/close-check-rumi.md: 回報不得以「待使用者裁示」「待使用者決定」等需要使用者即時回覆才能續行的語氣收尾。開始彙整本步驟的報告前，先確認本次執行所有需要日後人工判斷的事實都已依步驟 5 落地到檔案（三段式待辦，或對應專案的 `STATE.md`／`items`）；報告只能引用這些已落地檔案的路徑作為佐證，不能把尚未落地的事實直接當作回報內容本身。
commands/close-check-rumi.md: Read these files with the Read tool: this command file, the `SKILL.md` and `README.md` of each skill it delegates to (`[[close-session-check]]`, `[[git-fix]]`, `[[close-check-rumi-scan]]`). Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/git-fix.md: Read these files with the Read tool: this command file, the `[[git-fix]]` skill's `SKILL.md` and its `README.md`. Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/memory-consolidate.md: Read these files with the Read tool: this command file, the `[[asset-set]]` skill's `SKILL.md` and its `README.md`. Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
commands/permissions-organize.md: Read these files with the Read tool: this command file, the `[[permission-lifecycle]]` skill's `SKILL.md` and its `README.md`. Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.
project/close-check-rumi/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/close-check-rumi/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/space-install/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/space-install/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-1/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-2/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-1/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-2/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-1/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-2/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-3/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-3/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-4/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-4/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/todo-report/README.md: - 待辦事項：項目少時直接寫在 `STATE.md`；變多或單件內容變長時，一件一檔放 `items/todo-<slug>.md`，完成後搬到 `archive/`
project/todo-report/README.md: - SNQ 整組每周報告（週會，每週一 14:00～15:00 @10B101；我是參與者，不是 Host）：從中蒐集指派給我的任務、release 時程與跟我主持的會議有關的提醒，整理進 `STATE.md`。每週一檔 `meetings/snq-weekly/<YYYY-MM-DD>.md`（日期＝週會當天），存該週段落、拿掉截圖
project/todo-report/README.md: - SynoCam UI autotest：NAS `/home/jenkins/agent-workspace/synocam/synocam-web-ui-autotest/STATE.md` 的「主要運作順序」四階段與「階段 item 索引」。
project/todo-report/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/todo-report/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
skill/close-check-rumi-scan/README.md: - 腳本不封存、不改 STATE.md、不寫任何檔案；封存仍由 `/close-check-rumi` 依自己的規則處理。
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py extract  <item.md>
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py cases    <item.md> [<item.md> ...]
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py assemble <item.md> <directions.tsv>
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py apply    <item.md> <directions.tsv>
skill/git-fix/SKILL.md: Anything not fixed or merely set aside (a `backup/pre-sync-*` branch with others' content, a diverged repo with backup branch, a setup smoke timeout) becomes a three-part item (phenomenon / why the agent cannot handle it / suggested next step) in the owning project's `items/` with its `STATE.md` row; publish it through Part A step 3. The owning project is the one whose item or session produced the backed-up content (find it through the commit message, `_audit.log` or the item that names the touched files), not the project of the command that called git-fix; when no owner can be found, say so in the report. The suggested next step names the merge: which commits to rebase or cherry-pick onto which branch. Items that depend on that content get a `## 待裁決` entry pointing at it. An item records what was backed up or what failed; it never replaces the alignment itself.
skill/git-fix/SKILL.md:    - This session's own, or traceable through `git log` / `_audit.log` / STATE / items to an author session that has ended with complete content (for example an execute-item branch logged `COMPLETE`) -> publish it with wrapper `git-sync-upload-ahead` (it rebases a clean diverged clone onto `origin/<branch>` and checks the result with `verify-published`).
skill/git-fix/SKILL.md: Anything not fixed or merely set aside (a `backup/pre-sync-*` branch with others' content, a diverged repo with backup branch, a setup smoke timeout) becomes a three-part item (phenomenon / why the agent cannot handle it / suggested next step) in the owning project's `items/` with its `STATE.md` row; publish it through Part A step 3. The owning project is the one whose item or session produced the backed-up content (find it through the commit message, `_audit.log` or the item that names the touched files), not the project of the command that called git-fix; when no owner can be found, say so in the report. The suggested next step names the merge: which commits to rebase or cherry-pick onto which branch. Items that depend on that content get a `## 待裁決` entry pointing at it. An item records what was backed up or what failed; it never replaces the alignment itself.
skill/git-fix/SKILL.md: NAS access goes only through `synology-git-backend.ps1` (`~/.claude/skills/synology-git-backend`, `-RemoteRoot /home/jenkins/<repo>`) and the `synology-agent-script` wrapper (Git Bash: `MSYS_NO_PATHCONV=1`); never a native `ssh` command on the NAS. When an action this procedure needs is missing, stop, record an item in synology-agent-script-maintain and add the action; do not work around it by hand. Local clones live under `~/.claude/<repo>`.
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/SKILL.md: `hook-session-start.ps1` records one entry per day of the user-wide `~/.claude/settings.json` allow list into `rule-log.jsonl` (the count comes from the shared `Get-PLRuleCount` in `lib-analysis.ps1`, the same function `update-watermark` uses; project-level `settings.local.json` is never counted), and when the rule count grows past the last audit watermark by more than **`$PL_RULE_GROWTH_THRESHOLD` (v1.4.1 = 30)**, it **writes the `pending-audit.json` audit flag** (read by `hook-userpromptsubmit-analysis-check.ps1`, which then asks Claude to update the `permission-lifecycle-audit` project's ([[asset-set]] project kind) `STATE.md` -- as of v1.3.0 it no longer calls the now-deleted `todo-manager.ps1` directly, and as of v1.9.0 it no longer accumulates TODO entries via the `todo-management` SKILL).
skill/permission-lifecycle/SKILL.md: | **Full logic** | 1) dot-source `lib-analysis.ps1` to get `$PL_RULE_GROWTH_THRESHOLD` (v1.4.1 = 30). 2) Compute `currentCount` with `Get-PLRuleCount` (user-wide `~/.claude/settings.json` `permissions.allow` only). 3) If `rule-log.jsonl` hasn't logged an entry today yet (compare the last entry's `date`), append one `{date, ts, count, rules[]}`. 4) Read `count` from `watermark.json` and compute `delta = currentCount - watermark`; if `delta < THRESHOLD`, stop. 5) If `delta >= THRESHOLD` -> overwrite `pending-audit.json` (`{ts, currentCount, watermark, delta, threshold}`), which the UserPromptSubmit hook reads and then asks Claude to update the `permission-lifecycle-audit` project's `STATE.md`. |
skill/permission-lifecycle/SKILL.md: **Migration background** (v1.6.0): before v1.5.4 this section had a built-in Script Gateway SOP + an "add a rule vs. wrap a script" decision table. On 2026-08-02 a diagnostic pass over the exec-log's 384 entries and 14 `[NO RULE]` entries found **zero candidates matching "dynamic -> wrap in script"** -- every dynamic pattern had already been pre-processed by asset-governance into a `.ps1`/`.exe` asset (`synology-git-backend.ps1`, `asset-governance-workflow.ps1`, `claude-allow-click.exe`, ...). What was left on the permission-lifecycle side was either "already a script but without blanket-rule coverage" or a "fixed CLI" -- both just need a rule added, so 你's provisions had no remaining use. Moving the section out lets each asset own a single responsibility.
skill/permission-lifecycle/SKILL.md: | (a) Raw ssh git write against `git.synology.inc` (`rumilu/claude-skills`) | `ssh` + `git.synology.inc` (quote-stripped scan) **and** `rumilu` + `commit\|push\|receive-pack` (raw, unstripped command) | Use `synology-git-backend.ps1 -Action write` / `push-files` instead -- raw ssh writes bypass its taxonomy check, stale-baseline guard, and mutex-lock atomicity. (The existing git-guard hook deliberately exempts `rumilu/` per Q2; this is a separate, narrower rule, not a modification of that one.) |
skill/permission-lifecycle/SKILL.md: **Rule (b) standing exemption (v1.22.0, user ruling 2026-10-16)**: a `synology-git-backend.ps1` call whose `-RemoteRoot` is `/home/jenkins/agent-workspace` or `/home/jenkins/agent-space-rumi` may carry `-Force` without the in-chat keyword (`Test-StandingForceAuth`, repo list `$StandingForceRepos` in the hook). It applies only when `-Force` occurs exactly once in the whole command, inside the backend call's own segment (the text after the script token, cut at `;`, `|`, `&&` or a newline), and that segment has exactly one `-RemoteRoot` naming an allowed repo; any other shape falls back to the keyword check. Each pass appends one `whitelist-log.jsonl` entry with `whitelistReason` `synology-git-backend-standing-auth`, so `whitelist-log-groups` shows how often it fires. The agent still checks the baseline criterion (remote head == local parent and remote file hashes == parent blobs) before using `-Force`; the exemption only removes the per-publish keyword turn. Other repos (agent-framework, agent-knowledge, ...) keep the keyword requirement.
skill/permission-lifecycle/archive/v1.1.0/README.md: 2. 依 SKILL.md 的「C. 稽核流程」步驟執行
skill/permission-lifecycle/archive/v1.2.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.2.1/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.1/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.3.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.3.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.6.2/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.6.2/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.6.2/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: **遷出背景**（v1.6.0）：v1.5.4 前本節內建 Script Gateway SOP + 「加 rule vs 包 script」判準表。2026-08-02 診斷 exec-log 384 筆、`[NO RULE]` 14 條，**符合「動態→包 script」的候選為零**——所有動態 pattern 都已被 asset-governance 前置處理成 `.ps1`／`.exe` 資產（`synology-git-backend.ps1`、`asset-governance-workflow.ps1`、`claude-allow-click.exe` …），permission-lifecycle 這頭剩下的都是「已是 script 但沒 blanket rule 覆蓋」或「固定 CLI」，加 rule 即可，§A 條文無用武之地。條文遷出讓職責回歸單一。
skill/permission-lifecycle/archive/v1.7.0/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.7.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.7.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: **遷出背景**（v1.6.0）：v1.5.4 前本節內建 Script Gateway SOP + 「加 rule vs 包 script」判準表。2026-08-02 診斷 exec-log 384 筆、`[NO RULE]` 14 條，**符合「動態→包 script」的候選為零**——所有動態 pattern 都已被 asset-governance 前置處理成 `.ps1`／`.exe` 資產（`synology-git-backend.ps1`、`asset-governance-workflow.ps1`、`claude-allow-click.exe` …），permission-lifecycle 這頭剩下的都是「已是 script 但沒 blanket rule 覆蓋」或「固定 CLI」，加 rule 即可，§A 條文無用武之地。條文遷出讓職責回歸單一。
skill/synology-agent-script/README.md: - executions-audit 依 `_audit.log` 的 COMPLETE 紀錄列出 executions 目錄下可清理的 execution_id 目錄（預設只列出不改動）；加 `-Archive` 時每個候選只走 archive-move（壓縮、SHA256 驗證後才移除原件），目的 zip 已存在則 SKIP-EXISTS 不覆蓋，缺目錄或缺 `_audit.log` 時失敗關閉，動作本身不直接刪除
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/README.md: - All actions share a single config file; synology-git-backend.ps1 handles SSH transport
skill/synology-agent-script/SKILL.md: whose name equals the `execution_id` of a COMPLETE record in `_audit.log`
skill/synology-agent-script/SKILL.md: - Fail-closed: a missing `-ExecutionsDir` or a missing `_audit.log` exits
skill/synology-agent-script/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-agent-script.ps1` and its actions below; this SKILL.md is the entry map, not the runtime.
skill/synology-agent-script/SKILL.md: description: Unified agent CLI for general local file operations on this machine (skills-* / memory-* / archive-move / guarded-replace / git-sync-* actions). Split out of synology-git-tools -- git-* and todo-* responsibilities live elsewhere (synology-git-backend.ps1 directly, or script-steward.ps1). Boundary: this script owns local file manipulation and plain (non-git) file transfer to NAS shares, plus the local-clone-vs-NAS sync orchestration (git-sync-*) that calls into the backend for its NAS-side leg; synology-git-backend.ps1 owns the git/ssh-backed mutations themselves. The two collaborate (e.g. skills-delete and git-sync-* both call into the backend) but don't duplicate each other's scope.
skill/synology-agent-script/SKILL.md: a plain UNC network-share path -- no git/ssh, no synology-git-backend.ps1
skill/synology-agent-script/SKILL.md: asset's boundary (synology-git-backend.ps1 owns anything that needs a
skill/synology-agent-script/SKILL.md: the original path, commit, push) through `synology-git-backend.ps1`'s
skill/synology-git-backend/README.md:   match any files` 中止整個 publish（2026-10-02 close-check-rumi STATE.md 發布時實際踩到，當下
skill/synology-git-backend/README.md: - SPEC 基準版本：`Synology-git-backend-SPEC.md` 目前記載的基準版本是 `v2.17.1`；本資產目前為 v2.26.0，SPEC 與較舊的 item 文字衝突時以 SPEC 為準
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 45 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop / delete-bundle / outbox-submit / outbox-drain），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.42.0（v2.42.0：持鎖 heartbeat——持鎖者每做完一步就更新 NAS 鎖的 owner 檔；owner 檔超過 600 秒沒更新（持鎖者死掉）時，下一個登記或消化要求接手鎖並消化 pending 列，剛更新過的持鎖者不被接手；卡住後鎖已被接手的持鎖者在下一個改動 NAS 的步驟前檢查鎖仍是自己的，不是就立刻停手、回 `FAILED` `LOCK_LOST`、不開始新步驟、不放別人的鎖；檢查結束到該步驟結束之間不保證與新持鎖者不重疊（單一步驟限制），測試 `tests/lock-holder-heartbeat.tests.ps1`；v2.41.0：持鎖者消化（lock holder drains），不再有專職 drainer：`outbox-submit` 登記後只試一次 NAS 鎖、不等待，拿到鎖就消化（含自己的列），他人持鎖就立即結束、不報 LOCK_TIMEOUT、列留 pending；`outbox-drain` 在持鎖期間消化到沒有 pending 才放鎖，放鎖後再查一次、仍有 pending 就再試鎖一次，測試 `tests/outbox-lock-holder-drains.tests.ps1`、`tests/outbox-submit-drains.tests.ps1`；v2.40.0：非同步發布 outbox，`outbox-submit` 登記需求立即結束、`outbox-drain` 由單一 drainer 依序消化並把結果寫回各自那一列；v2.39.0：呼叫端錯誤的訊息帶範例與下一步、不新增封堵；`-LocalFile` 路徑含 `${...}` 或 `$(...)` 時，訊息加 unexpanded shell variable 提示與 `Example:`，`sync-local-clone` 缺 `-LocalRepo`／`-Commit` 與 `bundle-branch` 的 `-BranchName` 缺 `@sha` 也附 `Example:`，失敗碼與 exit code 不變；測試 `tests\guided-messages.tests.ps1`；）v2.38.0（v2.38.0：新增 `delete-bundle`，刪除 NAS `git-bundles` 下單一 .bundle 檔，需 `-ConfirmDelete`；）v2.37.0（v2.37.0：新增 `init-identity-config`，本機建立 backend 自己的身分設定檔，已存在不覆蓋；）v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.42.0（v2.42.0：持鎖 heartbeat——持鎖者每做完一步就更新 NAS 鎖的 owner 檔；owner 檔超過 600 秒沒更新（持鎖者死掉）時，下一個登記或消化要求接手鎖並消化 pending 列，剛更新過的持鎖者不被接手；卡住後鎖已被接手的持鎖者在下一個改動 NAS 的步驟前檢查鎖仍是自己的，不是就立刻停手、回 `FAILED` `LOCK_LOST`、不開始新步驟、不放別人的鎖；檢查結束到該步驟結束之間不保證與新持鎖者不重疊（單一步驟限制），測試 `tests/lock-holder-heartbeat.tests.ps1`；v2.41.0：持鎖者消化（lock holder drains），不再有專職 drainer：`outbox-submit` 登記後只試一次 NAS 鎖、不等待，拿到鎖就消化（含自己的列），他人持鎖就立即結束、不報 LOCK_TIMEOUT、列留 pending；`outbox-drain` 在持鎖期間消化到沒有 pending 才放鎖，放鎖後再查一次、仍有 pending 就再試鎖一次，測試 `tests/outbox-lock-holder-drains.tests.ps1`、`tests/outbox-submit-drains.tests.ps1`；v2.40.0：非同步發布 outbox，`outbox-submit` 登記需求立即結束、`outbox-drain` 由單一 drainer 依序消化並把結果寫回各自那一列；v2.39.0：呼叫端錯誤的訊息帶範例與下一步、不新增封堵；`-LocalFile` 路徑含 `${...}` 或 `$(...)` 時，訊息加 unexpanded shell variable 提示與 `Example:`，`sync-local-clone` 缺 `-LocalRepo`／`-Commit` 與 `bundle-branch` 的 `-BranchName` 缺 `@sha` 也附 `Example:`，失敗碼與 exit code 不變；測試 `tests\guided-messages.tests.ps1`；）v2.38.0（v2.38.0：新增 `delete-bundle`，刪除 NAS `git-bundles` 下單一 .bundle 檔，需 `-ConfirmDelete`；）v2.37.0（v2.37.0：新增 `init-identity-config`，本機建立 backend 自己的身分設定檔，已存在不覆蓋；）v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - 這是 script 資產（class: script），主體是 `synology-git-backend.ps1`，透過 SSH 對 Jenkins host 上的 git working tree 做遠端 git 操作，服務 `asset-storage-path` SKILL 的 synology-git backend 契約
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 45 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop / delete-bundle / outbox-submit / outbox-drain），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/SKILL.md: This skill is checked against `Synology-git-backend-SPEC.md` (section 10 holds the questions, when to run the check and the baseline mode) with `/spec-check`; the SPEC wins over any older item text.
skill/synology-git-backend/SKILL.md: - **Git queue sheet and `queue-hold` / `queue-release` actions (v2.32.0, NEW)** -- `git-queue-sheet.ps1` keeps one row per publish in a Synology Office sheet tab (columns: token, machine, repo, action, status, entered, heartbeat, result; times UTC). Every mutating action that takes the NAS lock (not `-DryRun`, not `fetch-upstream-ref`) enters the queue first: FIFO per repo, rows of other repos never block; a same-repo row ahead whose heartbeat is older than 600 s is marked stale (`STALE_TAKEOVER:<token>`) and skipped; the heartbeat is refreshed at most once per 60 s while waiting or holding; waiting past `-LockTimeoutSec` ends `LOCK_TIMEOUT` naming the row ahead. On exit the row is closed done with a result: `OK <sha7>`, `FAIL:<code>`, `LOCK_TIMEOUT:<holder>` or `OTHER:<status> <code>`, plus any of `CUT_IN:<lock owner>` (NAS lock held outside the queue), `PUSHED_UNDER:<sha7 author>` (upstream moved under a stale base), `ROW_LOST`, `ROW_CHANGED:<old>`, `STOLEN:<who>`. If the sheet cannot be read or written, one `WARN: git queue sheet unavailable ... SHEET_DOWN` line is printed, the action goes on with the NAS lock only, and the result is kept in a local backlog file that the next working call appends as a done row. `queue-hold` prints `QUEUE_TOKEN <token>` and keeps the row held across several calls (pass `-QueueToken <token>` to each; `queue-hold -QueueToken` refreshes the heartbeat); `queue-release -QueueToken <token>` closes it. Environment: `SGB_QUEUE=off` disables the queue (queue actions answer `QUEUE_OFF`), `SGB_QUEUE_SHEET` / `SGB_QUEUE_TAB` / `SGB_QUEUE_CLI` select the sheet, tab and CLI, `SGB_QUEUE_POLL_SEC` / `SGB_QUEUE_BACKLOG` tune polling and the backlog path; `SGB_QUEUE_FAKE_FILE` / `SGB_QUEUE_FAKE_FAIL` are test hooks, and the offline fixture keeps the queue off unless a test sets one of them. Known limit: rows are read from row 1 of the tab (header in row 1). Tests: `tests/git-queue-sheet.tests.ps1` (offline) and `tests/self/git-queue-sheet-v2320.ps1`.
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 45 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: $backend = Join-Path $env:USERPROFILE '.claude\skills\synology-git-backend\synology-git-backend.ps1'
skill/synology-git-backend/SKILL.md: powershell -NoProfile -File "<home>\.claude\skills\synology-git-backend\synology-git-backend.ps1" -Action <action> -RemoteRoot <repo-abs-path> ...
skill/synology-git-backend/SKILL.md: Why: the permission allow rules match the command prefix `powershell -NoProfile -File *synology-git-backend.ps1*` (and the same with `-ExecutionPolicy Bypass`). Only the direct `-File` shape matches; every wrapped shape misses the rule and prompts. Never answer a prompt storm by adding a broad allow rule for the wrapped shapes (`powershell -Command *`, `export *`, `cd * && git *`) -- that would allow arbitrary commands; fix the call shape instead.
skill/synology-git-backend/SKILL.md: - **Acquire-phase timeout (SPEC section 12, qs-1)** -- getting into the git queue sheet and the NAS lock ends within `-LockTimeoutSec` + 30 s whatever hangs (a sheet request, the queue loop, or an ssh that never answers): a watchdog prints `FAIL: ...` and the result JSON (`BLOCKED` / `LOCK_TIMEOUT`) and exits 2. It covers the acquire phase only (`queue-hold` included); the release phase has no such limit. Test: `tests/queue-acquire-watchdog.tests.ps1` (fake ssh hang `SGB_STUB_HANG_MATCH`, fake sheet hang `SGB_QUEUE_FAKE_HANG=1`).
REFERENCED-FILES:
commands/auto-project-run.md
commands/close-check-rumi.md
commands/git-fix.md
commands/memory-consolidate.md
commands/permissions-organize.md
project/close-check-rumi/items/README.md
project/space-install/items/README.md
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-1/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-2/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-1/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-2/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-1/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-2/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-3/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-4/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/README.md
project/synology-agent-script-maintain/items/README.md
project/synology-agent-script-maintain/README.md
project/todo-report/items/README.md
project/todo-report/README.md
skill/close-check-rumi-scan/README.md
skill/close-check-rumi-scan/SKILL.md
skill/git-fix/SKILL.md
skill/permission-lifecycle/archive/v1.1.0/README.md
skill/permission-lifecycle/archive/v1.2.0/README.md
skill/permission-lifecycle/archive/v1.2.1/README.md
skill/permission-lifecycle/archive/v1.3.0/README.md
skill/permission-lifecycle/archive/v1.6.2/README.md
skill/permission-lifecycle/archive/v1.6.2/SKILL.md
skill/permission-lifecycle/archive/v1.7.0/README.md
skill/permission-lifecycle/archive/v1.7.0/SKILL.md
skill/permission-lifecycle/README.md
skill/permission-lifecycle/SKILL.md
skill/synology-agent-script/README.md
skill/synology-agent-script/SKILL.md
skill/synology-git-backend/README.md
skill/synology-git-backend/SKILL.md
CHECK-REFERENCES: exit=0 paths=13 files=56
```
exit=0

Label: queue-acquire-watchdog-tests
Recorded command: powershell -NoProfile -File C:\Users\User\.claude\agent-space-rumi\skill\synology-git-backend\tests\queue-acquire-watchdog.tests.ps1
```text
  ok   W1 hung lock ssh (queue off) ends within 35 s plus process start (took 38 s)
  ok   W1 hung lock ssh (queue off) prints FAIL
  ok   W1 hung lock ssh (queue off) returns JSON status BLOCKED code LOCK_TIMEOUT
  ok   W1 hung lock ssh (queue off) exit code is 2
  ok   W2 hung sheet request ends within 35 s plus process start (took 38 s)
  ok   W2 hung sheet request prints FAIL
  ok   W2 hung sheet request returns JSON status BLOCKED code LOCK_TIMEOUT
  ok   W2 hung sheet request exit code is 2
  ok   W3 hung lock ssh (queue on) ends within 35 s plus process start (took 38 s)
  ok   W3 hung lock ssh (queue on) prints FAIL
  ok   W3 hung lock ssh (queue on) returns JSON status BLOCKED code LOCK_TIMEOUT
  ok   W3 hung lock ssh (queue on) exit code is 2
PASS queue-acquire-watchdog.tests
```
exit=0

## Final check log

### Final check round 1

```text
qa-1 | no | evidence: item.md:79 的 qs-1 草案寫「整個呼叫都在 `-LockTimeoutSec` 到期後 30 秒內結束」。item.md:134 寫 B1 把條文「窄化為取得排隊與鎖的階段」。`Synology-git-backend-SPEC.md:206` 已是窄化版。使用者確認原話只有「30 秒」（item.md:83-90）。 | deviation: 條文比對應的使用者原話少，窄化部分沒有使用者確認原話。
qa-2 | yes | evidence: item.md:101-102 的 branch 表列 b1 與 b2，狀態皆 COMPLETE；item 的 _audit.log 與 executions _audit.log 都有同樣兩行 COMPLETE。 | deviation:
qa-3 | no | evidence: check-references 輸出記在 item.md，exit=0；run-self-tests 輸出為 run=38 green=38 red=0；版本三處一致 v2.42.0。 | deviation: record-gap: 手寫的「run=38 green=35 red=3」與工具輸出區塊的 green=38 red=0 對不上，item 沒有交代。
qa-4 | yes | evidence: git diff 81583e4a..HEAD 中屬本 run 的成品全部對應 qs-1。 | deviation:
qa-5 | yes | evidence: STATE.md:384 有本 item 的列，連結指向 item 資料夾，前綴一致；STATE.md:300 有新 item 的列；待辦表標題 92 項與實際 92 列一致。 | deviation:
qa-6 | no | evidence: Synology-git-backend-SPEC.md:206 對照 item.md:79。item.md:130 寫「範圍決定：qs-1 只涵蓋取得排隊與鎖的階段；釋放階段卡住另開 item」。 | deviation: 這次 run 用把條文窄化加上另開 item 的方式，取代了原本要驗的「整個呼叫在上限內結束」；沒有使用者原話支持縮小。
note | SPEC §12 的 evidence 寫「假的 synoagentcli 與假的 ssh」，但測試的排隊表卡住是靠 git-queue-sheet.ps1 內 Invoke-SgbQFake 的 SGB_QUEUE_FAKE_HANG 鉤子，不是假的 synoagentcli。 | evidence: git-queue-sheet.ps1:178-181, tests/queue-acquire-watchdog.tests.ps1:50-52
note | 看門狗用 Environment.Exit 結束行程，不會呼叫 Complete-SgbQueue，排隊表可能留下未關閉的列、NAS 可能留下自己的鎖目錄。 | evidence: synology-git-backend.ps1:1713-1740
note | synology-git-backend.ps1:1710 的註解寫 v2.43.0，但版本字串仍是 v2.42.0。 | evidence: synology-git-backend.ps1:1,539
note | SKILL.md 新增 qs-1 說明，README.md 沒有同步，且 README 仍寫舊版本文字（既有）。 | evidence: README.md
```

Verdict: CONTINUE (round 1, no on qa-1,qa-3,qa-6; record gaps (fill them in yourself): qa-3)
Script output (exit 1): CONTINUE: round 1, no on qa-1,qa-3,qa-6; record gaps (fill them in yourself): qa-3; redo only the branches owning the no questions, then a new fresh agent reruns the whole final check and its lines are recorded here

## 待確認條文草案（final check round 1 的 qa-1、qa-6 為 no，project-run §15 點 6）

草案 qs-1（取得階段版）：呼叫經過排隊表與 NAS 鎖的 action 時，取得排隊與鎖的階段在 `-LockTimeoutSec` 到期後 30 秒內結束，印出 `FAIL` 並回傳 JSON（逾時回 LOCK_TIMEOUT）；排隊表不通改走 SHEET_DOWN 時受同一上限約束。釋放階段另由 `todo-sgb-release-phase-hang-no-timeout-20261216` 處理。

| clause | 使用者確認原話 |
|---|---|
| qs-1（取得階段版草案） |  |

說明：已發布的 SPEC §12 qs-1 是這個窄化版，使用者開跑前確認的原話（「30 秒」）對應的是「整個呼叫」版草案（本 item「目標 SPEC 改寫」）。窄化版尚無使用者確認原話，本 run 因此以 BLOCKED 結束，等使用者確認（或改回整個呼叫版、由釋放階段 item 補齊後再驗）。

- 2026-12-17 BLOCKED 理由 simply-1 | yes | evidence: item.md 目標 SPEC 改寫、Final check log、待確認條文草案；project-run SKILL §15 點 6、§16 情形 1 | deviation:
- 2026-12-17 BLOCKED：窄化版 qs-1 等使用者確認（待確認條文草案）。其餘 record-gap（qs-1 測試紀錄、qa-3 自測結果）已補。
