---
name: project-rumilu-claude-skills-rollback
description: claude-skills 上游從 snq/agent-workspace 回滾到 rumilu/claude-skills.git 的決策與現況（2026-09-21）
metadata: 
  node_type: memory
  type: project
  originSessionId: 3caf9b9c-286d-4759-8ab1-4607c4fdaf0d
  modified: 2026-09-21T07:42:31.654Z
---

2026-09-21：使用者要求把 `/home/jenkins/claude-skills`（claude-skills 兩跳架構的 hop-2）從 `git@git.synology.inc:snq/agent-workspace.git`（`Rumi` branch）改回 `git@git.synology.inc:rumilu/claude-skills.git`（`master` branch），並已清理成該遠端只留 `master`（刪掉了推送過程中意外多出來的 `Rumi` branch）。

**Why:** 整個 `snq/agent-workspace` 架構要重新設計，使用者先把運作基礎退回舊的 `rumilu/claude-skills.git`，等新架構定案後再重新搬過去；新架構已定案的方向是只留 `master`，不做 per-person branch，見 [[project_snq_agent_workspace_single_master_branch]]。

2026-09-21 補記：使用者接著定案「日後 snq/agent-workspace 重新設計也只留 master」（見 [[project_snq_agent_workspace_single_master_branch]]），因此當場把 jenkins host 本地端多餘分支也一併清掉：`Rumi`（是 master 祖先，`-d` 安全刪）、`baseline`（唯一 commit `3c8418b5`）、`master-population-source`（唯一 commit `41616460`）都用 `-D` 強制刪除，這兩個唯一 commit 已變成不可達、會被 GC 清除——使用者已確認不需要保留。目前 jenkins host 本地端與 `rumilu/claude-skills.git` 遠端都只剩 `master`。

**How to apply:** 目前 claude-skills 的「真上游」是 `rumilu/claude-skills.git` 的 `master`，不是 `snq/agent-workspace`。詳細技術記錄（hop-1/hop-2 定義、config 變更內容、fast-forward 驗證）在另一個 project 的 memory `reference_asset_storage_path_claude_skills_repo.md`（project: C--Users-Synology）。claude-skills repo 內部仍有 4 份治理文件記載「上游是 snq/agent-workspace」尚未更新（待新架構定案後走 `/asset-set` + `/execute-division` 一併處理）——遇到這些文件內容與實際 git remote 不符時，以本記憶記載的實況為準，不要誤判成文件本身錯了要立即修正。
