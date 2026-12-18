# project-run-migration（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/project-run-migration`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 個資已換成佔位符。

---

# project-run-migration

> 起因：`project/onetime/20260907-apply-claude-skills-workflow/` 待辦 1——把 `R:\claude-skills`
> 的 `04-commands/project-run.md`（Contract 起草 → QA subagent 審核 → 執行 → QA 執行後審核 流程）
> 與 `04-commands/close-one-shot.md`（onetime 專案收尾流程）移植到 workflow-backup，改寫路徑引用
> 使其貼合本倉庫既有 `TAXONOMY.md`／`CONTRACT.md`。使用者已裁示：MEMORY 排除規則（R 版步驟 0.6）
> 照搬不放寬；onetime 完工標記採用 R 的 `(done)YYYYMMDD-` 資料夾改名做法（取代目前僅在
> RESUME.md 文字註記的做法）。
>
> **範圍排除**：`project/onetime` ↔ `one-shot` 改名、`longterm` 併入 `repeatable`——這是同一
> onetime 專案的待辦 2，屬於另一個 plan，本次不動。本 plan 產出的兩份 command 檔內容一律引用
> **現行**的 `project/onetime/` 路徑（因為待辦 2 尚未執行，改名前引用未改名的路徑才是可執行的）。

## Contract

objective: 在 `commands/` 新增 `project-run.md` 與 `close-one-shot.md` 兩份 slash command，把 R:\claude-skills 的 Contract-QA 審核執行方法論與 onetime 專案收尾流程移植到 workflow-backup；並在 `TAXONOMY.md`／`TAXONOMY.rules.json` 補上 onetime 完工的 `(done)YYYYMMDD-` 資料夾改名規則。

inherits: project/onetime/20260907-apply-claude-skills-workflow/agent/PROJECT.md（兩邊倉庫對照與使用者裁示決定）

targets:
  - commands/project-run.md
  - commands/close-one-shot.md
  - TAXONOMY.md
  - TAXONOMY.rules.json
  - plans/project-run-migration/**
  - project/onetime/20260907-apply-claude-skills-workflow/runtime/RESUME.md
  - project/onetime/20260907-apply-claude-skills-workflow/runtime/PROCESS_LOG.md

outcomes:
  - id: O1
    kind: fix
    statement: commands/project-run.md 存在，內容改寫自 R 版 project-run.md，路徑引用全部代換為 workflow-backup 對應物（R 的 `07-plans/` → `plans/`、`02-project/one-shot/` → `project/onetime/`；`CONTRACT.md`／`TAXONOMY.md` 本來就同名，僅需確認引用的章節/規則存在於 workflow-backup 版本），不殘留任何 R 專屬字串（倉庫名 `claude-skills`、`02-project`、`03-skills`、`07-plans` 等）；步驟 0.6（MEMORY 排除規則）依使用者裁示照搬，語意不放寬。
    verification: |
      (a) 檔案存在於 commands/project-run.md。
      (b) 對全文執行字串檢查，`claude-skills|02-project|03-skills|07-plans|04-commands` 不得出現（除非是本檔案自身文件開頭以外的必要說明性文字——本次不需要此類說明，命中即 RED）。
      (c) 逐句核對 MEMORY 排除規則段落：語意與 R 版一致（過程記錄一律寫回 project/ 或 plans/ 專案檔案，不得寫入 MEMORY），僅路徑代換，規則強度未放寬（不得加上「除非…」等但書）。
      (d) 檔案內引用的 CONTRACT.md／TAXONOMY.md 規則名稱（如「三條完成規則」）與 workflow-backup 兩份規範檔的實際章節標題逐字相符，不得沿用 R 版的章節編號（R 用 §A-§I 字母編號，workflow-backup CONTRACT.md 無此編號）。
      (e) `commands/project-run.md` 已複製到 `~/.claude/commands/project-run.md`，且 Claude Code 的可用 slash command 清單中出現 `project-run`（可被 `/project-run` 實際呼叫）。

    <!-- contract-amend 2026-09-08：原 verification (a) 只核對 repo 內 commands/ 的原始檔存在，
    未涵蓋「部署到 ~/.claude/commands/ 才能被實際呼叫」這一步——R 版 README 明確區分 repo 是
    source of truth、~/.claude/commands/ 才是 runtime 位置。使用者實測 /project-run 不存在，
    才發現這個缺口。statement 未變、原有 (a)-(d) 未縮小，僅新增 (e) 使驗證更嚴格。 -->

  - id: O2
    kind: fix
    statement: commands/close-one-shot.md 存在，內容改寫自 R 版 close-one-shot.md，定義 workflow-backup 的 onetime 專案收尾流程：依 CONTRACT.md「三條完成規則」核對 outcome→verification→evidence、待裁示事項逐項要求 disposition、確認後將資料夾改名為 `(done)YYYYMMDD-<project-name>`。
    verification: |
      (a) 檔案存在於 commands/close-one-shot.md。
      (b) 內容不新增或重新定義任何驗收判準（只描述如何依循 CONTRACT.md 操作）——逐句核對無「本檔自訂完成條件」的字樣或實質內容，違反即 RED。
      (c) `(done)YYYYMMDD-<project-name>` 格式與路徑目標 `project/onetime/` 一致（不是 R 的 `02-project/one-shot/`）。
      (d) 不殘留 R 專屬字串，同 O1(b) 的字串檢查。
      (e) `commands/close-one-shot.md` 已複製到 `~/.claude/commands/close-one-shot.md`，且可用 slash command 清單中出現 `close-one-shot`（可被 `/close-one-shot` 實際呼叫）。

    <!-- contract-amend 2026-09-08：同 O1 的 (e)，理由同上，一併補上。 -->

  - id: O3
    kind: fix
    statement: TAXONOMY.md 與 TAXONOMY.rules.json 補上 onetime 完工的資料夾改名規則（`(done)YYYYMMDD-` 前綴），取代目前「僅在 RESUME.md 文字註記已結案」的規則描述；修改遵循 TAXONOMY.md 61-66 行「修改此檔案的流程」三步驟；不新增第三份 root 規範檔。
    verification: |
      (a) TAXONOMY.md 對應段落（現行第 55 行「onetime/ 已結案專案同樣建完整骨架，RESUME.md 內容寫『已結案』與結案依據」一句）改為同時記載「完工時資料夾改名加 `(done)YYYYMMDD-` 前綴」的規則，且與 `commands/close-one-shot.md` 的流程一致。
      (b) TAXONOMY.rules.json 的 R6/R7（或新規則 id）同步反映新規則；json 可被解析（合法 JSON）。
      (c) 未新增 TAXONOMY.md／CONTRACT.md 以外的第三份 root 規範檔（`ls *.md` 根目錄檢查）。
      (d) 本次不變動 R6 的 `allowed: ["longterm","repeatable","onetime"]` 桶清單（bucket 改名屬待辦 2，範圍排除見文件開頭）。

  - id: O4
    kind: fix
    statement: 本次待辦 1 的完成狀態、決定與產出，記錄進 project/onetime/20260907-apply-claude-skills-workflow/runtime/{RESUME,PROCESS_LOG}.md。
    verification: RESUME.md 待辦 1 項目改為已完成狀態並附產出路徑；PROCESS_LOG.md 新增一筆對應本次 plan 路徑（`plans/project-run-migration/`）的 session 紀錄。

completion: all outcomes GREEN

## Evidence

- outcome: O1
  evidence: |
    (a) `commands/project-run.md` 已建立（1 個檔案，多 heading 結構，改寫自 R 版）。
    (b) `Grep "claude-skills|02-project|03-skills|07-plans|04-commands"` 於全檔執行，0 命中。
    (c) 步驟 0.6「內容存放：一律存回 project，不進本機 MEMORY」逐句核對：與 R 版語意一致（過程記錄一律寫回 project/ 或 plans/，不得寫入 MEMORY），僅 `02-project/`→`project/`、`07-plans/`→`plans/` 路徑代換，未加任何放寬但書。
    (d) 引用章節「三條完成規則」「I-1 enforcement 規則」逐一以 `Grep "^## " CONTRACT.md` 核對，字面完全相符（CONTRACT.md 第 107 行「## 三條完成規則」、第 123 行「## Enforcement（I-1 五條規則）」）；未沿用 R 版 §E／§I-1 字母編號。
    附帶事項：步驟 0.5 任務分桶邏輯依 workflow-backup 實際三桶（onetime／repeatable／longterm，見 TAXONOMY.md 定義）重寫，不是 R 版兩桶（one-shot／repeatable）的直接代換——此為語意調整，非路徑代換，記錄於本專案 PROCESS_LOG.md。
    (e) 2026-09-08 補測：`cp commands/project-run.md ~/.claude/commands/project-run.md`；複製後系統回報的可用 skill/command 清單中出現 `project-run`。**此項原始執行時遺漏，由使用者實測發現後於同日補做，見 contract-amend 說明與 PROCESS_LOG.md。**

- outcome: O2
  evidence: |
    (a) `commands/close-one-shot.md` 已建立。
    (b) 逐句核對全文：僅描述「依 CONTRACT.md 三條完成規則核對」「待裁示事項要求 disposition」「資料夾改名」三個操作步驟，未新增或重新定義任何驗收判準；「邊界」一節明文聲明不定義驗收標準。
    (c) 步驟 3 格式 `project/onetime/(done)YYYYMMDD-<project-name>/`，路徑與桶名為 `project/onetime/`（非 R 的 `02-project/one-shot/`）。
    (d) `Grep "claude-skills|02-project|03-skills|07-plans|04-commands"` 於全檔執行，0 命中（執行過程中發現原範例專案名稱 `20260907-apply-claude-skills-workflow` 巧合含 `claude-skills` 子字串會誤觸此檢查，已改用既有已結案專案 `20260826-game-scheduler-semaphore-design` 為例）。
    (e) 2026-09-08 補測：`cp commands/close-one-shot.md ~/.claude/commands/close-one-shot.md`；複製後系統回報的可用 skill/command 清單中出現 `close-one-shot`。同 O1(e)，原始執行時遺漏，補做見 PROCESS_LOG.md。

- outcome: O3
  evidence: |
    (a) `TAXONOMY.md` 第 55-56 行已改寫：明載「完工時依 commands/close-one-shot.md 收尾，資料夾改名加 (done)YYYYMMDD- 前綴」，並區分建立日期前綴（YYYYMMDD-）與完工確認日期前綴（(done)YYYYMMDD-）。
    (b) `TAXONOMY.rules.json` 新增規則 id `R8`（pattern `project/onetime/*/`，naming regex `^(\(done\))?[0-9]{8}-.+$`），與人類版描述一致；以 `python -c "import json; json.load(...)"` 驗證整份 json 合法，輸出 `valid`。
    (c) `Get-ChildItem -Path workflow-backup -File -Filter *.md`（非遞迴）確認根目錄僅 `CONTRACT.md`、`TAXONOMY.md`、`TODO.md` 三個 .md 檔；本次未新增任何根目錄檔案，`TODO.md` 為本次之前既存狀態（不在 TAXONOMY.md R4 allowed 清單內，屬於既存 drift，非本次造成，記錄於 PROCESS_LOG.md 供後續另案處理，不影響本 outcome——本 outcome 驗證的是「本次修改沒有新增第三份規範檔」，不是「根目錄現況零違規」）。
    (d) 確認 `TAXONOMY.rules.json` R6 的 `allowed: ["longterm", "repeatable", "onetime"]` 未變動（`Read` 全檔核對）。

- outcome: O4
  evidence: |
    `project/onetime/20260907-apply-claude-skills-workflow/runtime/RESUME.md`：待辦 1 標題改為「☑ 待辦 1（優先）：移植 project-run 方法論 —— 已完成 2026-09-07」，內含執行紀錄連結（本 plan 路徑）與 4 項產出連結；「現況」段落更新為「待辦 1 已完成…待辦 2～4 尚未開始」。
    `project/onetime/20260907-apply-claude-skills-workflow/runtime/PROCESS_LOG.md`：新增「2026-09-07（同日第三輪）· session claudecode-a3 · 執行待辦 1」條目，含完整執行步驟、關鍵發現（三桶改寫、章節編號修正、範例字串陷阱）、未做事項（含 TODO.md 既存 drift 的記錄）。

completion: O1 / O2 / O3 / O4 全部 GREEN
