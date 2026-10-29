---
name: reference-agent-knowledge-synology-git-backend-identity
description: "synology-git-backend connection params for the agent-knowledge repo (distinct from claude-skills and agent-framework repos' params)"
metadata:
  node_type: memory
  type: reference
  modified: 2026-10-02T03:38:56.682Z
  originSessionId: 7a173d28-4dfd-4a8e-b7af-e256fe14ab66
---

`agent-knowledge` repo's own `synology-git-backend` connection parameters (derived 2026-10-02 while building first-level domain-index `README.md` files for every subdirectory):

- `RemoteHost`: `rumi725p.synology.me`
- `Port`: `23231`
- `SshUser`: `root`
- `RemoteRoot`: `/home/jenkins/agent-knowledge`
- `SshKey`: same key as `claude-skills`/`agent-framework`, `C:\Users\Synology\.ssh\id_ed25519`

**Why**: [[reference_synology_git_backend_identity_location]] only documents `claude-skills`; [[reference_agent_framework_synology_git_backend_identity]] only documents `agent-framework`. `agent-knowledge` is a third separate repo on the same jenkins host (same host/port/user/key, different `RemoteRoot`), needed its own params derived from scratch the first time a task wrote to it directly via `write-commit`.

**How to apply**: use these params directly for any `synology-git-backend.ps1` call targeting `/home/jenkins/agent-knowledge`, instead of re-deriving them. Note: this repo currently has no local git clone on this machine — all access so far has been via the remote `read`/`list`/`write-commit` actions only, never a local `git remote -v`.
