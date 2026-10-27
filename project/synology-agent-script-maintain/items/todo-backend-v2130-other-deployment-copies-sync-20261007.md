# todo：`synology-git-backend` v2.13.0 的其他部署副本尚未同步

來源：2026-10-07 `/project-run` 修復 backend（v2.13.0）後。

## 現象

v2.13.0 只落在 `skill/synology-git-backend/`。其他部署點仍是舊版：`06-utils/claude-tools/synology-git-backend.ps1`、本機 runtime 副本 `.claude/tools/synology-git-backend/`、claude-skills 遠端 `03-skills/tools/synology-git-backend/`（使用者 2026-10-07 說明：claude-skills 已停用只存查，此副本不需同步）。另外本資產目錄沒有追蹤中的 `.basehash`，README 仍寫 sidecar 同步 refresh。

## 為什麼 agent 不能直接處理

治理資產，須走 `/asset-set` + `/execute-division`。哪些副本仍在使用、哪些該移除，需使用者確認。

## 建議下一步

1. 只需處理 `06-utils` 與本機 runtime 兩處（claude-skills 已排除）：確認現況與版本，向使用者確認保留／移除。
2. 保留者同步到 v2.13.0；README 對齊 `.basehash` 現況。

## 追加 2026-10-22（來自 done-sgb-upload-guard-upstream-baseline-20261022）

- 本機 runtime 複製 `~/.claude/scripts/synology-git-backend/synology-git-backend.ps1` 仍是 `version = '1.6.0'`，沒有 `-TempWorktree`、沒有任何上游比對，也沒有 v2.22.0 的上傳守門（`-BaseCommit`）。
- 這份複製的上傳（write、write-commit、push-files、sync-upload-ahead、archive）可整檔蓋掉上游已發布的改動，repo 層無法強制，只能靠部署替換或移除；它的 allow rule 仍在，所以不能當作無害。
- 新版 backend 對舊複製的唯一保證是：呼叫端傳 `-BaseCommit`（包裝層 `git-sync-upload-ahead` v1.3.8 一律傳）時，舊複製會因未知參數失敗（fail-closed）；不傳該參數的直接呼叫沒有保護。
- 建議下一步新增：此複製取代為 v2.22.0 以上或移除（仍需使用者確認保留／移除）。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-backend-v2130-other-deployment-copies-sync-20261007.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-backend-v2130-other-deployment-copies-sy | `delegate/ts-cls-sasm-backend-v2130-other-deployment-copies-sy/out/classify.tsv` | 待回收 |
