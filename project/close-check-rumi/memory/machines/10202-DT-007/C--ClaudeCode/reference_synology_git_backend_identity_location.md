---
name: reference-synology-git-backend-identity-location
description: synology-git-backend.ps1 的現行腳本路徑（agent-space-rumi 部署的 junction）與連線參數存放位置；舊 C:\ClaudeCode\work-script\ 路徑已失效
metadata: 
  node_type: memory
  type: reference
  originSessionId: 955ea310-0e85-418e-ac43-de3b9bd394a5
  modified: 2026-11-11T10:07:24.633Z
---

**腳本現行路徑（2026-10-14 驗證）**：`C:\Users\Synology\.claude\skills\synology-git-backend\synology-git-backend.ps1`
- 這是 junction，指向 `C:\Users\Synology\.claude\agent-space-rumi\skill\synology-git-backend\`（實體 clone）。
- 由 `/space-install` 部署：`agent-space-rumi/install/manifest/install-items.json` 第一項 `synology-git-backend`（`skill/synology-git-backend` → `skills/synology-git-backend`）。**space-install 沒有漏裝**；找不到通常是因為去找舊路徑。
- 舊路徑 `C:\ClaudeCode\work-script\synology-git-backend\`（含 `work-script\script-steward\`）已不存在，不要再找；若該路徑下確實沒東西，先確認 `~/.claude/skills/synology-git-backend` junction 在不在，不在才跑 `/space-install`。

**連線參數（2026-11-11 直接抄進本檔，免跨 project 查）**：`-RemoteHost rumi725p.synology.me -Port 23231 -SshUser root -SshKey C:\Users\Synology\.ssh\id_ed25519`，`-RemoteRoot /home/jenkins/<repo>`（agent-workspace／agent-framework／agent-knowledge／agent-space-rumi 都同一組 host/port/user/key）。2026-11-11 token-saving session 壓縮後找不到這組參數、停下來問使用者，就是因為原本只寫「去另一個 project 查」。

**原始出處**（script-steward 沒包裝的 action 如 `remove`／`rev-parse`／`diff-paths`／`find`／`grep` 要直接呼叫時用）不在本 project（`C--ClaudeCode`）的 MEMORY，而在另一個 project 的 memory：
- `C:\Users\Synology\.claude\projects\C--Users-Synology\memory\reference_asset_storage_path_claude_skills_repo.md` —— RemoteHost（`rumi725p.synology.me`）、Port（`23231`）、SshUser（`root`）、SshKey（`C:\Users\Synology\.ssh\id_ed25519`）、RemoteRoot（`/home/jenkins/claude-skills`）。
- 該 project 的 `reference_asset_storage_path_synology_git_backend_script.md` 仍有 2026-09-07 的遷移註記，但其本機路徑描述（`.claude\claude-skills\` clone）也已過時，以本檔為準。

**How to apply**：要呼叫 backend 時直接用上面 `~/.claude/skills/synology-git-backend/synology-git-backend.ps1`，不用 Glob 搜尋；連線參數查上面那份 claude_skills_repo memory。相關：[[feedback-close-one-shot-ambiguity-ask-before-acting]]、[[reference-agent-knowledge-synology-git-backend-identity]]。
