---
name: project-script-adoption-cleanup
description: 固化 script 採用後清理舊 auto-allow 規則的判斷邏輯
metadata: 
  node_type: memory
  type: project
  originSessionId: aaf7e8f7-efa1-4c77-a001-c59b57811999
  modified: 2026-07-27T14:13:10.063Z
---

採用固化 script 後、清理對應舊 auto-allow 規則的判斷準則。

**Why:** 固化 script 採用後，原本對應的逐條 auto-allow 規則就成了冗餘——保留只會讓清單膨脹、規則 7 audit 的計數也會虛高。清掉才能讓「一支 script 一條規則」的固化收益真正實現。

**How to apply:** 採用某支固化 script 後，對照下方判斷邏輯清理 `~/.claude/settings.json` + `.claude/settings.local.json`。

---

## 判斷邏輯

**可清（script 已完整涵蓋的寫動作）**：
- `skill-manager.ps1` 採用後 → 移除 `Edit(**/SKILL.md)` / `Write(**/SKILL.md)` / `Edit(**/CHANGELOG.md)` 等（若當初有加的話）
- `synology-git-sync.ps1` 採用後 → 移除對 GitLab claude-skills repo 的個別 SSH/SCP/git 規則（含 baseline guard，取代已退役的 `claude-skills-git.ps1`）

**必須保留（唯讀查詢，script 沒涵蓋）**：
- `git log*` / `git diff*` / `git status` / `git fetch*` — 手動查詢常用，script 不包這些

完整規則見 [[feedback-auto-allow-management]] § 規則 10。
