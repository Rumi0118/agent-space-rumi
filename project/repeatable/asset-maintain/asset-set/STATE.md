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

## 待辦索引（items）

| item | 內容 |
|---|---|
| [items/todo-skill-reorganize-with-new-asset-set.md](items/todo-skill-reorganize-with-new-asset-set.md) | Skill 用新版 /asset-set 重新整理 |
| [items/todo-project-systematize-all.md](items/todo-project-systematize-all.md) | 每個 project 用 /project-systematize 整理 |
| [items/todo-agent-knowledge-classify.md](items/todo-agent-knowledge-classify.md) | agent-knowledge 資料夾分類整理 |
| [items/todo-space-rumi-project-classify.md](items/todo-space-rumi-project-classify.md) | agent-space-rumi/project 資料夾分類整理 |
| [items/todo-archived-folder.md](items/todo-archived-folder.md) | 封存內容集中到 archived/ |
| [items/todo-repos-full-backup-to-nas.md](items/todo-repos-full-backup-to-nas.md) | 三個 repo 完整備份到 NAS |
| [items/todo-local-folder-path-cleanup.md](items/todo-local-folder-path-cleanup.md) | 徹底整理本地端資料夾、避免舊路徑被誤解 |
| [items/todo-oldata-claude-archive-consolidate.md](items/todo-oldata-claude-archive-consolidate.md) | NAS 舊備份整理並防再散亂 |
| [items/todo-llm-wiki-vs-wiki-skills-compare.md](items/todo-llm-wiki-vs-wiki-skills-compare.md) | llm-wiki 現行運作與 /wiki-save、/wiki-ingest 的差異比較 |

item 內的 NAS 位址以 `<NAS-SMB>` 表示，實際值只在本機 `asset-maintain/machine-env/ENV.md`（不進 repo）。

## 舊 plans 與 TODO.md 轉入（2026-12-19）

舊備份 repo 的 `plans/` 與 `TODO.md` 依內容性質分到本專案。plan 的完成狀態只認 plan 內的 `status` 記錄：全 GREEN 或帶 `(done)` 才放 `archive/`；有 RED 或沒有 status 記錄的放 `items/`，備註欄寫明。證據檔放 `runtime/plan-evidence/<名稱>/`，圖片與超過 1 MB 的檔案沒有帶入。

| item | 內容 | 備註 |
|---|---|---|
| [items/todo-llm-wiki-ingest-lint-mandatory.md](items/todo-llm-wiki-ingest-lint-mandatory.md) | 舊 plan：llm-wiki-ingest-lint-mandatory | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-project-bucket-restructure.md](items/todo-project-bucket-restructure.md) | 舊 plan：project-bucket-restructure | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-project-run-migration.md](items/todo-project-run-migration.md) | 舊 plan：project-run-migration | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-repo-freshness-attribution.md](items/todo-repo-freshness-attribution.md) | 舊 plan：repo-freshness-attribution | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-repo-freshness-hooks.md](items/todo-repo-freshness-hooks.md) | 舊 plan：repo-freshness-hooks | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-todo-game-automation-ops-skill-plan-check.md](items/todo-todo-game-automation-ops-skill-plan-check.md) | 舊 plan：todo-game-automation-ops-skill-plan-check | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-todo-repeatable-empty-stale.md](items/todo-todo-repeatable-empty-stale.md) | 舊 plan：todo-repeatable-empty-stale | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-permission-lifecycle-clean-verb-20260816.md](items/todo-permission-lifecycle-clean-verb-20260816.md) | 舊 plan：permission-lifecycle-clean-verb-20260816 | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-skill-registry-migration-plan.md](items/todo-skill-registry-migration-plan.md) | 舊 plan：skill-registry-migration-plan | plan 內沒有 status 記錄，完成與否待判定 |
| [items/todo-videorganizer-asset-sync-20260816.md](items/todo-videorganizer-asset-sync-20260816.md) | 舊 plan：videorganizer-asset-sync-20260816 | plan 內沒有 status 記錄，完成與否待判定 |
| [archive/done-oldtodo-503.md](archive/done-oldtodo-503.md) | 舊 TODO.md： ask-gemini-web asset 建置完成（2026-08-13） | 已完成 |
| [items/todo-oldtodo-512.md](items/todo-oldtodo-512.md) | 舊 TODO.md： Windows本機密碼管理小程式構想(DPAPI加密) | 待辦 |
| [items/todo-oldtodo-521.md](items/todo-oldtodo-521.md) | 舊 TODO.md： 修 ask-chatgpt-web State B selector 失效  | 待辦 |
| [items/todo-oldtodo-537.md](items/todo-oldtodo-537.md) | 舊 TODO.md： 正規化 8 份平鋪 plan 的 Contract 標題  | 待辦 |
| [items/todo-oldtodo-546.md](items/todo-oldtodo-546.md) | 舊 TODO.md： PowerShell危險操作未列入hook硬擋 | 待辦 |
| [items/todo-oldtodo-550.md](items/todo-oldtodo-550.md) | 舊 TODO.md： workflow-backup-git.ps1 NAS index.lock 卡死無自動復原（sonnet | 待辦 |
| [items/todo-oldtodo-556.md](items/todo-oldtodo-556.md) | 舊 TODO.md： permission-lifecycle audit -- delta 312 new rules (total: 424)  | 待辦 |
| [archive/done-oldtodo-561.md](archive/done-oldtodo-561.md) | 舊 TODO.md： permission-lifecycle audit -- delta 309 (total 424)（2026-09-10） | 已完成 |
| [archive/done-oldtodo-566.md](archive/done-oldtodo-566.md) | 舊 TODO.md： force-workflow-build work-script 資料夾退役（2026-08-18） | 已完成 |
| [archive/done-oldtodo-569.md](archive/done-oldtodo-569.md) | 舊 TODO.md： permission-lifecycle audit -- delta 305 new rules (total: 416)（2026 | 已完成 |
| [archive/done-oldtodo-572.md](archive/done-oldtodo-572.md) | 舊 TODO.md： permission-lifecycle audit -- delta 312 new rules (total: 423)（2026 | 已完成 |
| [items/todo-oldtodo-575.md](items/todo-oldtodo-575.md) | 舊 TODO.md： NAS push 假陽性：確認 script 的 fetch 是否已足夠  | 待辦 |
| [archive/done-oldtodo-583.md](archive/done-oldtodo-583.md) | 舊 TODO.md： llm-wiki ingest SOP 加強制 lint 語氣（已完成 2026-10-15：� | 已完成 |
| [items/todo-oldtodo-589.md](items/todo-oldtodo-589.md) | 舊 TODO.md： NAS bare repo push 失敗 SOP 固化到 Backup System wiki  | 待辦 |
| [items/todo-oldtodo-596.md](items/todo-oldtodo-596.md) | 舊 TODO.md： 手動加 Write(hooks) rule 到 user-wide settings.json  | 待辦 |
| [items/todo-oldtodo-615.md](items/todo-oldtodo-615.md) | 舊 TODO.md： plans 未落實 TAXONOMY R3 目錄形式  | 待辦 |
| [items/todo-oldtodo-622.md](items/todo-oldtodo-622.md) | 舊 TODO.md： 4 個 skill frontmatter 損壞，停放在 _inbox 待修  | 待辦 |
| [items/todo-oldtodo-629.md](items/todo-oldtodo-629.md) | 舊 TODO.md： wiki-save 仍是 candidate，未 ACCEPT  | 待辦 |
| [items/todo-oldtodo-634.md](items/todo-oldtodo-634.md) | 舊 TODO.md： runtime log 被 git 追蹤造成 status 噪音  | 待辦 |
| [items/todo-oldtodo-640.md](items/todo-oldtodo-640.md) | 舊 TODO.md： P6 Bucket 維度收斂（計畫標可無限期延後）  | 待辦 |
| [items/todo-oldtodo-645.md](items/todo-oldtodo-645.md) | 舊 TODO.md： P7-B execute 系列重新定位（需先討論）  | 待辦 |
| [archive/done-oldtodo-651.md](archive/done-oldtodo-651.md) | 舊 TODO.md： memory 資料夾規劃退場，跨機參考價值低（2026-08-27 完 | 已完成 |
| [items/todo-oldtodo-657.md](items/todo-oldtodo-657.md) | 舊 TODO.md： NAS git hook 規劃退場，不做備份  | 待辦 |
| [items/todo-oldtodo-667.md](items/todo-oldtodo-667.md) | 舊 TODO.md： llm-wiki lint 固化成腳本  | 待辦 |
| [items/todo-oldtodo-675.md](items/todo-oldtodo-675.md) | 舊 TODO.md： repo 自身的 git index.lock 逾時殘留無自動復原  | 待辦 |
| [archive/done-oldtodo-682.md](archive/done-oldtodo-682.md) | 舊 TODO.md： project 的 repeatable 分類目前沒有成員（已完成 2026-10-1 | 已完成 |
| [items/todo-oldtodo-688.md](items/todo-oldtodo-688.md) | 舊 TODO.md： 行為規範失去自動載入強制力，需決定替代機制  | 待辦 |
| [items/todo-oldtodo-694.md](items/todo-oldtodo-694.md) | 舊 TODO.md： SKILL 內殘留 memory 前置步驟，載入後無法照做  | 待辦 |
| [items/todo-oldtodo-699.md](items/todo-oldtodo-699.md) | 舊 TODO.md： asset.ps1 的 asset 存放路徑解析早已失效  | 待辦 |
| [items/todo-oldtodo-705.md](items/todo-oldtodo-705.md) | 舊 TODO.md： permission-lifecycle audit — allow rule 數量超出 watermark  | 待辦 |
| [items/todo-oldtodo-712.md](items/todo-oldtodo-712.md) | 舊 TODO.md： todo-management SKILL 解析鏈斷裂  | 待辦 |
| [archive/done-oldtodo-723.md](archive/done-oldtodo-723.md) | 舊 TODO.md： 修正 TODO.md 兩處指向已刪檔案的路徑  | 已完成 |
| [items/todo-oldtodo-729.md](items/todo-oldtodo-729.md) | 舊 TODO.md： permission-lifecycle audit -- delta 312 new rules (total: 424)  | 待辦 |
| [items/todo-oldtodo-753.md](items/todo-oldtodo-753.md) | 舊 TODO.md： NAS SMB 對外網路曝露（家用機負責）：目前 NAS 的 SMB  | 待辦 |
| [items/todo-oldtodo-781.md](items/todo-oldtodo-781.md) | 舊 TODO.md： 收集 token 節省方法（sonnet） | 待辦 |
| [items/todo-oldtodo-790.md](items/todo-oldtodo-790.md) | 舊 TODO.md： KNOWLEDGE.md 廢除改用 WIKI 替代  | 待辦 |
