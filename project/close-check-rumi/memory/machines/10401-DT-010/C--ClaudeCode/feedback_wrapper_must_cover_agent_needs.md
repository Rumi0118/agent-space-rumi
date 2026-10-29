---
name: feedback-wrapper-must-cover-agent-needs
description: Wrapper script（asset-*.ps1 等）的 action 集合必須覆蓋 agent 會用到的所有語意操作，否則 agent 會繞過 wrapper 直呼 backend → 觸發獨立 allow rule 檢查 → 破壞單一入口原則
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 4a415704-d38e-4e0f-be1f-6a16147bf5b5
  modified: 2026-09-02T11:58:26.937Z
---

Wrapper script 的 action 集合必須完整覆蓋 agent 語意需求。若缺 action，agent 為了完成任務會繞過 wrapper 直呼 backend script，觸發獨立 top-level tool call → hook 走一次獨立 allow rule 檢查 → 額外 ALLOW 對話框；同時破壞「單一入口」的架構完整性。

**Why**：2026-08-06 session `asset-todo.ps1` 缺 `read-body` action，Claude 為了讀 TODO body 只能直呼 `synology-git-backend.ps1`，觸發 ALLOW 對話框。使用者定位這是設計缺陷，觸發全面 refactor：`asset-ops` SKILL 更名為 [[asset-storage-script-generator]] + 兩 script 合併為 `asset.ps1` + [[asset-storage-path]] 新增 §E consult 求助流程，把「wrapper 有缺 → 走治理 SKILL 強化」變成 first-class 流程。

背後機制：Claude Code hook 只在 Claude 頂層 tool call 時檢查一次；wrapper 內部 spawn 的子 process 不會二次觸發 hook。這意味著單一 wrapper allow rule 涵蓋所有內部 backend 呼叫——但**只在 agent 走 wrapper 時才成立**。任何 bypass 都獨立觸發 hook。

**2026-09-02 更新**：原案例的 wrapper `asset.ps1`/`script-steward.ps1` 已於 v1.6.0 退休，功能併入 [[reference-synology-git-tools-script]]（synology-git-tools skill）。原則不變，仍適用於檢查新 wrapper 的 action 覆蓋度。

**How to apply**：
- 設計 / review wrapper script（asset-*.ps1、SKILL 提供的 driver 等）時，逐一問「agent 為了做 X，會用哪個 action？」若答案是「wrapper 沒這個 action，agent 只能直呼 backend」，補齊該 action
- 發現既有 wrapper 有 gap 時：不要 inline patch，也不要繞過去。走 [[asset-storage-path]] §E consult → 對應 generator SKILL（例 [[asset-storage-script-generator]]）強化 wrapper → sap 再驗證。閉環結束
- 特別注意「唯讀語意 API」易被忽略：list / read / describe 這類看似「查看即可繞道」的操作，缺了就等於邀請 bypass。read-body 就是本案例
