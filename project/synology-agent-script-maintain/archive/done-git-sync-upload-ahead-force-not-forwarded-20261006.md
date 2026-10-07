---
source: items/todo-basehash-guard-no-baseline-helper-20260911.md（2026-10-06 補充段）
source_heading: "git-sync-upload-ahead 因 baseline-guard 必定失敗（Force 未轉傳）"
original_date: 2026-10-06
status: done
---

## git-sync-upload-ahead 因 baseline-guard 必定失敗（`-Force` 未轉傳給 backend）

**來源**：本專案 `/project-run` 2026-10-06 盤點時實測兩次失敗（`Refusing to overwrite … no baseline
recorded`），根因分析詳見 `items/todo-basehash-guard-no-baseline-helper-20260911.md` 的「2026-10-06
補充」段。本檔是從該段拆出的**可獨立驗收的修復項**；該檔仍保留「baseline mismatch 修法是否固化成
helper」的評估範圍，不隨本項結案。

## Contract

### Scope（要改什麼）

`synology-agent-script` 資產內，僅限以下範圍，且只為了讓 `git-sync-upload-ahead` 呼叫 backend
`sync-upload-ahead` 時一律帶 `-Force`，並補上因此需要的安全前置檢查：

1. `script/synology-agent-script.ps1` 的 `Do-GitSyncUploadAhead`：`$backendArgs` 加 `Force = $true`。
2. 同函式新增前置檢查：`origin/<branch>` 必須是 HEAD 的祖先（`git merge-base --is-ancestor`），否則
   拒絕上傳並提示先 merge（見下方「Plan 審查裁示」）。
3. `tests/git-sync-upload-ahead.tests.ps1`：共用 stub 改為把 `$Force.IsPresent` 寫入 `report.json`；
   新增「stub 收到 `-Force`」與「diverged 時拒絕」兩個情境；e2e 情境加一個「修改已追蹤檔案」的
   版本（修前會因 no baseline 失敗，才有判別力）；`-Only` 用法清單同步更新。
4. 版本字串對齊：script 檔頭註解、`Do-Describe`、`SKILL.md` frontmatter `version` 同步升到下一個
   patch 版（現況 script 為 v1.3.2、SKILL.md 為 v1.3.1，本次一併消除這個既有 drift），SKILL.md 的
   「git-sync-* implementation note」補一句「upload-ahead 一律帶 `-Force`，原因：內容來自已提交的
   git blob、暫存路徑每次全新，baseline-guard 對此 action 無意義；改以祖先檢查擋 DIVERGED」。
5. `tests/self/`（2026-10-06 使用者裁示納入）：新增對應新版號的 `script-version-v<新版>.ps1`
   （慣例：每次升版新增一支，取代前一支）、更新 `skill-md-seven-classifications.ps1` 的版號斷言、
   修正 `ps1-ascii-and-portability.ps1` 已壞掉的 `script-version-v1-3-1.ps1` 引用。

**語言約束**：SKILL.md note、測試內容與註解、script 註解一律英文 ASCII（`skill-md-seven-classifications`
與 `ps1-ascii-and-portability` 會檢查）。

### Plan 審查裁示（2026-10-06，使用者）

`qa-coverage-verifier` 審查 Plan 發現兩個 Major 缺口，使用者逐一裁示：

- **DIVERGED 防護**：`Do-GitSyncUploadAhead` 只看 `rev-list` 數量，不檢查 origin 是否為 HEAD 祖先；
  NAS 另有新 commit 時，NAS 才有的變更會被當成「要上傳」並以舊內容覆蓋，原本靠 baseline-guard 的 bug
  意外擋下，加 `-Force` 後會變成靜默覆蓋。**裁示：加祖先檢查＋diverged 測試。**
- **版本升級弄壞 `tests/self`**：寫死舊版號的 self-test 升版必 FAIL。**裁示：納入 Scope 同步更新。**
- 設計取捨說明：wrapper 既有的 `-Force` 開關在這個 action 內變成 no-op（一律轉傳），無法 opt-out；
  因有祖先檢查補位，接受此取捨。

### Out of scope（明確不做）

- 不改 `synology-git-backend`（backend 的 baseline-guard 對人工 `write` 仍有保護價值）。
- 不處理「baseline mismatch 修法 helper 化」（留在 basehash 那個 item）。
- 不動其他 action 的 `-Force` 行為，不新增對外參數。

### 目標（Goal）

對一個 repo 內「已存在、曾被追蹤」的檔案做本機 commit 後，直接呼叫
`synology-agent-script.ps1 -Action git-sync-upload-ahead` 就能成功上傳並對齊，不再需要
scp + `nas-commit-native` 手動繞法。

### 驗收標準（Acceptance criteria）

  1. **AC-1**：`Do-GitSyncUploadAhead` 傳給 backend 的參數 hashtable 含 `Force = $true`，且其餘既有欄位
  （Action/RemoteRoot/FileMapFile/MessageFile/DeletePaths）行為不變。
  2. **AC-2**：新增測試先 RED（修前 stub 收不到 `-Force`）再 GREEN（修後收到），且既有 5 個情境
  （git-show-lf-normalization、filemap-and-delete-dispatch、local-align-after-success、
  dirty-worktree-aborts、end-to-end-disposable-repo-lf-roundtrip）全部仍 PASS。
  3. **AC-3**：script 檔頭、`Do-Describe` 輸出、`SKILL.md` frontmatter 三處版本字串一致，且 SKILL.md
  note 已記載 upload-ahead 一律 `-Force` 及原因；`tests/self/` 全部腳本升版後仍 PASS（含修好
  `ps1-ascii-and-portability.ps1` 的壞引用），SKILL.md 與 script 維持純 ASCII。
  4. **AC-4**：實機驗證——先把工作樹 commit 乾淨，對 `agent-space-rumi` 的本機領先 commit（含修改已
  追蹤檔案）直接呼叫 `git-sync-upload-ahead`，成功、輸出無 `no baseline recorded`，上傳後本機 clone
  與 origin 對齊（backup branch 已建立），且 NAS 端檔案內容與本機 blob 逐位元相同（雜湊比對）。
  5. **AC-5**：修完後 `-Action describe` 與 `git-sync-status` 仍正常（回歸）。
  6. **AC-6**：`Do-GitSyncUploadAhead` 對 DIVERGED（`origin/<branch>` 非 HEAD 祖先）拒絕上傳，且有
  先 RED 後 GREEN 的 diverged 測試；錯誤訊息提示先 merge；不呼叫 backend。

### 路徑判斷（light / heavy）

**採 heavy path**（`/asset-set` + `[[execute-division]]` / `[[execute-item]]`）。

理由：(a) 改動目標是受治理的 skill 資產——script 本體加 `SKILL.md` frontmatter 版本與說明；本專案先前
同類（改 `synology-agent-script` 的 script/SKILL.md）一律走此路徑，且使用者既有規則是 governed
asset 不直接 Edit 完 push；(b) 落地需走 NAS-native commit（scp + `nas-commit-native`）這種對外且
不易回復的動作；(c) 改動本身雖只有一個分支，heavy path 的 RED-first 與 Plan QA Gate 剛好能防止
「測試一次就綠」的假驗證。使用者 2026-10-06 回覆「依照 /project-run 處理」，據此依 `/project-run`
section 2 的判準裁定，非使用者指定路徑。

## Plan

走 `[[execute-division]]`（heavy path）。Reuse 檢查：沒有可複用的新資產；本修復是擴充既有
`synology-agent-script` 的一個函式，不新建資產。

execute-target：`~/.claude/execute-targets/target-20261006-git-sync-upload-ahead-force.json`，
**單一 branch** `forward-force-in-upload-ahead`（skills：synology-agent-script / execute-item /
asset-set；tdd 無獨立 README，不列入）。由 `[[execute-item]]` 走 RED → GREEN：

1. **RED**：在 `tests/git-sync-upload-ahead.tests.ps1` 先改共用 stub 記錄 `$Force.IsPresent`，再新增
   「收到 `-Force`」、「diverged 拒絕」兩個情境與「修改已追蹤檔案」的 e2e 版本；修前全部必定失敗
   （AC-2、AC-6 的 RED）。
2. **GREEN**：在 `script/synology-agent-script.ps1` 的 `Do-GitSyncUploadAhead` 的 `$backendArgs`
   加 `Force = $true`（AC-1），並在上傳前加 `origin/<branch>` 祖先檢查（AC-6）；重跑新測試轉綠並確認
   既有 5 個情境（git-show-lf-normalization 等）仍 PASS（AC-2）。
3. **版本與文件**：script 檔頭、`Do-Describe`、`SKILL.md` frontmatter 三處升到同一 patch 版，
   SKILL.md 的 git-sync-* note 補記「upload-ahead 一律帶 `-Force`」、原因與祖先檢查（AC-3）；
   同步更新 `tests/self/`（新版 script-version 檢查、`skill-md-seven-classifications` 版號、
   修 `ps1-ascii-and-portability` 壞引用），全部以英文 ASCII 撰寫，並實跑整個 `tests/self/`（AC-3）。
4. **實機驗證（QA 階段，非 branch 內動作）**：先把工作樹 commit 乾淨，再對 `agent-space-rumi`
   已有的本機領先 commit 直接呼叫 `git-sync-upload-ahead`（同時也是本專案這次 Contract／Plan／
   Execute commit 的落地方式），確認無 `no baseline recorded`、本機對齊並建立 backup branch、
   NAS 端內容雜湊與本機 blob 一致（AC-4）；再跑 `-Action describe` 與 `git-sync-status` 做回歸
   （AC-5）。
5. **QA rework（2026-10-07 追加，非原 Plan）**：qa-coverage-verifier 回報 M-2（拉取 origin 失敗時
   祖先檢查對舊 ref 判斷＝fail-open；SKILL.md 宣稱「never overwrite」過強）。經 execute-item
   小型 cycle（exec-20261007-git-sync-upload-ahead-force-qa-rework，3 項）：① 拉取失敗即拒絕
   （新增 `fetch-failed-refused` 測試）；② SKILL.md 改述實際保證與限制（不鎖 NAS、看不到 NAS
   工作樹未提交變更），並擴充 `script-version-v1-3-3` 檢查；③ 流程權威檢查。TOCTOU／NAS 未提交 WIP
   屬 backend 層，另立 todo，不在本次修。
涉及檔案：`script/synology-agent-script.ps1`、`tests/git-sync-upload-ahead.tests.ps1`、
`SKILL.md`、`tests/self/script-version-v<新版>.ps1`（新增）、`tests/self/skill-md-seven-classifications.ps1`、
`tests/self/ps1-ascii-and-portability.ps1`（皆在 `skill/synology-agent-script/` 下，同屬 agent-space-rumi repo）。

落地：這些檔案本身就在 agent-space-rumi repo 內，與 item／STATE.md 一同本機 commit；
實際推上 NAS 一律由修好的 `git-sync-upload-ahead` 完成，若它仍失敗才退回 scp + `nas-commit-native`
（並在 QA 記為 AC-4 FAIL）。

## State Tracker

- Contract：已 commit（a4db83a）
- Plan：已 commit（2c85286）；Plan QA Gate 通過
- Execute：完成（execute-item exec-20261007-git-sync-upload-ahead-force，12 項全 GREEN，已寫 _audit.log）
- QA：完成（check-references、§11、qa-coverage-verifier、QA rework、AC-4 實機上傳、AC-5 回歸皆已執行；AC-1/2/3/5/6 PASS，AC-4 FAIL 且原因已拆出，見 Session Log 與驗收結果）
- 結案：2026-10-07 搬進 `archive/`（修復範圍內的目標已達成；AC-4 的失敗原因屬 backend／wrapper 的另一個缺陷，已另立 todo）

### 驗收結果（2026-10-07）

- AC-1 PASS：`$backendArgs` 含 `Force = $true`，其餘欄位不變。
- AC-2 PASS：RED→GREEN 皆有紀錄（舊碼 stub 收不到 `-Force`），原 5 個情境仍 PASS，現共 9 個情境 PASS。
- AC-3 PASS：script 檔頭／`describe`／SKILL.md frontmatter 皆 v1.3.3，note 已補；tests/self 相對基準線無回歸（11/13，2 支既有過期檢查，另立 todo）；SKILL.md 與 script 純 ASCII。
- AC-4 **FAIL（部分達成）**：
  - 達成：對 agent-space-rumi 的領先 commit 實際呼叫 `git-sync-upload-ahead`，輸出**不再出現** `no baseline recorded`，scp 上傳階段成功（Force 轉傳有效）。
  - 失敗：該批 commit 含刪檔，backend `sync-upload-ahead` 在 `Invoke-PublishCore` 的 scoped `git add` 對已 `git rm` 的路徑報 `pathspec did not match`，未產生 commit。→ 依 Plan 退回 `nas-commit-native` 收尾（NAS commit `bf975d7`，已 push）。
  - 雜湊比對：13 個髒檔中 12 個與本機 blob（LF 正規化後）逐位元相同；1 個（`todo-basehash-guard-…md`，blob 結尾有 2 個換行）被 wrapper 讀 blob 時丟掉 1 個換行，已手動 scp 精確內容補正後雜湊一致。
  - 本機對齊：已建立 `backup/pre-sync-*` 分支並 `checkout -B master origin/master`，與 origin 的差異僅該 md 檔的 CRLF/LF（忽略 CR 後相同）。
  - 兩個失敗原因皆在本項 Out of scope（backend／wrapper 的另一缺陷），已拆成獨立 todo：`todo-backend-sync-upload-ahead-delete-path-git-add-fails-20261007.md`、`todo-upload-ahead-trailing-blank-line-dropped-20261007.md`。
- AC-5 PASS：`describe` 回 v1.3.3；`git-sync-status` 落地後為 `OK`（local／NAS head 同為 `bf975d7`）。
- AC-6 PASS：diverged 時拒絕上傳、不呼叫 backend，有 RED→GREEN 測試；實際上也在 QA 時擋下過一次真實的 DIVERGED（ahead 3／behind 10）。

## Session Log

- 2026-10-06：Contract 寫入。
- 2026-10-06：Plan 寫入並通過 Plan QA Gate；使用者裁示加祖先檢查＋納入 tests/self。
- 2026-10-07：Execute 完成。程式 v1.3.3（Force 一律轉傳＋祖先檢查）、測試新增 force-forwarded／diverged-refused／e2e-modify-tracked-file 三個情境（原 5 個仍 PASS）、SKILL.md note 補記、tests/self 升版（script-version-v1-3-3 取代 v1-3-2、修好 ps1-ascii 壞引用）。
- 2026-10-07：Execute 期間發現（均不在 Contract 內，已如實記錄、未擅自處理）：
  1. `tests/self/land-skill-and-script-match-draft.ps1`、`remote-published.ps1` 是 close-check-rumi item 51 的一次性落地檢查（綁死歷史 draft／commit），本變更之前就已 FAIL；synology-agent-script 的 tests/self 因此為 11/13 PASS，這 2 項屬既有失敗。
  2. 權威 skill 的 tests/self 本來就有既有失敗（project-run 15/130、execute-division 8/29、asset-set 10/77、execute-item 0/32）；故 item-009~012 的「suite passes」經 execute-item 重設計改為「相對基準線無回歸」（基準線與 hash 清單存於 `~/.claude/executions/cov-artifacts/exec-20261007-git-sync-upload-ahead-force/baseline.json`）。
  3. SKILL.md 原有 2 個 em dash（非 ASCII，HEAD 就有），先前 ASCII 檢查因 PS5 以 ANSI 解碼而漏抓；已改為 `--` 並把新版 ASCII 檢查改為 byte 層級。
- 2026-10-07：QA（qa-coverage-verifier）結果：0 Blocker／2 Major／4 Minor；check-references 通過、§11 僅 `items/README.md`／`archive/README.md` 既知誤報。**QA rework**：
  - M-1（agent-space-rumi 本機與 origin 已 DIVERGED：ahead 3／behind 10，peer 持續推送）→ AC-4 實機上傳前必須先 `git merge origin/master`（新的祖先檢查正確拒絕了這種狀況，也是它的真實驗證）；不屬程式缺陷。
  - M-2 路徑 A（拉取 origin 失敗時對舊 ref 判斷）→ 已修：拉取失敗即 throw，新增 `fetch-failed-refused` 測試（舊碼 RED：exit 0 且呼叫 backend；新碼 GREEN；全套 9 情境 PASS）。SKILL.md 宣稱改為如實描述（含 fail-closed 與限制）。
  - M-2 路徑 B（檢查與 scp 間無鎖）、路徑 C（NAS 工作樹未提交 WIP 看不到）→ 屬 backend `sync-upload-ahead` 層，另立 todo，本次不修；SKILL.md 已明載此限制。
  - m-1（merge-base 退出碼 128 被一律說成 diverged）、m-2（detached HEAD／非 master 分支無測試）→ 不修，記錄於此。
  - m-3（範圍外新增的 3 支 `tests/self/readme-*.ps1`，用於覆蓋 README bullet、execute-item coverage-pass 要求）→ 於此補登記，全 PASS 無害。
  - m-4（`SKILL.md.basehash` sidecar 與新內容不符）→ 由 backend publish 流程維護，與 todo-basehash-guard 同源，不手改。
- 2026-10-07：AC-4／AC-5 實機驗證與結案。前置誤判：Git Bash 的 MSYS 路徑轉換把 `-RemoteRoot /home/...` 轉成 Windows 路徑，`git-sync-status` 因而靜默回報 `NAS_UNREACHABLE`（NAS 實際可連），加 `MSYS_NO_PATHCONV=1` 後正常；已另立 todo。結果見「驗收結果」。另立的後續 todo（皆 2026-10-07）：backend 含刪檔批次 `git add` 失敗、wrapper 結尾空行丟失、NAS TOCTOU／未提交 WIP（M-2 B/C）、過期 tests/self 與權威 suite 既有失敗、非 POSIX RemoteRoot 靜默 UNREACHABLE。
