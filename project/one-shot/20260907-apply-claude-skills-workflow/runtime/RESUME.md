# RESUME — 最權威進度／下一步

**最後更新**：2026-09-08 ｜ session `claudecode-a3` 完成待辦 2 Phase A；Phase B 盤點完成、**暫停等待使用者指示**

---

## 現況

待辦 1 已完成（`plans/project-run-migration/`，O1-O4 全 GREEN，含部署缺口修正）。**待辦 2 Phase A 已完成**（`plans/project-bucket-restructure/`，O1-O6 全 GREEN，4 輪 QA 審核 + 執行後審核 + 1 個 contract-amend 收斂）：`project/onetime/` → `project/one-shot/`；`project/longterm/` 12 個專案 + 原 `project/repeatable/creditcard-statement-sync` 依領域分類重組為 `project/repeatable/{game-automation,home-life,finance}/<topic>/`。**本專案自己也已搬到現在的路徑**（`project/one-shot/20260907-apply-claude-skills-workflow/`）。全部改動已 commit（`0f221a9`→`88a313b`→`ea495eb`→`ad1364e`→`9cf3f49`），**尚未 push**。

**待辦 2 Phase B（頂層 11 個目錄數字前綴改名）：盤點與編號方案已確認，執行本身暫停，等待使用者指示**——見下方「Phase B 現況快照」。使用者原話（2026-09-08）：「先把狀態完整記錄回專案，因為要改動 asset 我需要先 import 內容，存好等我指示」，即：使用者要先做某個 asset import 動作，之後才會下指示繼續執行；本檔這次更新只是把盤點結果存好，**沒有任何檔案異動**（`git status` 確認乾淨）。

待辦 3、4 與待辦 2 Phase B 彼此獨立，可任意順序執行、可分開的 session 各自接手。

`/project-run`、`/close-one-shot` 已用於 Phase A 的完整執行（Contract 起草 → 4 輪 QA 審核 → Checkpoint 0/A/B/C 分段執行 → 收尾），證明流程本身可用；執行細節與 4 輪審核踩到的坑，見 `plans/project-bucket-restructure/project-bucket-restructure.md` 與本檔下方 PROCESS_LOG。

### 2026-09-08 修正：待辦 1 曾誤報完成

2026-09-07 完成待辦 1 執行後，session 誤把「repo 內 `commands/project-run.md` 檔案存在」等同於「`/project-run` 可用」回報給使用者，並據此宣稱待辦 2 的依賴已解除。**兩者都是錯的**：repo 的 `commands/` 只是原始檔位置，`~/.claude/commands/` 才是 Claude Code 實際讀取 slash command 的地方（見 R 版 README「匯入方式」一節），當時漏了這個部署步驟。

使用者 2026-09-08 實測「沒有 `/project-run` 可以用」，才發現這個缺口。已修正：
- `cp commands/project-run.md ~/.claude/commands/project-run.md`
- `cp commands/close-one-shot.md ~/.claude/commands/close-one-shot.md`
- Contract 走 `contract-amend:` 補上 O1(e)/O2(e) 驗證項（部署到 `~/.claude/commands/` 且可被實際呼叫），避免同一類「檔案存在≠可用」的驗證缺口再次發生在其他待辦。

**教訓記錄**：往後任何「移植/新增 command 或 skill」類的 outcome，verification 除了確認 repo 內原始檔正確，**必須額外核對是否已部署到 `~/.claude/` 對應目錄且系統實際認得**（可用 Skill/command 清單核對），不能只憑 repo 內檔案存在就宣稱完成。

## 待辦清單

每一項執行時，依 root `CONTRACT.md` 在 `plans/<name>/` 開 Contract（不得只憑下面的描述直接動手），完成後在本檔記錄結果並勾選。

### ☑ 待辦 1（優先）：移植 project-run 方法論 —— 已完成 2026-09-07

執行紀錄：`plans/project-run-migration/project-run-migration.md`（O1-O4 全部 GREEN，見該檔 Evidence 段落）。

產出：
- [commands/project-run.md](../../../../commands/project-run.md)（+ 已部署 `~/.claude/commands/project-run.md`，2026-09-08 補）
- [commands/close-one-shot.md](../../../../commands/close-one-shot.md)（+ 已部署 `~/.claude/commands/close-one-shot.md`，2026-09-08 補）
- `TAXONOMY.md`「建立新目錄的規則」段落：onetime（現 one-shot）完工改為資料夾改名 `(done)YYYYMMDD-` 前綴（取代原本只在 RESUME.md 文字註記的做法；行號已於待辦 2 Phase A 變動，用段落標題定位不用行號）
- `TAXONOMY.rules.json`：新增 R8 規則，機器可讀版同步

以下為原始待辦描述（保留供追溯，內容已執行完成）：

**對應使用者項目 3**。**2026-09-07 使用者已裁示以下決定，執行時直接照辦，不再是開放問題**：

- 步驟 0.6「過程記錄不得寫進 MEMORY，一律寫回專案/plans 檔案」**照搬**，不因單人多機用同一份 MEMORY 而放寬。
- 收尾採用 R 的 `(done)YYYYMMDD-` 資料夾改名做法（不是只在 RESUME.md 文字註記）——一併新增 `close-one-shot.md`（bucket 改名見待辦 2，統一用 `one-shot` 命名）。

- 範圍：在 `workflow-backup/commands/` 新增 `project-run.md`，改寫自 `R:\claude-skills\04-commands\project-run.md`，路徑引用換成 workflow-backup 對應物（`07-plans/` → `plans/`、`02-project/one-shot/` → `project/one-shot/`，bucket 改名依待辦 2）；同時新增 `close-one-shot.md`（改寫自 R 的 `close-one-shot.md`）。
- 這個決定會牽動 `TAXONOMY.md`（onetime 完工規則從「RESUME.md 文字註記」改成「資料夾改名 `(done)` 前綴」）——依 `TAXONOMY.md` 61-66 行「修改此檔案的流程」跑 `taxonomy:` commit，且要同步 `TAXONOMY.rules.json`。
- 產出：`commands/project-run.md` + `commands/close-one-shot.md` + `TAXONOMY.md`／`TAXONOMY.rules.json` 的對應修改。
- 為什麼優先：後續 3 項待辦都要用這個指令定義的「Contract 起草 → QA subagent 審核 → 執行 → QA 執行後審核」流程來跑。

### ☑ 待辦 2 Phase A：project bucket 重組 —— 已完成 2026-09-08 ／ ☐ Phase B：頂層目錄數字前綴 —— 未開始

**對應使用者項目 1**。原始待辦描述分兩個 Phase 執行（執行時發現規模差異過大，Phase A 執行中拆分，見下方 PROCESS_LOG）。

**Phase A 執行紀錄**：`plans/project-bucket-restructure/project-bucket-restructure.md`（O1-O6 全部 GREEN，4 輪 QA 審核 `a2d80b40`→`ad28d872`→`adc2cb6f`→`a309792a` 核准，見該檔 Evidence 段落）。

Phase A 產出：
- `project/onetime/` → `project/one-shot/`（整桶改名，5 個既有專案含本專案自己隨之搬移）
- `project/longterm/` 12 個專案 + 原 `project/repeatable/creditcard-statement-sync` → `project/repeatable/{game-automation,home-life,finance}/<topic>/`（領域分類見下方原始決策）
- 133 筆 R100 + 2 筆 `.gitkeep` 刪除（純搬移）+ 33 檔內容路徑更新 + 3 份 MEMORY 檔案更新（含改名）+ 2 份 `~/.claude/commands/` 部署副本更新 + `TAXONOMY.md`／`TAXONOMY.rules.json`（R6/R7/R8/R9）更新
- `plans/project-bucket-restructure/evidence/c-list.txt`：44 個「歷史敘事、故意不動」檔案的完整清單，供未來同類收尾判定參考

**Phase B（頂層 11 個目錄數字前綴改名）未開始**，原因：Phase A 執行前盤點發現 Phase B 牽動的路徑引用規模（`skills/` 376 檔、`work-script/` 1019 檔、`llm-wiki/` 236 檔）遠大於 Phase A，兩者疊在一起做難以排查，故 Phase A 執行中決定拆成獨立 plan。Phase B 執行時建議：（1）沿用 Phase A 這次驗證過的 Checkpoint 分段 + collar 集合比對（非魔術數字）方法論；（2）JSON 驗證用 PowerShell `ConvertFrom-Json`，不要用 `python`（本機是 Store stub 地雷，已記入本專案 PROCESS_LOG）；（3）盲目 sed 替換對「討論舊結構本身」的歷史敘事類文字是危險的（Phase A 執行中在自己的 agent/PROJECT.md 上真的踩到過），逐檔案判斷內容性質後再決定要不要機械替換。

以下為 Phase A 的原始待辦描述（保留供追溯，內容已執行完成）：

1. **頂層目錄導入數字前綴**（`1-` 開頭，屬 Phase B，未執行）。
2. **project bucket 併成兩桶**：`project/longterm/` 併入 `project/repeatable/`，`project/onetime/` 改名 `project/one-shot/`（跟 R 用詞對齊）。（已執行）

- 領域分類（2026-09-08 使用者確認）：`game-automation/`（game-scheduler、sikulix-game-automation、nikke、gf2、pokecard、sikulix-runcmd-dependency）、`home-life/`（home-devices、fishtank、balcony-succulent、fitness）、`finance/`（tw-stock-holdings、stock-query-tool、creditcard-statement-sync）。

#### Phase B 現況快照（2026-09-08，盤點完成，未執行）

**編號方案（使用者已確認）**：對齊 R 的部分沿用同樣編號，R 沒有的桶（`knowledge/`、`settings/`、`desktop-tools/`）**這次不編號、不處理**——使用者原話「09 10 11 跟 process log 都不需要，先把其他做完再跟我討論你歸類到這幾項的內容我們怎麼分配」。`process-logs/`（TAXONOMY.md 有記載但實際 0 個 tracked 檔案的既存 drift）也一併排除在本次範圍外。

確認要做的 8 桶對應：
| 新編號 | 桶 | 現有檔案數 |
|---|---|---|
| `00-llm-wiki/` | `llm-wiki/` | 236 |
| `01-intro/` | （新建，保留空白，內容待待辦 3 產出） | 0 |
| `02-project/` | `project/`（Phase A 剛重組完的新結構） | 133 |
| `03-skills/` | `skills/` | 376 |
| `04-commands/` | `commands/` | 4 |
| `05-agents/` | `agents/` | 2 |
| `06-work-script/` | `work-script/` | 1019 |
| `07-plans/` | `plans/` | 23 |
| `08-archive/` | `archive/` | 2 |

**規模**：8 桶合計 1795 檔待搬移（純 `git mv`，機械操作）；內容引用掃描（anchored pattern `(^|[^a-zA-Z0-9_-])(skills|project|plans|agents|commands|llm-wiki|work-script|archive)/`）廣義命中 **392 檔**，排除 `llm-wiki/sources/`（immutable archive）、`llm-wiki/inbox/`、已結案 plan（動態偵測 `## Evidence` 存在，目前 7 個：`game-scheduler-project-init`、`game-script-semaphore-restore`、`pokecard-backtitle-loop-fix`、`project-bucket-restructure`、`project-run-migration`、`repo-freshness-attribution`、`repo-freshness-hooks`）、`requirements-raw.md`、`PROCESS_LOG.md`、`runtime/evidence/**` 後，剩 **286 檔候選需要人工逐檔判斷是否要改內容**（比 Phase A 的 35 檔大 8 倍——這個規模跳躍在盤點過程中已經讓 session 自己漏掉 4 個已結案 plan，靠改用動態偵測才抓回來，記錄在案供 Phase B 正式執行時提高警覺）。另外 repo 外有 **9 個檔案**（4 份 MEMORY + `~/.claude/commands/` 下 5 份已部署 command：`project-run.md`／`close-one-shot.md`／`skill-ingest.md`／`skill-promote.md`／`update-from-NAS.md`）也引用這些桶名，需要納入未來 Contract 的 (D) 分類，這次盤點時就先規劃進去，不要等審核抓。

**各桶搬移數／內容修改粗估**（由小到大）：
| 桶 | 搬移 | 內容修改(粗估) |
|---|---|---|
| `archive/` | 2 | 0 |
| `agents/` | 2 | 1 |
| `commands/` | 4 | 4 |
| `plans/` | 23 | 2 |
| `llm-wiki/` | 236 | 11 |
| `project/` | 133 | 53 |
| `work-script/` | 1019 | 94 |
| `skills/` | 376 | 109 |

**建議執行方式（已跟使用者對過，未定案）**：拆成多個獨立 Contract 分批執行，不要一次涵蓋全部 8 桶；前 4 小桶（archive/agents/commands/plans，合計 31 搬移、7 內容修改）可以合併成一個 Contract 先驗證方法論在新規模下依然可靠，後 4 桶（llm-wiki/project/work-script/skills）各自獨立開 Contract。沿用 Phase A 驗證過的方法論：Checkpoint 分段 commit、collar 用檔案集合比對（`comm -23`）取代魔術數字、JSON 驗證用 PowerShell 不用 python、批次字串替換前先判斷檔案是否為「討論結構本身的歷史敘事」。

**下一步**：等待使用者指示（使用者提到要先做 asset import，之後才會下指示）。恢復執行時，先讀本節，確認上述編號方案與批次順序是否仍然適用（尤其確認 `plans/`／`llm-wiki/` 底下有沒有新的已結案 plan 或 inbox 內容，用動態偵測重新跑一次，不要沿用這次的舊數字）。

### ☑ 待辦 5（新增，2026-09-08）：import `R:\claude-skills\02-project\repeatable\asset-maintain\asset-set` 完整機制 —— 已完成 2026-09-08

**執行紀錄**：`project/repeatable/asset-maintain/asset-set/`（治理專案，含完整 `runtime/RESUME.md`／`PROCESS_LOG.md`）。

**產出**：
- 治理專案骨架（`project/repeatable/asset-maintain/asset-set/`，六檔骨架）
- 3 份 KNOWLEDGE.md 內容完整遷移進 `llm-wiki/wiki/memory-and-skill-system.md`（commit `db652b4`）
- `skills/execute-division` v0.4.0→v0.5.0（commit `a8f8e65`，7/7 測試 GREEN）
- `skills/asset-set` v0.7.5→v0.10.0（commit `9a653e1`，22/22 測試 GREEN）
- `skills/execute-item` v0.7.0→v0.8.0（commit `09f7847`，coverage-asset-set 24/24 + self 16/16 GREEN；hook-gate 預期全 RED，hooks 未在 settings.json 啟用）
- `.gitignore` 新增 `*.basehash`；13 個先前誤入版控的 basehash 檔案已 `git rm --cached` 修正

**未處理項**（刻意留給之後）：`skills/execute-item/hooks/` 未註冊進 `settings.json`（比照 R 側「出貨但不預設啟用」原則）；全部 commit 尚未 push。

以下為原始盤點記錄（保留供追溯，內容已執行完成）：

**使用者原話**：「這邊需要把 `R:\claude-skills\02-project\repeatable\asset-maintain\asset-set` 完整的機制套用進我們這邊」。追問後確認範圍：**(a)** 在 `project/repeatable/asset-maintain/asset-set/` 建立治理專案本身（六檔骨架）；**(b)** 同時把 `skills/{asset-set,execute-division,execute-item}` 三個既有 skill 本體更新到 R 的最新版本。

**背景發現**：workflow-backup 早已有這三個 skill（在本 session 之外的某個更早時間點就從 R 搬過來），但版本落後：
| skill | 我方版本 | R 現行版本 |
|---|---|---|
| `asset-set` | v0.7.5 | v0.10.0 |
| `execute-division` | v0.4.0 | v0.5.0 |
| `execute-item` | v0.7.0 | v0.8.0 |

`asset-set` 版本剛好卡在 R 自己 STATE.md 記載「remote 落後 local」那次 drift 修復**之前**的版本，強烈暗示我方是在那次 drift 期間或之前搬的、之後再也沒同步過。

**差異內容盤點（已完成 diff，未執行任何修改）**：
1. **`KNOWLEDGE.md` 這個檔案概念在 R 側已徹底退役**（R 案例 7，2026-08-30），改用「個人 LLM wiki + `/wiki-save` 寫入 `inbox/`」承載踩雷記錄。三個 skill 的 README/SKILL.md 都要同步這個改動——workflow-backup 剛好已經有對等的 `llm-wiki/` + `/wiki-save` 機制，不需要另外建置，只需要把內容遷移過去。
2. **我方三個 skill 現有 `KNOWLEDGE.md` 內容需要先遷移到 `llm-wiki/wiki/`，才能刪除**（不可直接砍）：`asset-set` 50 行、`execute-division` 27 行（9 條目）、`execute-item` 34 行（9 條目），合計 111 行/約 18+ 條要遷移的踩雷記錄。查過 `llm-wiki/wiki/` 目前沒有這三個 skill 的對應頁面，需要新建。
3. **`asset-set` README 新增/變更**（28 條 vs 我方 26 條）：kind 必要檔從 4 份降為 3 份（拿掉 KNOWLEDGE）；SKILL.md 不再要求 `## KNOWLEDGE INDEX` 段；新增 `tests/self/*.ps1` regression suite 規則（每條 README bullet 一份，由 execute-item 建立維護）；腳本規則從「不含 CJK」加嚴為「純 ASCII」（PS 5.1 codepage 靜默誤譯風險，不只是解析失敗）；新增 desktop-tool `dist/` 資料夾慣例；新增腳本用環境變數解析機器特定路徑的規則。
4. **`execute-division`**：README 內容**完全相同**（純版本號差異）；SKILL.md 差異小（拿掉 KNOWLEDGE.md 讀取步驟、KNOWLEDGE INDEX 段，改指向 `/wiki-save`）。
5. **`execute-item`**：差異最大——README 新增 3 條規則：**Authority-source inclusion gate**（防「使用者說『依 X』但 X 的 README 沒被排進 coverage」的漏洞）、**Asset-shape basename detection gate**（防「新建 asset 或依過期 plan 執行時 asset-set 規範被跳過」）、**Asset self-test persistence**（coverage verification 產出的 script 必須落地成 `tests/self/*.ps1` 永久保留，不隨 execution context 刪除）；新增 `script/coverage-pass.ps1`（把 coverage 檢查從「AI 手動宣稱」機械化成「腳本執行、exit code 判定」，我方目前只有 `script/verify-asset-set-compliance.ps1`，沒有這支）；hooks 有小幅差異（`hook-pretooluse.ps1` diff 4 行、`validator.ps1` diff 16 行）；測試檔案數我方 41 支 vs R 現行 55 支（少 14 支，對應上述新規則）。

**規模評估**：這是另一個 Phase A/B 等級的大任務，不是小修改——牽動 3 個 skill 的 README/SKILL.md/hooks/script/tests（新增 14+ 測試檔）+ 新建治理專案 + 至少 18 條 KNOWLEDGE 內容遷移進 wiki，且部分規則有真實行為影響（`execute-item` 的三個新 gate 會改變 design 階段的通過條件）。

**下一步**：等待使用者指示批次順序（類比 Phase B 的拆批做法：可能先做 `execute-division`（差異最小）驗證方法論，再做 `asset-set`，最後做 `execute-item`（差異最大、含新腳本與新測試）；治理專案本身的建立可以獨立於三個 skill 更新先做）。

### ☐ 待辦 3：01-intro 安裝範例移植評估

**對應使用者項目 2**。

- 範圍：盤點既有 `claude-backup` skill（GitHub+NAS 雙遠端 push/pull）+ `update-from-NAS` skill（skills_to_activate/hooks_to_ensure 同步）是否已涵蓋 R 的 `01-intro` 8 步 bootstrap 序列（`git-setup → repo-clone → hook-check → skill-ref-check → agent-install` 依賴鏈 + 3 個獨立步驟）想解決的問題。
- 重點抓 gap：R 的 `03-hook-check` / `04-skill-ref-check` 有明確的「驗收」步驟（跑腳本確認 hook 都登記、skill 目錄都是指向 clone 的 junction）——workflow-backup 現有兩個 skill 有沒有等效的驗收動作，還是只有「同步」沒有「驗收」。
- 產出：gap 分析報告；若確認有缺口，補一份對應文件（放哪個目錄要先查 `TAXONOMY.md`，很可能落在 `knowledge/` 而非 `project/`，因為這是「怎麼做」的參考資料，不是一次性任務）。

### ☐ 待辦 4：wiki-ingest / skill-ingest 現況比對

**對應使用者項目 4**。

- 範圍分兩塊：
  1. **skill-ingest/skill-promote 逐項核對**：兩邊指令檔文字格式一致，但要實地核對 workflow-backup 的 `skills/_registry/registry.yaml`／`capabilities.yaml`／`_registry/reports/` 實際結構是否跟指令描述一致（不能只看指令檔文字就採信）。
  2. **wiki-ingest 決策**：R 把 wiki 的 ingest/lint/query 包成正式 `skills/behaviors/wiki-ingest/` SKILL 資產（可被 Skill 工具指名呼叫、被 capability-index 索引）；workflow-backup 目前直接寫在 `llm-wiki/.claude/CLAUDE.md` 裡常駐觸發。決定要不要也包成正式 skill 資產，或維持現狀（CLAUDE.md 常駐已經夠用，因為 llm-wiki 操作本來就是「進目錄工作」觸發，不是靠 Skill 工具主動挑選）。
- 產出：核對結果 + wiki-ingest 決策記錄；若決定要包裝成正式 skill，新資產要先進 `skills/_inbox/`，走 `skill-ingest` → `skill-promote` 流程（吃自己的狗糧）。

## 相關

- 上游參考倉庫（唯讀）：`R:\claude-skills`
- 既有規範：`TAXONOMY.md`、`CONTRACT.md`（root 層）
- 既有相關 skill：`claude-backup`、`update-from-NAS`、`skill-ingest`、`skill-promote`

## 未提交的變更

Phase A 全部已 commit（見上方「現況」的 commit 清單），**尚未 push**。本次更新（Phase B 盤點記錄）待記錄完成後 commit。`~/.claude/commands/` 與 `~/.claude/projects/C--ClaudeCode/memory/` 底下的動作是本機檔案系統操作，不進 workflow-backup repo（兩者本來就不受這個 repo 版控）。
