---
name: feedback_governed_asset_edit_via_asset_set_execute_division
description: "Governed asset (SKILL.md/KNOWLEDGE.md/README.md/USER-PROMPT.md under an asset-set four-file skill) edits must go through /asset-set + /execute-division, never direct Edit+push — including small follow-up edits made under time pressure."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 341633e1-8309-4264-8529-c53482dd724b
  modified: 2026-08-27T19:14:53.853Z
---

Governed asset = has `.basehash` sidecar + version frontmatter + asset-set file layout (e.g. `asset-set` itself, `execute-item`, `delegation-maintenance`, `wiki-ingest`, `wiki-lint`). Any content change to its README.md/USER-PROMPT.md/SKILL.md/KNOWLEDGE.md must go through `EnterPlanMode` → `/execute-division` → `/execute-item` (design → coverage-pass → verify Red→Green → COMPLETE → push). Never direct `Edit` + push, even for a one-line follow-up in the middle of a larger already-approved change.

**Why:** Recurring violation, not a one-off. Documented in the ingested LLM wiki (session-20260824-claude-violations, session-20260826-172944) as a repeated Claude failure mode: "使用者說『幫我把X註冊到<governed-SKILL>』或類似『改一下<governed-SKILL>』的簡短指令" → direct Edit tool used, caught by the user each time. On 2026-08-28, mid-way through a properly-governed asset-set change (already inside an approved EnterPlanMode plan for one edit), a *second* follow-up edit to the same asset (adding a KNOWLEDGE.md note) was done via direct `Edit` instead of re-entering the governed flow — caught by the user with "你要修改 asset-set 要用 asset-set 專案下去跑". The pattern: the first edit in a session gets the proper process; a *subsequent* small edit to the same already-open asset gets treated as "I'm already in here, this is trivial" and slips past the discipline. That shortcut reasoning is exactly what this rule exists to block — asset size/triviality is not a valid reason to skip the flow.

**How to apply:** Before *any* Edit/Write call targeting a path under `~/.claude/skills/<governed-asset>/`, stop and check: is there an active, properly-scoped execute-item context for this specific change? If not — even mid-session, even for "just one more line" — re-enter via EnterPlanMode/execute-division, not direct Edit. Never offer "direct edit" as a fast-path option when proposing how to make the change (see [[feedback_never_offer_direct_governed_asset_edit_as_option]]).
