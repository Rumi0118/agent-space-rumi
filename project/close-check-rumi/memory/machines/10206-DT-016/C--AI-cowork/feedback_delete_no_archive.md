---
name: feedback-delete-no-archive
description: 刪除檔案不建 archive 副本，直接完整刪除，git history 是唯一救回路徑
metadata: 
  node_type: memory
  type: feedback
  modified: 2026-07-27T14:08:55.062Z
  originSessionId: 22dbb27e-2379-47ab-9eb2-39cd5544827f
---

刪除檔案/資料夾時**不建 archive 副本**，直接完整刪除，git history 是唯一救回路徑。

**Why**：archive/ 副本會誤導後續 Claude 或工具（例如 Cowork validator 掃到多份 SKILL.md 就拒收，2026-07-27 已踩過），且 git history 本來就完整記錄了。留 archive 屬「多此一舉、還可能反咬」的操作。

**How to apply**：
- 任何 SKILL / MEMORY / 資產型檔案改版或刪除，禁止建 `archive/vX.Y.Z/` 或類似「舊版備份」的子目錄
- 現有 archive/ 逐步清乾淨（不主動掃全 repo，遇到再刪）
- 需要救回舊版：`git log <path>` 找到目標 commit → `git show <commit>:<path>` 或 `git checkout <commit> -- <path>`
- 例外：真正的 rollback 需求（例如 workflow 進行中要保留可回退點），改用 git branch 或 stash，不建 archive 目錄

**觸發實例**：2026-07-27 synology-git-connection SKILL 更新，我把 `archive/v1.0.0/` 一起打進 install zip → Cowork validator 拒收（要求 exactly one SKILL.md）→ commit `d84e8b8` 清 archive/ 並重打 zip 修復。使用者原話：「刪除的不要到 archive 直接刪除了，直接完整刪除免得又認錯，之後真有需要再 git 救回就好了」。

**跟其他 memory 關聯**：與 [[feedback-use-memory-manager]] 並列的 asset lifecycle 規則。
