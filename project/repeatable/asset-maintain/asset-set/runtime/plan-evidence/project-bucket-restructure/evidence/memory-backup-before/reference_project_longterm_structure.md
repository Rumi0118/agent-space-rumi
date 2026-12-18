---
name: reference-project-longterm-structure
description: Personal/game-automation projects have a project/longterm/<name>/ doc skeleton (agent/AGENT.md entry point) separate from any per-script asset-set docs — check for it before assuming asset-set docs are the whole picture
metadata: 
  node_type: memory
  type: reference
  originSessionId: a5a9bc2b-5392-4daa-99eb-f6394e0f502d
  modified: 2026-09-06T05:16:50.380Z
---

`<LEGACY-BACKUP-REPO>\project\longterm\<name>\` (also `project\repeatable\<name>\`) holds a six-file skeleton for ongoing projects: `INDEX.md`, `requirements-raw.md`, `agent/AGENT.md`, `agent/PROJECT.md`, `runtime/RESUME.md`, `runtime/PROCESS_LOG.md`. `agent/AGENT.md` is the mandated entry point for a new session picking up the project — it states hard rules and a read order (`AGENT.md` → `RESUME.md` → `PROJECT.md` when coding).

Confirmed to exist for at least: `nikke`, `gf2`, `sikulix-game-automation`, `pokecard`, `creditcard-statement-sync`.

**Why this matters:** on 2026-09-06 a session spent an entire multi-hour PokeCard incident using only the `PokeCard.sikuli/` folder's own asset-set docs (PURPOSE.md/KNOWLEDGE.md/SKILL.md/CHANGELOG.md) — a different, parallel documentation system — and never found `project/longterm/pokecard/` until the user said "先讀專案不要瞎做" three times. That folder held a whole prior incident's findings (F1–F7) that were directly relevant. It also turned out to have never been committed to git since its creation, despite being treated as authoritative.

**How to apply:** Before starting any non-trivial task on a named recurring project (a game script, a sync tool, etc.), `Glob` for `project/longterm/<name>/` and `project/repeatable/<name>/` explicitly — don't assume a SKILL's own bundled asset-set docs, or `llm-wiki`, are the complete picture. If found, read `agent/AGENT.md` first per its own stated order. Pairs with [[feedback_persist_to_project_docs_continuously]] (write back to it) and [[feedback_reread_loaded_docs_before_rederiving]] (check loaded docs before re-deriving).
