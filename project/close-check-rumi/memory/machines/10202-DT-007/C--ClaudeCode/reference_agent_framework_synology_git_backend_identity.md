---
name: reference-agent-framework-synology-git-backend-identity
description: "synology-git-backend connection params for the agent-framework repo (distinct from claude-skills repo's params)"
metadata:
  node_type: memory
  type: reference
  originSessionId: f72ebbaa-39d4-4bf5-abdf-d39967edd638
  modified: 2026-10-01T10:04:52.029Z
---

`agent-framework` repo's own `synology-git-backend` connection parameters (confirmed via `git remote -v` on the local clone, 2026-10-01, during the qa-execution-mode restructure project's Branch C):

- `RemoteHost`: `rumi725p.synology.me`
- `Port`: `23231`
- `SshUser`: `root`
- `RemoteRoot`: `/home/jenkins/agent-framework`
- `SshKey`: same key as the `claude-skills` repo, `C:\Users\Synology\.ssh\id_ed25519`

**Why**: [[reference_synology_git_backend_identity_location]] only documents the `claude-skills` repo's params (stored in a different project's MEMORY). `agent-framework` is a separate repo on the same jenkins host and needed its own params derived from scratch the first time a heavy-path `execute-item` branch had to write to it directly via `write-commit`/`push-files`.

**How to apply**: use these params directly for any `synology-git-backend.ps1` call targeting `/home/jenkins/agent-framework` (e.g. `-RemoteRoot`), instead of re-deriving them via `git remote -v` each time.
