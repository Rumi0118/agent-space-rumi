# PROCESS LOG — 逐 session 紀錄

> append-only。新紀錄加在**最下面**，照時間順序讀。

---

## 2026-09-07 · session `claudecode-a3` · 建立專案骨架 + 資訊蒐集 + 待辦拆分

**使用者要求**：建立 `project/onetime` 底下的新專案，目的是把 `R:\claude-skills` 的運作模式套用到 workflow-backup；先蒐集資訊，把任務拆成獨立待辦存進專案，優先套用「`02-project` 運作模式 + `project-run.md`」這一項。

**做了什麼**

1. 讀 `TAXONOMY.md`、`CONTRACT.md`、`llm-wiki/wiki/index.md` 確認 workflow-backup 現有規範與知識庫現況。
2. 用 PowerShell 遞迴列出 `R:\claude-skills`（排除 `.git/`）全部檔案，抓出頂層目錄結構（`00-SNQ-wiki-Rumi` ~ `08-archive`）。
3. 讀 `R:\claude-skills` 的 `README.md`、`CLAUDE.md`、`01-intro/README.md`、`02-project/README.md`、`04-commands/project-run.md`、`04-commands/close-one-shot.md`、`04-commands/skill-ingest.md`、`04-commands/skill-promote.md`、`03-skills/behaviors/wiki-ingest/`（列目錄，未逐檔讀取內容細節）。
4. 比對 workflow-backup 對應物：`commands/skill-ingest.md`、`commands/skill-promote.md`（已存在且格式一致）、`llm-wiki/.claude/CLAUDE.md`（wiki-ingest 等效但無獨立 SKILL 包裝）、`project/onetime/` 既有專案（讀 `20260826-game-scheduler-semaphore-design` 作為六檔骨架格式範本）。
5. 建立本專案六檔骨架：`INDEX.md`、`requirements-raw.md`、`agent/AGENT.md`、`agent/PROJECT.md`（含 4 項差異的詳細對照表）、`runtime/RESUME.md`（含 4 個獨立待辦項，待辦 1 標記優先）、本檔。

**關鍵發現**

- workflow-backup 的 `TAXONOMY.md`/`CONTRACT.md`/`CLAUDE.md` 三份規範文字已經明顯脫胎自 `R:\claude-skills` 同名檔案（`CLAUDE.md` 開頭三行幾乎逐字對應）——這不是從零開始的移植，是接續過去已做的一半。
- `skill-ingest`/`skill-promote` 已經移植到位，指令文字格式一致；使用者項目 4 真正待辦是**核對細節**（registry.yaml 結構）+ **決定 wiki-ingest 要不要也包成正式 skill 資產**，不是從零建立。
- workflow-backup **完全沒有** `project-run` / `close-one-shot` 等效指令——這是使用者要求優先套用的項目 3 的具體缺口。
- R 的 `01-intro` 是多人團隊倉庫的新機器 bootstrap 序列，workflow-backup 是單人多機，既有 `claude-backup` + `update-from-NAS` 兩個 skill 可能已涵蓋大半，但缺「驗收」步驟（對應 R 的 hook-check / skill-ref-check）需要進一步確認，未在本次 session 內盤點。

**沒有做的事**

- 未實際移植/建立 `commands/project-run.md`（待辦 1，留待下次 session 依 CONTRACT.md 開 `plans/` 執行）。
- 未逐檔讀取 `03-skills/behaviors/wiki-ingest/` 的 `SKILL.md`/`schema.md` 內容細節，只確認了檔案存在與資料夾結構。
- 未核對 `skills/_registry/registry.yaml` 實際欄位是否與指令描述一致（待辦 4 範圍）。
- 未對 `TAXONOMY.md` 做任何修改。

---

## 2026-09-07（同日第二輪）· session `claudecode-a3` · 取得裁示決定

**背景**：回報資訊蒐集結果後，列出 3 個開放問題請使用者裁示；使用者主動額外提出第 4 個決定（bucket 併桶）。因為「頂層目錄改名」「bucket 併桶」牽動全 repo 路徑引用、且觀測到有其他 session 正在 `project/longterm/nikke/` 即時工作（commit `93f2a85`），先用 `AskUserQuestion` 確認兩個關鍵分岔點，避免猜錯方向。

**使用者裁示（逐字採用）**：
> 資料夾希望導入1- 這種開頭方便排序辨認
> memory 排除希望照搬
> onetime一樣做法
> 另外project 分資料夾的方式也要跟進

**AskUserQuestion 確認結果**：
1. project bucket 併桶方式 → 「併成兩桶（跟 R 一致）」（`longterm` 併入 `repeatable`，不是只改名不搬內容）
2. 頂層目錄改名執行時機 → 「先記錄決定，之後用 Contract 正式跑」（不在本次 session 內對 repo 執行改名）

**做了什麼**

1. 更新 `agent/PROJECT.md`：把「1. 資料夾的命名」「3. 02-project 運作模式」兩節的開放問題改寫成已裁示的決定，並記錄執行時機（等待辦 1 完成、走 Contract）與撞車風險（`project/longterm/nikke/` 有其他 session 活動）。
2. 更新 `runtime/RESUME.md`：待辦 1 加上「MEMORY 排除規則照搬」「新增 close-one-shot.md + (done) 標記」的明確產出；待辦 2 從「盤點決策」改寫成「執行遷移」（列出 12 個 `project/longterm/` 底下待搬子專案清單、編號方案待設計、要求 audit 型窮舉引用檢查），並註明依賴待辦 1、以及與其他 session 的撞車風險。
3. 未執行任何實際搬移／改名／`TAXONOMY.md` 修改——本輪僅記錄決定。

**沒有做的事**

- 未設計實際的頂層目錄編號方案（待辦 2 執行時才做）。
- 未搬移任何 `project/longterm/` 子專案。
- 未修改 `TAXONOMY.md`／`TAXONOMY.rules.json`。
- 未建立 `commands/project-run.md`／`commands/close-one-shot.md`（待辦 1 本身）。

---

## 2026-09-07（同日第三輪）· session `claudecode-a3` · 執行待辦 1

**使用者要求**：「先跑待辦1，把 project-run.md 移植出來」。

**做了什麼**

1. 開 `plans/project-run-migration/project-run-migration.md`，先寫 Contract（O1-O4）再動 targets，遵循 CONTRACT.md 規則。
2. 讀 `TAXONOMY.rules.json`、`CONTRACT.rules.json` 確認機器可讀規則現有結構；讀既有 `plans/repo-freshness-attribution/` 作為 Contract 格式範本。
3. 新增 `commands/project-run.md`：改寫自 `R:\claude-skills\04-commands\project-run.md`。路徑代換（`07-plans/` → `plans/`、`02-project/one-shot/` → `project/onetime/`）；步驟 0.5 任務分桶邏輯改寫為 workflow-backup 的三桶（onetime／repeatable／longterm，R 只有兩桶）；步驟 0.6 MEMORY 排除規則依使用者裁示**照搬**，僅路徑代換；章節引用（三條完成規則、Contract 區塊格式、I-1）逐一核對與 `CONTRACT.md` 實際標題相符，不沿用 R 版 §A-§I 字母編號。
4. 新增 `commands/close-one-shot.md`：改寫自 R 版 `close-one-shot.md`，收尾流程改為 `project/onetime/` 路徑；範例專案名稱刻意選用已結案的 `20260826-game-scheduler-semaphore-design`，避免用本專案自己的資料夾名稱（含 `claude-skills` 子字串）誤觸「不得殘留 R 專屬字串」的驗證。
5. 修改 `TAXONOMY.md`（第 55-56 行）：onetime 完工規則從「僅在 RESUME.md 文字註記」改為「資料夾改名 `(done)YYYYMMDD-` 前綴」，並區分建立日期前綴與完工確認日期前綴。同步在 `TAXONOMY.rules.json` 新增 R8 規則，驗證 JSON 合法性通過。
6. 逐項核對 Contract O1-O4 verification：對兩份新指令檔 grep `claude-skills|02-project|03-skills|07-plans|04-commands` 確認 0 命中；逐句核對 MEMORY 排除規則語意未放寬；逐一核對章節引用字面與 `CONTRACT.md` 標題相符；`Get-ChildItem` 確認未新增根目錄第三份規範檔（既有 `TODO.md` 為本次之前已存在的狀態，非本次新增，不在本 Contract 範圍內）。
7. 填 `plans/project-run-migration/project-run-migration.md` 的 Evidence 段落，O1-O4 全部 GREEN。
8. 更新本專案 `runtime/RESUME.md`：待辦 1 標記已完成並附產出連結；「現況」段落更新為待辦 2 依賴已解除。

**關鍵發現**

- R 的 project-run.md 步驟 0.5 只分兩桶（one-shot／repeatable），workflow-backup 是三桶（onetime／repeatable／longterm）——這段不能只做路徑代換，必須依 `TAXONOMY.md` 的三桶定義重寫分類邏輯，是本次移植中唯一需要「改寫語意」而非「代換路徑」的部分。
- R 版 close-one-shot.md 引用「CONTRACT.md（root級）§E 三條完成規則」，workflow-backup 的 `CONTRACT.md` 沒有 §A-§I 字母編號，只有純標題「三條完成規則」——若照搬字母編號會變成指向不存在的章節，已修正為直接用標題文字引用。
- 自我驗證時踩到一個小陷阱：close-one-shot.md 原本用本專案自己的資料夾名稱 `20260907-apply-claude-skills-workflow` 當範例，該字串巧合包含 `claude-skills` 子字串，被自己的 O2(d) 驗證規則（禁止殘留 R 專屬字串）命中——改用既有已結案專案名稱 `20260826-game-scheduler-semaphore-design` 當範例後解決，順帶讓範例更貼近「已結案專案」的情境。

**沒有做的事**

- 待辦 2（bucket 併桶、頂層目錄改名）未執行——依 Contract 範圍排除聲明，本次刻意不動。
- 未把新指令 `/project-run`／`/close-one-shot` 實際跑一次驗證其可用性（例如拿一個假任務跑一輪 QA subagent 審核）——本次只驗證檔案內容正確，未做端到端行為測試。留意：下次執行待辦 2 時若 `/project-run` 用起來有實際問題，屬於待補的回歸發現，不是本次遺漏。
- `TODO.md` 是根目錄下第三份 `.md` 但不在 `TAXONOMY.md` R4 的 allowed 清單——本次確認這不是本 Contract 造成的新違規（本次未新增任何根目錄檔案），但屬於既有、本次觀測到但未處理的既存 drift，記錄於此供之後決定是否需要另開 Contract 處理。

---

## 2026-09-08 · session `claudecode-a3` · 修正待辦 1 的部署缺口（使用者發現）

**背景**：前一輪（2026-09-07）回報待辦 1 完成、待辦 2 依賴已解除。使用者本輪直接指出：「待辦一還沒完成阿，沒有 /project-run 可以用啊」。

**Cause**：Contract O1/O2 的 verification 只核對 repo 內 `commands/project-run.md`／`commands/close-one-shot.md` **檔案存在**，沒有核對「已部署到 `~/.claude/commands/`」——R 版 README「匯入方式」一節明確區分 repo（source of truth）與 `~/.claude/commands/`（runtime 位置）兩者分開，執行時漏了部署這一步，且 Contract 的 verification 設計本身就沒涵蓋這一項，不是執行時單純忘記做完已規劃的檢查。

**驗證缺口如何被發現**：`ls ~/.claude/commands/` 確認只有既有的 `skill-ingest.md`／`skill-promote.md`，沒有 `project-run.md`／`close-one-shot.md`——證實使用者的說法完全正確。

**Impact**：待辦 1 的「完成」宣告與待辦 2「依賴已解除」的判斷皆基於錯誤前提，兩者都需要更正；使用者若照原回報去用 `/project-run` 會直接失敗。

**Fix（已執行）**：
1. `cp commands/project-run.md ~/.claude/commands/project-run.md`
2. `cp commands/close-one-shot.md ~/.claude/commands/close-one-shot.md`
3. 部署後系統回報的可用 skill/command 清單中確實出現 `project-run`、`close-one-shot`，證實可被實際呼叫。
4. `plans/project-run-migration/project-run-migration.md` 走 `contract-amend:`（Evidence 已存在，依 CONTRACT.md I-1-5 規則不能無標記修改 Contract）：O1 新增 verification (e)、O2 新增 verification (e)，皆為「已部署到 `~/.claude/commands/` 且可被實際呼叫」；原有 (a)-(d) 未縮小、statement 未變，只新增更嚴格的檢查項。同步補上 O1(e)／O2(e) 的 Evidence。
5. 本專案 `runtime/RESUME.md` 新增「2026-09-08 修正」區塊，明載錯誤前提、發現經過、修正內容與教訓記錄，不刪除原本錯誤的宣稱（保留可追溯）。

**教訓（已寫入 RESUME.md 供未來待辦參考）**：任何「移植/新增 command 或 skill」類的 outcome，verification 必須同時涵蓋「repo 內原始檔正確」與「已部署到 `~/.claude/` 對應目錄且系統實際認得」兩層，不能只驗證前者就宣稱完成。這條教訓對待辦 4（wiki-ingest 若決定包成正式 skill 資產）同樣適用，屆時執行需記得套用。

**沒有做的事**：
- 未對 `commands/skill-ingest.md`／`commands/skill-promote.md`（既有、非本次待辦 1 產出）重新核對部署狀態——已用 `ls` 確認兩者原本就存在於 `~/.claude/commands/`，屬於之前既已正確部署，非本次範圍。
- 未實際跑一次 `/project-run <假任務>` 做端到端行為測試——本輪只驗證「命令可被系統辨識並列出」，未驗證命令內部流程執行起來是否符合預期。這仍是待辦 2 執行時才會發生的第一次真實使用，留意屆時若有行為問題，屬新發現。

---

## 2026-09-08（同日第四輪）· session `claudecode-a3` · 待辦 2 Phase A：project bucket 重組（project-run 首次實戰）

**使用者要求**：先做「領域分類盤點」（`R:\claude-skills\02-project\repeatable` 的領域/主題兩層邏輯，依本地端專案性質分組，不套 R 的領域名稱），確認後直接開跑，用 `/project-run` 走 Contract-QA 流程。

**領域分類過程**：逐一讀 12 個 `project/longterm/` 專案 + 1 個 `project/repeatable/creditcard-statement-sync` 的 INDEX.md，提案 3 領域（`game-automation` 6 個、`home-life` 4 個、`finance` 3 個，共 13 個對上全部專案數），逐項附一句依據，列成完整清單請使用者核對。使用者兩輪回覆（「大致符合但要調整」→「先給列表我再說」）後確認「這樣的分類沒有問題」。六檔骨架套哪一層也先問過使用者：確認套在主題層，領域層純容器。

**執行前發現工作區有阻塞**：`git status` 顯示 `project/longterm/game-scheduler`／`gf2`／`project/repeatable/creditcard-statement-sync` 等 8 個待搬移檔案有其他 session 的未提交 WIP。使用者確認已請其他對話視窗 commit；重查後 game-scheduler/gf2/nikke/pokecard 已乾淨，但 `creditcard-statement-sync` 仍有 6 天未提交的真實工作（累積到 2026-09-02，使用者確認該視窗已關閉數天）——查證後判定是舊工作重新被其他行程觸碰 mtime 而非新編輯，經使用者同意後 commit（`2a19f84`，刻意排除含個資的 `_staging/` 暫存檔），連同本 session 自己欠的 `project-run-migration` 修正一併 commit（`59c11a3`）。

**Contract 起草與 4 輪 QA 審核**（`plans/project-bucket-restructure/`）：
- 第 1 輪（`a2d80b40`）：不核准，8 項缺陷（檔案數字錯誤、O1 scope 非精確枚舉、bucket 內 27 個導覽性質活引用漏在範圍外、MEMORY 3 檔硬編舊路徑完全漏在 targets 外、O2/O3 驗證時間點打架、O4 漏 TAXONOMY.rules.json 的 R8、O5 缺 kind/audit_ref 且路徑自相矛盾）。
- 第 2 輪（`ad28d872`）：不核准，3 個 Blocker（「收尾單一判定=43」算術本身不成立，`-n` 算行數非檔數且集合關係算錯，正確是 40；Contract 檔自己 commit 後會變成新的一筆卻沒有分類位置；工作區當時仍髒）+ 5 項中低度問題。
- 第 3 輪（`adc2cb6f`）：不核准，**全部靠實際跑指令查出來**：collar pattern 沒有 brace/反斜線形式，漏抓 `llm-wiki/wiki/memory-and-skill-system.md` 唯一用 `project/{longterm,repeatable,onetime}/` 寫法的一行；`~/.claude/commands/` 的內容檢查兩處都跑不動（`git grep` 對 repo 外絕對路徑 `fatal: outside repository`；另一條漏打 `-E`）；三個 `.gitkeep` 是同一空 blob，git rename 配對不保證特定配對；O5 的 JSON 驗證用 `python`，本機是 Store stub 會 `exit 49` 且無輸出（已知地雷，`finance-verify-twse-data` skill 也記過同款問題，這次自己又踩了一次，說明「已知地雷」不會自動被想起，寫進 Contract 之前仍要重新實測）。
- 第 4 輪（`a309792a`）：**核准**。全部指令逐條重新實測通過；額外提醒 `git mv` 前要先 `mkdir -p` 目標領域目錄（沒建立會 `fatal: renaming ... failed`），以及 O1 的 audit 理論上可以在 Checkpoint A 之前先產出 pre-move 版清單（不強制，記錄供參考）。

**執行（Checkpoint 0/A/B/C）**：
1. Checkpoint 0：Contract-only 版本先 commit（`0f221a9`），依 I-1-1 規則早於任何 targets 改動。
2. Checkpoint A：`mkdir -p` 三個領域目錄 → 14 個 `git mv`（onetime 整桶改名 + 13 個專案分類搬移）→ 刪 2 個 `.gitkeep` → 驗證 133 筆 R100 + 2 筆 D → commit（`88a313b`）。**驗證環節額外發現**：`git commit` 的 rename-detection 顯示會把內容高度相似的檔案（例如多個專案共用同一份 `agent/AGENT.md` 樣板文字）互相配對顯示成「跨專案改名」，是純 display 層的相似度演算法，不影響實際 `git mv` 結果——抽查多個 INDEX.md 的實際內容（含「多肉」「陽台」「天氣」等關鍵字）確認沒有真的搬錯，只是 log 好看起來嚇人。
3. Checkpoint B：以 O1 的規則重新枚舉 (B)/(C) 兩份清單（不沿用審核時的舊清單，因為 Checkpoint A 移動了路徑、且期間又有新 commit 進來讓廣義 pattern 從 78 變 79），產出 `c-list.txt`（44 檔）；對 (B) 檔案逐一 sed／Edit 修正路徑。**執行中踩到一個新坑**：對本專案自己的 `agent/PROJECT.md`／`runtime/RESUME.md` 用跟其他檔案一樣的批次 sed（`s#project/longterm/#project/repeatable/game-automation/#g`）處理，結果把「這兩份檔案在討論『project/longterm/ 這個桶概念本身該併入哪裡』的決策記錄」也錯誤代換成具體的 `game-automation` 路徑，變成語意錯誤的句子（例如把「project bucket 併成兩桶：project/longterm/ 併入 project/repeatable/」錯改成「project/repeatable/game-automation/ 併入 project/repeatable/」）。發現後立刻 `git checkout` 還原這兩檔，改留給 Checkpoint C 的 O6 手動處理。31 檔（33 減這兩檔，`TAXONOMY.md`／`TAXONOMY.rules.json` 也留給 Checkpoint C）完成路徑替換 → commit（`ea495eb`）。
4. Checkpoint C：O4（MEMORY 3 檔，先備份到 `evidence/memory-backup-before/` 再改——`reference_project_longterm_structure.md` 改名 `reference_project_repeatable_structure.md`，`feedback_persist_to_project_docs_continuously.md` 內文更新，`MEMORY.md` 索引行同步；歷史敘事段落故意保留舊路徑字面）+ O5（`TAXONOMY.md` 兩桶說明改寫、`TAXONOMY.rules.json` R6/R7 拆分/R8 改指向/新增 R9，JSON 用 PowerShell `ConvertFrom-Json` 驗證，不用 `python`）+ O6（本檔與 `agent/PROJECT.md`：加註記標明歷史快照性質、更新現況與待辦狀態，不機械替換歷史敘事段落的路徑字面）。

**關鍵教訓（供未來大型重構任務參考）**：
1. **QA 審核循環真的有效**——4 輪抓出的問題一輪比一輪細（從「數字錯」到「算法本身不成立」到「指令實際跑不動」），如果沒有審核直接執行，Checkpoint A/B 很可能已經留下靜默失敗的驗證漏洞。
2. **「已知地雷」不會自動被想起**——python stub 這件事本來已經在別的 skill 記過，這次寫 Contract 時還是先用了 python，靠審核 subagent 實際跑一次才抓到。教訓是：**寫進 Contract 的每一條指令，落筆前都要自己先跑一次**，不能只憑「這應該可以」的推理。
3. **批次字串替換對「討論結構本身」的歷史敘事文字是危險的**——同一份文件裡，「這個路徑指向哪裡」（該替換）跟「我們決定要把這個桶併到那個桶」（不該替換，是決策記錄）表面上都含著同一個字串，機械 sed 分不出差異，需要人工判斷內容性質。這次靠自己 review 抓到並修正，但如果是更大量的檔案，這類遺漏可能不會被立刻發現。
4. **git 的 rename-detection display 不等於實際搬移結果**——內容高度相似的檔案會在 `git commit` 輸出裡顯示成令人困惑的跨檔案配對，這是純顯示層演算法，實際搬移是否正確要靠讀取檔案內容驗證，不能只看 commit 訊息的 rename 配對。

**沒有做的事**：
- Phase B（頂層目錄數字前綴改名）完全未開始，已在 RESUME.md 明確列為獨立待辦。
- 未對 `desktop-tools/`、`process-logs/`（documented但不存在）等既有 drift 做任何處理——不在本次 Contract 範圍內，之前已記錄在案。
- MEMORY 備份（`evidence/memory-backup-before/`）只是單次快照，沒有做自動化的定期備份機制——這是本次任務的臨時復原手段，不是長期方案。

---

## 2026-09-08（同日第五輪）· session `claudecode-a3` · 執行後審核 + 1 個 Blocker 修正

依 `commands/project-run.md` 步驟 4，Checkpoint C 完成後把整個執行結果（不是計畫本身）交給另一個 QA subagent 做執行後審核（`a7c9591b878fa2282`）。

**審核結果**：O1/O2/O4/O5/O6 全部逐條實測通過（重新獨立跑過所有 Contract 裡的指令，數字與 Evidence 完全一致）。抓到 1 個 Blocker：Checkpoint C 執行 O6 時，把本專案自己的 `agent/PROJECT.md`／`runtime/RESUME.md` 從 (B) 改判為 (C)（這個判斷本身審核確認正確——那兩檔的舊路徑提及是決策記錄不是導覽指標），但**沒有依 CONTRACT.md 規則 7 走 `contract-amend:` 正式記錄這個重分類**，導致 O3 的收尾判定（`comm -23` 對 `c-list.txt`）在 Checkpoint C 之後的實際狀態上，字面上還有 2 檔沒被涵蓋，判定不成立。另抓到 4 項 Low/Medium 級文字錯誤（PROCESS_LOG 與 Evidence 對「收尾判定是否通過」的敘述互相矛盾；O2 Evidence 寫錯被刪 `.gitkeep` 的實際檔名；O3 Evidence 把 Checkpoint C 才完成的 2 檔也算進 Checkpoint B 的 commit 歸屬；O5 statement 承諾新增一條規則但實作時判斷不需要，未同步說明）。

**修正**：
1. `plans/project-bucket-restructure/project-bucket-restructure.md` 走 `contract-amend:`：文件開頭新增 contract-amend 說明段落；O1 的 (B)/(C) 數字更正為 33／46；`c-list.txt` 從 44 行擴為 46 行（加入那兩個檔案）；重跑收尾判定（`comm -23`）確認**輸出為空**，O3 真正 GREEN。
2. 一併修正 4 項文字錯誤（Evidence 的 gitkeep 檔名、commit 歸屬敘述、O5 的規則差異說明、PROCESS_LOG 的矛盾敘述）。

**教訓（第 5 條，接續前一輪的 4 條）**：**執行中臨時調整 Contract 範圍的判斷即使是對的，也必須立刻走 `contract-amend:` 補記錄，不能想著「反正判斷是對的，事後再說」**——這次的判斷內容從頭到尾沒有錯，錯的是「先斬後奏」的流程本身，而這正是 CONTRACT.md 規則 7 存在的理由：讓判斷有痕跡可查、讓 verification 的字面判定跟實際狀態同步，不依賴審核者「相信」執行者的臨場判斷是對的。

**沒有做的事**：
- 未重新跑第五輪完整審核（執行後審核已核准前 5/6，本輪只是針對 1 個 Blocker 的收斂修正，修正内容單純且可獨立驗證——`comm -23` 輸出為空即為判定依據，未額外再花一輪 subagent 審核這個小範圍修正）。

---

## 2026-09-08（同日第六輪）· session `claudecode-a3` · 待辦 2 Phase B 盤點，暫停等待使用者指示

**使用者要求**：延續 Phase A 的方法論繼續執行待辦 2 Phase B（頂層 11 個目錄數字前綴改名）。

**做了什麼**：
1. 確認 Phase A 全部 commit、工作區乾淨（除已知不相干的 `_staging/`、`pokecard-backtitle-loop-fix/`）。
2. 提案編號方案（對齊 R 的 8 桶直接沿用同編號，R 沒有的 `knowledge/`／`settings/`／`desktop-tools/` 延伸新編號），送 `AskUserQuestion` 確認。使用者裁示：**09/10/11 與 `process-logs/` 這次都不處理**，「先把其他做完再跟我討論這幾項的內容怎麼分配」——範圍縮小為 8 桶（`llm-wiki`／`project`／`skills`／`commands`／`agents`／`work-script`／`plans`／`archive`）。
3. 盤點 8 桶精確檔案數（合計 1795 檔待搬移）、內容引用掃描（anchored pattern，廣義命中 392 檔）。**盤點過程中犯了一個小錯**：用硬編的已結案 plan 清單排除歷史敘事類檔案，漏掉 4 個（`pokecard-backtitle-loop-fix`／`repo-freshness-attribution`／`repo-freshness-hooks`／原本清單裡打字漏掉的 `skill-registry-migration-plan`），改用動態偵測（`grep "^## Evidence"` 存在與否）重跑才抓回正確的 7 個，候選數從錯誤的 289 修正為正確的 286。**這個錯誤本身就是規模風險的證據**：Phase A 的 35 檔候選靠人工列舉沒出過這類錯，Phase B 的 286 檔規模一開始就讓同樣的人工列舉方式出錯，代表接下來正式寫 Contract 時，所有清單類 verification 都必須用可重跑的動態指令，不能用寫死的檔名列表。
4. 額外發現 repo 外有 9 個檔案（4 份 MEMORY + 5 份 `~/.claude/commands/` 部署副本，含 Phase A 沒動過的 `skill-ingest.md`／`skill-promote.md`／`update-from-NAS.md`）也引用這 8 個桶名，記錄下來供未來 Contract 的 (D) 分類使用，避免重犯 Phase A 「repo 內容對但 repo 外沒同步」的教訓。
5. 提案分批執行：8 桶依內容修改量由小到大排序（archive→agents→commands→plans→llm-wiki→project→work-script→skills），前 4 小桶建議合併成一個 Contract 先驗證方法論在新規模下依然可靠，後 4 桶各自獨立開 Contract。**這個提案還沒有得到使用者最終確認**。
6. 使用者指示暫停：「先把狀態完整記錄回專案，因為要改動 asset 我需要先 import 內容，存好等我指示」——本輪即是把上述盤點結果完整寫入 `runtime/RESUME.md`「Phase B 現況快照」小節，不做任何實際檔案異動。

**教訓**：**規模跳躍會讓原本可靠的人工方法失效**——Phase A 的手動枚舉在 35 檔規模下沒出錯，換到 286 檔規模第一次嘗試就漏了 4 個。往後任何「列舉已知例外清單」的步驟，規模超過幾十筆時應優先設計成動態偵測指令（例如 `grep` 某個結構性特徵，而不是列舉具體檔名），讓清單本身可以重跑驗證，不依賴人工記得列全。

**沒有做的事**：
- 未實際開始 Phase B 的任何一個 Contract（連分批提案都還沒得到使用者最終確認）。
- 未對「09/10/11 與 process-logs 怎麼分配」做任何盤點——使用者明確要求這次不處理，留待 Phase B 8 桶做完後再討論。
- 未 push 任何 commit（Phase A 全部 5 筆 + 這次記錄的 1 筆都還在本機）。
