---
source: STATE.md
source_heading: "待辦 (sub-item: lines 388-404)"
original_date: n/a
status: todo
---

- [ ] **script 設定檔不應寫死路徑，應動態解析**：`%APPDATA%\synology-git-tools\config.json` 的
  `todoPath` 欄位固定寫死 `"TODO.md"`（對應 repo root），但 2026-09-02 使用者已把 TODO.md 主檔搬到
  `07-plans/TODO.md`（`TAXONOMY.md` 已同步更新，見上方架構決策段旁的 TAXONOMY 相關記錄），
  導致這份 runtime config 立刻過期，跟本 case 上方「兩個 runtime config 的死路徑」條目是同一類問題
  （config 裡存絕對/固定路徑，來源實體一動就斷），只是這次是 `todoPath` 而非 `todoSyncPath`/
  `synologyGitBackendPath`。
  **根本問題**：`todo-management` SKILL 的規格是「位置一律由 MEMORY `reference_todo_sync_target.md`
  解析，SKILL/script 不硬編路徑」（見 SKILL.md §Sync Target Setup），但 `synology-git-tools` 的
  `config.json` 卻另外維護一份 `todoPath` 靜態值，形成雙重來源（MEMORY 是權威、config.json 是副本，
  兩者不同步時無法自動偵測）。
  **修法方向**：`synology-git-tools`（或改名後的 `synology-agent-workspace`）的 todo-* 相關 action
  不應該從自己的 `config.json` 讀寫死的 `todoPath`，改成每次執行時從 MEMORY
  `reference_todo_sync_target.md` 動態解析實際路徑；若機制上暫時做不到直接讀 MEMORY，至少要在
  TODO.md 搬移時同步更新 config.json，並在 SKILL.md 補一條「TODO.md 位置變更需同步更新
  config.json」的操作提醒，避免下次搬移又斷線。
  與上方「把 todo 業務邏輯搬進 synology-git-tools」條目的模型決策（Id vs `-Match`）待定，
  同一輪一併處理較有效率。

## 2026-10-06 補充（以現行核心文件核對，判定 moot）

`synology-git-tools`／`synology-agent-workspace` 先後改名為現行 `synology-agent-script`，核對其
SKILL.md 的 `## Config` 段落，欄位為 `remoteHost, port, sshUser, sshKey, remoteRoot,
remoteSkillsPrefix, localSkillsDir, synologyGitBackendPath, skillsManagerPath, archiveShareRoot`
——**完全沒有 `todoPath` 欄位**，且該資產自身 `description` 明文「git-\* and todo-\* responsibilities
live elsewhere」。todo-* 相關職責已隨資產拆分離開這支腳本的範圍，本待辦指出的「寫死路徑」本身已不
存在，判定 moot，歸檔存查（非執行修復，而是問題標的已消失）。
