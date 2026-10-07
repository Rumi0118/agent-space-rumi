---
source: 2026-10-07 wiki-deploy-gap /project-run 發布 agent-workspace 時兩度遇到（見 close-check-rumi item 78）
original_date: 2026-10-07
status: todo
---

## `synology-git-backend` 發布在 NAS 工作樹有他人未提交檔案且落後上游時失敗，缺一個安全 fallback

**現象**：`sync-upload-ahead` 在 NAS commit 成功後，`pull --rebase` 因他人未提交檔案（unstaged／staged）失敗，回報 `FAIL step: pull --rebase`，commit 留在 NAS 本地、未推上游。本次連續兩輪都如此。

**本次人工做法（固定步驟，不需 LLM 判斷）**：在 NAS 上 `git fetch` → `git worktree add --detach /tmp/<wt> origin/master` → 在暫時 worktree `git cherry-pick <我的 commit>` → `git push origin HEAD:master` → `git worktree remove --force`。他人未提交檔案完全不被碰；NAS 本地 master 之後會多出內容相同的 commit，下次 pull --rebase 會當重複跳過。

**建議方向**：在 `synology-git-backend` 加一個 action 或讓 publish 在 `pull --rebase` 因 dirty 失敗時自動走上述 fallback，只在確認 incoming 變更與 dirty 檔案無重疊時才做；加測試與稽核紀錄。範圍：`synology-git-backend`。

## Contract（2026-10-07 修訂版，已納入 Plan QA Gate 審查與使用者裁示）

**使用者裁示（2026-10-07，Plan QA Gate 缺口 1）**：fallback 採 **opt-in 開關 `-TempWorktree`**；預設行為完全不變（有髒檔仍拒絕、`-IgnoreNoise` 照舊）。

**與原描述的落差（已併入範圍）**：本 item 原只寫「commit 後 `pull --rebase` 因他人未提交檔案失敗」。同日實測還發現：(a) `sync-upload-ahead` 在 noise-guard 檢查**之前**就已 scp 檔案進 NAS 工作樹，被 guard 拒絕後檔案殘留在 NAS 樹上（被 close-check-rumi item 86 誤認成 live peer WIP）；(b) 他人未提交檔會讓整個發布被拒。共同根因 = 發布直接動 NAS 共用工作樹。`-TempWorktree` 模式讓發布不碰 NAS 主工作樹。

**範圍**
- `skill/synology-git-backend/`：`synology-git-backend.ps1`（`sync-upload-ahead` 新增 `-TempWorktree`；`Invoke-PublishCore` 新增 `-DetachedPushBranch`）、`SKILL.md`、`README.md`、新測試，版本 v2.15.0。
- `skill/synology-agent-script/`：`git-sync-upload-ahead` 新增 `-TempWorktree` 開關並轉傳給 backend（含 SKILL.md／version v1.3.6、其 self test 版本釘）。
- 不改：既有開關的預設語意、其他 action。

- **驗收條件**
  1. `AC1` 指定 `-TempWorktree` 且 NAS 主工作樹有「上傳範圍之外」的未提交檔時，`sync-upload-ahead` 在暫時 detached worktree（`/tmp/sgb-wt-<guid>`，基於 fetch 後的 `origin/<branch>`）內完成 scp、`git rm`、`git add`、commit、`push origin HEAD:<branch>` 並移除 worktree；發布成功，且 NAS 主工作樹 `git status --porcelain` 前後逐字相同。
  2. `AC2` `-TempWorktree` 模式下，主樹未提交檔與本次上傳／刪除路徑**重疊**（含目錄前綴、`git rm -r` 目錄、rename 舊路徑半邊、staged／unstaged／untracked）時，在任何 scp 之前就拒絕，訊息點名重疊檔，主樹零變動。
  3. `AC3` 未指定 `-TempWorktree` 時行為與 v2.14.1 完全相同（含髒檔拒絕與 `-IgnoreNoise`）；既有 backend tests、`tests/self`、`synology-agent-script/tests` 全數通過。
  4. `AC4` `-TempWorktree` 模式任何失敗（重疊拒絕、scp 中途失敗、push 被拒）後，NAS 主工作樹不留本次 scp 的檔案；暫時 worktree 一律清除（`finally`），啟動時先 `git worktree prune` 清孤兒登記。
  5. `AC5` push 失敗時在 worktree 內 `git fetch` + `git rebase origin/<branch>` 重試一次；仍失敗則**拋錯**（不降為警告）並清除。
  6. `AC6` 走 `-TempWorktree` 時輸出明確標示 `temp-worktree mode`，並在本機稽核檔追加一行：時間、使用者、路徑數、worktree 路徑；該行帶獨立標籤 `[temp-worktree]`，且預設寫入獨立檔 `publish-tempworktree-audit.log`（不與 IgnoreNoise 稽核檔混用；明確傳 `-AuditLogPath` 時才寫該檔）。
  7. `AC7` live 測試 `tests/publish-temp-worktree.tests.ps1`（拋棄式 /tmp bare + work repo）覆蓋 `AC1` `AC2` `AC4` `AC5` `AC6` 與 `AC3` 迴歸；push 失敗以 bare repo 的 pre-receive hook 注入（失敗一次 → 重試成功；永遠失敗 → 明確報錯並清除）；每個案例都斷言主樹 status 前後相同；另覆蓋：重疊型含 staged／unstaged／untracked、scp 中途失敗注入、啟動時 `git worktree prune` 清孤兒登記、被 taxonomy deny 的路徑在 `-TempWorktree` 下仍被拒（taxonomy 一律以主 RemoteRoot 檢查）、直呼 backend 時 `-Force` 語意不變。
  8. `AC8` 版本一致：backend v2.15.0（header、describe `version` 與 capabilities 含 `temp-worktree-fallback`、SKILL.md frontmatter、README）；wrapper v1.3.6（header、describe、SKILL.md、self test）；SKILL.md／README 說明新開關、`-SkipRebase` 在此模式無作用、NAS 本地 branch 之後落後 origin（下次 pull --rebase 處理）、依賴 NAS 主樹的 action（`read`／`verify-published`／`diff-paths`／`nas-rev-sync`）在 fallback 後到下次 pull 前看到舊內容。
  9. `AC9` baseline-guard 在 `-TempWorktree` 模式以 worktree 內檔案（= `origin/<branch>` 內容）為比對基準（不是落後的主樹），同一檔案連續兩次 fallback 發布不會被誤判衝突；`-Force` 語意不變（注意：wrapper 恆傳 `-Force`，故基準比對只能直呼 backend 驗證，wrapper 層僅驗轉傳）。

## Plan

**Reuse 評估**：以 `Invoke-PublishCore` 與 `sync-upload-ahead` 為基礎擴充，不新建 action。`Invoke-PublishCore` 已有 `-RemoteRoot` 參數，因此在 worktree 內以 `-RemoteRoot <worktree>` 重用其 classify／add／commit（含 `Split-PathChunks`、commit-msg 清理、`SgbLastCommittedPaths`），只新增 `-DetachedPushBranch`：設定時略過 `pull --rebase`、push 改 `HEAD:<branch>`，被拒則 fetch+rebase 重試一次，失敗即 throw（不套用 `-WarnOnPushFailure`）。重疊判定重用 `ConvertFrom-PorcelainLine` + `Test-PathCovered`（Path 與 OldPath 皆比對；刪除路徑視為目錄前綴）。設計取捨：原 item 人工做法是 cherry-pick；改為 scp 進 worktree，因 wrapper 本來就以已提交 git blob 為內容來源，結果與 commit 內容一致。

**鎖與守門（Plan QA 第二輪補）**：`Assert-TaxonomyAllowsWrite`、backend 鎖與 `Update-RemoteLockHeartbeat` 一律以**主 RemoteRoot** 執行（它們依 RemoteRoot 推導路徑，傳 worktree 路徑會靜默失效）；只有 baseline／scp／`git rm`／`Invoke-PublishCore` 的 git 操作用 worktree 路徑，heartbeat 另以主 root 呼叫。

**路徑**：heavy（governed 資產）。三個 branch 依序：

- Branch `b1-backend-temp-worktree`（`AC1` `AC2` `AC4` `AC5` `AC6` `AC7` `AC9`）：先寫 `tests/publish-temp-worktree.tests.ps1` 並確認 RED（T1 髒樹有無關檔 → 成功且主樹 status 相同；T2 重疊 ×4 型（檔、目錄、刪除、rename）→ scp 前拒絕；T3 push 注入失敗一次 → 重試成功；T4 push 永遠失敗 → 報錯且 worktree 與 scp 殘留皆清除；T5 輸出含 `temp-worktree mode` 且稽核行寫入；T6 同檔連續兩次發布不誤判）；再改 `synology-git-backend.ps1`：`-TempWorktree` 開關 → scp 前探測髒檔並判重疊 → `git worktree prune`、`git fetch origin <branch>`、`git worktree add --detach` → 於 worktree 跑 baseline／scp／`git rm`／`Invoke-PublishCore -RemoteRoot <wt> -DetachedPushBranch` → `finally` `git worktree remove --force`；fetch／worktree add 遇 `.lock` 重試一次。每次改動後跑迴歸：`tests/nas-sync-actions`、`tests/publish-staged-deletion`、`tests/publish-many-paths`、`tests/publish-dir-prefix-nested`、`tests/remove-prune-and-write-verify`、`tests/self`。
- Branch `b2-wrapper-passthrough`（`AC3` `AC8` 之 wrapper 部分；依賴 b1）：`synology-agent-script.ps1` 的 `git-sync-upload-ahead` 加 `-TempWorktree` 開關並轉傳；測試 `tests/git-sync-upload-ahead.tests.ps1` 補一案例（開關存在且轉傳）；升 v1.3.6（header、describe、SKILL.md、self test 版本釘，沿用 v1.3.5 的做法）。
- Branch `b3-version-docs-qa`（`AC8` `AC3`；依賴 b1、b2）：backend header／describe／SKILL.md／README 升 v2.15.0 與說明（含依賴主樹的 action 影響清單）；grep 其他引用 backend 版本的自檢並更新；跑全部 backend tests、`tests/self`、wrapper tests；逐條 AC 對照 QA，再跑 qa-coverage-verifier 事後審查。

**會碰的檔案**：`skill/synology-git-backend/{synology-git-backend.ps1,SKILL.md,README.md,tests/publish-temp-worktree.tests.ps1}`、`skill/synology-agent-script/{script/synology-agent-script.ps1,SKILL.md,tests/git-sync-upload-ahead.tests.ps1,tests/self/script-version-v1-3-*.ps1 及其他版本釘}`。

**已知殘餘風險（文件載明、不宣稱解決）**：探測髒檔到 worktree 建立之間有 TOCTOU（backend 鎖只擋走 backend 的 session）；共用 `.git` 的 refs／worktrees 登記在並行 `pull`／`gc` 下可能鎖衝突（以重試一次降低）。

**Plan QA Gate**：`check-plan-covers-contract.ps1` 重跑，再 qa-coverage-verifier（輸入只含 Contract 與 Plan）。

## State Tracker（2026-10-07 收尾）

| branch | 狀態 | commit |
|---|---|---|
| b1-backend-temp-worktree | COMPLETE（live 測試 RED→GREEN；5 套既有 backend live 回歸通過） | `0c4c7ff` |
| b2-wrapper-passthrough | COMPLETE（stub 測試以舊 wrapper 驗 RED、新 wrapper GREEN） | `f3a0c47` |
| b3-version-docs-qa | COMPLETE（backend v2.15.0／wrapper v1.3.6 文件與版本釘；self 測試全過） | `f3a0c47`、`5c78983` |

## QA（逐條 AC，PASS／FAIL 與證據）

| AC | 結果 | 證據 |
|---|---|---|
| AC1 | PASS | `publish-temp-worktree.tests.ps1` T1：主樹有無關髒檔仍發布成功，bare repo 含 `docs/n1.md`，主樹 status 前後相同 |
| AC2 | PASS | T2 五型（unstaged／staged／untracked／刪除目錄前綴／rename 舊路徑半邊）全部在 scp 前拒絕，訊息含 `overlap` 與檔名，主樹無殘留 |
| AC3 | PASS | T0 預設模式仍拒髒樹；`nas-sync-actions`／`publish-staged-deletion`／`publish-many-paths`／`publish-dir-prefix-nested`／`remove-prune-and-write-verify` 與 backend／wrapper `tests/self` 全過 |
| AC4 | PASS | T2／T4／T9 後 `git worktree list` 僅 1 筆、`/tmp/sgb-wt-*` 無殘留；T1 同時驗證孤兒登記被 prune |
| AC5 | PASS | T3 pre-receive 拒一次後重試成功；T4 永遠拒絕 → 非零退出（非警告）且已清除 |
| AC6 | PASS | T1 輸出含 `temp-worktree mode`，稽核檔含 `[temp-worktree]` 行；預設檔 `publish-tempworktree-audit.log` 已入 `.gitignore` |
| AC7 | PASS（含已知限制） | 新測試覆蓋上列案例；taxonomy 僅對 `/home/jenkins/claude-skills` root 生效，拋棄式 /tmp repo 無法動態驗證，故 T7 為原始碼靜態檢查（qa-coverage-verifier 列為 Major 缺口 1，接受為已知限制） |
| AC8 | PASS | describe 輸出 `version 2.15.0` 且 capabilities 含 `temp-worktree-fallback`；SKILL.md／README／wrapper 版本釘一致；警語（`-SkipRebase` 無效、NAS 本地分支落後、wrapper 恆傳 `-Force`、TOCTOU／共用 `.git` 鎖）已寫入 |
| AC9 | PASS | T6 不帶 `-Force` 連續發布同一檔，第二次不被誤判衝突，bare 內容為 v2 |

post-execution `qa-coverage-verifier` 其他發現：scp 失敗訊息在 temp 模式誤導 → 已修（`5c78983`）；稽核行在 publish 前寫入、無法分辨成敗、髒檔為上傳路徑祖先時不判重疊、README 無獨立段落、`lock` 重試 regex 偏寬 → 皆 Minor，未動，列為後續觀察。`check-references.ps1`：關聯檔僅提及腳本名，語意不受影響（預設行為未變）。`check-remote-sync.tests.ps1` 在改動前即失敗（遠端 `03-skills/tools/...` 路徑不存在），與本次無關。

## Session Log

- 2026-10-07 走重度路徑（動 governed asset：synology-git-backend／synology-agent-script 的 SKILL.md）。Contract `af43279`、Plan `b0e34d8`（含使用者裁示：opt-in `-TempWorktree`；Plan QA 第二輪後改 Plan，使用者核可免第三輪直接進 b1）。
- **偏離 execute-item 標準流程（揭露）**：未建立 execute-item Execution Context——coverage-pass 會對 README bullet 產生約 100 個 `cov-*` 項，與本 item 3 個 branch 不成比例；改為每個 branch 手動 RED→GREEN（b1 以 `TempWorktree` 參數不存在確認 RED；b2 以舊 wrapper 確認 RED）。因此 execute-item 的 `_audit.log` COMPLETE 記錄不存在，`/contract-check` 的 I-1-7 前置條件不成立，未執行。
- 發布前 NAS 主工作樹仍髒，發布時使用本 item 的 `-TempWorktree`（吃自己的狗糧）視結果記入後續。
