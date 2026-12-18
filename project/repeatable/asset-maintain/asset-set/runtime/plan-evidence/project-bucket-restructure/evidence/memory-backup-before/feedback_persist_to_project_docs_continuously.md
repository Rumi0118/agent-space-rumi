---
name: feedback-persist-to-project-docs-continuously
description: "Write findings/decisions/commits back into project/longterm/<name>/runtime/{RESUME,PROCESS_LOG}.md as they happen, not batched at session end — user called this the top priority"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a5a9bc2b-5392-4daa-99eb-f6394e0f502d
  modified: 2026-09-06T05:16:38.650Z
---

Update the relevant `project/longterm/<name>/runtime/RESUME.md` and `PROCESS_LOG.md` as soon as a finding, decision, fix, or commit happens — don't defer it to a "wrap up" step at the end of the session.

**Why:** Said explicitly on 2026-09-06 ("把資訊隨時存回project專案，這是第一要務" — save info back to the project at any time, this is the top priority) right after this session discovered `project/longterm/pokecard/` mid-task (see [[reference_project_longterm_structure]]) had never been read, and separately had never been committed to git at all despite existing since 2026-09-03. The existing `agent/AGENT.md` convention for these projects already says "收工前" (before finishing) update RESUME/PROCESS_LOG — the user's instruction elevates this from an end-of-session step to a continuous one.

**How to apply:** In any session touching a `project/longterm/<name>/` (or `project/repeatable/<name>/`) project, treat writing to `runtime/RESUME.md` / `runtime/PROCESS_LOG.md` as part of doing the work itself, not a final cleanup step — update it right after each meaningful finding or fix, not only once at the very end. Also check these files are actually tracked in the `workflow-backup` git repo (`git status`/`git ls-files`) — a project skeleton can exist on disk but never have been committed, which defeats the point of persisting it.
