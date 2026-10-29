---
name: claude-code-hook-command-env-expansion
description: "Claude Code invokes hook commands via powershell.exe directly (not cmd.exe), so cmd-style env var syntax like `%USERPROFILE%` is NOT expanded — pass absolute paths instead"
metadata: 
  node_type: memory
  type: reference
  originSessionId: d68a68e5-1fee-4031-bf0f-a11d602c7cc0
  modified: 2026-08-20T18:14:18.010Z
---

Claude Code's hook `command` string is executed by launching the executable named in that string (e.g. `powershell.exe`) with the remaining tokens as argv. It is NOT run through `cmd.exe /c`. Consequence: cmd-style env var expansion (`%NAME%`) does NOT happen.

**Symptom seen while installing Phase-0 SessionStart hook**:
- `settings.json` SessionStart entry: `"powershell -NoProfile -ExecutionPolicy Bypass -File \"%USERPROFILE%\\.claude\\hooks\\execute-core\\sessionstart-bootstrap.ps1\""`
- PowerShell received the literal path `%USERPROFILE%\.claude\hooks\execute-core\...` — no such file existed
- Hook silently exited (no stdout / no stderr surfaced back to Claude)
- Adjacent hook in the same `SessionStart` array (permission-lifecycle) fired normally because it used an absolute path
- Detection: `arm-state.json` mtime stayed pinned to a manual invocation; permission-lifecycle's `analysis-reminded-<today>.flag` and `rule-log.jsonl` DID update, proving one hook in the array fired but the other didn't

**How to apply**:
- In `~/.claude/settings.json` hook `command` strings, always use absolute paths (`C:\\Users\\...`, forward-slashed also OK), never `%USERPROFILE%`, `~`, `$HOME`, `%APPDATA%`, etc.
- For PowerShell-based hooks on Windows, also include `-ExecutionPolicy Bypass` since default Execution Policy on Windows PowerShell 5.1 blocks unsigned `.ps1` execution and the hook fails silently the same way.
- If a hook must be portable across machines, expand env vars at install-time (rewrite the settings.json entry with the actual path) rather than deferring to runtime expansion.

Related: [[phase-0-ecc-install]] hit this during ECC hook chain wiring on 2026-08-20.
