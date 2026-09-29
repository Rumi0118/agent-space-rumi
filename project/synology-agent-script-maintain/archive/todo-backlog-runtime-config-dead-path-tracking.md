---
source: STATE.md
source_heading: "待辦 (sub-item: lines 139-143)"
original_date: n/a
status: done
---

- [ ] **兩個 runtime config 的死路徑已於 2026-08-30 修好，但應納入本 case 追蹤**：
  `%APPDATA%\synology-git-tools\config.json` 的 `todoSyncPath` 原指不存在的 `C:\ClaudeCode\todo-sync\todo-sync.ps1`；
  `%APPDATA%\todo-sync\config.json` 的 `synologyGitBackendPath` 原指 `C:\Users\User\...`（**別台機器的帳號名**）。
  兩者都不是 governed asset，是本機自動產生的 runtime config——**這是佔位路徑問題的新受害面**，
  既有記載都集中在 script／SKILL 層，掃描時容易漏。換機器或工具沒反應時，先讀它的 config，不要只看 script。
