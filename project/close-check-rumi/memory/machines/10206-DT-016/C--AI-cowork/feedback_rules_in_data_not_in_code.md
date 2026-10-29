---
name: feedback-rules-in-data-not-in-code
description: 規則清單放 data 檔（JSON/YAML）不放 code；code 只放檢查引擎，內容可以獨立演進、不用改 code
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 81710acd-42de-42f3-be0a-97acad4739c8
  modified: 2026-08-07T17:37:50.054Z
---

**規則**：設計檢查／驗證／分類邏輯時，把「規則清單」放進 data 檔（JSON/YAML）、把「檢查引擎」放進 code。任何具體的 pattern / 名單 / 值域都不寫進 script。

**Why：**
- 2026-08-08 taxonomy engine 設計時原本要在 `synology-git-backend.ps1` 內硬編碼「一級目錄只允許 9 個編號目錄（01- ~ 09-）」——使用者一句「我覺得這邊是不是寫太死了」立刻打回票。
- 硬編碼的成本：每次 taxonomy 演進（加新 top-level dir、拆 sub-bucket、改命名慣例）都要改 script → bump 版本 → 各機器同步升級。這條路徑越走越僵化，最終導致「規則跟不上實際使用」（例如：`08-docs/` 廢除、`08-docs → 08-archive` rename、`asset-governance/` 歸位……全都需要 script 改動）。
- 資料驅動的效益：改 rules.json、publish，全 repo 立即生效。script 不動、版本不 bump、機器不同步。使用者要開新 pattern 只要走「兩步流程」（write rules.json → publish → write asset），完全不用碰 code。

**How to apply：**
- 設計檢查邏輯時先問自己：「這個 pattern / 名單一年後會不會變？」如果會 → 進 data 檔
- Script 端寫「執行守則」（fail-closed 行為、特殊路徑豁免、check order），不寫具體規則
- Data 檔要**機器可讀**（JSON prefer）——如果只是人類可讀（.md），就沒有這個好處
- 配對兩份檔：`X.md`（人類）+ `X.rules.json`（機器）；同步維護，backend 讀 .json 檢查
- **不要**在 code 裡放「fallback default rules」——那會退化成「code 就是 source of truth」，data 檔變成擺設。真的抓不到 rules → fail-closed，別提供硬編碼備援

**適用範圍**（不只 taxonomy）：
- 分類／位置規則（TAXONOMY.rules.json 是這次的實例）
- 允許／禁止清單（permission-lifecycle 的 rule 陣列走這個模式）
- 驗證 schema（JSON Schema、regex 集合）
- 命名慣例（前綴清單、副檔名規則）
- 環境相關的常數（IP、路徑）——但這種寫進 MEMORY 更合適，不是 rules.json

**反例（避免）**：
- 在 script 裡寫 `if ($topLevel -notin @('01-intro','02-project',...))` → 硬編碼，改起來痛
- 把「規則清單」註解在 script 開頭 → 一份 data 兩份 truth，會 drift
- 用 SKILL.md 描述規則但沒有機器可讀版 → 只能人類遵守，Sonnet 會 drift（見 [[feedback-hard-contract-over-soft-reminder]]）
