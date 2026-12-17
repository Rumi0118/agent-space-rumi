---
kind: project
snapshot_date: 2026-09-07
---

# PROJECT — 兩邊倉庫結構對照快照

> 2026-09-07 盤點時的快照。`R:\claude-skills` 是即時共用倉庫，可能持續變動——具體路徑/檔名/行號使用前先重讀確認（見 AGENT.md §1 真相優先序）。
>
> **2026-09-08 更新**：本檔以下內容（含「對照表」與「決定」段落）是 **2026-09-07 執行前的分析快照，保留原文不回頭改寫**——它描述的是「舊三桶結構」的比較與決策過程，是歷史記錄，不是即時導覽。待辦 1（project-run/close-one-shot 移植）與待辦 2 Phase A（bucket 重組：`project/longterm/` 併入 `project/repeatable/<domain>/<topic>/`、`project/onetime/` 改名 `project/one-shot/`）**皆已執行完成**，見 `runtime/RESUME.md` 現況與 `plans/project-run-migration/`、`plans/project-bucket-restructure/` 兩份 Contract 的 Evidence。本專案自身也已從 `project/onetime/20260907-apply-claude-skills-workflow/` 搬到現在的 `project/one-shot/20260907-apply-claude-skills-workflow/`（你正在讀的就是搬移後的位置）。

## 背景

`R:\claude-skills`：Synology SNQ 內部共用的 Claude 擴充功能倉庫（`R:\claude-skills\README.md`）。多人共用、多機同步，有 git 倉庫（`origin` remote）、`synology-git-backend` SSH/SCP 後端、`asset-storage-path` MEMORY-based 連線解析。

`workflow-backup`：使用者個人倉庫，單人多機（GitHub + NAS 雙遠端，見 skill `claude-backup`）。已有 `TAXONOMY.md` / `CONTRACT.md` 兩份規範檔，格式與精神明顯脫胎自 `R:\claude-skills`（兩邊 `CLAUDE.md` 開頭三行「Asset placement / Completion criteria / Skill Discovery」幾乎逐字對應）——代表這個移植工作**過去已經做過一輪**，本專案要補的是**尚未跟上的部分**，不是從零開始。

---

## 對照表：使用者提出的 4 個差異點

### 1. 資料夾的命名

| 面向 | R:\claude-skills | workflow-backup |
|---|---|---|
| 頂層目錄 | 數字前綴 + 功能名：`01-intro` `02-project` `03-skills` `04-commands` `05-agents` `06-utils` `07-plans` `08-archive`（+ `00-SNQ-wiki-Rumi` 個人 wiki） | 純功能名平鋪：`skills/` `project/` `plans/` `agents/` `commands/` `llm-wiki/` `knowledge/` `process-logs/` `settings/` `work-script/` `archive/`（見 `TAXONOMY.md`） |
| project bucket 切法 | 只有 2 桶：`02-project/one-shot/` `02-project/repeatable/` | 3 桶：`project/onetime/` `project/repeatable/` `project/longterm/`（`repeatable` vs `longterm` 是 R 沒有的區分——R 的 `repeatable/` 同時涵蓋「反覆維運」與「持續存在無終點」兩種語意） |
| onetime 完工標記 | 資料夾改名加前綴：`(done)YYYYMMDD-<name>/`（`04-commands/close-one-shot.md`） | 目前**無資料夾層級標記**——`TAXONOMY.md` 只說「`onetime/` 已結案專案同樣建完整骨架，`RESUME.md` 內容寫『已結案』」，資料夾名不變 |
| 六檔骨架 | R 的 one-shot 較鬆散：視需要寫 `PENDING.md`／`RECORD.md`，非固定六檔 | workflow-backup 較嚴格：`INDEX.md` + `requirements-raw.md` + `agent/{AGENT,PROJECT}.md` + `runtime/{RESUME,PROCESS_LOG}.md` 固定六檔骨架（`TAXONOMY.md` 41-57 行），本專案本身就是這個骨架的實例 |

**決定（2026-09-07，使用者裁示，見 `runtime/PROCESS_LOG.md`）**：
- 頂層目錄**導入數字前綴**（`1-` 這種開頭），對齊 R 的可排序辨認方式。workflow-backup 現有 11 個頂層目錄（比 R 的 8 個多），數字怎麼分配是執行待辦 2 時要設計的具體內容，本次只定案「要做」，不是「維持現狀」。
- **project bucket 併成兩桶**，跟 R 一致：`project/longterm/` 併入 `project/repeatable/`，`onetime/` 改名 `one-shot/`（用詞跟 R 對齊）。`longterm` 這個語意併入 `repeatable`。
- onetime 完工標記**採用 R 的做法**：資料夾改名加 `(done)YYYYMMDD-` 前綴（不是只在 RESUME.md 文字註記）——見下方「3. `02-project`」的更新決定。
- **執行時機**：不在本次 session 內對 repo 執行改名。先把決定記錄在本專案（本檔 + `runtime/RESUME.md`），實際搬移/改名/更新跨檔案路徑引用，等待辦 1（project-run 指令）做出來後，走正式 `plans/<name>/` Contract 流程執行——原因：目前有其他 session 正在 `project/longterm/nikke/` 下即時工作（2026-09-07 觀測到 commit `93f2a85`），現在直接動 `project/` 有撞車風險；且改名牽動大量既有檔案內部路徑引用，屬於需要窮盡核對的工作，不適合無 Contract 直接動手。

### 2. 安裝範例（`01-intro`）

`01-intro/README.md` 定義 8 步新機器 bootstrap 序列：`git-setup → repo-clone → hook-check → skill-ref-check → agent-install`（依賴鏈，缺一不可）+ `wiki-setup / syno-agent-cli-install / matt-pocock-skills-install`（各自獨立）。前提是團隊多人透過 SMB seed + `synology-git-backend` 連線同一個共用 repo。

workflow-backup 目前的等效機制分散在兩個既有 skill：
- `claude-backup`：本機（C:\ClaudeCode）與 GitHub + NAS 雙遠端的日常 push/pull、初次設定
- `update-from-NAS`：從 NAS `ClaudeConfig latest/` 同步 `skills_to_activate` / `hooks_to_ensure`，處理 orphan/rename

**尚未確認**：這兩個既有 skill 合起來是否已完整涵蓋「新機器第一次接上這個倉庫」的情境（R 的 01-05 步依賴鏈），還是有 gap（例如 hook 登記驗收、skill 是否為正確連結/junction 的驗收步驟，R 的 03-hook-check / 04-skill-ref-check 對應的東西）。見待辦 3。

### 3. `02-project` 運作模式 + `project-run.md`（使用者要求優先套用）

R 的 `04-commands/project-run.md` 定義一套「Contract 起草 → QA subagent 審核（上限 5 輪）→ 執行 → QA 執行後審核（不合格重做，非修補）」的流程，用來跑任何 one-shot 專案任務。關鍵設計：
- 步驟 0.5：先判斷任務屬於 `one-shot` 還是 `repeatable`，決定專案目錄位置
- 步驟 0.6：**明文禁止**把過程記錄寫進本機 MEMORY（因為 R 是跨機共用倉庫，MEMORY 是機器本地的，寫進去等於斷了交接）
- 步驟 1-4：Contract 起草送審 → 執行（範圍受 Contract 約束，且要核對這次改動有沒有破壞既有規則）→ 執行後再送審一次（不是自己說完成就算數）
- 步驟 3：**唯一允許中途問使用者的情境**——執行中發現範圍外、難以逆轉、或影響共享治理檔案的決策

workflow-backup **目前沒有對應的 `/project-run` 指令**（`commands/` 下只有 `skill-ingest.md` / `skill-promote.md`），也沒有 `close-one-shot` 等效指令。但 workflow-backup 的 `CONTRACT.md` 已經有幾乎對等的義務框架（Contract 格式、outcome kind、三條完成規則、I-1 五條 enforcement），**規則基礎已經在，缺的是把 project-run 這個「怎麼跑」的流程封裝成指令**。

**決定（2026-09-07，使用者裁示）**：步驟 0.6「過程記錄不得寫進 MEMORY，一律寫回專案/plans 檔案」**照搬**，不改寫、不因為 workflow-backup 是同一人多機就放寬。移植 `project-run.md` 時把路徑引用換成 workflow-backup 對應物（`02-project/` → `project/`、`07-plans/` → `plans/`），規則本身原樣保留。

同一批決定也確認：R 用 `close-one-shot.md` + `(done)YYYYMMDD-` 資料夾改名收尾，workflow-backup **同樣採用**這個做法（不是只在 RESUME.md 文字註記）——待辦 1 移植 `project-run.md` 時，一併新增 `close-one-shot.md`（或沿用改名後的 `close-onetime.md`／`close-one-shot.md`，兩者對齊 bucket 改名後統一用 `one-shot` 命名）。

### 4. wiki-ingest 和 skill-ingest

| | R:\claude-skills | workflow-backup |
|---|---|---|
| skill-ingest | `04-commands/skill-ingest.md`（指令，只產分類報告不寫入）+ `04-commands/skill-promote.md`（依報告 DISPOSITION 執行落地） | 已存在：`commands/skill-ingest.md` + `commands/skill-promote.md`，格式（6 行報告、DISPOSITION 語彙）與 R 版**高度一致** |
| wiki-ingest | 獨立 SKILL asset-set：`03-skills/behaviors/wiki-ingest/`（`README.md` + `SKILL.md` + `USER-PROMPT.md` + `schema.md`），可被 `capability-index.json` 索引、被 Skill 工具明確呼叫 | **沒有獨立 SKILL 包裝**——ingest/lint/query 三個操作直接寫在 `llm-wiki/.claude/CLAUDE.md` 裡，靠「進入 `llm-wiki/` 目錄工作時該檔案會被讀到」觸發，不是 Skill 工具可指名呼叫的資產 |

**尚未確認**：skill-ingest/skill-promote 雖然格式一致，但兩邊 `_registry/` 底下的實際結構（`registry.yaml` 欄位、`capabilities.yaml` 詞彙表、`_registry/reports/`）有沒有逐項對齊，需要實地核對而非只看指令檔文字。wiki-ingest 要不要也包成正式 `skills/wiki-ingest/` 資產是一個決策點，不是必然要做——CLAUDE.md 常駐觸發本身可能已經夠用。見待辦 4。

---

## 已確認的既有基礎（不需要重做）

- `TAXONOMY.md` / `CONTRACT.md` 兩份規範檔已存在且成熟，格式與 R 版同源
- `skill-ingest` / `skill-promote` 指令已移植，6 行報告格式一致
- `skills/_registry/generated/capability-index.json` 已存在（skill discovery 索引）
- `project/{onetime,repeatable,longterm}/` 六檔骨架慣例已在跑（本專案本身即用此骨架）
