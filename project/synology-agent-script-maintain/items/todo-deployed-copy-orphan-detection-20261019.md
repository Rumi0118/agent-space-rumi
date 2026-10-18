---
source: close-check-rumi Intent 2
original_date: 2026-10-19
status: todo
---

## 2026-10-19 新增待辦：verify 偵測不到「來源已從 manifest／repo 移除、本機仍留著的部署副本」

**現象**：
- 2026-10-19 `/close-check-rumi` 時，`/framework-verify`（36/36 OK）與 `/space-verify`（8/8 OK）都回報全部正常，但 `~/.claude/commands/` 底下還留著 4 份來源已刪除的 command：
  - `gate-contract.md`、`gate-plan.md`、`gate-execute.md`：agent-framework commit `0878364` 已刪除來源，manifest 也已移除條目；
  - `contract-check.md`：agent-framework commit `4969dee` 已刪除來源（2026-10-09 移除）。
- 這些殘留副本仍會出現在 slash command 清單裡，跟現行 project-run v3.1.0 的流程不一致。agent 或使用者可能誤用已退役的 `/gate-contract` 等 command。
- 這次是人工比對 `ls ~/.claude/commands` 和各 clone 的 `commands/` 才發現。已用 `synology-agent-script archive-move` 封存到 `\\snoopy.synology.com\homes\rumilu\tmp\ClaudeTmp\orphan-commands-20261019.zip`（SHA256 0449611B…AE36B），本機副本已移除。
- 另外觀察到 `asset-set.md`（command）存在於 agent-framework `commands/`、本機也有部署且內容一致，但 manifest 沒有 `asset-set` 的 command 條目（只有 skill 條目）。這屬於反方向的缺口：manifest 漏登記。
- 重驗方式：列出 `~/.claude/commands/*.md`、`~/.claude/agents/*.md`，再列出兩份 manifest（`agent-framework/skills/framework-lifecycle/manifest/install-items.json`、`agent-space-rumi/install/manifest/install-items.json`）所有 `deploy_target`；有任一部署檔不在任何 manifest 內就表示現象仍成立。

**為什麼是固定動作（不需 LLM）**：比對「部署目錄的檔案清單」和「所有 manifest 的 deploy_target 聯集」是純集合差。每輪 close-check 都該做，卻每次靠人工發現。

**建議下一步**：
- 在 verify 流程加一個唯讀的 `ORPHANED_DEPLOY` 掃描：部署目錄有、但所有已知 manifest 都沒有登記的檔案，逐一列出，不自動刪除。實作上可以放在 framework-lifecycle 的 `deploy-item.ps1`／`sync-status.ps1` 旁邊新增一支腳本，或放在 `synology-agent-script` 新增 action；歸屬由實作時依 TARGET.md 的分工決定。
- 需要注意：不在任何 manifest 裡的檔案，不一定都是孤兒。例如 `smb-update.md`（2026-08 舊 claude-skills 時代部署，附 `.basehash`）目前也不屬於任何 manifest。所以掃描只列出、不刪；處置交給 `/close-check-rumi` Intent 4，依「封存後才刪」規則處理。
- 反方向（repo 有 command、manifest 沒登記，例如 `asset-set.md`）可以由同一支腳本一併列出。
