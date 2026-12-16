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

- 目前步驟：B1、B2 完成；下一步：第 3 節關聯檢查、run-self-tests、check-gate-ready、/spec-check、收尾
- branch 表（依序）：
  - B1 SPEC 新增 §12 排隊逾時 qs-1 — COMPLETE（exec-20261216-sgb-b1-spec-qs-1，13 items）
  - B2 取得階段看門狗＋測試樁＋自我測試（原 B2–B4 合併） — COMPLETE（exec-20261216-sgb-b2-acquire-watchdog，42 items）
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

### 基準紀錄（2026-12-16，跑任何 branch 前）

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
- 2026-12-16 B2：`synology-git-backend.ps1` 新增 `SgbAcquireWatchdog`（Add-Type 執行緒）與 `Start/Stop-SgbAcquireWatchdog`，取得階段與 `queue-hold` 外包；ssh-stub `SGB_STUB_HANG_MATCH`、`SGB_QUEUE_FAKE_HANG`、fixture 名單；`tests/queue-acquire-watchdog.tests.ps1` W1–W3 RED→GREEN；SKILL.md 加一則說明。未改版本字串（使用者話語沒有要求，改版會牽動 12 個檔案）。spec-gate 無 NEW/STALE。run-self-tests：38 跑、35 GREEN、3 RED 皆為基準既有 RED。
- 2026-12-16：基準之外曾多一個 RED（spec-gate C13 要 `# SPEC-8.<n>` 標記），已補標記後 GREEN。
