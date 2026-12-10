---
description: 對 agent-space-rumi 執行單一 idempotent Install：clone/pull 同步 clone，補建缺少的部署 junction/檔案，完成後重新 check 確認——在全新機器上（agent-space-rumi 尚未 clone 過）也可以直接當第一步跑
argument-hint: （無需參數；只有 CONFLICT/SOURCE_MISSING 需要停下來取得使用者明確同意才能手動加 -Force，其餘狀態一律由腳本直接覆蓋，不停下來問）
---

執行本 repo 內 **`install/script/bootstrap-install.ps1`**，帶下列參數覆蓋預設值（其餘沿用腳本預設，含 `-RemoteUrl`、`-Branch`、`-HomeRoot`）：

## 0. Read gate

Read these files with the Read tool: this command file, the `[[framework-lifecycle]]` skill's `SKILL.md` and its `README.md`. Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.

- `-ClonePath` = `$env:USERPROFILE\.claude\agent-space-rumi`
- `-ManifestPath` = `$env:USERPROFILE\.claude\agent-space-rumi\install\manifest\install-items.json`

腳本內部行為完全對應 SKILL `framework-lifecycle` 的 `## Install flow`（clone/pull/refuse 分流 -> 逐項 check/create -> 最終重新 check 回報），差別只在於把原本要靠人工逐步呼叫 `sync-status.ps1`/`deploy-item.ps1` 的步驟收斂成一次腳本呼叫，不需要在每次要求安裝/驗證時重新手動拆解步驟。**不重複、也不修改共用的 `deploy-item.ps1`/`sync-status.ps1` 本身邏輯**，腳本只是呼叫它們並串起分流。

## 執行

直接跑這個腳本，不需要先跑過 `/space-verify`（腳本內部第一步就是 clone-or-check-sync-status）：

```
powershell -NoProfile -File "$env:USERPROFILE\.claude\agent-space-rumi\install\script\bootstrap-install.ps1"
```

若 `$env:USERPROFILE\.claude\agent-space-rumi` 完全不存在（全新機器），腳本會先自動 clone，再繼續走部署檢查；若已存在，直接走 sync-status 分流（`DIRTY` 時先跑 framework-lifecycle 的 `restore-published.ps1` 逐檔和遠端比對：改動全都是遠端已有的內容就還原後 pull 繼續；有真的沒發布的改動才拒絕，輸出會列出每個檔案的 `PUBLISHED`／`UNPUBLISHED`。`UNREACHABLE` 時（實體隔離機器，連不到上游屬正常狀態）clone 存在就不拒絕，改走「只部署、不同步」：略過同步、由本機 clone 部署，輸出與最後的 `RESULT: OK` 行都帶「未與上游同步」；`DIVERGED` 會拒絕並中止，不動任何部署目標）。離線安裝程序見 agent-framework 的 `skills/framework-lifecycle/offline-install.md`。

執行前先列出將被覆蓋的項目給使用者看，列出後不停下來等確認，直接往下執行；檔案複製項目覆蓋前，原檔會留成 `<目標>.bak`，輸出帶 `BACKUP:` 行，需要還原時從 `.bak` 取回。

## Hook 註冊（bootstrap 內建）

bootstrap 最後一步呼叫 `install/script/ensure-hooks.ps1`，依 `install/manifest/hooks-to-ensure.json` 把 permission-lifecycle 的三個 hook（SessionStart、PreToolUse、UserPromptSubmit）冪等註冊進 user-wide `settings.json`（絕對路徑由該機 `$env:USERPROFILE` 現算；已註冊者不重複、其他既有 hook 不動；改動前先備份 `settings.json.bak-ensure-hooks-*`）；同時移除指向舊 data dir（`hooks\permission-lifecycle\` 與其 `hooks\` 子資料夾）的重複註冊，並把 data dir 及其 `hooks\`、`script\` 子資料夾內的舊程式複本搬到 `archive\stale-code-*`（不刪除）。新註冊的 hook 要**重開 session** 才生效。每台 PC（含日後新增的）pull 後重跑 `/space-install` 即收斂；`/space-verify` 會以唯讀方式回報是否有未註冊的 hook。

## 授權規則（bootstrap 成功後接著執行）

`synology-git-backend` 是 NAS 發布的唯一入口，沒有 allow rule 時每次發布都會跳權限提示或被 auto-mode 分類器擋下。bootstrap 腳本回報 `RESULT: OK` 後，用 permission-lifecycle 的 `add-rule` 冪等補上下列兩條 user-wide allow rule（已存在則 no-op，不重複新增）：

```
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.claude\skills\permission-lifecycle\script\permission-lifecycle-clean.ps1" -Action add-rule -Rule "Bash(powershell -NoProfile -File *synology-git-backend.ps1*)"
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.claude\skills\permission-lifecycle\script\permission-lifecycle-clean.ps1" -Action add-rule -Rule "Bash(powershell -NoProfile -ExecutionPolicy Bypass -File *synology-git-backend.ps1*)"
```

- 腳本一律用 `skills\permission-lifecycle\script\` 底下那份（唯一一份程式碼）；執行期資料固定在 `hooks\permission-lifecycle\`（或 `PL_DATA_DIR`），不隨程式碼位置變動（close-check-rumi item 96）。
- 規則只針對 `synology-git-backend.ps1`，範圍刻意收窄；`remove` 等破壞性操作仍由 permission-lifecycle 的 PreToolUse hard-deny 把關，不因這兩條 allow rule 而放寬。
- 若 `skills\permission-lifecycle\script\permission-lifecycle-clean.ps1` 不存在（`permission-lifecycle` 尚未部署），不要失敗中止：在回報中標明「授權規則未補，permission-lifecycle 尚未部署」。
- 這兩條規則會寫入 user-wide `settings.json`，屬非唯讀動作；已存在 `PowerShell(*synology-git-backend*)` 的機器仍要補這兩條，因為 Bash 工具與 PowerShell 工具的規則是分開比對的。

## 回報

把腳本的完整 stdout 如實回報給使用者，包含：

- 是否有走到 clone/pull，以及其輸出
- 同步狀態被拒絕的原因（若中止於此）
- 每個 manifest 項目的最終狀態一覽（`<id>: OK` 或 `<id>: <check前狀態> -> <check後狀態>`）
- 是否有 `CONFLICT`/`SOURCE_MISSING` 項目卡住需要使用者裁示（此時不可自行加 `-Force` 重跑）
- 授權規則步驟的結果（兩條 `Added:` 或已存在的 no-op，或「未補」的原因）
- 最後一行 `RESULT: OK` / `RESULT: PARTIAL` / 其他拒絕原因

不自行改寫、精簡或省略腳本輸出後再摘要——原始輸出就是回報內容本身。
