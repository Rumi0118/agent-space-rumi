# item 34：`/framework-verify` 對 agent-framework 本機 clone 誤判 `DIRTY`，原因是 `.basehash` 側車檔未被忽略

## 現象

本輪執行步驟 3（`/framework-verify`，本機 `C:\Users\User\...`）：`script/sync-status.ps1`（不帶任何
`-IgnorePatterns`，`framework-verify.md` 本身也沒有覆蓋這個參數）回報 `DIRTY`。核對
`git status --porcelain` 實際內容，5 筆全部是未追蹤的 `*.basehash` 側車檔：

```
?? commands/project-run.md.basehash
?? skills/project-run/SKILL.md.basehash
?? skills/project-run/tests/self/cov-project-run-1.ps1.basehash
?? skills/project-run/tests/self/cov-project-run-2.ps1.basehash
?? skills/project-run/tests/self/cov-project-run-3.ps1.basehash
```

這些檔案是 `synology-git-backend` 用來追蹤基準雜湊的側車檔，本來就不進版控、也預期會以未追蹤檔案
長期存在於本機（`agent-framework` 本身沒有 `.gitignore`，`git ls-files` 確認沒有任何 `.basehash`
被追蹤）。依契約 `DIRTY` 一律拒絕執行 `/framework-install`（未動 clone 或任何部署目標），本輪僅
回報現況。

## 為什麼 agent 不能直接處理

- `install/space-verify.md` 已經為同一類噪音（`*.basehash`、
  `skill/synology-git-backend/publish-ignorenoise-audit.log`、
  `skill/synology-git-backend/auto-sync-cache.json`）加上 `-IgnorePatterns` 覆蓋參數，共用腳本
  `sync-status.ps1` 本身也原生支援這個過濾（見 `framework-lifecycle/SKILL.md` 第 16 行），但
  `commands/framework-verify.md` 目前完全沒有套用同一組覆蓋——這是兩個 command 檔之間的治理落差，
  修正屬於「修改共用治理資產（command 檔的參數覆蓋/或新增 `agent-framework/.gitignore`）」，兩者
  都會影響所有機器日後的 verify/install 判斷結果，需要使用者裁示要採哪一種修法（改
  `framework-verify.md` 加 `-IgnorePatterns`，或是在 `agent-framework` repo 根目錄新增
  `.gitignore` 排除 `*.basehash` 與對應稽核檔），不可由 agent 自行決定並逕行修改/發布共用腳本或
  command 契約。
- 此現象與既有 [[close-check-rumi-item-5-local-clone-drift-needs-review]] 同樣是「agent-framework
  本機 clone 呈 DIRTY」的子分類，但成因（`.basehash` 噪音 vs. `deploy-item.ps1` WIP 開發中變更）
  完全不同、彼此獨立，故另開新項目，不併入 item 5。

## 建議下一步

使用者可選擇以下之一：
(a) 比照 `install/space-verify.md` 的做法，在 `commands/framework-verify.md`（以及連動的
`framework-install.md` 若有需要）加上與 `space-verify.md` 相同的 `-IgnorePatterns` 覆蓋參數；
(b) 在 `agent-framework` repo 根目錄新增 `.gitignore`，排除 `*.basehash` 與
`skill/synology-git-backend/publish-ignorenoise-audit.log`、
`skill/synology-git-backend/auto-sync-cache.json` 等已知側車/稽核噪音（`git status --porcelain`
預設就不會列出被 `.gitignore` 排除的未追蹤檔案，連 `-IgnorePatterns` 都不需要）；
(c) 維持現狀，接受 `agent-framework` 本機 clone 只要曾經執行過 `synology-git-backend` 的 `read`
動作留下側車檔，`/framework-verify` 就會長期誤判 `DIRTY`、`/framework-install` 也會因此長期拒絕
執行。

本次未自行修改任何 command 檔或新增 `.gitignore`，純粹回報現況；`/framework-install` 依契約拒絕
執行，本機 agent-framework clone 內容本身未受影響（三層 HEAD 仍一致，差異純粹是未追蹤的側車檔）。

## 2026-10-04 裁示與處理（`/project-run`）

**裁示**：使用者經 `AskUserQuestion` 選擇「建議下一步」選項 (b)——在 `agent-framework` repo 根目錄
新增 `.gitignore`，排除 `*.basehash` 與既知側車/稽核噪音。

**處理路徑判斷（輕/重量路徑）**：本項改動對象是 `agent-framework` 根目錄新增 `.gitignore`，依
`project-run` README 的治理檔案判準屬於會影響所有機器日後 verify/install 判斷結果的共享治理變更，
本專案過去處理 `agent-framework` 異動的慣例是走完整 `/asset-set`+`/execute-division`+`/execute-item`
重量路徑。但使用者在本輪針對本項與 item 47 一併裁示：**直接採輕量路徑執行**，理由如下：
1. 重量機制（RED-first TDD、script 強制覆蓋率檢查、asset-shape 偵測）設計對象是「有測試覆蓋的
   SKILL 資產」，一個單純的 `.gitignore` 新增不具備可測試的程式邏輯形狀，套用該機制會是形式大於
   實質的空轉。
2. 已有 item 51 的前例：同類小範圍、單一分支的改動套用重量機制「跑不動」（`contract-check` 背後
   script 未部署、branch-diff 設計與單分支流程不匹配），改以人工核對驗收標準取代，顯示重量路徑
   不是本類改動唯一可行選項。
3. 改動本身風險可逆——`.gitignore` 僅新增排除規則，不刪除/修改任何既有追蹤內容，誤判可直接刪除
   該檔案或規則行還原，不符合「難以逆轉」判準。
綜合上述比例原則判斷，本項改動範圍單一（單一檔案、單一動作），依本 SKILL 第 2 節歸類為輕量路徑
Tier 3。

**Contract**：在 `agent-framework` NAS 端 repo 根目錄新增 `.gitignore`，內容至少排除
`*.basehash`、`skill/synology-git-backend/publish-ignorenoise-audit.log`、
`skill/synology-git-backend/auto-sync-cache.json` 三類既知噪音。驗收標準：
1. `agent-framework` 根目錄存在 `.gitignore`，且內容包含上述三條排除規則。
2. 有一筆明確 commit 記錄此次新增及原因。
3. 已推送至上游。
4. 實測驗證：核對本機 `agent-framework` clone 目前已存在的 5 個 `*.basehash` 側車檔案，新增
   `.gitignore` 生效後，`git status --porcelain` 不再將其列為未追蹤檔案（即 `DIRTY` 誤判根因已解除）。

**Plan**（Tier 3，單一動作，對話決定做法）：直接用 `synology-git-backend.ps1 -Action write-commit`
對 `agent-framework` NAS 端 repo 根目錄寫入一個新檔案 `.gitignore`（repo 目前未追蹤任何 `.gitignore`，
純新增、不覆蓋既有檔案），內容為三行排除規則（`*.basehash`、
`skill/synology-git-backend/publish-ignorenoise-audit.log`、
`skill/synology-git-backend/auto-sync-cache.json`），一次完成寫入+commit+push。不涉及
`commands/framework-verify.md` 或 `framework-install.md`（對應「建議下一步」選項 (a) 的範圍），
故無需動用 `-IgnorePatterns` 相關改動，單一檔案、單一步驟，不需要額外書面計畫。

**Execute**：已執行，透過 `synology-git-backend.ps1 -Action write-commit` 於 `agent-framework` NAS
端 repo 根目錄新增 `.gitignore`（3 行規則），commit `e7163cc`，已推送至
`git.synology.inc:snq/agent-framework.git`（`03e082f..e7163cc master -> master`）。

**QA**（逐條核對 Contract 驗收標準）：
1. `.gitignore` 存在且內容含三條排除規則 → PASS。`cat .gitignore`（本機 pull 後與 NAS 端一致）
   確認內容為：
   ```
   *.basehash
   skill/synology-git-backend/publish-ignorenoise-audit.log
   skill/synology-git-backend/auto-sync-cache.json
   ```
2. 有明確 commit 記錄與原因 → PASS。commit `e7163cc` message 明確說明目的（排除 synology-git-backend
   側車/稽核噪音、解決 `/framework-verify` 誤判 DIRTY 問題）並引用本項目編號。
3. 已推送上游 → PASS。`write-commit` 輸出確認 `OK push origin`，`03e082f..e7163cc master -> master`；
   本機 `agent-framework` clone 另行執行 `git pull --ff-only` 確認可正常 fast-forward 取得該 commit。
4. 實測驗證 `.gitignore` 實際生效排除 `*.basehash` → PASS。對 NAS 端 `agent-framework` 工作目錄
   實際建立一個測試檔 `commands/project-run.md.basehash` 後核對：`git status --porcelain`（預設
   不含 `--ignored`）回報空白（不列為未追蹤）；`git status --ignored --porcelain` 則明確列出
   `!! commands/project-run.md.basehash`（即被 `.gitignore` 規則排除、歸類為 ignored，而非
   untracked）。測試後已清除該測試檔，`git status --porcelain` 恢復空白，未留痕跡。另確認建立
   測試檔前 `find . -name '*.basehash'` 無任何既存殘留檔案，排除「本來就沒有側車檔、測試無意義」
   的疑慮。

全部 PASS，本項結案，移至 `archive/`。
