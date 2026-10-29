---
name: feedback-skill-body-no-hardcoded-script-refs
description: "SKILL 內文不直接引用具體 script 檔名或絕對路徑；需引用實體 script 時走 slug（[[reference-asset-storage-path-<slug>]]）由 asset-storage-path §A resolve"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: f76a02d9-a31c-4434-9d22-1c13a89bac08
  modified: 2026-08-03T08:53:25.354Z
---

SKILL 內文（含 consumer 對其他 SKILL 的引用敘述）**不寫死具體 script 檔名或絕對路徑**；需引用實體 script 時走 slug（`[[reference-asset-storage-path-<slug>]]`），由 [[asset-storage-path]] §A resolve 解出實體位置。

**Why**：使用者於 2026-08-03 asset-storage-path v1.1.0 patch 明確表態：「這種引用依照我們的規則應該都是記 MEMORY 不是寫進來」。原因：
- 換機器只改 MEMORY 一筆記錄，SKILL 本文不動——跨機可攜性
- Script 被 archive / rename / 移位時，寫死引用會 stale；走 slug 只需更新 MEMORY
- 具體案例：asset-storage-path SKILL v1.0.x 內文直接寫「呼叫 memory-manager.ps1」，該 script 已於 2026-07-23 archive 卻無 SKILL 感知；v1.1.0 patch 改為「用 Write tool 建 MEMORY 檔」（描述動作）+ 若需引用 script 走 slug

**How to apply**：
- 寫 SKILL / README / PURPOSE 內文時，若要指涉某個具體 script：
  - **禁止**寫 `memory-manager.ps1` / `C:\ClaudeCode\work-script\...\foo.ps1` 這類字面引用
  - **改用** `[[reference-asset-storage-path-<slug>]]` 走 §A resolve，或描述動作（例「用 Write tool 建 MEMORY 檔」）
- 走 asset-governance workflow 時，Step 10 起草 / Step 11 self-sufficiency-check 應把「有無 hardcoded script ref」納入 audit
- 例外：archive/tracked 檔的歷史文字（例 CHANGELOG 提及舊 script 名）合理保留、不算違反此原則

**適用範圍**：所有本 repo 內管理的 SKILL（`03-skills/behaviors/*`）；不限 asset-storage-path 一支。asset-governance / permission-lifecycle 等舊 SKILL 若有殘留寫死 script 引用，逐步走 asset-storage-path §A resolve 改寫。
