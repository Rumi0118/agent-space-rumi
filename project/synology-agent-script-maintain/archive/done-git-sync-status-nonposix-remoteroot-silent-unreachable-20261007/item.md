---
source: items/todo-git-sync-upload-ahead-force-not-forwarded-20261006.md（AC-4 前置，2026-10-07）
source_heading: "git-sync-* 在 RemoteRoot 被 Git Bash 路徑轉換後靜默回報 NAS_UNREACHABLE"
original_date: 2026-10-07
status: todo
---

## RemoteRoot 被 MSYS 路徑轉換時，`git-sync-status` 靜默回報 `NAS_UNREACHABLE`

**現象**：從 Git Bash 直接呼叫 `powershell ... -RemoteRoot /home/jenkins/agent-space-rumi`，MSYS 會把引數轉成
`C:/Program Files/Git/home/jenkins/...`。`Get-NasLeg` 因 RemoteRoot 不以 `/` 開頭而「為了讓本機測試不連網」
直接短路成 `reachable=false`，與真的連不上 NAS 的輸出完全相同，繞了一圈才查出（本次約耗 6 次呼叫）。

**因應**：呼叫前設 `MSYS_NO_PATHCONV=1`，並以 Windows 路徑引用 .ps1。

**建議方向**：`Get-NasLeg` 對「非 POSIX RemoteRoot」輸出明確警告（例如 `RemoteRoot is not a POSIX path`），
或在 classification 區分 `NAS_UNREACHABLE` 與「參數無效」；保留本機測試短路但不再靜默。範圍：`synology-agent-script`。

## Contract（2026-10-07，`/project-run`）

**路徑判定**：heavy path——動 `synology-agent-script` 治理資產（script／SKILL.md／README／版本 v1.3.3 → v1.3.4）。

**現況核實**：`Get-NasLeg`（`script/synology-agent-script.ps1:539`）對不以 `/` 開頭的 RemoteRoot 直接回 `reachable=false`，與真的連不上 NAS 輸出相同；從 Git Bash 呼叫時 `-RemoteRoot /home/...` 被 MSYS 改成 `C:/Program Files/Git/home/...` 即觸發，且無任何提示。保留短路是為了本機測試（以 Windows 路徑 fixture）不連網，不可破壞。

**Scope**：僅 `Get-NasLeg` 的非 POSIX 分支加明確警告；不改 classification 值、不改 JSON 輸出結構、不改 backend、不自動還原路徑（還原屬 backend `Resolve-RemoteRoot` 職責）。

**Goal**：非 POSIX RemoteRoot 不再靜默：呼叫者看到一行警告說明原因與解法，且 stdout（JSON）不受污染。

**驗收標準**
  1. `AC-1` 單元測試：`Get-NasLeg` 對 `C:/Program Files/Git/home/x`、`C:\tmp\fixture`、空字串以外之非 `/` 開頭值，回傳 `reachable=false` 且發出警告（stream 3，內含 `not a POSIX path` 與 `MSYS_NO_PATHCONV`／`//` 解法）；RED 先行。
  2. `AC-2` 對 POSIX RemoteRoot 的行為不變（不發警告；以 stub 取代 Invoke-Backend 驗證走連線分支）；空 RemoteRoot 不誤報該警告。
  3. `AC-3` 無回歸：`tests/*.tests.ps1` 與 `tests/self/*` 相對先前基準無新增失敗；`git-sync-status -JsonOut` 的 stdout 仍為可解析 JSON。
  4. `AC-4` 治理落地：版本 v1.3.4（header／describe／SKILL.md 一致）；版本釘死的自測（`script-version-v1-3-3.ps1`、`skill-md-seven-classifications.ps1`）改為 v1.3.4 並沿用「Supersedes」慣例；SKILL.md／README 記載警告行為；ASCII 檢查（`ps1-ascii-and-portability.ps1`）通過。
  5. `AC-5` 實機：以 Git Bash 預設路徑轉換呼叫 `git-sync-status`，輸出含警告且 JSON 可解析。
  6. `AC-6` 結案：item 歸檔、STATE 改列、consistency exit 0、發布 NAS。

## Plan

**Reuse**：不新增檔案；沿用現有 `Get-NasLeg` 與 `tests/git-sync-status.tests.ps1` 的 dot-source（`-Action describe`）測試模式，新增 `tests/self/nas-leg-nonposix-warning.ps1`（與 `nas-unreachable-classification.ps1` 同型）。

- Branch B1 `nonposix-warning`（TDD）：先寫測試對現行程式 RED，再於 `Get-NasLeg` 非 POSIX 分支加 `Write-Warning`（ASCII 訊息），GREEN。對應 AC-1、AC-2。
- Branch B2 `version-docs-live`（依賴 B1）：版本 v1.3.4（header 註記、describe、SKILL.md）、兩支版本自測更新（v1-3-3 → v1-3-4 改名承接）、SKILL.md／README 說明；全套測試比對基準；Git Bash 實機驗證。對應 AC-3、AC-4、AC-5。
- 結案 AC-6 於 closeout。

## Plan QA 修訂（2026-10-07，qa-coverage-verifier 審查後；以下取代前述 Contract／Plan 的衝突處）

**審查發現（Blocker）**：PS 5.1 子行程中 `Write-Warning` 落在 stdout 且前綴本機化／CP950 亂碼；而 `tests/git-sync-status.tests.ps1`（行 84/91/106/114/165）以 `2>&1` 取輸出並 `ConvertFrom-Json`，且 RemoteRoot 用 Windows temp fixture 路徑——對所有非 POSIX 值一律警告會令這些測試與 JSON 輸出壞掉。

**修訂設計**
- 警告**只針對「已知 MSYS 改寫特徵」**：RemoteRoot 符合 `^[A-Za-z]:[\/](Program Files( \(x86\))?[\/]Git|Git|msys64|msys2|cygwin64|cygwin)[\/]`（與 backend `Resolve-RemoteRoot` 同一組前綴）。Windows temp／其他 fixture 路徑維持原本靜默短路——本機測試不受影響、不需改測試。
- 警告走 **stderr**（`[Console]::Error.WriteLine`，ASCII 訊息，不用 `Write-Warning`），訊息含 `not a POSIX path`、`MSYS_NO_PATHCONV=1`、`//home/...` 解法；先確認 backend 實際接受 `//home/...`（v2.13.1 `Resolve-RemoteRoot` 已處理）。
- 分類值與 JSON 結構不變；`2>&1` 的呼叫端本來就會收到 stderr，故僅在真正踩到 MSYS 改寫時才出現。

**修訂後驗收（取代 AC-1／AC-2／AC-5，其餘不變）**
  1. `AC-1R` 單元：`Get-NasLeg` 對 `C:/Program Files/Git/home/x`、`C:\Program Files\Git\home\x`、`D:/msys64/home/x`、`C:/Program Files (x86)/Git/home/x` 發警告（stderr，含 `not a POSIX path`、`MSYS_NO_PATHCONV`、`//`）並回 `reachable=false`；RED 先行。
  2. `AC-2R` 單元：Windows temp fixture 路徑、`$null`、空字串、相對 `home/x`、UNC、`//home/x` 不發警告且回 `reachable=false`（短路行為不變）；POSIX `/home/x` 不警告且走連線分支（stub Invoke-Backend）。
  3. `AC-5R` 實機：Git Bash 預設路徑轉換下 `git-sync-status -JsonOut ... 2>/dev/null` stdout 為可解析 JSON，`2>&1 >/dev/null` 看得到警告。
- AC-3 前置：B1 動手前先全套跑一次記錄基準（`execution/baseline.txt`）；AC-4 以全量 grep `1.3.3` 窮舉待更新的測試與文件。

## Execute / QA 紀錄

- Execute：B1 `nas-leg-msys-warning.ps1` RED→GREEN；B2 版本 v1.3.4（header／describe／SKILL.md），版本自測 v1-3-3 改名承接為 v1-3-4。全套測試與 baseline 相同（僅既有失敗 `asset-set-suite-reverified`、`land-skill-and-script-match-draft`），另加新測試 PASS。
- AC-1R／AC-2R PASS：5 種 MSYS 前綴發 stderr 警告；temp fixture、`D:/work/fixture`、空字串、`$null`、`home/x`、UNC 靜默。註：原 AC-2R 的 `//home/x` 以 `/` 開頭會走 backend 分支（不會 `reachable=false`），該案例不屬於 Get-NasLeg 非 POSIX 分支，不列入靜默案例（QA 指出 Contract 該條自相矛盾，此處更正）。
- AC-3 PASS：既有 git-sync-status 測試未受影響。AC-4 PASS：版本三處一致；SKILL.md 記載警告行為；README 不含 git-sync 內容，無需更新。
- AC-5R PASS（實機 Git Bash，預設路徑轉換）：`-RemoteRoot /home/jenkins/...` 被改寫後，stdout 為單行可解析 JSON、警告僅出現於 stderr。
- QA：check-references 僅關聯 SKILL.md（已更新）；check-state-items-consistency exit 0；qa-coverage-verifier 無 Blocker/Major，Minor 1（版本自測正則點號未跳脫）已修回 `v1\.3\.4` 並重跑 PASS，Minor 2／3 如上更正。
