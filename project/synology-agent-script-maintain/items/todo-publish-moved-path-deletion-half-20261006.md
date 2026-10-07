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

- 範圍內：`synology-git-backend.ps1` 的 `Invoke-PublishCore`（scoped add 步驟，約 1085-1105 行）與 `sync-upload-ahead`（約 1646-1652 行，delete 路徑傳入 PathList 之處）；對應 `tests/`；SKILL.md／README.md 的行為說明與版本號、CHANGELOG。
- 範圍外：其他 action 的行為、`nas-commit-native` 手動繞法的移除（修好後另行處理）、identity／MSYS 包裝類待辦。

### Goal

`-Paths`／`PathList` 含「已 staged 的刪除」或「`git mv` 的舊路徑」時，`publish`、`remove-commit`、`sync-upload-ahead` 一次呼叫即可成功 commit，commit 同時含新增與刪除，且不再要求呼叫端先 `git reset` 或繞道 `nas-commit-native`。

### 根因

`Invoke-PublishCore` 以 `git status --porcelain` 探測是否有東西可 add；staged 刪除／rename 在 porcelain 中是 `D `／`R ` 行，被視為「仍有待 add」，於是執行 `git add -- <舊路徑>`，而該路徑工作樹與 index 皆已不存在 → `pathspec did not match any files`。v2.11.4 只修了 probe 為空的情況。`sync-upload-ahead` 先 `git rm` 再把刪除路徑當 PathList 傳入，同一失敗。

### 驗收標準

- **AC-1**：在 NAS 工作樹先 `git mv` 一個檔案（或資料夾）後，`publish -Paths <新路徑>,<舊路徑>` 一次成功；產生的 commit 同時包含新增與刪除，上游無舊路徑。
- **AC-2**：同情境但 `-Paths` 只給新路徑時，不得靜默遺留 staged 刪除半邊：要嘛納入 commit，要嘛在 commit 後輸出剩餘 staged 清單並警告（非空即警告）；行為擇一並於 SKILL.md 寫明。
- **AC-3**：`sync-upload-ahead` 的批次含至少一個 `-DeletePaths`（含與上傳並存）時，一次呼叫成功，單一 commit 涵蓋上傳與刪除，不再留下「已上傳、已 staged 刪除、未 commit」的半完成狀態。
- **AC-4**：既有行為不退化：v2.11.4 的「nothing left to add（已完全 staged）」略過 add 的情境、一般新增／修改檔案的 `publish`、noise-guard／`-IgnoreNoise` 行為、`-Paths` 缺省時 `git add -A` 的警告，皆維持原樣。
- **AC-5**：新增自動化測試覆蓋 AC-1、AC-2、AC-3 三種情境，且遵循 RED-first——修復前對舊程式碼先跑出失敗，修復後全綠；既有測試套件全數通過。
- **AC-6**：以 governed 流程落地：版本號遞增（minor 或 patch 依 SKILL.md 慣例）、SKILL.md／README.md 補上行為說明與已移除的暫行做法（`git reset -q -- <舊路徑>` 與 `nas-commit-native` 手動繞法的註記標示可移除）、CHANGELOG 有紀錄；Execute 階段不得直接 Edit 目標檔。
- **AC-7**：實機驗證：對 agent-space-rumi 以真實流程跑一次「`git mv` item 進 archive/ 後 publish」與「含刪檔的 `git-sync-upload-ahead`」，兩者皆一次成功，之後 `git-sync-status` 為 `OK`。
- **AC-8**：收尾時三個來源 todo 一併封存、STATE.md 列由 pending 移至 done，`check-state-items-consistency.ps1` 無本項造成的 ORPHANED／DANGLING。
