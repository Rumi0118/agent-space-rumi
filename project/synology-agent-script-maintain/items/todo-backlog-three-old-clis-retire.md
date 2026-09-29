---
source: STATE.md
source_heading: "待辦 (sub-item: lines 60-70)"
original_date: n/a
status: todo
---

- [ ] 06-utils/claude-tools/ 三個舊 CLI SKILL 退役（script-steward / skills-manager / todo-sync）
  封存步驟（三個各自執行）：
  1. 從 remote 下載整個子目錄（synology-git-backend read）
  2. 本機 tar.gz → 上傳 08-archive/skill/<name>-cli-archived-YYYYMMDD.tar.gz
  3. SSH: git rm 子目錄 + git add archive + commit (scoped) + push
  4. 更新 06-utils/claude-tools/ 根層 README.md / SKILL.md（移除退役條目）
  保留（不動）：
  - 06-utils/desktop-tools/todo-sync/、06-utils/desktop-tools/skills-manager/（GUI，供人用）
  - 06-utils/claude-tools/ 內：ask-gemini*、hooks/、synology-git-backend.ps1、validate-taxonomy.ps1
  - 本機 C:\ClaudeCode\todo-sync\ 和 skills-manager\（synology-git-tools 委派用）
  - 03-skills/tools/synology-git-backend/ SKILL（transport layer，仍在用）
