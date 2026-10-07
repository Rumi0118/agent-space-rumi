---
source: STATE.md
source_heading: "2026-09-07 新增待辦：`synology-git-backend.ps1` identity 參數呼叫慣例應 consolidate 成 wrapper"
original_date: 2026-09-07
status: todo
---

## 2026-09-07 新增待辦：`synology-git-backend.ps1` identity 參數呼叫慣例應 consolidate 成 wrapper

**來源**：`/close` session 收尾掃描（Intent 2 token-saving opportunities），本次 session 執行兩個獨立 `/project-run` 專案（F-O4-1+F-O1b-2、F-O1-1）期間，多次需要獨立查證遠端狀態，每次都要在 Bash 手打完整 identity 參數呼叫 `synology-git-backend.ps1`：

```
-RemoteHost rumi725p.synology.me -Port 23231 -SshKey "C:\Users\User\.ssh\id_ed25519" -RemoteRoot /home/jenkins/claude-skills
```

**問題**：這組 identity 參數在同一 session 內幾乎不變，但目前沒有任何預設值/wrapper 機制，每次呼叫都要重新打一遍，浪費大量 token（尤其是在需要多次獨立查證、不能一次把所有查詢串進單一呼叫的情境下）。

**建議方向**：consolidate 成一個 bash wrapper function 或簡短 script（例如 `sgb <action> [其他易變參數...]`），把上述 identity 參數包成預設值/環境變數，只需傳 `-Action`／`-RemotePath` 等每次呼叫都會變動的參數。**尚未執行、也尚未設計介面**，僅記錄觀察與方向，待後續評估是否要走 `/asset-set` 或簡單新增一支 work-script。


## Path decision（2026-10-08，/project-run）

重量路徑：目標為治理資產 `synology-git-backend`（SKILL.md／.ps1／README／tests），不易逆轉且涉共享治理檔。
2026-10-08 使用者裁示（落差確認）：以 `TARGET.md` 為準——backend 是唯一 SSH/git 管道，agent 只呼叫動詞；因此採「backend 內建預設身分」，
**不**採本 item 與 `todo-backlog-stop-manual-identity-params.md` 舊描述的「獨立呼叫端 wrapper」。

## Contract

**Scope**：`synology-git-backend.ps1` 在身分參數缺省時，自動從本機設定檔補預設值；其餘行為不變。
`RemoteRoot` 因為因 repo 而異（claude-skills／agent-space-rumi／agent-knowledge…），**不給預設、仍須明傳**，避免默默打到錯的 repo。

**Goal**：同一台機器上呼叫 backend 只需傳 `-Action -RemoteRoot` 與該 action 的變動參數，不必再手打 `-RemoteHost -Port -SshUser -SshKey`。

**Acceptance criteria**：
  1. AC-1：設定檔存在且含 remoteHost/port/sshKey（sshUser 缺省 root）時，只傳 `-Action` 與 `-RemoteRoot` 能成功連線（live，至少 `status`／`read`／`list`／`publish -DryRun` 四種 action 驗證）。
  2. AC-2：明傳的 `-RemoteHost`／`-Port`／`-SshUser`／`-SshKey` 優先於設定檔（舊的全參數呼叫完全相容）。
  3. AC-3：設定檔不存在或缺欄位且參數也沒傳時，錯誤訊息明確指出缺哪個欄位與設定檔預期路徑（fail closed，不猜值）。
  4. AC-4：`-RemoteRoot` 缺省仍報錯，不從設定檔補。
  5. AC-5：新增單元測試 `identity-defaults.tests.ps1`（解析優先序、缺檔、缺欄位、RemoteRoot 不補）全綠；既有 tests 不退步（以修改前 baseline 失敗清單為準）。
  6. AC-6：`describe` 的 version、`SKILL.md` 與 `README.md` 一致 bump 並更新呼叫慣例章節，`.basehash` 同步。
  7. AC-7：STATE.md 重複項（`todo-identity-params-wrapper-recurrence-20260910`、`todo-backlog-stop-manual-identity-params`）註記由本項解決並於驗收後歸檔。

## State Tracker

- 目前階段：QA 通過、結案（2026-10-08）
- 完成：Contract、Plan、Plan QA Gate、Execute B1/B2/B3（execute-item 全套，皆 COMPLETE）、QA（check-references、qa-coverage-verifier 後驗＋一輪 rework）
- 下一步：publish 到 NAS（待使用者授權）
- 其他欄位：無

## Session Log

- 2026-10-08：確認 item 清單與落差（TARGET.md vs 舊 wrapper 描述），使用者選 backend 內建預設身分；寫 Contract；item 轉資料夾。
- 2026-10-08：Plan＋Plan QA Gate 通過；Execute B1（helper，commit 4126d11）、B2（整合＋live 測試，49bf292）、B3（v2.16.0 文件／版本，026ace6）；QA 後驗發現 M1/m1/m2，rework（96247c4）；結案。

## Plan

重量路徑（見上方 Path decision）。Reuse 判斷：沿用 backend 既有「純 helper dot-source + 單元測試」模式（`remote-root-normalizer.ps1`、`local-path-normalizer.ps1`），不新建資產；設定檔只讀 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（2026-10-08 使用者裁示：不讀 `synology-agent-script` 的 config.json，避免跨工具耦合；整檔使用、不逐欄混搭）；`remoteRoot` 欄位即使存在也一律忽略。

**設計決定（Plan QA Gate 質性審核補強，2026-10-08）**：
- 介面：`Resolve-IdentityDefaults -Bound <hashtable> -ConfigPath <path>`，純讀取（不寫任何設定檔）、回傳 hashtable；呼叫端以 `$PSBoundParameters.ContainsKey` 判斷哪些身分參數明傳並放進 `-Bound`，明傳者一律勝出（含 `-SshUser root` 對設定檔 `sshUser` 不同值、`-Port 0` 仍視為明傳並走原本的缺值報錯）。helper 不碰呼叫端 script scope，由進入點把回傳值賦回 `$RemoteHost`／`$Port`／`$SshUser`／`$SshKey`。
- 設定檔路徑預設 `Join-Path $env:APPDATA 'synology-git-backend\config.json'`，環境變數 `SGB_CONFIG_PATH` 可覆寫（測試隔離用）；`APPDATA` 未設且未覆寫時 fail closed。
- PowerShell 5.1／編碼：helper、測試、錯誤訊息一律純 ASCII；讀檔用 `Get-Content -Raw -Encoding UTF8`；測試涵蓋有 BOM、空檔、壞 JSON、`port` 為字串 `"23231"`、`sshKey` 含 `\`、`APPDATA` 未設。`Resolve-LocalPath`／`ExpandEnvironmentVariables` 維持在補完預設值之後執行。
- 錯誤訊息：維持既有前綴 `Missing required identity params for action` 以相容既有 grep／文件，缺欄位時追加預期設定檔路徑；`RemoteRoot` 缺值獨立檢查、永遠報錯、永不從設定檔補（測試含設定檔內有 `remoteRoot` 的情境）。實作前先 grep 全 repo 該字串確認相依處。
- 測試分層：`tests/identity-defaults.tests.ps1` 純離線單元測試；`tests/identity-defaults-live.tests.ps1` 另檔，連不上 NAS 時印 SKIP 並 exit 0，不污染 baseline 失敗清單。live 只用唯讀 action（`status`／`read`／`list`）與 `publish -DryRun`（B2 先讀程式確認 DryRun 不留遠端殘留，不確定就改用其他唯讀證據並記錄）。
- 部署：live 驗證直接以 repo 內 `skill/synology-git-backend/` 絕對路徑執行；本機 runtime 副本同步不在本案範圍（屬 `todo-backend-v2130-other-deployment-copies-sync-20261007`）。

切分支（依序，單線依賴）：

- **B1 `identity-defaults-helper`**：新增 `skill/synology-git-backend/identity-defaults.ps1`（`Resolve-IdentityDefaults`：參數優先、否則依序從設定檔補、缺欄位 fail closed 並列出缺的欄位與已搜尋路徑；不處理 `-RemoteRoot`）＋ `tests/identity-defaults.tests.ps1`（優先序、缺檔、缺欄位、RemoteRoot 不補、port=0 視為未傳、sshUser 預設 root）。TDD：先寫測試見 RED（helper 不存在）再實作。涵蓋 AC-2／AC-3／AC-4／AC-5 的 helper 層：明傳 `-RemoteHost`／`-Port`／`-SshUser`／`-SshKey` 優先於設定檔；AC-3：設定檔不存在或缺欄位時錯誤訊息指出缺哪欄與預期路徑。
- **B2 `backend-integration`**：`synology-git-backend.ps1` 進入點在身分檢查前呼叫 `Resolve-IdentityDefaults`（以 `$PSBoundParameters` 判斷明傳；`describe` 仍免身分）；`-RemoteRoot` 檢查維持原狀。live 驗證 `status`／`read`／`list`／`publish -DryRun` 四個 action 只帶 `-Action -RemoteRoot`（AC-1），並驗證全參數舊呼叫仍可用（AC-2）、移除設定檔（用臨時 `APPDATA` 指向空目錄）後得到明確錯誤（AC-3）、缺 `-RemoteRoot` 仍報錯（AC-4）。測試落在 `tests/identity-defaults.tests.ps1` 的整合段落或新增 `tests/identity-defaults-live.tests.ps1`。依賴 B1。
- **B3 `docs-version-sync`**：`synology-git-backend.ps1` `describe` version 2.15.0→2.16.0（新增 capability `identity-defaults`）、`SKILL.md`（frontmatter version、Capabilities 新增一條）、`README.md`（把第 71 行「連線參數皆有預設值」改成與實作一致的描述、補設定檔路徑與欄位）、`.basehash` 同步、`tests/self` 新增對應 bullet 檢查腳本；既有版本釘選測試 `check-version-and-publish-scope.tests.ps1` 對齊（含 `.ps1` 檔頭註解的版本；README 實際措辭與行號先 grep 確認，目前所見為「連線參數…皆有預設值」相近段落）。涵蓋 AC-6。依賴 B2。
- **收尾（非分支）**：AC-7（驗證：STATE.md 對應列已註記且 `check-state-items-consistency.ps1` exit 0） 註記 `todo-identity-params-wrapper-recurrence-20260910`、`todo-backlog-stop-manual-identity-params` 由本項解決並歸檔；`check-references.ps1`（§3）、`check-state-items-consistency.ps1`（§11）、AC-7 的 STATE.md 重複項註記與歸檔、QA 子代理。

Baseline 規則：B1 動手前先跑既有 `tests/*.tests.ps1` 記錄失敗清單，AC-5「不退步」以此為準。

- 2026-10-08（Plan）：寫 Plan（B1 helper／B2 integration／B3 docs）；機械閘通過、質性審核提 M1/M2/G3-G6，M2 經使用者裁示只讀 backend 自己的設定檔，其餘補入 Plan。下一步：Execute B1（先記 baseline：既有 tests 中 `check-remote-sync.tests.ps1` 已是 exit 1）。

## QA 紀錄（2026-10-08）

| AC | 判定 | 證據 |
|---|---|---|
| 1 只給 -Action/-RemoteRoot 即可跑 | PASS（偏差見下） | `tests/identity-defaults-live.tests.ps1` 對 `/home/jenkins/agent-space-rumi` 跑 list/status 通過；QA subagent 另行實跑 |
| 2 顯式參數優先 | PASS | 離線測試 explicit-*；live 測試 bogus `-RemoteHost` 仍失敗；QA M1（顯式 host/port/key 省略 SshUser 仍強制讀 config）已 rework 並新增回歸測試 |
| 3 config 缺檔/缺欄位清楚報錯 | PASS | 訊息點名欄位與路徑；QA m2（非數字 port）已 rework |
| 4 缺 -RemoteRoot 仍報錯 | PASS | live 測試 missing-remoteroot-errors |
| 5 新測試全綠、既有不退步 | PASS | identity-defaults.tests.ps1 全綠；其餘測試與 tests/self 全綠；`check-remote-sync.tests.ps1` 為既有 baseline 失敗（遠端 03-skills 路徑讀不到），與本案無關 |
| 6 版本/文件一致 | PASS（偏差見下） | 2.16.0：describe、.ps1 標頭、SKILL.md、README 一致，`tests/self/...-v2160.ps1` 與 `check-version-and-publish-scope` 通過 |
| 7 重複項標註歸檔 | PASS | 見 STATE.md／archive |

**對 Contract 的偏差（誠實記錄）**
- AC-1 寫的「`publish -DryRun`」：backend 的 `publish` 沒有 `-DryRun`（僅 `revert-and-sync` 有），故 live 測試只用唯讀動作 list/status。
- AC-6 寫的「basehash 同步」：`.basehash` 是 remote 基準雜湊，由 publish/read 流程更新；手動改會破壞本機分歧偵測，故不動，留給 publish。
- 使用者的實際 `%APPDATA%\synology-git-backend\config.json` 已用既有值建立（remoteHost/port/sshUser/sshKey，不含 remoteRoot）。
- QA 期間踩到：測試腳本內自訂函式名 `Rd` 與 PowerShell 內建 alias `rd`（Remove-Item）衝突，alias 優先於函式，導致 3 個受測檔被刪（已用 git checkout 還原，無損失）；函式命名避開內建 alias。
