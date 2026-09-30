---
description: 唯讀檢查 agent-space-rumi 本機 clone 的同步狀態，以及其 manifest 內每個部署項目的 junction/檔案狀態
argument-hint: （無需參數）
---

依 SKILL `framework-lifecycle` 的 Verify flow 執行，套用下列參數覆蓋預設值（其餘含 `-HomeRoot`、`-Branch` 沿用 SKILL 預設）：

- `-ClonePath` = `$env:USERPROFILE\.claude\agent-space-rumi`
- `-ManifestPath` = `$env:USERPROFILE\.claude\agent-space-rumi\install\manifest\install-items.json`

**本 command 只描述流程順序與參數覆蓋，不展開方法細節**——做法一律以 SKILL `framework-lifecycle` 的 `## Verify flow` 為準，唯步驟 1 的同步層檢查為例外，見下方說明。

## 1. 同步層檢查

執行本 repo 內 **`install/script/sync-status.ps1`**（非 SKILL 共用那份）`-ClonePath <上述覆蓋值>`，取得 `NOT_INSTALLED` / `UNREACHABLE` / `DIRTY` / `OUT_OF_DATE` / `OK` 其中一種狀態。

這是刻意的本地變體，不是共用腳本的替代品：agent-space-rumi 自己的內容是用 `synology-git-backend` 管理的，其 sidecar（`*.basehash`）與稽核檔（`skill/synology-git-backend/publish-ignorenoise-audit.log`）本來就不進版控、也永遠會以未追蹤檔案存在於本機——若沿用 SKILL 共用那份腳本（任何 `git status --porcelain` 條目都判 `DIRTY`），同步層會長期誤判為 `DIRTY`，即使沒有任何真正未提交的異動。本地這份腳本邏輯完全比照共用版，只多了已知噪音樣式的過濾：只有在扣掉這些已知噪音後仍有其他未追蹤/未提交項目時才回報 `DIRTY`；不修改、也不會修改共用的 `agent-framework/skills/framework-lifecycle/script/sync-status.ps1`。

## 2. 部署層檢查

僅當步驟 1 結果為 `OK` 時，對 `<上述 -ManifestPath>` 內每個項目執行 `script/deploy-item.ps1 -Op check -ItemId <id> -ManifestPath <上述覆蓋值> -ClonePath <上述覆蓋值>`，取得每個項目的部署狀態——`type: skill` 為 junction 狀態，`type: command` 為檔案內容比對狀態。

## 3. 回報

彙整同步狀態與（若有跑到）各部署項目的 junction/檔案狀態成一份結構化報告，回報給使用者。不修改任何內容。
