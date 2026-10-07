---
source: STATE.md
source_heading: "待辦 (sub-item: lines 436-441)"
original_date: n/a
status: todo
---

- [ ] **`synology-git-backend.ps1` 呼叫需搭配 `MSYS_NO_PATHCONV=1`，否則 git-bash 自動路徑轉換會炸掉 unix 風格路徑——維持未解決，明確排除於 `07-plans/synology-git-backend-upload-reliability/` Contract 範圍外（2026-09-04 查證）**：該 Contract O1(e) 逐條掃過本檔案全部待辦時已將此條列入候選，但判定 disposition 為 defer/out-of-scope——這是呼叫端環境（Windows git-bash 的路徑轉換行為）與腳本本身的互動問題，不是 `synology-git-backend.ps1` 契約邏輯的缺陷；該 Contract 的 O2 範圍明確限定在「上傳/推送失敗」相關的腳本端修復（partial-force、二跳驗證、分支刪除），未涵蓋呼叫慣例層級的環境變數/雙斜線前綴問題。此條目維持原狀未修，下方「修法（擇一）」兩個方向仍待另案處理。從 Windows git-bash（非 PowerShell 直接呼叫）用 `-RemoteRoot`/`-RemotePath` 帶 unix 路徑（例如 `/home/jenkins/claude-skills`）呼叫 `synology-git-backend.ps1` 時，git-bash 的自動路徑轉換會把它改寫成 Windows 路徑（例如 `C:/Program Files/Git/home/jenkins/claude-skills`），導致遠端 SSH 指令組出錯誤路徑而整段失敗（`cat: ... No such file or directory`）。目前每次呼叫都要額外加 `MSYS_NO_PATHCONV=1` 環境變數繞過，屬於會重複發生的機械性問題。
  **修法（擇一）**：
  1. 在 `synology-git-backend.ps1` / `synology-git-tools`（或改名後的 `synology-agent-workspace`）wrapper 內部啟動時就固定設定該環境變數（若判斷是透過 git-bash 呼叫）
  2. 或至少在呼叫慣例文件（`remote-git-backend-conventions`）明確補一句提醒，避免每次臨時加旗標
  （發現於 2026-09-03 session，排查 synoagentcli office/drive auth secret 過期問題時，讀 wiki index 過程中反覆踩到此問題）
  **補充（2026-09-03，第二次獨立踩到）**：另一輪 session 實測 `MSYS_NO_PATHCONV=1` **不足以完全解決**——設定後 `-RemoteRoot` 雖不再被轉換，但 `-SshKey C:\Users\User\.ssh\id_ed25519` 這類 Windows 路徑反而被跟著轉成 unix 風格（`/c/Users/User/.ssh/id_ed25519`），導致腳本自己的「-SshKey path not found on this machine」檢查失敗，等於用一個新錯誤換掉舊錯誤。改用**雙斜線前綴** `-RemoteRoot //home/jenkins/claude-skills`（MSYS 對雙斜線開頭路徑不轉換）才是可靠繞法，`-SshKey` 維持原本 Windows 路徑不動、不需要一起加雙斜線。上面「修法 1」（wrapper 內部固定設環境變數）若真的要做，建議改成內部固定用雙斜線前綴組 `-RemoteRoot`，而不是設 `MSYS_NO_PATHCONV`——後者對本 case 已知的另一個參數（`-SshKey`）有副作用。
  **補充（2026-09-26，第三次獨立踩到）**：`/close-session-check` 執行 wiki-save 時再次獨立踩到同一組交互問題——`-RemoteRoot /home/jenkins/claude-skills` 不加 `MSYS_NO_PATHCONV=1` 會被 git-bash 轉成 Windows 路徑（`publish` 的 pre-commit `cd` 直接報 "too many arguments"）；加了 `MSYS_NO_PATHCONV=1` 後 `-SshKey $HOME/.ssh/id_ed25519` 果然如上一輪補充所述被轉換失敗（"path not found on this machine"）。本次繞法：不改用雙斜線前綴，而是保留 `MSYS_NO_PATHCONV=1` 但把 `-SshKey` 直接寫死成 Windows 反斜線字面路徑（`C:\Users\Synology\.ssh\id_ed25519`，不經過 `$HOME` 變數展開）成功繞過——與上面建議的雙斜線前綴法是兩種不同但都可行的繞法，未來若做 wrapper 固定化，兩者皆可選。另外，`write` 若在路徑未修正前跑過一次，即使該次回報 "OK write"，實際可能寫到錯誤（被轉換過）的遠端路徑，導致本機留下的 `.basehash` sidecar 與遠端真實路徑不一致，之後在正確路徑重跑 `write` 會被 baseline-guard 擋下（"sidecar exists but remote file is gone"），需要額外加 `-Force` 才能在正確路徑補寫一次——這是本問題的一個新增副作用，值得收進「修法」考量：wrapper 固定化時應確保路徑修正在第一次 `write` 呼叫前就生效，避免產生這種 sidecar/實際路徑不一致的殘留狀態。
  **補充（2026-09-29，第四次獨立踩到，根因定位到腳本內部）**：`/close-session-check` 執行 `archive-plan` 的後續 `publish` 時第四次獨立踩到，本次新增兩項先前未記載的細節：(1) **根因已在 `synology-git-backend.ps1` 原始碼定位**：`publish` action 內約第 966 行 `Invoke-SSH -RemoteCmd "cd $RemoteRoot && git status --short --untracked-files=all" -Desc 'pre-commit status'` 的 `$RemoteRoot` 沒有加引號——當它被 git-bash 轉換成含空白的 Windows 路徑（如 `C:/Program Files/Git/home/jenkins/claude-skills`）時，遠端 `cd` 收到多個參數而報 "too many arguments"；這代表長期修法不必只停在「呼叫端加雙斜線前綴」這種呼叫慣例層級，腳本本身把這類 `$RemoteRoot` 用法統一加雙引號（`"cd \"$RemoteRoot\" && ..."`）才是根治，且應該是一次性、涵蓋腳本內全部同類用法的修正，而非逐一補丁。(2) **同一 mangling 會靜默污染 `archive-plan` 自己的 scp 目的路徑**：先前用未加雙斜線前綴的 `-RemoteRoot /home/jenkins/claude-skills` 呼叫 `archive-plan` 時，tarball 被上傳到錯誤位置（`/root/C:/Program Files/Git/home/jenkins/claude-skills/08-archive/plans/...`），但 scp 本身 exit 0、`archive-plan` 回報 "OK archive-plan ... Local deleted" 完全沒有錯誤訊號——只有在後續 `publish` 對正確路徑跑 `git add` 對不到檔案時才會發現。本次繞法沿用第二次補充建議的雙斜線前綴（`-RemoteRoot //home/jenkins/claude-skills`），本次驗證對 `-SshKey` 用既有 unix 風格路徑（`/c/Users/Synology/.ssh/id_ed25519`，未套用 `MSYS_NO_PATHCONV`）完全沒有副作用，順利完成 `publish`——代表雙斜線前綴法本身不需要搭配 `MSYS_NO_PATHCONV`，兩者是互斥的兩條獨立繞法，混用才會踩到 `-SshKey` 被牽連轉換的副作用。

---

## Contract

> 2026-10-07 由 `/project-run` 建立（使用者裁示：先 publish 上一輪歸檔，再處理本項）。

### 路徑判定

**重量路徑**。理由：目標 `synology-git-backend.ps1` 是共用 governed asset（TARGET.md 三資產之一，所有遠端 git 變更的唯一通道），改動影響所有專案的 publish／write／archive-plan 流程；依規須走 `/asset-set` + `/execute-division`，並過 Plan QA Gate。

### 現況核實（2026-10-07，對照現行程式碼與實測）

- 實測重現：從 Git Bash 直接呼叫 PowerShell、參數 `/home/x`，PowerShell 收到的是 `C:/Program Files/Git/home/x`。
- `synology-git-backend.ps1` v2.13.0 內仍有約 30 處 `"cd $RemoteRoot && ..."` 未加引號（例如第 877、1041、1173、1200、1224 行），原 item 描述的「根因」屬實。
- **與舊描述的落差**：舊 item 把「補雙引號」當根治。核實後不成立——引號只能把「too many arguments」換成「No such file」，被轉換後的路徑本身就是錯的；而且同一 mangling 會讓 `archive-plan`/`write` 的 scp 目的路徑靜默寫到錯誤位置且回報成功（2026-09-29 補充 (2)）。真正根治是在腳本入口把被 MSYS 轉換的 `-RemoteRoot` 還原，並對無法還原的 Windows 磁碟機路徑 fail-closed。舊 item 的兩個修法選項（wrapper 設 `MSYS_NO_PATHCONV`、只補文件）均已被實測證明不足（見上方補充一、二），本項以入口還原取代。

### Scope

- 範圍內：`synology-git-backend.ps1` 入口對 `-RemoteRoot` 的 MSYS 轉換還原與 fail-closed 檢查（一處，涵蓋全部 action）；對應 `tests/`；SKILL.md／README.md 的行為說明與版本號（v2.13.1，無 CHANGELOG.md，git history 為稽核軌跡）；呼叫慣例文件中「必須加 `MSYS_NO_PATHCONV`／雙斜線」的敘述更新為「不再需要，仍相容」。
- 範圍外：`-SshKey` 等其他參數（Windows 路徑，維持原樣）；`synology-agent-script.ps1`；其他部署副本的同步（另案 `todo-backend-v2130-other-deployment-copies-sync-20261007`）；`-RemotePath` 若為相對路徑則不涉及（若發現有絕對路徑用法，記為新待辦，不在本項擴張）。
- 同根因待辦 `todo-msys2-arg-conv-excl-required-20260916`、`todo-powershell-quoting-pitfalls-wrapper-20261001`（MSYS 段）：收尾時對照，是否一併封存由使用者裁示。

### Goal

從 Git Bash 以 `-RemoteRoot /home/jenkins/<repo>` 直接呼叫 backend（不加 `MSYS_NO_PATHCONV`、不加 `MSYS2_ARG_CONV_EXCL`、不加雙斜線前綴），所有 action 的遠端路徑都正確，不再有「靜默寫到錯誤位置卻回報成功」。

### 驗收標準

  1. `AC-1`：RED-first——新增單元測試（不需 SSH）：輸入 `C:/Program Files/Git/home/jenkins/x`（及 `C:\Program Files\Git\...`、`C:/Git/...`、`C:/msys64/...` 變體）還原為 `/home/jenkins/x`；已是 `/home/...`、`//home/...`（雙斜線）輸入維持等效 `/home/...`；修復前先跑出失敗且失敗訊息為預期的「未還原」，不是環境失敗。
  2. `AC-2`：fail-closed——`-RemoteRoot` 是 Windows 磁碟機路徑但不符合已知 MSYS 前綴樣式時，腳本在任何 SSH／scp 之前以明確訊息（含收到的值與建議寫法）退出非零，不得放行。
  3. `AC-3`：實機——不設任何 MSYS 環境變數，從 Git Bash 對真實 NAS 執行唯讀 action（`status`／`read`／`list` 至少各一）帶 `-RemoteRoot /home/jenkins/agent-space-rumi`，結果正確；並在拋棄式 `/tmp/sgb-test-<ts>` bare repo 上驗證 `write`／`archive-plan` 類 scp 目的路徑落在正確位置（不碰真實 repo）。
  4. `AC-4`：不退化——原本可用的呼叫法（`//home/...`、`MSYS_NO_PATHCONV=1`、`MSYS2_ARG_CONV_EXCL='*'`、PowerShell 直接呼叫）行為與修復前一致；`-SshKey` 與其他 Windows 路徑參數不被改動；既有 `tests/` 與 `tests/self/` 與基線相比無新增失敗（基線失敗清單見 `todo-backend-selftests-preexisting-failures-20261007`）。
  5. `AC-5`：governed 落地——版本升 v2.13.1，腳本 header、`describe` 的 `version`、SKILL.md frontmatter 三處一致，`tests/check-version-and-publish-scope.tests.ps1` 通過；SKILL.md／README.md 補行為說明；經 `/asset-set` + `/execute-division` 流程，不直接 Edit 後 push。
  6. `AC-6`：收尾——本 item 搬至 `archive/`（整個資料夾）、STATE.md 列由待辦移至已完成，`check-state-items-consistency.ps1` exit 0；同根因待辦的處置已由使用者裁示並記錄。

---

## Plan

> 2026-10-07 由 `/project-run` 建立，交 `execute-division` Reuse -> Plan -> Divide -> Dispatch。

### Reuse 決定

- 不新建 action／script：修復落在 `synology-git-backend.ps1` 入口（identity 檢查之後、`Invoke-SSH` 定義之前）。還原邏輯放獨立的 dot-source 檔 `remote-root-normalizer.ps1`，沿用 `nas-rev-sync-parser.ps1` 的既有模式（可離線單元測試、不需 SSH）。
- 測試重用 `tests/publish-staged-deletion.tests.ps1` 的 `/tmp/sgb-test-<ts>` 拋棄式 bare repo 模式與 `Assert-True` 慣例；自我檢查 bullet 比照 `tests/self/synology-git-backend-new-publish-staged-deletion-v2130.ps1`。
- 部署：`~/.claude/skills/synology-git-backend` 是指向 `agent-space-rumi/skill/synology-git-backend` 的 junction，改 clone 即改部署副本；新增的 `remote-root-normalizer.ps1` 隨目錄一起部署。

### 還原規則（`Resolve-RemoteRoot`，純函式）

1. 輸入以 `//` 開頭 -> 合併為單一 `/`（等效 `/home/...`）。
2. 輸入以 `/` 開頭 -> 原樣。
3. 輸入為 Windows 磁碟機路徑（`^[A-Za-z]:[\/]`）且符合已知 MSYS 前綴 `^[A-Za-z]:[\/](Program Files( \(x86\))?[\/]Git|Git|msys64|msys2)(?<rest>[\/].*)$`（不分大小寫）-> 回傳 `rest`，反斜線轉 `/`。
4. 其他 Windows 磁碟機路徑 -> `throw`（訊息含收到的值，說明 NAS 路徑須以 `/` 開頭、如何避免 MSYS 轉換），在任何 SSH／scp 前終止。
5. 結尾多餘 `/` 去除（保留單獨的 `/` 視為非法：與 `remove` 的根目錄保護一致，另行 `throw`）。

### Branch B1 `remote-root-normalizer`（TDD：先 RED 再 GREEN）

- 新增 `tests/remote-root-normalizer.tests.ps1`（純單元，不連 SSH），涵蓋 `AC-1`（還原與等效輸入）與 `AC-2`（fail-closed）。
- 先建立 `remote-root-normalizer.ps1` 的**恆等 stub**（函式存在但原樣回傳），跑測試取得 RED，失敗訊息須為「expected /home/... got C:/Program Files/Git/home/...」類的預期斷言，而非找不到檔案／語法錯誤；再實作還原規則轉 GREEN。
- 檔案：`remote-root-normalizer.ps1`（新）、`tests/remote-root-normalizer.tests.ps1`（新）。

### Branch B2 `wire-version-docs-live`（依賴 B1）

- 在 `synology-git-backend.ps1` identity 檢查後 dot-source 並以 `$RemoteRoot = Resolve-RemoteRoot $RemoteRoot` 覆寫；失敗即 `throw`（`AC-2`，位於 `Invoke-SSH` 使用之前）。
- 版本升 v2.13.1：腳本 header 第一行與變更說明段、`describe` 的 `version`、SKILL.md frontmatter，`tests/check-version-and-publish-scope.tests.ps1` 通過（`AC-5`）。
- SKILL.md／README.md：補「`-RemoteRoot` 入口還原」說明；把「須加 `MSYS_NO_PATHCONV`／雙斜線前綴」改為「不再需要、仍相容」（`AC-5`）。
- 新增 `tests/self/synology-git-backend-new-remote-root-normalizer-v2131.ps1`（自我檢查 bullet：dot-source 存在、呼叫在 `Invoke-SSH` 前、版本一致）。
- 實機驗證（`AC-3`）：不設任何 MSYS 環境變數，從 Git Bash 對真實 NAS 跑 `status`／`read`／`list`（唯讀）；在拋棄式 `/tmp/sgb-rr-<ts>` bare repo 上跑 `write`／`archive-plan` 類 scp 路徑驗證，之後清理拋棄式目錄。
- 不退化（`AC-4`）：用 `//home/...`、`MSYS_NO_PATHCONV=1`、`MSYS2_ARG_CONV_EXCL='*'`、PowerShell 直接呼叫各跑一次唯讀 action；跑既有 `tests/`、`tests/self/`，與基線失敗清單（`todo-backend-selftests-preexisting-failures-20261007`）比對，不得新增失敗；`-SshKey` 行為不變。
- 以 governed 流程落地（`AC-5`）：commit 範圍僅限 backend 目錄與本專案 item；經 `/asset-set` 標準（無 CHANGELOG.md，git history 為稽核軌跡）。
- 收尾（`AC-6`）：封存本 item 資料夾至 `archive/`、STATE.md 列移至已完成、`check-state-items-consistency.ps1` exit 0，同根因待辦處置請使用者裁示。

### 路徑判定紀錄

重量路徑，理由見 Contract。

### Plan QA Gate 修訂（2026-10-07，機械檢查 PASS 後，`qa-coverage-verifier` 審查結果的處置；以下條目優先於上方同主題敘述）

**使用者裁示（M1，`/tmp`）**：`/tmp` 一律 fail-closed。實測 Git Bash 把 `/tmp/x` 轉成 `C:/Users/<u>/AppData/Local/Temp/x`（非 `Program Files\Git` 前綴），無法還原；`/home`、`/usr`、`/etc`、`/opt`、`/var` 皆轉成 `C:/Program Files/Git/...`，可還原。處置：
- 規則 4 的錯誤訊息針對「值落在使用者 Temp 目錄」特別說明：「`/tmp/...` 已被 Git Bash 轉成 Windows Temp 路徑，無法還原；請寫成 `//tmp/...` 或設 `MSYS2_ARG_CONV_EXCL='*'`」。
- `AC-2` 測試新增 `/tmp` 轉換結果、`/usr`、`/etc`、`/opt`（後三者應可還原）案例。
- `AC-3` 的拋棄式 bare repo 建在 `/home/jenkins/sgb-rr-<ts>`（不是 `/tmp`），測完清理。

**其餘審查項的處置（未涉及範圍變更，直接納入 Plan，不另案）**：
- 規則 1 改為 `^/+` 合併為單一 `/`（含 `///`、`////`），加測試。
- 新增規則：非 `/` 開頭且非磁碟機路徑（相對路徑 `home/x`、`\home\x`、UNC `\srv\x`、`~`）一律 `throw`。MSYS 前綴清單補 `cygwin64`、`cygwin`；其他磁碟機／scoop 安裝位置落入規則 4 `throw`，`AC-2` 測試各列一案證明訊息有用。
- 還原點改放在 identity 缺漏檢查之後、`$sshKeyPath` 解析與 `Test-Path` 之前，使 RemoteRoot 的診斷先於 SshKey 診斷；`describe` 在更早處 `exit`，不經過還原（刻意，無遠端動作）。
- `AC-3`／`AC-4`：`-SshKey` 兩種寫法（Windows 反斜線路徑、`/c/Users/...` unix 風格）各跑一次唯讀 action；`read` 的標的固定為 `agent-space-rumi` 的 `README.md`、`list` 固定為專案根目錄，預期輸出為非空且與 NAS 一致。
- `AC-4` 基線：在任何程式變更之前先跑一次 `tests/` 與 `tests/self/` 全部（含 live-SSH 者），輸出存為 `execution/baseline.txt`；完成後同樣再跑並逐項比對。已知基線失敗清單來源 `todo-backend-selftests-preexisting-failures-20261007`。
- `native-publish-verify.ps1`、`tests/self/remote-published.ps1` 內部自己設 `MSYS_NO_PATHCONV`／`MSYS2_ARG_CONV_EXCL`：維持不動，並作為「仍相容」的證據。
- 版本字串：實作前先 `grep -rn "2.13.0"` 全量列舉（腳本、SKILL.md、README、tests），逐一確認要不要同步。
- 行為變化須在 SKILL.md／README.md 揭露：原本被轉換的 RemoteRoot 讓 taxonomy 守衛（約第 571 行）與 claude-skills 自動同步判斷（約第 961 行）靜默失效；還原後這兩者對 `/home/jenkins/claude-skills` 會重新生效。
- RED 檢查：每個斷言案例（包含規則 4/5 的 `throw` 案例）在恆等 stub 下的失敗訊息都須是預期的斷言訊息（「expected ... got ...」／「expected throw」），執行紀錄逐案列出。

## Execute / QA 紀錄（2026-10-07）

- 基準線：`execution/baseline.txt`（修改前既有 5 支失敗：check-asset-shape、check-call-convention、check-remote-sync、self/asset-set-suite-reverified、self/local-files-match-draft；與本變更無關）。
- B1 RED→GREEN：`tests/remote-root-normalizer.tests.ps1`（19 案例）先以 identity stub 跑出逐案 RED，再實作 `remote-root-normalizer.ps1` 轉 GREEN。
- B2：主腳本 dot-source + 入口 `Resolve-RemoteRoot`（identity 檢查後、`Test-Path $sshKeyPath` 前）、版本 v2.13.1（header／describe／SKILL.md frontmatter 一致）、README／SKILL.md 文件更新、`tests/self/...-remote-root-normalizer-v2131.ps1`。
- 實機（Git Bash、無任何 MSYS 環境變數）：`status` 於 `/home/jenkins/agent-space-rumi`、`//home/...`、`MSYS_NO_PATHCONV=1`，`-SshKey` 兩種寫法（Windows／`/c/...`）皆成功；`list`、`read` 成功；拋棄式 repo 的 `write`（scp）成功並已清除；`/tmp/x` 於連線前 fail-closed 並提示 `//tmp`。
- `qa-coverage-verifier` 後審：無 Blocker／Major；Minor「Trim 會改動前後空白的合法路徑」已修（移除 Trim）；`..`、`//` 中段不清理屬設計。
- 驗收：AC-1 PASS（單元測試）、AC-2 PASS、AC-3 PASS（見上）、AC-4 PASS（既有測試與基準線相比無新增失敗；`nas-sync-actions`／`publish-staged-deletion`／`check-version-and-publish-scope` 仍 exit 0）、AC-5 PASS、AC-6 見結案。
- 已知影響：從 Git Bash 對 `/home/jenkins/claude-skills` 呼叫時，taxonomy guard／auto-sync 現在會正確啟用；遠端 lock 鍵由先前被改寫的 `C_Program_Files_Git_...` 變回正確路徑（遷移期無影響）。
