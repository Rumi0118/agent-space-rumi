---
name: feedback-script-api-inline-body-param
description: PowerShell scripts that accept text payloads from Claude should expose both -Body (inline string) and -BodyFile (file path) params; file-only forces an extra Write tool call
metadata: 
  node_type: memory
  type: feedback
  originSessionId: e96cf828-9f04-4c7e-aa2f-61991326f459
  modified: 2026-09-02T11:58:29.813Z
---

When designing PowerShell scripts that accept text content from the Claude agent (e.g. body text for a new entry, commit message, note content), expose **both**:
- `-Body <string>` — inline text, passed directly in the tool call
- `-BodyFile <path>` — path to an already-existing file (legacy/fallback)

With `-Body` taking precedence when both are supplied.

**Why:** If a script only accepts `-BodyFile`, Claude must first call the Write tool to create a temp file, then call PowerShell. That is a guaranteed extra tool call and extra tokens on every invocation. This was observed when `asset-todo.ps1` v1.1.0 only had `-BodyFile`, requiring a Write-then-PS two-step; v1.2.0 added `-Body` and collapsed it to a single PS call.

**How to apply:** Whenever authoring or reviewing a new script that will receive agent-generated text (entry bodies, summaries, messages, notes), add an inline string parameter as the primary path. `-BodyFile` stays for cases where the content already exists as a file (e.g. plan drafts, existing documents). The script's error message should clearly state: "requires -Body (inline string) or -BodyFile (path to existing file)".

Applies to: any script in the claude-skills ecosystem that accepts text payloads — future process-log entry scripts, SKILL draft submission scripts, etc.

**2026-09-02 update:** `asset-todo.ps1` no longer exists — its `todo-add` action was absorbed into the successor tool [[reference-synology-git-tools-script]] (synology-git-tools skill). The lesson still applies to that tool's `-Body`/`-BodyFile` params and any future scripts.
