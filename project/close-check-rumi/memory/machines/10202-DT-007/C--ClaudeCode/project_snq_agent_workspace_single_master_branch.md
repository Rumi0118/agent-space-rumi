---
name: project-snq-agent-workspace-single-master-branch
description: "snq/agent-workspace 重新設計時的分支策略決定——只留 master,不做 per-person branch"
metadata: 
  node_type: memory
  type: project
  originSessionId: 3caf9b9c-286d-4759-8ab1-4607c4fdaf0d
  modified: 2026-09-21T07:40:45.481Z
---

使用者決定：`snq/agent-workspace` 之後重新設計上線時，也只會留 `master` 一條 branch，不採用之前那種 per-person branch（`Rumi`、`baseline` 等）的多分支架構。

**Why:** 之前 `snq/agent-workspace` 的多分支設計（`Rumi`/`baseline`/`master-population-source` 等）被使用者判定為不必要的複雜度，2026-09-21 已把 `rumilu/claude-skills.git`（回滾後的暫時運作 repo）清成只留 `master`，使用者接著明確表示日後 `snq/agent-workspace` 也要走同一個「只留 master」的簡化方向，見 [[project_rumilu_claude_skills_rollback]]。

**How to apply:** 之後任何關於 `snq/agent-workspace` 重新設計/搬遷的討論或提案，預設走單一 `master` branch，不要主動提議恢復 per-person branch 或其他多分支機制；若情境明顯需要多分支才能達成使用者目標，先確認是否仍符合這個已定案的簡化方向，而不是直接照舊架構延續。
