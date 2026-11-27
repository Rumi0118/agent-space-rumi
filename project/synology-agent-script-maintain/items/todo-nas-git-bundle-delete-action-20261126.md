---
狀態: 待辦
日期: 2026-11-26
---

# 工具沒有刪除 NAS `git-bundles` 下 bundle 檔的動作

## 觀察到的現象

2026-11-26 執行 [[todo-slides-pyramid-principle-restyle-20261117]] 時，需要刪除 NAS `/home/jenkins/git-bundles/agent-workspace/` 下兩個已對照完的 bundle：`backup__pre-sync-20261118-145633-clone-ab80968e0bdf.bundle`、`pyr-wt-backup2-8393e6b288e1.bundle`。

`synology-git-backend.ps1`（只有 `bundle-branch` 建 bundle，`retire-branch`、`delete-branch` 刪分支）與 `synology-agent-script.ps1`（`git-delete-branches -Bundle` 只建 bundle）都沒有刪除 bundle 檔的動作；`archive-move` 只處理本機路徑。依規則不可改走原生 ssh，所以這兩個檔仍留在 NAS。

## 要做的事

- 在 `synology-git-backend.ps1` 新增 `delete-bundle`（參數：bundle 檔名或 `<repo>/<檔名>`），只允許刪 `/home/jenkins/git-bundles/<repo>/` 下副檔名 `.bundle` 的檔，輸出刪除結果。
- 刪除前要求先執行 `git bundle verify` 通過，或由呼叫端明確帶 `-Confirm` 之類的確認參數（不另加使用者沒要求的規則時，以最簡為準）。
- 用新動作刪掉上面兩個檔。

## 驗收

- 新動作對上述兩個 bundle 輸出刪除成功，之後 NAS 該目錄列檔看不到這兩個檔。
- 對 `.bundle` 以外的檔或目錄外路徑，動作拒絕並結束碼非 0。

## 移出（2026-11-27，/auto-project-run review-1 範疇檢查）

- 原專案：`agent-workspace/asset-maintain/agent-workspace-maintain`。
- 判定依據：本項要改的是 `synology-git-backend.ps1`（`agent-space-rumi/skill/synology-git-backend`）。agent-workspace-maintain `STATE.md`「範疇」段只追蹤三 Repository 的治理與核心參照文件；synology-agent-script-maintain `STATE.md` 檔案結構表寫明 `TARGET.md` 管 `synology-git-backend` 的分工、`Synology-git-backend-SPEC.md`「`synology-git-backend` 的修改以它為準」。
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`。

## 執行指示

（2026-11-27，/auto-project-run review-7）

# 第 1 段：synology-git-backend 能刪除 NAS git-bundles 下的 bundle 檔

- 目標：synology-git-backend 能刪除 NAS git-bundles 下的 bundle 檔。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：依本項「要做的事」與「驗收」新增 `delete-bundle`：只允許刪 `/home/jenkins/git-bundles/<repo>/` 下 `.bundle` 檔，其他路徑拒絕且結束碼非 0；確認方式取最簡（本項原文）；補測試、同步 SPEC 後用新動作刪掉本項列出的兩個 bundle。
- 已裁決：
  （無；本項做法已明確，不需使用者裁示）
