# permission-lifecycle-clean-verb-20260816（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/permission-lifecycle-clean-verb-20260816`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 個資已換成佔位符。

---

# permission-lifecycle clean-project-local 補漏 — 2026-08-16

## Context

本 session 依 delegation-maintenance §4.1 將 `clean-project-local` 加入
`permission-lifecycle-clean.ps1`，但漏做了以下兩步：

- Step 5：version bump + CHANGELOG entry
- Step 8：SKILL.md 文件更新（§C-3 action table、§C-3 CLI 列表、KNOWLEDGE INDEX）

asset-governance 已刪，改用 asset-set 處理。

## Goal

1. `permission-lifecycle-clean.ps1` 版本號 bump（v1.8.0 → v1.9.0），
   CHANGELOG.md 加一條 v1.9.0 entry。
2. `permission-lifecycle/SKILL.md` 補 `clean-project-local` action：
   - §C-3 稽核步驟加說明（何時用、效果）
   - CLI action 完整列表補一列
   - KNOWLEDGE INDEX 加 `project-local-utf8-read` 條目

## Branches

### Branch 1: bump-version-changelog
- 檔案：`permission-lifecycle-clean.ps1` 第 1 行 header + `CHANGELOG.md`
- 版本：v1.8.0 → v1.9.0
- CHANGELOG 格式參考既有 v1.8.0 條目

### Branch 2: update-skill-doc
- 檔案：`permission-lifecycle/SKILL.md`
- 兩處插入：§C-3 step 8（新增）和 CLI 完整列表（新增一列）
- KNOWLEDGE INDEX 新條目：`project-local-utf8-read`
