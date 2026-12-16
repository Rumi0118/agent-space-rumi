# Synology Git Publish Contract

## 1. 目的

統一所有 Agent 的 Git 發布流程，讓 Agent 能一次選對操作、遇到問題時明確停止，並以可重現的證據確認發布結果。

適用於 `synology-git-backend` 及所有使用它的 Agent。

目前基準版本：`v2.37.0`

## 2. 核心原則

1. **Single Source of Truth**：沿用 `synology-git-backend.ps1`，不另建平行發布引擎、wrapper 或重複的狀態管理系統。
2. **先查證，再操作**：依實際程式碼、測試、SKILL、hooks 和 repo 拓撲判斷，不以 action 名稱或文件描述代替驗證。
3. **一次選對 action**：發布前完成必要檢查；失敗後先診斷，不得盲目切換 action 或反覆改寫指令。
4. **Fail Closed**：不得擅自刪除、覆寫、stash、reset 或提交其他 Agent 的變更。
5. **Minimal Change**：只修正已證實的契約缺陷，優先補測試，不重寫無關功能。
6. **結果可驗證**：操作回傳成功不等於發布完成，必須驗證實際發布拓撲中的所有必要節點。

## 3. 統一發布流程

`REQUESTED → PREFLIGHT → EXECUTE → VERIFY → COMPLETED`

任何階段都可進入明確的終止狀態：

- `ALREADY_SYNCED`：目標狀態已存在，無須重複提交。
- `BLOCKED`：缺少安全條件、權限或必要授權。
- `FAILED`：操作失敗，且未能證明完成。
- `PARTIAL`：部分發布成功，但完整驗證尚未通過。

### PREFLIGHT

操作前確認：

- Repo、分支、發布拓撲及目標路徑。
- 預期變更、範圍外 dirty files、baseline 與同步狀態。
- 適用 action、權限及驗證方法。
- 是否已經完成相同操作。

### EXECUTE

- 使用唯一適用的既有 action。
- 嚴格限制提交範圍，保留其他工作檔案。
- 發布結果不明時先檢查實際狀態，不直接重試。
- 不得把 `-Force` 當成一般故障排除手段。
- 多台電腦同時發布時，先在 git 排隊試算表依 repo 先到先排，輪到才取 NAS 鎖；試算表無法使用時只靠 NAS 鎖發布並印出 WARN。每筆排隊列都記下結果，供日後除錯改進。
- git 排隊分頁共 A..M 十三欄；除 H「結果」短碼外，I「摘要」（失敗時結果訊息第一行，password／token 之類字串遮掉，最多 200 字，OK 列空白）、J「細節」（branch、base、commit、after）、K「持有時間」、L「工作識別」（環境變數 SGB_QUEUE_NOTE，最多 80 字）、M「版本」（sgb 版本）幫助日後看懂每一列；舊 8 欄 sheet 仍可讀，表頭就地升級。

### VERIFY

依 repo 的實際拓撲驗證 commit、提交路徑、遠端內容及必要的第二跳。

優先使用已確認適用的 `verify-published`、`nas-rev-sync` 等既有唯讀能力。

只有必要驗證全部通過，才能回報 `COMPLETED`。

## 4. Action 選擇與阻擋處理

依照實際程式碼及測試確認下列用途：

| 情境 | 優先評估的既有 action |
|---|---|
| 更新單一檔案，不要求同次提交 | `write` |
| 單檔上傳、提交與發布 | `write-commit` |
| 單一路徑刪除並發布 | `remove-commit` |
| 多檔批次上傳並發布 | `push-files` |
| 多檔上傳至 NAS 並建立單一 commit | `sync-upload-ahead` |
| 提交遠端既有的指定路徑變更 | `publish -Paths` |
| 範圍外變更阻擋 scoped publish | 先檢查 `-IgnoreNoise` 的適用條件 |
| 驗證第二跳 | `verify-published` |
| 檢查 NAS 工作樹與同步狀態 | `nas-rev-sync` |
| NAS 主工作樹與上游分歧（HEAD 有上游沒有的 commit） | `realign-main-tree` |
| 發布後要把本機 clone 對齊 origin/master（不想手打 reset） | `sync-local-clone -LocalRepo <clone> -Commit <發布 sha>`：依序 realign-main-tree、確認 sha 在 origin/master、建 `backup/sync-local-clone-<時間戳>` 分支、才 reset；任一步失敗或本機 clone 有未提交變更都不動 clone，並把原因寫進「git 排隊」表 |
| 這台電腦還沒有 backend 自己的身分設定檔（`Identity config not found`），要建一份 | `init-identity-config -RemoteHost <h> -Port <n> -SshKey <path> [-SshUser <u>]`：只在本機寫 `config.json`（路徑與 `SGB_CONFIG_PATH` 規則同身分預設值），不連網、不讀既有設定、不需要 `-RemoteRoot`；檔案已存在就拒絕不覆蓋，缺 `-RemoteHost`／`-Port`／`-SshKey` 或 `-Port` 不是正整數也拒絕且什麼都不寫；`-SshUser` 不給就是 root |
| 要在「git 排隊」表補一筆說明（例如本機操作失誤） | `record-note -Summary <s> -Detail <d> [-Result FAIL:<CODE>]`：寫一列（I..M 欄、`SGB_QUEUE_NOTE`），密碼類字串先遮掉；不給 `-Result` 時 H 欄是 NOTE，給 `-Result FAIL:<CODE>` 時 H 欄是該值（失敗不得只記 NOTE，格式與 backend 自己的 FAIL 列相同），其他 `-Result` 值拒絕（ARGUMENT_INVALID）；缺 `-Summary` 或 `-Detail` 拒絕 |
| 要看 NAS 工作樹有哪些 stash、某份 stash 的內容是否已在工作樹或上游 | `stash-list`（唯讀，JSON 清單）、`stash-show -Ref <stash@{N}\|完整 sha>`（唯讀，逐檔 `present` 與整份 `all_present`；`stash^3` 未追蹤檔算新增；刪除型在工作樹或上游已無該檔才算已存在；沒有任何檔案改動的 stash `all_present` 為 false） |
| 丟掉一份已全部存在的 stash | `stash-drop -Ref <完整 sha>`：丟棄前重新比對，`all_present` 為 true 才丟，只丟該 sha（序號位移不影響）；有差異、缺 `-Ref`、不是完整 sha（含 `stash@{N}`）、sha 不在清單都 BLOCKED 且不丟任何 stash；受 `-DryRun` 管轄 |
| `push-files` 留在 NAS 主樹的自己的殘留（擋 TempWorktree overlap 或 realign-main-tree dirty 前置檢查） | `reclaim-uploads` |
| NAS 主工作樹有別人未 commit 的內容，要先備份到上游分支再清乾淨 | `snapshot-backup -Align` |
| 不會再 merge 的分支要收尾且內容不丟 | `archive-branch` |
| 四個 repo 的本機／NAS／upstream 三層分支要比對並收斂 | `branch-heads`（唯讀）、`push-branch`；由 wrapper `git-sync-branches` 呼叫 |
| NAS `git-bundles` 下已對照完的 bundle 檔要刪除 | `delete-bundle`（需 `-ConfirmDelete`，只刪 `.bundle` 檔） |

以上為選擇指引，正式契約以實際實作及測試為準。

範圍外存在 dirty files 時，預設停止，不得自動清理或納入提交。`-IgnoreNoise` 與 `-Force` 不可視為同義參數。任何例外操作都必須符合既有權限、範圍保護及 audit 契約。

整檔上傳（`write`、`write-commit`、`push-files`、`sync-upload-ahead`（含 `-TempWorktree`）、`archive-plan`）會取代上游那一份，所以每次上傳都必須以上游目前內容為基底：呼叫端以 `-BaseCommit <sha>` 宣告編輯起點的 commit（`read -Ref` 印出的 sha，或自己 clone 裡 `git merge-base <上游> HEAD`），backend 對剛 fetch 的上游逐檔比對；檔案已在上游、上傳內容又不是上游本身的內容時，上游自該基底起改過該檔、或沒有宣告基底，一律拒絕並印出上游改過的行。此檢查不受 `-Force` 影響、不依賴 `.basehash`（`.basehash` 只證明最後一次讀取，不證明編輯起點），拒絕與放行都寫 audit 行（含 force 與 base 欄位）。不認得 `-BaseCommit` 的舊版 backend 會因未知參數而拒絕執行，不會靜默放行；已部署的舊版副本（例如 v1.6.0）無法由本 repo 改正，須以更新部署處理。

## 5. Dry-run 契約

任何宣稱為 dry-run 或 preview 的操作，都必須保證零副作用。

- 不建立 commit、不 push、不修改遠端檔案。
- 不改變 index、工作樹或遠端 ref。
- 能顯示預計操作、範圍與可能的阻擋原因。
- 以操作前後狀態比對及自動化測試證明零副作用。

**未經程式碼及測試證實，不得宣稱既有 `-DryRun` 參數有效。**

若現有能力不足，先評估最小必要修正；不得為了表面上的預演而執行真實發布。

## 6. 標準結果契約

每次發布都應回傳可直接判讀的結果，至少包含：

- `status`：`COMPLETED`、`ALREADY_SYNCED`、`BLOCKED`、`FAILED`、`PARTIAL`
- `code`：穩定的錯誤代碼
- `repo`、`branch`、`action`、`requested_paths`
- `commit`：已建立的 commit SHA，否則為 null
- `published`、`verified`
- `side_effects`
- `requires_user_authorization`
- `safe_next_action`：唯一建議的下一步

此為目標契約，不代表現有 backend 已支援完整欄位。

Agent 不得只回傳大量 log，或要求使用者重新判斷已能由系統查明的問題。

呼叫端錯誤（缺參數、路徑沒展開、參數格式不對）的訊息要帶範例與下一步，不新增封堵：錯誤碼與退出碼不變，只在訊息裡指出錯在哪、給一個可照抄的 `Example:`。

## 7. 重試與授權

- 重試前先查詢目前狀態，避免重複 commit。
- 傳輸失敗只能在符合明確條件及次數上限時重試。
- 權限拒絕應回報原因，不得改寫指令、切換 action 或擴大 allow rules 以繞過限制。
- 需要使用者授權時，清楚列出目標 repo、路徑、操作及已知風險；未獲授權不得執行。
- 授權某項操作不代表允許修改範圍外檔案或擴大權限邊界。

## 8. 測試與驗收

優先補齊以下契約測試：

1. 正常 scoped publish 與範圍外 dirty files。
2. `-IgnoreNoise` 的提交範圍及範圍外檔案保留。
3. Dry-run 零副作用。
4. 操作成功但回應遺失時的冪等重試。
5. 第一跳成功、第二跳失敗。
6. baseline 過期、併發操作及 permission hook。
7. 無變更、rename、delete、非 ASCII 路徑。
8. 結果格式、錯誤代碼及退出碼一致性。

任何契約修改都必須同步更新實作、SKILL、相關測試及必要的 audit 文件。

## 9. 實施順序

1. **只讀稽核**：盤點 README、SKILL、backend、測試、hooks 與各 repo 的發布拓撲。
2. **確認根因**：找出重複診斷、action 選擇錯誤、預演失效、權限衝突及驗證缺口。
3. **最小修正**：先測試重現問題，再修改既有能力及必要文件。
4. **驗收**：執行相關回歸測試，確認安全邊界與發布結果。

不得只改文件而未驗證實際行為。

## 最終原則

正常情況下一次選對 action；異常情況下明確停止、提供唯一安全的下一步。

**先統一契約，再修正實作；先證明問題，再改動系統。**

## 10. 檢查（`/spec-check`）

本專案的 `synology-git-backend` 用 `/spec-check <skill 資料夾> Synology-git-backend-SPEC.md` 檢查；題目是本節的 sgb-1..9，加內嵌的 `simply-1`（`[[spec-check]]`）。作答、判定與記錄規則見 `spec-check` SKILL；本 SPEC 優先於任何較舊的 item 文字。

### 10.1 何時檢查

發布 `synology-git-backend.ps1` 的任何改動之前，帶 `-BaselineFile` 跑下方機械腳本（10.3）；改完 backend、本 SPEC 或 SKILL 後跑完整的 `/spec-check`。

### 10.2 題目

sgb-1 是機械腳本的 exit code；sgb-2..9 由審查員依各題指名的檔案判斷。

- sgb-1: Does `tests/spec-gate/check-sgb-spec.ps1 -SpecPath <SPEC> -BaseRef <ref> -DeployRoot <claude-home>` exit 0 (no MISMATCH line)?
- sgb-2: Does every change since BaseRef come with a test that failed before the change (section 9 step 3)?
- sgb-3: Do the action-selection rules in `SKILL.md` match the section 4 table and its stop-on-out-of-scope-dirty-files and `-IgnoreNoise` versus `-Force` rules?
- sgb-4: Does every action documented as dry-run have a test that compares state before and after and shows zero side effects (section 5)?
- sgb-5: Does every document in this skill directory avoid offering `-Force`, a plain retry, action-switching or a wider allow rule as a general fix, leaving `safe_next_action` as the only next step (sections 2, 3, 6 and 7)?
- sgb-6: Does every retry path in the backend query the current state before it commits again (sections 3 and 7)?
- sgb-7: Does the permission hook test cover the call form `SKILL.md` prescribes (section 8 item 6)?
- sgb-8: Do the documents report COMPLETED only after the required verification passed, using `verify-published` / `nas-rev-sync` where confirmed applicable (section 3)?
- sgb-9: Is no change reported as done unless its actual behavior was verified by running it (section 9, last line)?

### 10.3 機械腳本與基準線模式

先跑腳本（sgb-1 是它的 exit code；每條 MISMATCH 都帶它所屬的 AC 編號）；腳本離線、唯讀：

```
powershell -NoProfile -File "<skill-root>\tests\spec-gate\check-sgb-spec.ps1" -SpecPath "<SPEC>" -BaseRef <BaseRef> -DeployRoot "<claude-home>"
```

SpecPath 預設為 synology-agent-script-maintain 專案裡的本 SPEC；BaseRef 是工作起點的 commit。

Baseline mode. The backend still carries known violations, so the script has `-BaselineFile <subjects.txt>` (committed as `tests/spec-gate/baseline-subjects.txt`). Every MISMATCH line is followed by `SUBJECT <check-id> <subject>` lines; a subject is a stable content key (action name, field name, file name, or the trimmed text of a code line, never a line number). With `-BaselineFile` the script compares the current subjects with the baseline and prints `NEW <check-id> <subject>` (a violation the baseline does not list) and `STALE <check-id> <subject>` (a baseline entry that has stopped occurring). Exit codes: exit 3 when any NEW exists; exit 4 when STALE exists and NEW does not; exit 1 when MISMATCH lines remain but every one is baselined; exit 0 when zero MISMATCH lines remain and nothing is STALE; exit 2 for a usage error such as a missing baseline file. Without `-BaselineFile` the exit codes are the old ones (1 on any MISMATCH, 0 otherwise).

Rule: before any change to `synology-git-backend.ps1` is published, run the script with the baseline file; the run must show neither NEW nor STALE. When a change fixes a baselined violation, remove its lines from `baseline-subjects.txt` in the same change (the baseline may only shrink; never add a line to hide a new violation, fix the backend instead). `tests/self/synology-git-backend-spec-gate-no-new.ps1` enforces this through `run-self-tests.ps1`: it fails on exit 2, 3 or 4.

## 11. 非同步發布

- ob-1：session 要發布時，把需求登記到表格後立即結束；登記時只試一次取 NAS 鎖、不等待；別人持有鎖時登記照樣立即完成、沒有 LOCK_TIMEOUT。證據：別人持有 NAS 鎖時登記，立即完成、無 LOCK_TIMEOUT。
- ob-2：沒有專用處理者；哪個呼叫拿到鎖就是消化者，照「同 repo 先到先排」處理每一筆，結果寫回該列，放鎖前重查表格，一直消化到沒有 pending 才放鎖；任何一台電腦都能消化別台登記的列；發布完成仍照 §3 VERIFY 驗證。證據：登記 N 筆，N 筆都被處理、結果寫回對的那列；消化途中新登記的列也在同一次持鎖內被處理。
- ob-3：消化者放鎖後再查一次表格，還有 pending 就再試取鎖，所以登記時試鎖失敗的那一筆不會被漏掉。證據：放鎖後仍有 pending 時再試取鎖一次。
- ob-4：持鎖者每做完一個步驟就更新 heartbeat；持鎖者死掉（NAS 鎖的 owner 檔超過 600 秒沒更新）後，下一個來的登記或消化要求接手這把鎖並把 pending 的列消化完；持鎖者還活著（heartbeat 未過期）時不接手。證據：測試模擬死掉的持有者，登記一筆後該筆被消化完成；owner 檔剛更新時不接手、列維持 pending。
- ob-5：持鎖者卡住很久、鎖已被別人接手後才恢復，它在下一個會改動 NAS 的步驟之前先檢查鎖還是不是自己的；不是就立即停手，回報 LOCK_LOST，不再開始新的步驟。從檢查完成到該步驟結束這段不保證不與新持有者重疊（backend 檔頭已記載的單步限制）。證據：測試讓鎖在持有者的步驟之間被換成別人的 token，該持有者下一個會改動的步驟沒有執行、回 LOCK_LOST、NAS 主樹沒被它改。

## 12. 排隊逾時

- qs-1：呼叫經過排隊表與 NAS 鎖的 action（write、write-commit、publish、push-files、merge-ff 等）時，取得排隊與鎖的階段不管卡在排隊表請求（讀列、更新列、心跳、放列）、排隊迴圈或對 NAS 的 ssh 連線哪一步，整個呼叫都在 `-LockTimeoutSec` 到期後 30 秒內結束，印出 `FAIL` 並回傳 JSON（逾時回 LOCK_TIMEOUT）；排隊表不通照現行規則改走 SHEET_DOWN 只靠 NAS 鎖，仍受同一個上限約束。證據：自測用假的 synoagentcli 與假的 ssh 模擬無回應，呼叫在上限內印 `FAIL` 並回傳 JSON；`skill/synology-git-backend/tests/queue-acquire-watchdog.tests.ps1` GREEN。
