---
description: 唯讀檢查 agent-space-rumi 本機 clone 的同步狀態，以及其 manifest 內每個部署項目的 junction/檔案狀態
argument-hint: （無需參數）
---

依 SKILL `framework-lifecycle` 的 Verify flow 執行，套用下列參數覆蓋預設值（其餘含 `-HomeRoot`、`-Branch` 沿用 SKILL 預設）：

## 0. Read gate

Read these files with the Read tool: this command file, the `[[framework-lifecycle]]` skill's `SKILL.md` and its `README.md`. Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.

- `-ClonePath` = `$env:USERPROFILE\.claude\agent-space-rumi`
- `-ManifestPath` = `$env:USERPROFILE\.claude\agent-space-rumi\install\manifest\install-items.json`

**本 command 只描述流程順序與參數覆蓋，不展開方法細節**——做法一律以 SKILL `framework-lifecycle` 的 `## Verify flow` 為準，唯步驟 1 的同步層檢查額外帶一組固定參數，見下方說明。

## 1. 同步層檢查

執行 SKILL 共用的 **`agent-framework/skills/framework-lifecycle/script/sync-status.ps1`** `-ClonePath <上述覆蓋值>`，並額外帶 `-IgnorePatterns @('*.basehash', 'skill/synology-git-backend/publish-ignorenoise-audit.log', 'skill/synology-git-backend/auto-sync-cache.json')`，取得 `NOT_INSTALLED` / `UNREACHABLE` / `DIRTY` / `OUT_OF_DATE` / `LOCAL_AHEAD` / `DIVERGED` / `OK` 其中一種狀態。

`-IgnorePatterns` 是必要的：agent-space-rumi 自己的內容是用 `synology-git-backend` 管理的，其 sidecar（`*.basehash`）與稽核檔（`publish-ignorenoise-audit.log`、`auto-sync-cache.json`）本來就不進版控、也永遠會以未追蹤檔案存在於本機——若不帶這個參數，任何 `git status --porcelain` 條目都會判 `DIRTY`，同步層會長期誤判，即使沒有任何真正未提交的異動。共用腳本本身原生支援這個過濾（只有扣掉已知噪音後仍有其他未追蹤/未提交項目時才回報 `DIRTY`），agent-space-rumi 不再需要維護自己的一份副本。

## 2. 部署層檢查

僅當步驟 1 結果為 `OK` 或 `UNREACHABLE` 時（`UNREACHABLE` 是實體隔離機器的正常狀態，仍照常逐項檢查，回報標示「未與上游同步」），對 `<上述 -ManifestPath>` 內每個項目執行 `script/deploy-item.ps1 -Op check -ItemId <id> -ManifestPath <上述覆蓋值> -ClonePath <上述覆蓋值>`，取得每個項目的部署狀態——`type: skill` 為 junction 狀態，`type: command` 為檔案內容比對狀態。

## 3. Hook 註冊檢查

不論步驟 1 結果為何都執行：`powershell -NoProfile -File "$env:USERPROFILE\.claude\agent-space-rumi\install\script\ensure-hooks.ps1" -Check`（唯讀；若 clone 尚落後，先看步驟 1 結論再判讀），回報每個 hook 的 `REGISTERED` / `UNREGISTERED` / `SCRIPT_MISSING`，另外回報舊路徑殘留 `STALE_REGISTRATION`（舊 data dir 的 hook 註冊，含 v1.10 的 `hooks\permission-lifecycle\hooks\` 子資料夾）與 `STALE_CODE_COPIES`（data dir 及其 `hooks\`、`script\` 子資料夾內的舊 *.ps1 與 *.ps1.basehash）；有 `UNREGISTERED` 或 STALE 時提示改跑 `/space-install`（會移除舊註冊、把舊 *.ps1 搬到 data dir 的 archive）。

## 4. 孤兒掃描

不論步驟 1 結果為何都執行：`powershell -NoProfile -File "$env:USERPROFILE\.claude\skills\framework-lifecycle\script\orphan-scan.ps1" -ClonePath "$env:USERPROFILE\.claude\agent-space-rumi"`（`-ManifestPath` 沿用預設，同時涵蓋 agent-framework 與 agent-space-rumi 兩份 manifest，否則另一份 manifest 登記的部署項目會被誤判成孤兒）。回報 `DEPLOYED-ONLY:`（部署目錄有、manifest 沒登記）與 `SOURCE-ONLY:`（agent-space-rumi clone 有、manifest 沒登記）清單，沒有發現時為一行 `OK:`。本步驟 read-only，只列出，不刪除、不搬移任何東西；清單上的項目怎麼處理是另一個決定。

## 5. 回報

彙整同步狀態、（若有跑到）各部署項目的 junction/檔案狀態、hook 註冊狀態與孤兒掃描清單成一份結構化報告，回報給使用者。不修改任何內容。
