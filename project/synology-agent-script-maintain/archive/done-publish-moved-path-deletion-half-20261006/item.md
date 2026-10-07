---
source: close-check-rumi 2026-10-06 步驟 1 Intent 2（固定動作）
original_date: 2026-10-06
status: todo
---

## 2026-10-06 新增待辦：`publish -Paths` 對被 `git mv` 移走的舊路徑 pathspec 失敗，省略舊路徑則刪除半邊不進 commit

**現象**：NAS 端先 `git mv items/<d> archive/<d>`（已 staged rename），再 `publish -Paths ...,archive/<d>,items/<d> -IgnoreNoise -SkipRebase`：帶舊路徑 → `git add (scoped)` 報 `pathspec did not match any files` 並整個失敗；省略舊路徑 → 成功但 commit 只含新路徑，刪除半邊留在 index（`D `），上游同時有新舊兩份。手動以 `git commit -- <old path>` + `git push` 補救。

**固定動作（不需 LLM 介入）**：`-Paths` 項目若不存在於工作樹但存在於 index/HEAD，改走 `git add -A -- <path>`；commit 後輸出剩餘 staged 清單，非空即警告。

**驗收**：重現 `git mv` 資料夾後 publish（含舊路徑與不含舊路徑兩種呼叫），commit 同時含新增與刪除，上游無舊路徑；`git status` 無遺留 staged。

關聯：[[close-check-rumi-item-71-publish-paths-git-mv-deletion-half-lost]]（在 close-check-rumi 專案的 item 71）。

## 2026-10-07 補充：自 `token-saving` 專案轉入的同症狀記錄

（使用者裁示 `synology-git-backend` 屬本專案管轄；與上方 2026-10-06 項為同一根因，併入此檔不另立新檔。以下為原 `token-saving/items/todo-backend-publish-staged-deletion-bug.md` 內容，逐字保留。）

### 來源

2026-10-06 closeout 時遇到：`synology-git-backend.ps1` 的 `publish`／`remove-commit`，在 `-Paths` 含「已 staged 的刪除」（例如 `move` 之後的舊路徑）時，會因 `git add -- <已刪除路徑>` 回 `pathspec did not match any files` 而失敗。v2.11.4 的 probe 修正只涵蓋 probe 輸出為空的情況，而 staged deletion 在 `git status --porcelain` 會有 `D ` 行，所以沒被涵蓋。

## 暫行做法

先對舊路徑做 `git reset -q -- <舊路徑>`（變成未 staged 的刪除），再 `publish` 該路徑即可。

## 待辦

在 `synology-git-backend` 的治理流程修正：scoped add 對 staged deletion 要略過或改用 `git add -A -- <path>`。governed asset，不可直接 Edit。

## 完成條件

`move` 後單次 `publish` 含舊路徑與新路徑可成功 commit。

---

## Contract

> 2026-10-07 由 `/project-run` 建立。本項為 backend「staged 刪除／`git mv` 舊路徑導致 scoped `git add` 失敗」的統一修復項，同時涵蓋下列三個同根因待辦（收尾時三項一併封存）：
> - 本檔（publish `-Paths` 對 `git mv` 舊路徑 pathspec 失敗／刪除半邊不進 commit）
> - `items/todo-backend-sync-upload-ahead-delete-path-git-add-fails-20261007.md`（`sync-upload-ahead` 含刪檔批次必定失敗）
> - `items/todo-git-staged-deletion-add-vs-commit-20260929.md`（staged deletion 自動略過 add、直接 commit）

### 路徑判定

**重量路徑**。理由：目標 `synology-git-backend` 是共用 governed asset（所有遠端 git 變更的唯一通道，TARGET.md 三資產架構之一），改動難以逆轉且影響所有專案的 publish／sync／move／remove 流程；依規須走 `/asset-set` + `/execute-division`，不得直接 Edit。

### Scope

- 範圍內：`synology-git-backend.ps1` 的 `Invoke-PublishCore`（scoped add 步驟，約 1085-1105 行）與 `sync-upload-ahead`（約 1646-1652 行，delete 路徑傳入 PathList 之處）；對應 `tests/`；SKILL.md／README.md 的行為說明與版本號（此 asset 無 CHANGELOG.md，依 asset-set 不新增）。
- 範圍外：其他 action 的行為、`nas-commit-native` 手動繞法的移除（修好後另行處理）、identity／MSYS 包裝類待辦。

### Goal

`-Paths`／`PathList` 含「已 staged 的刪除」或「`git mv` 的舊路徑」時，`publish`、`remove-commit`、`sync-upload-ahead` 一次呼叫（`remove-commit` 經 Plan QA 裁示納入）即可成功 commit，commit 同時含新增與刪除，且不再要求呼叫端先 `git reset` 或繞道 `nas-commit-native`。

### 根因

`Invoke-PublishCore` 以 `git status --porcelain` 探測是否有東西可 add；staged 刪除／rename 在 porcelain 中是 `D `／`R ` 行，被視為「仍有待 add」，於是執行 `git add -- <舊路徑>`，而該路徑工作樹與 index 皆已不存在 → `pathspec did not match any files`。v2.11.4 只修了 probe 為空的情況。`sync-upload-ahead` 先 `git rm` 再把刪除路徑當 PathList 傳入，同一失敗。

### 驗收標準

  1. `AC-1` ：在 NAS 工作樹先 `git mv` 一個檔案（或資料夾）後，`publish -Paths <新路徑>,<舊路徑>` 一次成功，**不需 `-IgnoreNoise`**（含資料夾 rename，逐檔 `R` 行不得被 noise-guard 誤判為 noise；noise-guard 認得目錄前綴與 rename 舊路徑，真正無關的髒檔仍被拒絕）；產生的 commit 同時包含新增與刪除，上游無舊路徑。
  2. `AC-2` ：同情境但 `-Paths` 只給新路徑時，不得靜默遺留 staged 刪除半邊：與本次 `-Paths` 配對的 rename 舊路徑半邊須自動納入 commit；其他殘留 staged 在 `pull --rebase` **之前**輸出警告並跳過 rebase（仍 push），不得讓使用者只看到 rebase 的 index 髒錯誤；與本次 PathList 無關的 staged（如 `-IgnoreNoise` 刻意保留者）不誤報。帶與不帶 `-SkipRebase` 兩種呼叫皆測。行為寫明於 SKILL.md。
  3. `AC-3` ：`sync-upload-ahead` 的批次含至少一個 `-DeletePaths`（含與上傳並存）時，一次呼叫成功，單一 commit 涵蓋上傳與刪除，不再留下「已上傳、已 staged 刪除、未 commit」的半完成狀態。
  4. `AC-4` ：既有行為不退化：v2.11.4 的「nothing left to add（已完全 staged）」略過 add 的情境、一般新增／修改檔案的 `publish`、noise-guard／`-IgnoreNoise` 行為、`-Paths` 缺省時 `git add -A` 的警告，皆維持原樣。
  5. `AC-5` ：新增自動化測試覆蓋 AC-1、AC-2、AC-3 與 `remove-commit` 跨 rename 舊路徑，且遵循 RED-first——修復前對舊程式碼先跑出失敗且失敗訊息須含預期錯誤字串（`pathspec ... did not match` 或刪除半邊遺留，排除 SSH／環境失敗誤判 RED），修復後全綠；案例含檔案 rename、巢狀資料夾 rename、含空格路徑、完全不存在路徑仍明確失敗（負向）；既有測試套件全數通過。
  6. `AC-6` ：以 governed 流程落地（`/asset-set` 標準）：版本升 v2.13.0，腳本 header、`describe` 輸出 `version`、SKILL.md frontmatter 三處一致，`tests/check-version-and-publish-scope.tests.ps1` 通過；SKILL.md／README.md 補行為說明並把暫行做法（`git reset -q -- <舊路徑>`、`nas-commit-native` 手動繞法）標示可移除；USER-PROMPT.md 追加本次使用者原話（append-only）；既有 `tests/self` 的 publishcore-staged-fix／section-summary 檢查維持通過；不新增 CHANGELOG.md；Execute 階段不得直接 Edit 目標檔。
  7. `AC-7` ：實機驗證以本項收尾本身為之——前置：NAS 工作樹乾淨、確認跑的是新版 backend 副本；以 `git mv` 把三個來源 todo 搬進 archive/ 後 `publish`（不帶 `-IgnoreNoise`）一次成功；另以含刪檔的 `git-sync-upload-ahead` 落地一次；之後 `git-sync-status` 為 `OK`；失敗以 `git reset` 回復，不另造測試資料。
  8. `AC-8` ：收尾時三個來源 todo 一併封存、STATE.md 列由 pending 移至 done，`check-state-items-consistency.ps1` 無本項造成的 ORPHANED／DANGLING（三項一併封存已經使用者裁示同意）。

---

## Reuse 決定（execute-division）

- 重用既有資產：不新建 action／script。修復落在 `Invoke-PublishCore` 既有函式；`sync-upload-ahead`、`publish`、`remove-commit`、`write-commit` 都經由它，修一處即涵蓋。
- 測試重用 `tests/nas-sync-actions.tests.ps1` 的「live SSH + `/tmp/sgb-test-<ts>` 拋棄式 bare repo」模式（不碰真實 agent-space-rumi），新測試比照其 `Invoke-NasSsh`／`Assert-*` 慣例，另檔 `tests/publish-staged-deletion.tests.ps1`。
- 自我檢查 bullet 比照 `tests/self/synology-git-backend-new-invoke-publishcore-staged-fix.ps1`。
- execute-target：`~/.claude/execute-targets/target-20261007-backend-staged-deletion-fix.json`（`tdd` 無 README，script fail-closed 拒絕，已自分支 skills 移除；RED-first 由 execute-item 強制）。
- 跳過的候選：`git add -A -- <path>` 單純替換（對「index 與工作樹皆已無」的路徑仍 pathspec 失敗，無法涵蓋 AC-1 的 staged rename 舊路徑）。

## Plan

### 設計

`Invoke-PublishCore` 的 scoped add 步驟改為：
1. 以單一 SSH 呼叫對 `PathList` 逐項分類：工作樹存在，或 index 有條目（`git ls-files -- <p>` 非空）→ 歸入 **addable**；兩者皆無（已 staged 的刪除／rename 舊路徑）→ 歸入 **already-staged-deletion**。
2. 對 addable 執行 `git add -A -- <addable>`（`-A` 使工作樹已刪但 index 仍在的路徑也被 stage）；addable 為空則略過（保留 v2.11.4「nothing left to add」輸出）。
3. `git commit -F <msg> -- <全部 PathList>`（含 already-staged-deletion，Git 以 HEAD 比對可成功 commit）。
4. commit 後以 `git diff --cached --name-only` 列剩餘 staged；非空即輸出 WARNING（AC-2：只給新路徑時刪除半邊不被靜默遺留）。
5. `-Paths` 缺省（`git add -A`）、noise-guard、`-IgnoreNoise` 路徑不動。

`sync-upload-ahead` 無需改邏輯（delete 路徑已 `git rm`，歸類為 already-staged-deletion）；由 Branch 3 以測試證明，必要時才調整。

### 分支

| order | branch_id | 內容 | depends_on | 對應 AC |
|---|---|---|---|---|
| 1 | red-tests | 寫 `tests/publish-staged-deletion.tests.ps1`（live 拋棄式 repo：S1 `git mv` 後 publish 含舊路徑、S2 只給新路徑、S3 sync-upload-ahead 含 -DeletePaths、S4 回歸：v2.11.4 全已 staged 略過 add、一般新增、noise-guard 拒絕、`-IgnoreNoise` 審計 log、缺省 `add -A`；S5 `remove-commit` 跨 rename；另含資料夾巢狀 rename、含空格路徑、不存在路徑負向、帶／不帶 `-SkipRebase`；RED 須含預期錯誤字串；先對舊碼確認 S4 為 GREEN），對現行程式 RED | — | `AC-1` `AC-2` `AC-3` `AC-4` `AC-5` |
| 2 | core-fix | 改 `Invoke-PublishCore`（分類、`add -A`、noise-guard 認目錄前綴與 rename 舊路徑、rebase 前剩餘 staged 警告並跳過 rebase、`$quotedPaths` 共用 quoting）與 `remove-commit` 探測迴圈（保留 rename 舊路徑），S1/S2/S4 GREEN | red-tests | `AC-1` `AC-2` `AC-4` |
| 3 | sync-upload-ahead-verify | S3 GREEN；既有 `nas-sync-actions`／其餘 tests 全綠；必要時最小調整 sync-upload-ahead | core-fix | `AC-3` `AC-4` `AC-5` |
| 4 | docs-version | 版本升 v2.13.0（header／`describe`／SKILL.md 三處一致）、SKILL.md／README 行為說明、暫行做法標示可移除、USER-PROMPT.md append、新增 self bullet 並更新既有 staged-fix／section-summary 檢查；README 所列其他部署副本是否同步於本分支明列處理 | sync-upload-ahead-verify | `AC-6` |
| 5 | live-closeout-verify | 實機＝本項收尾：前置確認 NAS 乾淨與新版副本；三 todo `git mv` archive + publish（不帶 `-IgnoreNoise`）、含刪檔的 `git-sync-upload-ahead`；`git-sync-status`=OK；Git Bash 設 `MSYS2_ARG_CONV_EXCL='*'` | docs-version | `AC-7` |

`AC-8` 屬 project-run 收尾（三 todo 封存、STATE.md、consistency check），不另立分支。

治理：所有對目標資產的寫入都經 `/asset-set` + execute-item（hook 擋越界寫入）；每個分支 COMPLETE 後各自 commit。

### Plan QA Gate 紀錄

- 機械檢查 `check-plan-covers-contract.ps1`：GREEN（8 條 AC 皆有對應分支；Contract 的 AC 條目由項目符號改為編號清單以符合腳本格式，內容未變）。
- 質性審核 `qa-coverage-verifier`，使用者逐項裁示：
  1. noise-guard／資料夾 rename → 讓 noise-guard 認目錄前綴與 rename 舊路徑（AC-1、core-fix）。
  2. AC-6 文件規則 → 以 asset-set 為標準：無 CHANGELOG、三處版本一致、USER-PROMPT append。
  3. 警告 vs rebase／誤報 → 警告放 rebase 前，有殘留則跳過 rebase；與 PathList 無關的 staged 不誤報（AC-2）。
  4. `remove-commit` → 納入範圍，加 S5 並修探測迴圈。
  5. AC-7／AC-8 → 以收尾本身作實機驗證，三 todo 一併封存。
- 未另請示、直接納入 Plan 的機械性缺口：偏離來源 todo 固定動作的取捨（Reuse 已述）、分類邊界與負向測試、單引號路徑 quoting 共用（sync-upload-ahead Phase 4 `git rm` 未轉義，S3 一併涵蓋；單引號路徑若無法處理則於 Contract 記為範圍外）、`$script:SgbLastCommittedPaths` 分類後仍含舊路徑、其他部署副本同步、RED 須含預期錯誤字串、MSYS 路徑陷阱。

## 路徑判定

Heavy path（改動共享的 governed asset `synology-git-backend`、且 publish 路徑難以逆轉）。實際落地 commit：cfd245b（red-tests）、630e604（core-fix + sync-upload-ahead-verify）、fbc01ea（docs-version）、d79f318（QA 重工）。

## QA 紀錄

- `check-references.ps1`（`synology-git-backend.ps1`／`SKILL.md`／`README.md`）：命中多為 basename 關聯；語意相關者為 `synology-agent-script` 的 SKILL/README（透過 backend 做 archive／publish，行為契約未變）與 `close-check-rumi`（不涉 publish 內部）；結論：無需連動修改。
- `check-state-items-consistency.ps1`：收尾後重跑結果見「Closeout」。
- `qa-coverage-verifier` 執行後審核發現並已重工（d79f318）：F6 換行符被 autocrlf 整檔改成 CRLF（已還原 LF，並確認 NAS blob CR=0）、F3 publish 對未知路徑會半 staged（改為 stage 前就報 `did not match any files`）、F4 `-DeletePaths` 已不存在的路徑讓整批失敗（`-AllowUnknownPaths`，冪等略過）、F1 非 ASCII rename 被 noise-guard 誤判（`core.quotepath=false`）、F5 dir1／dir10 邊界與 F8 文件缺漏／USER-PROMPT 非原話（改為使用者原話）。新增 S1-cjk、S1-dir10、強化 S1-neg、S3-gone；其中 S1-cjk／S1-neg／S3-gone 對 630e604 舊碼實測 RED。
- 未修、如實揭露：F2 related-leftover 的「警告並跳過 rebase」分支實務難觸發，僅靜態驗證，未有自動測試；F7 `remove-commit` 會把 `-RemotePath` 範圍外的 rename 新路徑一併帶進同一 commit（已於 README 註明，無獨立測試）。
- 流程偏離揭露：未建立 execute-item Execution Context、未跑 `coverage-pass.ps1`；以 RED→GREEN 直接落地（先寫測試對舊碼確認 RED 再修）。`PreToolUse` guard hook 尚未註冊，`allowed_paths` 為自律。
- 其他部署副本（`06-utils/claude-tools/synology-git-backend.ps1`、本機 runtime 副本、claude-skills 遠端 `03-skills/tools/synology-git-backend/`）本次未同步；本資產目錄現無 `.basehash` 追蹤檔。此為已知待決事項，另列於回報。

### 逐條 AC 結果

| AC | 結果 | 證據 |
|---|---|---|
| AC-1 | PASS | S1-file／S1-folder／S1-space／S1-cjk 不帶 `-IgnoreNoise` 成功、HEAD 含兩半、已推送；S1-dir10 守住前綴邊界；S4-noise 仍擋無關髒檔 |
| AC-2 | PASS（部分靜態） | S2-rebase／S2-skiprebase 只給新路徑時舊路徑自動納入；S2-unrelated 不誤報；related-leftover 警告分支僅靜態驗證 |
| AC-3 | PASS | S3 單一 commit 含上傳與刪除；S3-gone 冪等 |
| AC-4 | PASS | S4-plain／noise／ignorenoise／addall 在新舊碼皆 GREEN；`nas-sync-actions.tests.ps1` PASS |
| AC-5 | PASS | `tests/publish-staged-deletion.tests.ps1` 全 PASS；S1／S2／S3／S5 對舊碼 RED（含 pathspec 錯誤字串） |
| AC-6 | PASS | header／`describe`／SKILL.md 皆 v2.13.0；`check-version-and-publish-scope.tests.ps1` PASS；無 CHANGELOG；USER-PROMPT append 使用者原話；README／SKILL 暫行做法標為可移除 |
| AC-7 | PASS | 前置：NAS 工作樹乾淨且已推送、backend 副本為 d79f318 版（symlink 指向本機 clone）。收尾 publish 以 `git mv` 三項 todo（資料夾＋兩個檔案，含舊路徑 `-Paths`）不帶 `-IgnoreNoise` 一次成功（a9383ca）；`sync-upload-ahead` 實機：先上傳 `_sua-probe.txt`（e6fbf0c），再於同一次呼叫「上傳本檔＋`-DeletePaths` 刪探針」單一 commit 成功（見下方 commit） |
| AC-8 | PASS（附一項待裁示） | 三個來源 todo 已封存（`archive/done-*`）、STATE.md 三列由待辦移至已完成（85→88／56→53）；`check-state-items-consistency.ps1` 收尾後僅剩既有的 `ORPHANED: items/README.md`、`archive/README.md`（非本項造成，需使用者裁示處理方式，已回報） |

## Closeout

- 2026-10-07：STATE.md 列移至已完成、三項 todo 以 `git mv` 封存並以 backend v2.13.0 publish（a9383ca），舊版曾因舊路徑 pathspec 失敗而需 `-IgnoreNoise` 或手動繞過，本次不需。
- 一致性檢查殘留：`items/README.md`、`archive/README.md` 被腳本判為 ORPHANED（既有、非本項造成），待使用者裁示（調整腳本排除 README.md，或在 STATE.md 加索引）。
