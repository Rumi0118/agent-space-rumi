# Purpose

- Provides a single agent CLI entry point for general local file operations on this machine -- not limited to skills/memory; any file-operation capability that doesn't need git/ssh transport belongs here
- Boundary with synology-git-backend.ps1: that script owns git/ssh-backed mutations against the NAS git repos (read/write/move/remove/status/list/publish/remove-commit); this script owns everything else (local file manipulation, plus any local-to-NAS-share transfer that is plain file copy, not a git operation) and delegates to synology-git-backend.ps1 whenever a step does need a git-tracked remote path -- the two collaborate but don't duplicate each other's responsibility
- skills-* actions (drift/sync-folder/add/delete/init/show-config) let agents manage the local/remote skill index
- memory-* actions (read/write/list/find/update-index) manage project memory files under ~/.claude/projects/*/memory/
- skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
- archive-move compresses a local folder, copies the archive to a NAS network share (plain UNC file copy, not a git-tracked path -- no synology-git-backend.ps1 involvement), verifies via SHA256, then removes both the local original folder and the local archive copy once verified -- a single "move" action, not a two-step "you archive / user deletes" split
- All git/ssh-backed actions share a single config file; synology-git-backend.ps1 handles SSH transport for those
- describe action returns a JSON manifest listing every available action name
