# todo：`synology-git-backend` v2.13.0 的其他部署副本尚未同步

來源：2026-10-07 `/project-run` 修復 backend（v2.13.0）後。

## 現象

v2.13.0 只落在 `skill/synology-git-backend/`。其他部署點仍是舊版：`06-utils/claude-tools/synology-git-backend.ps1`、本機 runtime 副本 `.claude/tools/synology-git-backend/`、claude-skills 遠端 `03-skills/tools/synology-git-backend/`（使用者 2026-10-07 說明：claude-skills 已停用只存查，此副本不需同步）。另外本資產目錄沒有追蹤中的 `.basehash`，README 仍寫 sidecar 同步 refresh。

## 為什麼 agent 不能直接處理

治理資產，須走 `/asset-set` + `/execute-division`。哪些副本仍在使用、哪些該移除，需使用者確認。

## 建議下一步

1. 只需處理 `06-utils` 與本機 runtime 兩處（claude-skills 已排除）：確認現況與版本，向使用者確認保留／移除。
2. 保留者同步到 v2.13.0；README 對齊 `.basehash` 現況。
