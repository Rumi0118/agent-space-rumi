---
name: reference-agent-workspace-three-repo-split
description: claude-skills 單一 monorepo 已拆分為 agent-framework/agent-knowledge/agent-workspace 三個獨立 repo；00-SNQ-wiki 實際拆兩半（inbox 在 agent-workspace，已 ingest 的 wiki/entity 在 agent-knowledge）
metadata:
  node_type: memory
  type: reference
  originSessionId: e0cba1f3-7e5b-4305-adf6-1f4a3c08fad3
  modified: 2026-10-02T17:01:25.100Z
---

Jenkins host（`rumi725p.synology.me`）上原本的單一 `claude-skills` monorepo（`/home/jenkins/claude-skills`）已依使用者 2026-09-21 裁決的「三 repo 方向」拆分為三個各自獨立的 git repo（皆位於 `/home/jenkins/` 下、各自有自己的 `.git`）：

- `/home/jenkins/agent-framework` — SKILL／command／hook／agent 等執行機制（`skills/`、`commands/`、`hooks/` 等），對應 upstream `agent-framework` repo
- `/home/jenkins/agent-knowledge` — 純知識/能力內容，含 `00-SNQ-wiki/`（wiki 現在的 canonical 位置）、`QA-wiki/`、`automation-synoci/`、`issue-verify/`、`srm/`、`synocam/`、`synology-office/` 等
- `/home/jenkins/agent-workspace` — Project 骨架與運作（`asset-maintain/`、`common/`、`personal/`、`srm/`、`svs/`、`test-environment-maintain/` 等分桶結構，攤平方向已被使用者推翻、維持分桶）

舊 `/home/jenkins/claude-skills` 目錄截至 2026-09-29 仍存在於 host 上（最後修改 2026-09-19），但已非現行寫入/讀取目標，屬拆分前遺留。

**Why**：這是一次多階段（9+ 小階段）的架構重建，記錄在 [[reference-todo-sync-target]] 舊指向的 TODO 系統已隨此重建一併退役（見 [[reference-asset-maintain-todo-location]]）。舊有多筆 memory（`reference-asset-storage-path-claude-skills-repo`、`reference-synology-git-connection`、`reference-todo-sync-target`、`reference-asset-storage-path-todo-management-remote`）仍引用單一 `claude-skills` repo 路徑，皆已過時。完整重建過程記錄於 `agent-workspace` repo 內 `asset-maintain/agent-workspace-maintain/items/todo-agent-workspace-rebuild-goals.md`（+ `STATE.md` 索引）。

**How to apply**：
- 之後任何要讀寫「舊 claude-skills 路徑下的某資產」的任務，先判斷該資產現在落在哪個新 repo（skill/command/hook → `agent-framework`；wiki/知識內容 → `agent-knowledge`；Project 骨架/asset-maintain → `agent-workspace`），不要預設還是 `claude-skills`。
- 連線資訊（host/port/user/key）不變，仍是 [[reference-synology-git-connection]] 記載的那組；只有 `-RemoteRoot`／repo 根目錄要換成對應的三個新路徑之一。
- 若不確定某資產現在的位置，先用 SSH 直接 `ls`/`grep` 三個新 repo 根目錄確認現況，不要依賴舊 memory 猜測（曾在 2026-09-29 實測驗證過一次，見 `wiki-save` SKILL.md repo root 仍寫死舊路徑的案例）。
- 已知具體已過時的舊引用範例：`agent-framework/skills/wiki-save/SKILL.md` §2 仍寫死 Repo root 為 `/home/jenkins/claude-skills`，正確應為 `/home/jenkins/agent-knowledge`（`00-SNQ-wiki` 現在在這裡）——已記錄為待辦於 `agent-workspace` 的 `asset-maintain/agent-workspace-maintain` 專案（`items/todo-wiki-save-agent-knowledge-migration.md`），尚未執行落地修正。

**更正（2026-10-03 實測，推翻上一條的簡化版說法）**：`00-SNQ-wiki` 不是整個搬去 `agent-knowledge`，而是拆成兩半：
- `inbox/`、`index.md`、`log.md`（尚未 ingest 的暫存筆記）實際落在 **`agent-workspace/00-SNQ-wiki/`**（2026-10-03 實測：這份有 319 個 inbox 檔、最新一筆就是今天的 commit；`agent-knowledge` 那份 inbox 只有 1 個 2026-10-01 的舊檔，形同廢棄）。
- 已 ingest 的正式知識庫（`wiki/entity/`、`wiki/concept/`、`wiki/summary/`，共 39 個 entity 頁）才在 **`agent-knowledge/00-SNQ-wiki/wiki/`** 下；`agent-workspace` 這份完全沒有 `wiki/entity`（0 筆）。

所以上一條「wiki-save SKILL.md 寫死舊路徑」的判斷本身是誤判——`wiki-save` SKILL.md 寫「repo root 是 agent-workspace」就 inbox 寫入這個狹義動作而言其實是對的，不需要修正成 `agent-knowledge`；`items/todo-wiki-save-agent-knowledge-migration.md` 這個待辦如果真的把 repo root 改成 `agent-knowledge`，反而會改錯。**How to apply 更新**：要寫新的 `/wiki-save` inbox 筆記 → 去 `agent-workspace/00-SNQ-wiki/inbox/`；要查/改已 ingest 的 entity/concept/summary 內容 → 去 `agent-knowledge/00-SNQ-wiki/wiki/`。CLAUDE.md 全域指示裡「讀取方式：先讀 `00-SNQ-wiki/index.md`」這條，`index.md` 本身也是在 `agent-workspace` 這份（上面列出的三個檔案之一），不在 `agent-knowledge`。
