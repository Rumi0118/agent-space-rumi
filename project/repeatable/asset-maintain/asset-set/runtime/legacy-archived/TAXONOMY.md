# TAXONOMY — workflow-backup 資產放置規則

## 第一查詢點

建立任何新檔案前先查此文件，確認放置位置。

---

## 目錄結構

| 目錄 | 放什麼 | 格式 |
|---|---|---|
| `skills/<name>/` | Skill 定義（flat 命名，`<category>-<name>/SKILL.md`） | SKILL.md + README.md + USER-PROMPT.md |
| `skills/_inbox/` | 待審核 skill 草稿；不套用格式檢查 | 任何格式 |
| `knowledge/` | Knowledge 類資產（PURPOSE frontmatter `kind: knowledge`） | `<name>/CONTENT.md` |
| `plans/<name>/` | 一次執行的計畫文件（Contract + Evidence 兩段，含 `evidence/` 子目錄） | 見 CONTRACT.md |
| `project/one-shot/<YYYYMMDD-name>/` | **一次性專案**——做完就結束，需要能看出何時發生 | **目錄形式**，見下方六檔骨架；目錄名開頭加日期 |
| `project/repeatable/<domain>/<topic>/` | **持續存在或反覆執行的項目**（含原本區分的「長期」與「可重複」兩種語意，2026-09-08 合併）——沒有結束日，或同一套動作會反覆跑；`<domain>` 是領域分組（例：`game-automation`／`home-life`／`finance`），`<topic>` 是實際專案 | **目錄形式**，同上；`<domain>` 層純目錄容器不建骨架、不需日期前綴，`<topic>` 層才是六檔骨架 |
| `agents/` | Subagent 定義（`name`/`description`/`tools` frontmatter） | MD |
| `process-logs/` | 個人專案工作日誌 | MD |
| `settings/` | `global-permissions-allowlist.json`（settings.json 的 allow 清單備份） | JSON |
| `work-script/<ProjectName>/` | 固化工具腳本，每個專案獨立子目錄 | 依專案格式 |
| `commands/` | Slash command 定義（`.md`，供 `~/.claude/commands/` 同步使用） | MD |
| `llm-wiki/` | LLM wiki（wiki-save SKILL 負責管理） | 見 llm-wiki/.claude/CLAUDE.md |
| `archive/` | 退役資產的 zip 封存 | zip |

### Boundary 規則

1. **新資產一律先進 `skills/_inbox/`**，通過 `skill-ingest` 報告並人工標注處置後，再由 `skill-promote` 落地至正式位置。
2. **`skills/` 正式區的格式檢查仍有效**；`skills/_*/`（inbox / registry）不套用格式檢查。
3. **`TAXONOMY.md` 與 `CONTRACT.md` 是 root 層唯二的規範檔**，不得新增第三份。

---

## 建立新目錄的規則

- **不得新增 root 層目錄**（`skills/`、`project/`、`plans/` 等以外）——需先提出理由並等待確認。
- **skills/** 維持 **flat 一層**結構（`skills/<name>/`），不准巢狀。
- **plans/** 採**目錄形式**（`plans/<name>/`），內含 `<name>.md`（Contract + Evidence 兩段）與 `evidence/` 子目錄。
- **project/** 兩個 bucket（`one-shot/`、`repeatable/`）一律採**目錄形式**，**不得放單一 .md**。`one-shot/<name>/` 與 `repeatable/<domain>/<topic>/` 固定六檔骨架：

  ```
  project/one-shot/<name>/                  或  project/repeatable/<domain>/<topic>/
  ├── INDEX.md               導覽索引 + 真相優先序
  ├── requirements-raw.md    使用者原始需求（verbatim，不改寫）
  ├── agent/
  │   ├── AGENT.md           新 session 進入點 + 紅線
  │   └── PROJECT.md         專案規格 / 基準資料（含 frontmatter）
  └── runtime/
      ├── RESUME.md          最權威進度／下一步
      └── PROCESS_LOG.md     逐 session 紀錄（append-only）
  ```

  - `repeatable/<domain>/`（領域層，例：`game-automation/`）**不建六檔骨架**，純粹是分組容器；六檔骨架只在 `<topic>` 層。目前已有五個領域：`game-automation`（遊戲自動化腳本與排程）、`home-life`（家居生活管理，例：陽台多肉／魚缸／體能）、`finance`（財務/記帳）、`asset-maintain`（workflow-backup repo 自身資產／流程維護，例：`claude-fail-count`；2026-09-08 新增，比照 `R:\claude-skills` 同名 bucket 慣例）、`home-assistant`（Home Assistant 生態系，含 `home-devices` 裝置規格單一真相來源與 `home-assistant-maintain` HA 系統維運/客製化；2026-09-08 新增，`home-devices` 由 `home-life` 移入，與泛用居家生活分開）、`entertainment`（娛樂/休閒，含 `spotify` 歌單整理與 `free-game` 免費遊戲領取提醒；2026-09-09 新增，兩個 topic 互不相關，純粹同屬娛樂分組）、`web-station`（NAS `<NAS-SMB>\web` 上的網頁服務與其總綱：`overview` 總綱、`comic` 漫畫整理與閱讀器、`todo-page` 待辦頁、`commute-weather` 通勤天氣、`free-game` 免費遊戲看板；2026-10-28 新增，`comic`、`free-game` 由 `entertainment` 移入，`commute-weather` 由 `one-shot/20260718-commute-weather-app` 移入）。新增領域前先確認現有七個都不合適。
  - **例外（2026-09-08）**：`repeatable/asset-maintain/claude-fail-count/` 不套用六檔骨架。它是一份持續累積的 Claude Code 失敗事件帳本（`INDEX.md` 分類索引 + `categories/*.md` 依分類記錄事件），沒有六檔骨架設計的「session 接續進度」需求，結構完整移植自 `R:\claude-skills\02-project\repeatable\asset-maintain\claude-fail-count`（原始案例內容不保留）。`asset-maintain/` 底下其他未來的 topic 若同屬「持續累積的帳本/索引」性質，可比照本例外；若屬一般可續作專案，仍套用六檔骨架。
  - `one-shot/` 已結案專案同樣建完整骨架；完工時依 `commands/close-one-shot.md` 收尾，資料夾改名加 `(done)YYYYMMDD-` 前綴（`YYYYMMDD` 為完工確認日期，非建立日期），`RESUME.md` 內容同步改寫為結案狀態記錄。未完工的 one-shot 專案不得加 `(done)` 前綴。`repeatable/` 底下的專案沒有 `(done)` 完工標記機制。
  - 目錄名：`repeatable/<domain>/<topic>/` 兩層皆不加日期；`one-shot/` 建立時加 `YYYYMMDD-` 前綴（建立日期），完工後前面再加 `(done)`，變成 `(done)YYYYMMDD-<name>/`。
  - **單一事實、清單、參考資料不屬於 project/**——那些應進 `knowledge/` 或 `llm-wiki/`。

---

## 修改此檔案的流程

1. 確認變更不違反「root 規範檔最多兩份」規則。
2. 同步更新 `TAXONOMY.rules.json`（兩份必須一致）。
3. commit 前綴使用 `taxonomy:`。
