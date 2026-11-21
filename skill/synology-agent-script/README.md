# Purpose

- Provides a single agent CLI entry point for skills-index and project-memory operations on this machine
- skills-* actions (drift/sync-folder/add/delete/init/show-config) let agents manage the local/remote skill index
- memory-* actions (read/write/list/find/update-index) manage project memory files under ~/.claude/projects/*/memory/
- skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
- All actions share a single config file; synology-git-backend.ps1 handles SSH transport
- describe action returns a JSON manifest listing every available action name
- git-sync-branches makes every branch the same SHA on the local clone, the NAS tree and upstream without force or native ssh, and reports per branch, with missing and mismatch counts, what it could not sync; with -PruneStale it also drops stale tracking refs that lose nothing and restores the rest as branches
- git-archive-branches closes branches that will not be merged by moving them to archive/<b> on all three layers, nothing lost
- git-delete-branches deletes an ended branch on all three layers without force; with -Bundle it first saves a restore-verified git bundle on the NAS
- git-snapshot-backup backs up the local clone's uncommitted state to a branch verified on the NAS and upstream before -Align cleans the tree
- git-sync-upload-ahead publishes a local clone's commits end to end through existing backend actions only (nas-rev-sync, merge-ff, sync-upload-ahead, verify-published): a lagging NAS main tree is caught up first, a clean diverged clone is rebased, and the clone is aligned onto the verified published upstream tip (head_sha reports that tip); when it cannot be aligned safely (merge-ff refused, local commits outside the upload, dirty tree) it reports ok:false and leaves the clone untouched; since v1.8.0 every such failure the backend leaves no queue row for (a pre-check before the backend call, or the alignment after the backend row is OK) is recorded in the git queue sheet as FAIL:<CODE> through the backend's record-note -Result, and manual handling after a wrapper failure is recorded the same way (a failed attempt as FAIL:<CODE>, never only NOTE)
