---
source: STATE.md
source_heading: "待辦 (sub-item: lines 80-92)"
original_date: n/a
status: todo
---

- [ ] **新增本機檔案／目錄刪除能力**：`synology-git-tools` 目前的 ValidateSet 只涵蓋
  `git-*` / `todo-*` / `skills-*` / `memory-*`，**沒有任何刪除本機檔案或目錄的動作**
  （`skills-delete` 刪的是 skill 資產，不是任意路徑）。2026-08-30 清理一個殘留的 git worktree
  空目錄（`C:\ClaudeCode\wtB`，`git worktree remove --force` 回 `Permission denied`）時，
  只能退回用 `rmdir`。
  補這個動作的理由不是方便，是**可控**：`rm -rf` / `Remove-Item -Recurse` 會被 permission hook
  擋下（正確行為），但擋下之後 agent 就只剩「請使用者自己跑」或「繞過 hook」兩條路，
  前者把工作丟回去、後者不可接受。由工具提供一個帶護欄的刪除動作，才有第三條路。
  設計要求（實作時逐條驗）：
  1. 預設只刪**空目錄**（`rmdir` 語意）；要刪非空目錄必須另一個明確參數
  2. 拒絕刪除 repo 內路徑、`~/.claude/skills/` 的 junction 目標、以及任何 `.git` 目錄
  3. 先印出將刪除的完整清單（dry-run 語意），確認後才執行
  4. 每次執行寫入 audit log，含呼叫者、路徑、授權來源

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-backlog-local-file-delete-capability.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-backlog-local-file-delete-capability | `delegate/ts-cls-sasm-backlog-local-file-delete-capability/out/classify.tsv` | 待回收 |
