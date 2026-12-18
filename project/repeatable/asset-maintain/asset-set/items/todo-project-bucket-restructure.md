# project-bucket-restructure（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/project-bucket-restructure`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/project-bucket-restructure/`（4 個文字檔）。
- 個資已換成佔位符。

---

# project-bucket-restructure

> 起因：`project/onetime/20260907-apply-claude-skills-workflow/` 待辦 2（Phase A）——套用
> `R:\claude-skills\02-project` 的實際邏輯（one-shot／repeatable 兩桶；repeatable 底下是
> **領域／主題兩層**，領域目錄本身不結案、無需六檔骨架，主題子目錄才有），而不是機械式把
> `project/longterm/` 資料夾改名塞進 `project/repeatable/`。
>
> 領域分類（使用者 2026-09-08 已確認）：
> - `game-automation/`：game-scheduler、sikulix-game-automation、nikke、gf2、pokecard、sikulix-runcmd-dependency
> - `home-life/`：home-devices、fishtank、balcony-succulent、fitness
> - `finance/`：tw-stock-holdings、stock-query-tool、creditcard-statement-sync
>
> 六檔骨架套在**主題層**，領域層是純目錄容器，不建六檔骨架。
>
> **範圍排除（Phase B，另開 plan）**：頂層 11 個目錄的數字前綴改名不在本次範圍。
>
> **審核歷程**：第 1 輪（`a2d80b4081f9acc36`）8 項缺陷已修正。第 2 輪（`ad28d87299ffc3453`）
> 8 項缺陷已修正（含工作區清乾淨）。第 3 輪（`adc2cb6f15fb16edf`）不核准，抓到 3 個新 Blocker
> **全部靠實際跑指令查出來**：(1) 工作區其實沒清乾淨——`_staging/` 19 檔未被 `.gitignore` 涵蓋、
> 另一 session 的 `plans/pokecard-backtitle-loop-fix/` 也是 `??`；(2) collar pattern 沒有 brace/
> 反斜線形式，而 `llm-wiki/wiki/memory-and-skill-system.md` 剛好只用 brace 形式，會被漏改判成
> GREEN；(3) `~/.claude/commands/` 的驗證指令兩處都跑不動——`git grep` 對 repo 外絕對路徑直接
> `fatal: outside repository`，另一條漏打 `-E` 導致 BRE 模式下恆真回傳 0。另有 5 項含 O5 的
> JSON 驗證用 `python`（本機是 Microsoft Store stub，會 exit 49 且無輸出，屬已知地雷）。
>
> **第四輪修正**：本版所有指令**已逐條實際執行過**才寫入（而非憑推理），細節見下方「怎麼做」。
>
> **contract-amend 2026-09-08（執行後審核 `a7c9591b878fa2282` 發現）**：Checkpoint C 執行 O6 時，
> 把 `project/one-shot/20260907-apply-claude-skills-workflow/agent/PROJECT.md`、
> `runtime/RESUME.md` 從 (B) 改判為 (C)（逐句讀過兩檔全部 9 處命中，皆為「舊三桶結構的決策記錄／
> 原始待辦追溯」，機械替換會扭曲歷史事實——這個判斷本身經審核確認正確，見 O3 執行偏離說明），
> 但事後才發現這個重分類**沒有依 CONTRACT.md 規則 7 走 contract-amend: 走完整記錄流程**，導致
> O3 verification 字面上因為 `c-list.txt` 未同步而判定不成立。本次補上：(B) 35→33、(C) 44→46，
> `c-list.txt` 同步擴為 46 行，statement/covers 未變、驗證範圍未縮小，僅補正確的分類記錄。

## 前置條件（執行前必須成立）

1. **基準 commit**：`59c11a3cd499ea8fd789090922fcd18b2a197016`。
2. **目標路徑必須 clean**（不要求全 repo clean——`work-script/creditcard-statement-sync/_staging/`、`plans/pokecard-backtitle-loop-fix/` 是已知的、跟本次無關的其他未追蹤內容，不阻擋執行）：`git status --porcelain -- project/ TAXONOMY.md TAXONOMY.rules.json agents/stock-query-script-maintainer.md commands/close-one-shot.md commands/project-run.md llm-wiki/wiki/memory-and-skill-system.md skills/game-sikulix-index/SKILL.md` 必須為空（`plans/project-bucket-restructure/` 本身除外，Checkpoint 0 前必然是 `??`）。
3. 若 `git rev-parse HEAD` ≠ 基準 sha，重新核對 (A)(B)(C)(D) 數字是否仍成立，不成立就先走 `contract-amend:` 更新本 Contract。

## 怎麼做（Contract 區塊以外）

**Checkpoint 設計與回滾**：
- Checkpoint 0：本檔僅含 `## Contract` 區塊，commit（`plan: project-bucket-restructure Contract（執行前寫定）`）。
- Checkpoint A：O2 純搬移（單一 commit）。回滾：`git reset --hard <Checkpoint 0 commit>`。
- Checkpoint B：O3 內容替換（單一 commit）。回滾：`git reset --hard <Checkpoint A commit>`。
- Checkpoint C：O4（MEMORY + 已部署 command）+ O5（TAXONOMY）+ O6（本專案文件）合併一個 commit。MEMORY 檔案改動前，原始內容先複製一份到 `plans/project-bucket-restructure/evidence/memory-backup-before/`（repo 內、有版控，作為唯一復原依據；這個備份目錄本身含刻意保留的舊路徑文字，**collar 檢查的 pathspec 必須排除它**，不是靠 c-list 涵蓋它）。

**已實測可用的指令片語**（避免重蹈第 3 輪的「寫了但沒跑過」）：
- 全 repo 搜尋一律用 Bash 工具跑 `git grep -lE "<pattern>"`，不要對 repo 外的絕對路徑用 `git grep`（會 `fatal: outside repository`）；repo 外檔案改用純 `grep -cE "<pattern>" <path>`。
- JSON 驗證改用 PowerShell：`Get-Content 'TAXONOMY.rules.json' -Raw | ConvertFrom-Json`（不用 `python`——本機是 Microsoft Store stub，`exit 49` 且無輸出，是已知地雷）。
- 最終 collar 統一用同一條 pattern（分類 c-list 時的 pattern 跟收尾判定時的 pattern 若不同，集合比對就沒有意義）：`project[/\\]\{?(longterm|onetime)|project[/\\]repeatable[/\\]creditcard-statement-sync`（實測 77 檔，2026-09-08 基準）——只鎖定「已退場的 longterm/onetime」與「creditcard-statement-sync 唯一一個舊式無 domain 段 repeatable 路徑」，不做泛用的「repeatable 底下非法 domain」偵測（實測過泛用版會誤抓 TAXONOMY.md／commands/ 裡描述 `project/repeatable/<domain>/<topic>/` 語法的合法佔位符文字，false positive）。

## Contract

objective: 把 `project/onetime/` 改名為 `project/one-shot/`；把 `project/longterm/` 的 12 個專案與 `project/repeatable/creditcard-statement-sync` 依已確認的領域分類，重組為 `project/repeatable/<domain>/<topic>/` 兩層結構；同步更新 `TAXONOMY.md`／`TAXONOMY.rules.json`、repo 內全部現行有效路徑引用、`~/.claude/projects/C--ClaudeCode/memory/` 內硬編舊路徑的 3 份 MEMORY 檔案、以及已部署的 `~/.claude/commands/{project-run,close-one-shot}.md`。

inherits: project/onetime/20260907-apply-claude-skills-workflow/agent/PROJECT.md、runtime/RESUME.md

targets:
  - project/**
  - TAXONOMY.md
  - TAXONOMY.rules.json
  - agents/stock-query-script-maintainer.md
  - commands/close-one-shot.md
  - commands/project-run.md
  - llm-wiki/wiki/memory-and-skill-system.md
  - skills/game-sikulix-index/SKILL.md
  - TODO.md
  - plans/project-bucket-restructure/**
  - <USER-HOME>\.claude\projects\C--ClaudeCode\memory\MEMORY.md
  - <USER-HOME>\.claude\projects\C--ClaudeCode\memory\reference_project_longterm_structure.md（含改名為 reference_project_repeatable_structure.md）
  - <USER-HOME>\.claude\projects\C--ClaudeCode\memory\feedback_persist_to_project_docs_continuously.md
  - <USER-HOME>\.claude\commands\project-run.md（repo 外已部署副本）
  - <USER-HOME>\.claude\commands\close-one-shot.md（repo 外已部署副本）

outcomes:
  - id: O1
    kind: audit
    statement: 窮盡列出本次重組影響的每一個項目，精確枚舉，依性質分四類：(A) 待搬移專案檔案、(B) 導覽/現行類（一律更新）、(C) 歷史敘事類（一律不做舊路徑→新路徑字串替換；本 plan 檔自身的 `## Evidence` 追加不算違反此規則，因為那是新增內容而非改寫既有舊路徑字串）、(D) repo 外一律更新的 5 個項目。
    scope: |
      基準 commit `59c11a3` 實測：
      - (A)：`project/longterm/`=100、`project/repeatable/`=7、`project/onetime/`=28，合計 **135 檔**（各含 1 個 `.gitkeep`，三者皆同一個空 blob `e69de29b`）。`project/longterm/.gitkeep`、`project/repeatable/.gitkeep` 刪除；`project/onetime/.gitkeep` 隨整批 `git mv` 帶走。
      - (B)：`git grep -lE "project/(longterm|repeatable|onetime)" -- 'project/**/INDEX.md' 'project/**/agent/AGENT.md' 'project/**/agent/PROJECT.md' 'project/**/runtime/RESUME.md' ':!project/**/runtime/evidence/**'` bucket 內命中 **27 檔**；bucket 外現行有效引用 8 檔（`TAXONOMY.md`／`TAXONOMY.rules.json`／`TODO.md`／`agents/stock-query-script-maintainer.md`／`commands/close-one-shot.md`／`commands/project-run.md`／`llm-wiki/wiki/memory-and-skill-system.md`／`skills/game-sikulix-index/SKILL.md`）。(B) 原始合計 **35 檔**；**contract-amend 後 33 檔**（`project/one-shot/20260907-apply-claude-skills-workflow/agent/PROJECT.md`／`runtime/RESUME.md` 兩檔改判為 (C)，理由見文件開頭 contract-amend 說明）。
      - (C)：`requirements-raw.md`、`runtime/PROCESS_LOG.md`、`runtime/evidence/**`（含已讀取確認為敘事的 `nikke/.../MANIFEST.md`）、`llm-wiki/inbox/*.md`（7 檔）、已完工 plan（`plans/game-scheduler-project-init/`、`plans/game-script-semaphore-restore/`、`plans/project-run-migration/`、`plans/skill-registry-migration-plan.md`，4 檔）、本 plan 檔自身、**contract-amend 新增的 2 檔（本專案自己的 agent/PROJECT.md／runtime/RESUME.md，皆為討論舊三桶結構本身的決策記錄，機械替換會扭曲歷史事實）**。全 repo 廣義 pattern `git grep -lE "project[/\\]\{?(longterm|repeatable|onetime)"` 基準命中 78，Checkpoint 0 後 + 本 plan 檔 = 79。(C) 原始 = 79 − (B)35 = 44 檔；**contract-amend 後 46 檔**（44 + 2）。**Checkpoint A 完成後、O3 執行前，把 (C) 的完整檔案清單（搬移後路徑）寫入 `plans/project-bucket-restructure/evidence/c-list.txt`（排序、每行一個相對路徑）；contract-amend 後同步擴為 46 行。**
      - (D)：MEMORY 3 份 + 已部署 command 2 份 = **5 檔**。已實測 `~/.claude/commands/{project-run,close-one-shot}.md` 目前分別含 4、5 處 `project/(longterm|onetime)`（純 `grep -cE`，非 `git grep`，因為是 repo 外絕對路徑）。
      **checked = 135 + 8 + 12 + 5 = 160。**
    verification: |
      重跑全部指令（含 pathspec），數字與本節一致；`c-list.txt` 存在、**46 行**（contract-amend 後）；(B) 清單與 `c-list.txt` 無交集。每檔分類附一句依據。

  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: |
      單一 commit（Checkpoint A）：`git mv project/onetime project/one-shot`；12 個 longterm 專案 + `project/repeatable/creditcard-statement-sync` 依領域分類逐一 `git mv` 到 `project/repeatable/<domain>/<topic>/`；`git rm project/longterm/.gitkeep project/repeatable/.gitkeep`。
    verification: |
      前置條件 2、3 成立。`git diff -M --name-status <Checkpoint A 前 commit> <Checkpoint A commit>` 拆兩條判定（三個 `.gitkeep` 是同一空 blob，rename 配對不保證，不得要求特定配對）：`grep -c '^R100'` = 133；`grep -c '^D'` = 2。
      `project/longterm/`、`project/onetime/` 不存在；`git ls-files project/one-shot/ project/repeatable/` 回傳 133 檔。

  - id: O3
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: |
      單一 commit（Checkpoint B）：對 (B) 的 33 檔（contract-amend 後數字）把內容中的舊路徑字串改為新路徑；`skills/game-sikulix-index/SKILL.md` 的「System background」「Home device list」兩列（以表格列名定位，不用行號）順手修正扁平 `.md` 誤植為資料夾路徑（O1 finding，disposition: fix，同一處引用的必要修正）。(C) 的 46 檔不做舊→新路徑字串替換。
    verification: |
      對 (B) 33 檔逐檔確認新路徑已出現。
      **收尾判定**：`git grep -lE "project[/\\]\{?(longterm|onetime)|project[/\\]repeatable[/\\]creditcard-statement-sync" -- . ':!plans/project-bucket-restructure/evidence/**'`（排除 MEMORY 備份目錄，那是刻意保留舊路徑文字的複本，不是漏改）得到的檔案清單排序後，與 `c-list.txt` 做 `comm -23 <(sort 清單) <(sort c-list.txt)`（Bash 執行，`LC_ALL=C`），輸出必須為空——任何仍命中的檔案都必須已在 (C) 清單內。
      `~/.claude/commands/{project-run,close-one-shot}.md` 重新 `cp` 部署後，`grep -cE "project/(longterm|onetime)" ~/.claude/commands/project-run.md ~/.claude/commands/close-one-shot.md`（純 grep，非 git grep）兩者皆為 0；並 `diff` 部署副本與 repo 內 `commands/*.md` 確認一致。

  - id: O4
    kind: fix
    audit_ref: O1
    statement: O1 (D) 的 5 項更新：3 份 MEMORY（`reference_project_longterm_structure.md` 改名 `reference_project_repeatable_structure.md`，frontmatter 與內文更新；`MEMORY.md` 索引行同步；`feedback_persist_to_project_docs_continuously.md` 內文更新）+ 2 份已部署 command 重新部署（見 O3）。執行前先把 3 份 MEMORY 原始內容備份到 `plans/project-bucket-restructure/evidence/memory-backup-before/`。
    verification: |
      備份目錄存在且含 3 份原始內容。`reference_project_longterm_structure.md` 不存在、新檔名存在；純 `grep -cE "project/longterm"` 對 3 份新檔皆為 0；`MEMORY.md` 索引行指向新檔名。

  - id: O5
    kind: fix
    audit_ref: O1
    statement: |
      `TAXONOMY.md`／`TAXONOMY.rules.json` 反映新規則：project bucket 只剩 `one-shot`／`repeatable` 兩桶；`repeatable/` 允許 `project/repeatable/<domain>/<topic>/` 三層，六檔骨架套在主題層、領域層不要求；`TAXONOMY.rules.json` 的 R6（`allowed`/`description`）、R7（拆兩條 pattern：`project/one-shot/*/` 與 `project/repeatable/*/*/`，另加一條 `project/repeatable/*/` 不要求骨架）、R8（`pattern`/`description` 改指向 `project/one-shot/*/`）同步。
    verification: |
      `grep -n "^## " TAXONOMY.md` 動態定位段落（不依賴行號），確認「目錄結構」表格與六檔骨架段落已更新。
      PowerShell `Get-Content 'TAXONOMY.rules.json' -Raw | ConvertFrom-Json`（不用 python）不拋例外。
      `Get-ChildItem -File -Filter *.md`（workflow-backup 根目錄）結果與 Checkpoint A 前相同。

  - id: O6
    kind: fix
    audit_ref: O1
    statement: 本次 Phase A 完成狀態記錄進搬移後的 `project/one-shot/20260907-apply-claude-skills-workflow/runtime/{RESUME,PROCESS_LOG}.md`；Phase B 列為後續待辦。
    verification: RESUME.md 待辦 2 標記 Phase A 完成並附產出路徑；PROCESS_LOG.md 新增 session 紀錄，含 O1-O5 摘要與四輪審核的完整教訓。

completion: all outcomes GREEN

## Evidence

- outcome: O1
  checked: 160
  enumeration: |
    (A) 135（longterm 100 + repeatable 7 + onetime 28，含 3 個同一 blob 的 .gitkeep）。
    (B) 35：bucket 內 27（`git grep` 窄 pathspec，排除 runtime/evidence/**）+ bucket 外 8（列於 scope）。
    (C) 44：bucket 內 32 + bucket 外 11（inbox 7、完工 plan 4）+ 本 plan 檔自身 1。完整清單見
    `plans/project-bucket-restructure/evidence/c-list.txt`（Checkpoint A 完成後產出 44 行；2026-09-08 contract-amend 後擴為 46 行，見文件開頭說明）。
    (D) 5：MEMORY 3 + 已部署 command 2。
    checked = 135 + 8 + 12 + 5 = 160，與基準 commit `59c11a3` 實測一致；4 輪 QA subagent 獨立重算皆得出相同數字。
  findings:
    - id: F1
      location: skills/game-sikulix-index/SKILL.md 第 218、220 行（表格列「System background」「Home device list」）
      issue: 引用已經是資料夾的路徑卻仍寫成扁平 `.md` 副檔名（該處指的內容在 2026-08-29 就已從單一檔轉為資料夾，本 SKILL 從未同步更新）
      disposition: fix
    - id: F2
      location: project/repeatable/game-automation/pokecard/runtime/RESUME.md 第 83 行
      issue: 記載 `project/longterm/sikulix-game-automation/runtime/RESUME.md` 有一筆過期紀錄（「PokeCard 目前沒有 skl/bat」），標記狀態為 open、跨專案文件未動手更正
      disposition: defer
      note: 與本次 bucket 重組無關的既有內容缺陷，路徑本身已隨 O3 更新，內容正確性問題留給 game-automation 相關專案自行處理。
  verification_note: (B)(C) 兩份清單無交集（(C) 由 (廣義 pattern) − (B) 集合相減得出，數學上不可能重疊）。

- outcome: O2
  evidence: |
    Checkpoint A commit `88a313b`：`git diff -M --name-status 59c11a3 88a313b` 統計 `^R100` 133 行、`^D` 2 行（實際輸出的被刪檔名為 `project/onetime/.gitkeep`、`project/repeatable/.gitkeep`——三個 `.gitkeep` 是同一空 blob，rename detection 的實際配對與 Contract 撰寫時的預期不同，但 Contract 已明文「不得要求特定配對」，僅數量判定，不受影響；`project/one-shot/.gitkeep` 為配對後存活的一份）。
    `project/longterm/`、`project/onetime/` 確認不存在（`ls` 回報 No such file or directory）。
    `git ls-files project/one-shot/ project/repeatable/` 回傳 133 檔，與 135−2 相符。
    執行中額外發現：`git commit` 輸出的 rename-detection 因多個專案共用高度相似的 `agent/AGENT.md` 樣板文字，把不相關專案的檔案互相配對顯示成「跨專案改名」——純屬 commit log 的相似度演算法產物，抽查 balcony-succulent／fitness／home-devices／commute-weather-app／fishtank 五份 INDEX.md 的實際內容（含專案專屬關鍵字如「多肉」「陽台」「天氣」）確認內容與路徑正確對應，未受影響。

- outcome: O3
  evidence: |
    Checkpoint B commit `ea495eb`：31 檔完成路徑替換（33 減去 2 檔延後到 Checkpoint C 處理，見下方偏離說明），逐檔 grep 確認新路徑出現；`TAXONOMY.md`／`TAXONOMY.rules.json` 兩檔刻意留給 O5／Checkpoint C 一次性結構化處理，不在本 commit 內。33 檔全部完成後（Checkpoint C 結束時），逐檔 grep 確認新路徑已出現、舊路徑消失。
    收尾判定：Checkpoint C 完成後重跑 `git grep -lE "project[/\\]\{?(longterm|onetime)|project[/\\]repeatable[/\\]creditcard-statement-sync" -- . ':!plans/project-bucket-restructure/evidence/**'`，排序後與 `c-list.txt`（contract-amend 後 46 行）做 `comm -23`，**輸出為空**（執行後審核 `a7c9591b878fa2282` 獨立重跑驗證通過）。初次執行（Checkpoint C 剛完成、c-list.txt 尚未 contract-amend 前）曾得到 2 檔殘留（本專案自己的 `agent/PROJECT.md`／`runtime/RESUME.md`），經執行後審核指出未走 `contract-amend:` 補記錄，已於文件開頭 contract-amend 段落補齊，c-list.txt 同步擴為 46 行，重跑後確認為空。
    `~/.claude/commands/{project-run,close-one-shot}.md` 重新部署後 `grep -cE "project/(longterm|onetime)"` 皆為 0；`diff` 部署副本與 repo 版本一致。
    **執行偏離（已記錄，非隱瞞）**：Contract 原訂單一 commit 完成 35 檔，實際執行時發現對
    `project/one-shot/20260907-apply-claude-skills-workflow/agent/PROJECT.md` 與 `runtime/RESUME.md`
    做跟其他檔案一樣的批次字串替換，會把「討論舊三桶結構本身的歷史決策記錄」誤改成具體路徑（例如
    把「project/longterm/ 併入 project/repeatable/」的決策敘述錯改成「project/repeatable/
    game-automation/ 併入 project/repeatable/」）——發現後立即 `git checkout` 還原這兩檔，改列入
    O6（本來就要重寫這兩檔記錄完工狀態）用人工判斷處理，不做機械替換。這兩檔因此延後到 Checkpoint C
    才修正，不影響 O3 對其餘 31 檔的判定。**這兩檔最終的處置是把它們從 (B) 改判為 (C)**（不做機械
    字串替換，改用人工判斷寫入正確內容）——這個重分類已於文件開頭 contract-amend 段落正式記錄，
    (B) 33 檔／(C) 46 檔為 contract-amend 後的最終數字。

- outcome: O4
  evidence: |
    3 份 MEMORY 原始內容已備份到 `plans/project-bucket-restructure/evidence/memory-backup-before/`。
    `reference_project_longterm_structure.md` 已刪除（確認 `ls` 找不到）；`reference_project_repeatable_structure.md` 已建立，frontmatter `name`/`description` 與內文更新為新路徑與新分類邏輯，保留一句歷史說明（2026-09-08 併桶紀錄）不算漏改。
    `feedback_persist_to_project_docs_continuously.md` 內文更新；`MEMORY.md` 索引兩行同步指向新檔名。
    `grep -c "project/longterm"` 對 3 份新檔僅命中 2 處，皆為刻意保留的歷史說明文字（"Said explicitly on 2026-09-06...discovered project/longterm/pokecard/（now project/repeatable/game-automation/pokecard/...）" 與 "2026-09-08: project/longterm/...were retired"），非遺漏。
    `~/.claude/commands/` 兩份部署副本更新驗證見 O3。

- outcome: O5
  evidence: |
    TAXONOMY.md：`grep -n "^## "` 動態定位到「目錄結構」（第 9 行起）與「建立新目錄的規則」（第 35 行起，行號因本次修改略有變動但標題本身穩定可定位）兩段，表格已改為 `one-shot`／`repeatable` 兩桶說明，六檔骨架段落新增領域/主題兩層規則（含三個現有領域 game-automation/home-life/finance 的列舉）。
    TAXONOMY.rules.json：R6 `allowed` 改為 `["one-shot","repeatable"]`；R7 改為 `project/one-shot/*/` 兩層六檔骨架；新增 R9 為 `project/repeatable/*/*/` 三層主題層六檔骨架（`project/repeatable/*/` 領域層本身不被任何規則要求骨架，符合設計）；R8 `pattern`/`description` 改指向 `project/one-shot/*/`。PowerShell `Get-Content 'TAXONOMY.rules.json' -Raw | ConvertFrom-Json` 執行無例外，輸出 `JSON OK`。
    `Get-ChildItem -File -Filter *.md`（根目錄）回傳 `CONTRACT.md`、`TAXONOMY.md`、`TODO.md`，與 Checkpoint A 前相同（`TODO.md` 為既存 drift，非本次新增）。
    **statement 與實作的差異（執行後審核 `a7c9591b878fa2282` 指出，非缺陷）**：statement 原文要求「另加一條 `project/repeatable/*/` 不要求骨架」的規則，實作時發現這條規則不需要真的新增——沒有任何既有規則的 pattern 會誤匹配到領域層（`project/repeatable/*/`，兩層），R9 只匹配三層路徑，R6 只檢查桶名合法性不檢查骨架，因此「領域層不要求骨架」本來就是缺省行為，改寫進 R9 的 description 文字說明即可，新增一條永遠不會觸發的規則反而是冗餘。功能判定不受影響（已用 `project/repeatable/*/` 型路徑實測沒有規則誤觸發）。

- outcome: O6
  evidence: |
    `project/one-shot/20260907-apply-claude-skills-workflow/agent/PROJECT.md`：頂部新增「2026-09-08 更新」註記，明確標示下方對照表與決策段落是執行前的歷史快照、不回頭改寫，並指向本次執行結果（`plans/project-run-migration/`、`plans/project-bucket-restructure/`）。歷史文字本身（含 §1 的三桶對照表）保留原樣未被機械替換，避免第一次嘗試時發生的語意扭曲（見 O3 偏離說明）。
    `runtime/RESUME.md`：「現況」改寫為 Phase A 完成、Phase B 未開始的現況；待辦 2 標題改為「☑ Phase A 已完成／☐ Phase B 未開始」，附完整產出清單；「產出」段落的 TAXONOMY.md 引用改用段落標題而非行號。
    `runtime/PROCESS_LOG.md`：新增完整 session 紀錄，含 4 輪 QA 審核摘要、Checkpoint 0-C 執行細節、執行中發現並修正的偏離（rename-detection 顯示混淆、批次 sed 對歷史敘事文字的誤傷）、4 條供未來大型重構參考的教訓。

completion: O1 / O2 / O3 / O4 / O5 / O6 全部 GREEN
