---
description: 對 agent-space-rumi 執行單一 idempotent Install：clone/pull 同步 clone，補建缺少的部署 junction/檔案，完成後重跑 Verify 確認
argument-hint: （無需參數；只有 CONFLICT 需要停下來取得使用者明確同意才能手動加 -Force，其餘狀態含 JUNCTION_MISMATCH/MISMATCH 一律直接覆蓋，不停下來問）
---

依 SKILL `framework-lifecycle` 的 Install flow 執行，套用下列參數覆蓋預設值（其餘含 `-HomeRoot`、`-Branch` 沿用 SKILL 預設）：

- `-ClonePath` = `$env:USERPROFILE\.claude\agent-space-rumi`
- `-ManifestPath` = `$env:USERPROFILE\.claude\agent-space-rumi\install\manifest\install-items.json`

**本 command 只描述流程順序與參數覆蓋，不展開方法細節**——做法一律以 SKILL `framework-lifecycle` 的 `## Install flow` 為準。

## 1. 先跑 Verify

呼叫 `/space-verify` 取得目前同步狀態與部署層狀態。

## 2. 依同步狀態分流

- `NOT_INSTALLED` -> clone `agent-space-rumi` repo 到上述 `-ClonePath`。
- `OUT_OF_DATE` -> `pull --ff-only`。
- `DIRTY` 或 `UNREACHABLE` -> 拒絕執行，回報原因，不動 clone 或任何部署目標。
- `OK` -> 不需動 clone。

## 3. 補建缺少的部署項目

對每個 junction/檔案狀態不是 `OK` 的 manifest 項目：

- `JUNCTION_MISSING` / `MISSING` / `JUNCTION_MISMATCH` / `MISMATCH` -> 執行 `script/deploy-item.ps1 -Op create -ItemId <id> -ManifestPath <上述覆蓋值> -ClonePath <上述覆蓋值>`。不需要 `-Force`，這些都是單純的原地覆蓋，沒有需要先移除的既有真實內容。
- `CONFLICT` -> 拒絕，回報衝突路徑。移除既有真實內容需要先取得使用者明確同意——不可在自動化流程中靜默加 `-Force`；停下來問，使用者同意後才手動帶 `-Force` 重跑。
- `SOURCE_MISSING` -> 拒絕並回報為異常狀況（clone 步驟理應已避免這個狀態）。

## 4. 重跑 Verify 確認

再次呼叫 `/space-verify`，以這次的結果作為本次 Install 是否成功的依據，不以步驟 2-3 本身自行宣告成功。
