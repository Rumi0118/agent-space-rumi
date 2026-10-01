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
