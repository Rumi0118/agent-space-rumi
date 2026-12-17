---
kind: project
---

# asset-set（資產維護治理專案）— STATE

> 持續運作專案：定義怎麼正確新增、修改、合併、刪除一個 skill 資產本身。狀態 active；治理規則在 SPEC.md，三個 skill 本體升版已完成（見 runtime/RESUME.md）。

## 這個資料夾怎麼讀

| 檔案 | 放什麼 | 什麼時候讀 |
|---|---|---|
| `README.md` | 專案目的，指向 SPEC | 第一次接觸本專案 |
| `STATE.md` | 本頁：現況、索引、Blockers | 想知道現況與待辦 |
| `SPEC.md` | 治理規則本體（唯一的指導文件） | 要新增/修改/合併/刪除一個 skill 資產前 |
| `USER-PROMPT.md` | 使用者原話（verbatim，只往後加） | 需求有歧義時回頭查原話 |
| `agent/AGENT.md` | 新 session 進入點，含紅線 | 每個新 session 的第一份 |
| `runtime/RESUME.md` | 最權威進度／下一步 | 想知道現在做到哪 |
| `runtime/REPOS-STATE.md` | 三個 repo 的安裝來源與現況 | 要知道 repo 來源、HEAD、遠端時 |
| `runtime/PROCESS_LOG.md` | 逐 session 紀錄（append-only） | 追溯某個決定是哪次做的 |
| `items/`、`archive/` | 待辦與已封存項目 | 見下方索引 |

## Blockers

無。

## 已完成索引

| item | 內容 |
|---|---|
| （尚無，`archive/` 為空） | |

## 讀取順序

```
新 session 開場       → agent/AGENT.md → runtime/RESUME.md
要新增/改/合併/刪 skill → SPEC.md（治理規則）
收尾                 → 更新 runtime/RESUME.md + append runtime/PROCESS_LOG.md
```

## 與其他資產的關係

- 本專案**只管「asset 本體怎麼做對」**，不管 `_registry` 那條線（`skills/_inbox/` → `/skill-ingest` → `/skill-promote` 分類定案流程），也不管 SKILL 內容本身的寫作規範（那是 `meta-skill-writing-guide` 的職責）。
- 依賴的三個能力型 skill：`asset-set`（檔案規格本體）、`execute-division`（Reuse→Plan→Divide→Dispatch）、`execute-item`（design→coverage-pass→verify TDD 迴圈）。
- 姐妹專案：`project/repeatable/asset-maintain/claude-fail-count/`（另一個 session 2026-09-08 同步匯入，Claude Code 失敗事件帳本，與本專案同屬 `asset-maintain` 領域但職責不同）。

## 真相優先序

```
R:\claude-skills\02-project\repeatable\asset-maintain\asset-set 的即時內容（唯讀參考，可能持續變動）
  > SPEC.md（本次移植時的翻譯結果）
  > runtime/PROCESS_LOG.md 的歷史判斷
```

## 待辦索引（items）

| item | 內容 |
|---|---|
| [items/todo-skill-reorganize-with-new-asset-set.md](items/todo-skill-reorganize-with-new-asset-set.md) | Skill 用新版 /asset-set 重新整理 |
| [items/todo-project-systematize-all.md](items/todo-project-systematize-all.md) | 每個 project 用 /project-systematize 整理 |
| [items/todo-agent-knowledge-classify.md](items/todo-agent-knowledge-classify.md) | agent-knowledge 資料夾分類整理 |
| [items/todo-space-rumi-project-classify.md](items/todo-space-rumi-project-classify.md) | agent-space-rumi/project 資料夾分類整理 |
| [items/todo-archived-folder.md](items/todo-archived-folder.md) | 封存內容集中到 archived/ |
| [items/todo-repos-full-backup-to-nas.md](items/todo-repos-full-backup-to-nas.md) | 三個 repo 完整備份到 NAS |
| [items/todo-local-folder-path-cleanup.md](items/todo-local-folder-path-cleanup.md) | å¾¹åºæ´çæ¬å°ç«¯è³æå¤¾ãé¿åèè·¯å¾è¢«èª¤è§£ |
| [items/todo-oldata-claude-archive-consolidate.md](items/todo-oldata-claude-archive-consolidate.md) | NAS 舊備份整理並防再散亂 |

item 內的 NAS 位址以 `<NAS-SMB>` 表示，實際值只在本機 `asset-maintain/machine-env/ENV.md`（不進 repo）。
