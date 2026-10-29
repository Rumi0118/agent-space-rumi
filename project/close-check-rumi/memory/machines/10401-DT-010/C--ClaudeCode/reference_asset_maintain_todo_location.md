---
name: reference-asset-maintain-todo-location
description: 目前 TODO 追蹤機制實際位置與格式——per-project index+items 結構，位於新拆分出的 agent-workspace repo 下
metadata:
  node_type: memory
  type: reference
  originSessionId: e0cba1f3-7e5b-4305-adf6-1f4a3c08fad3
  modified: 2026-09-29T06:37:29.191Z
---

舊的單一 `TODO.md`（曾記載於 [[reference-todo-sync-target]] / [[reference-asset-storage-path-todo-management-remote]]，`todo-management` SKILL）已於 repo 三拆分（見 [[reference-agent-workspace-three-repo-split]]）過程中一併退役（`agent-workspace-maintain` 專案 STATE.md「已完成索引」小項目 2：汰除 `todo-management`）。

**現行機制**：TODO 追蹤是「per-project」的，不是全域單一檔案。每個維護專案位於：

```
/home/jenkins/agent-workspace/asset-maintain/<project-name>/
├── README.md      # 專案目標與範圍
├── STATE.md        # index：已完成索引表 + 待辦索引表 + Blockers + 新項目記錄規則
└── items/
    ├── done-<slug>.md   # 已完成項目，逐字保留原始記錄
    └── todo-<slug>.md   # 待辦項目，逐字保留原始記錄
```

截至 2026-09-29 已知的專案（`asset-maintain/` 底下）：`agent-workspace-maintain`（架構重建/install-direction 相關殘留待辦，含這次新增的 `wiki-save` repo root 待辦）、`close-step-maintain`、`execute-item-tdd-maintain`、`project-running-maintain`。

**新增一筆 TODO 的標準流程**（依 `agent-workspace-maintain/STATE.md` §「新項目如何記錄」，其他專案應比照）：
1. 判斷「已完成」或「待辦」，在該專案 `items/` 下新建 `done-<slug>.md` 或 `todo-<slug>.md`，逐字保留實質敘事、不過度摘要。
2. 在該專案 `STATE.md` 對應索引表新增一列（項目／摘要／檔案連結）。
3. 有交叉關聯時用 `[[wiki-link]]`（對應 `items/` 檔名不含副檔名）互相連結。
4. 落地：`STATE.md` 與新建 `items/*.md` 一起 commit + push 到 `agent-workspace` repo。
5. **實際執行待辦內容本身**（非記錄動作）才需要走 `/asset-set` → `/execute-division` → `/execute-item`——單純記錄一筆待辦不需要這道流程。

**Why**：2026-09-29 加入 `wiki-save` SKILL.md repo root 過時問題的 TODO 時，直接沿用舊 memory 指向的 `claude-skills/TODO.md` 會寫錯地方——該路徑機制已退休。

**How to apply**：之後使用者要求「加待辦」且未指定專案時，先判斷內容屬於哪個既有 `asset-maintain/<project-name>`（讀對應 README.md 的「範圍」段落比對），選不到再詢問使用者要歸在哪個專案或是否需要新建專案。落地時走 SSH 直接讀寫該 repo 工作樹（連線資訊見 [[reference-synology-git-connection]]，`-RemoteRoot` 換成 `/home/jenkins/agent-workspace`）+ git commit/push；若共用工作樹有其他 session 未提交的變更，只 add/commit 自己動到的檔案再直接 `git push`，不要 `pull --rebase`（會被別人的 dirty tree 卡住），見 [[feedback-dont-force-push-others-dirty-tree]]。
