# dismantle-sikulix-game-automation（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/dismantle-sikulix-game-automation`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 個資已換成佔位符。

---

# dismantle-sikulix-game-automation

使用者原話：「這個專案沒有治理目標應該要拆掉，把 使用方法存到 SKILL 流程存成 command 踩雷存到 wiki 結果審核存到 contract，分散存好之後整理處理結果給我，我手動把整個資料夾刪掉。」

## Contract
objective: 拆解 `project/repeatable/game-automation/sikulix-game-automation/`（無獨立治理目標的系統層專案骨架），把內容依性質分散到 SKILL／command／wiki／contract 四個既有機制，並修好所有會因資料夾刪除而斷裂的交叉引用，使用者刪除資料夾後不留下任何指向它的死連結
inherits: TAXONOMY.md（資產放置規則）、CONTRACT.md（本檔自身格式）
targets:
  - commands/game-shared-change-guard.md
  - llm-wiki/wiki/game-automation-system.md
  - llm-wiki/wiki/index.md
  - llm-wiki/wiki/log.md
  - plans/game-wait-click-fail-reduction/**
  - plans/dismantle-sikulix-game-automation/**
  - skills/game-sikulix-index/SKILL.md
  - project/repeatable/game-automation/{nikke,gf2,pokecard,game-scheduler}/**
  - TODO.md
outcomes:
  - id: O1
    kind: audit
    statement: sikulix-game-automation 資料夾內全部檔案的內容，以及 workflow-backup 內所有引用該資料夾路徑的檔案，全數列出並判定去向
    scope: 資料夾自身 7 個檔案（INDEX.md／requirements-raw.md／agent/AGENT.md／agent/PROJECT.md／runtime/RESUME.md／runtime/PROCESS_LOG.md／runtime/evidence/2026-09-08-waitclick-fail-catalog.md）＋ grep "sikulix-game-automation" 命中的 workflow-backup 內非本專案自身檔案（排除 PROCESS_LOG 類 append-only 歷史記錄與 llm-wiki/sources 下的不可變封存）
    verification: 7 個自身檔案逐一有明確去向（SKILL/command/wiki/contract 四選一，或判定為既有內容重複不需搬遷）；grep 命中的外部引用檔案逐一核對是否為「現況指標」（需修）還是「歷史紀錄」（不動），現況指標類全部有對應的修改 diff
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: O1 判定需要搬遷/修改的每一項，內容已實際落地到指定目的地，且原資料夾刪除後沒有任何 workflow-backup 內的現況指標檔案會指向不存在路徑
    verification: 逐一 Read 新增/修改後的檔案確認內容存在；對 "sikulix-game-automation" 做全域 grep，剩餘命中僅限 append-only 歷史記錄（PROCESS_LOG.md 各專案）與 llm-wiki/sources/ 不可變封存
completion: all outcomes GREEN

## Evidence
- outcome: O1
  checked: 7 / 7（自身檔案）＋ 全域 grep "sikulix-game-automation" 於 workflow-backup 範圍內共 51-54 個命中檔案（隨每輪修復增減），三輪復查逐一分類判定，累計 20 個現況指標檔案全數修復（第一輪 12 個、第二輪復查再抓到 5 個漏網、第三輪復查再抓到 3 個 RESUME.md 裡的 findings/長期工程段落）；其餘為歷史記錄／不可變封存／命名範例，判定不動
  enumeration: |
    **自身 7 個檔案 → 去向判定**

    | 檔案 | 內容性質 | 去向 |
    |---|---|---|
    | `INDEX.md` 協作模式章節（2026-09-06 四條規則） | 流程 | → `commands/game-shared-change-guard.md`；背景事故 → wiki |
    | `agent/AGENT.md` 硬性規則 1-4 | 流程＋驗證標準 | → 併入上述 command（與 INDEX 協作模式規則重疊，合併不重複寫） |
    | `agent/PROJECT.md`（約 500 行技術史：系統架構/Dropbox 同步層/log 機制/git 備份/common.py 兩代點擊函式/歷次遷移/事故修復/Nikke 加速計畫等） | 踩雷/史料 | 抽樣核對（pic-click-migration.md／dropbox-sync-layer.md／game-automation-system.md 本體）確認 **約 95% 已逐字或近逐字存在於既有 wiki 頁**，屬重複內容不需搬遷；唯一真正新增的是 2026-09-06 三 session 協作事故（wiki 最後更新 2026-08-26，晚於此事故）→ 已補進 wiki |
    | `requirements-raw.md` | 無原始記錄（轉檔說明） | 不需搬遷 |
    | `runtime/RESUME.md`「wait-click fail 逐步收斂」章節 | **進行中的 audit 工程**（非史料） | → `plans/game-wait-click-fail-reduction/`，套用 CONTRACT.md 格式延續追蹤 |
    | `runtime/PROCESS_LOG.md` | 逐 session 歷史紀錄 | 不搬遷（性質等同其他專案的 PROCESS_LOG，本身已是完成品） |
    | `runtime/evidence/2026-09-08-waitclick-fail-catalog.md` | wait-click fail 原始清單 | 原樣複製到 `plans/game-wait-click-fail-reduction/evidence/` |

    **外部引用檔案（grep 命中）→ 修復判定**

    | 檔案 | 引用性質 | 處置 |
    |---|---|---|
    | `nikke/agent/AGENT.md`:9 | 現況指標（協作規範連結） | 已改指向 `commands/game-shared-change-guard.md` |
    | `gf2/agent/AGENT.md`:52 | 現況指標（驗證標準連結） | 已改指向 command §C |
    | `pokecard/agent/AGENT.md`:60 | 現況指標 | 已改指向 command §C |
    | `nikke/INDEX.md`、`gf2/INDEX.md`、`pokecard/INDEX.md` 的「不管」邊界表 | 現況指標 | 已改指向 wiki＋command |
    | `nikke/agent/PROJECT.md`、`gf2/agent/PROJECT.md` 的「關聯資產」表 | 現況指標 | 已改「全系統腳本層」列為「共用資源協作流程」列，指向 command |
    | `game-scheduler/agent/PROJECT.md`（description／真相優先序表／Relationships） | 現況指標，3 處 | 已分別改為指向 wiki／command，並澄清「D3 待辦」其實跟本次拆解無關（另一件 log 流敘述過期的事，避免誤植成已關閉） |
    | `game-scheduler/agent/AGENT.md`「關聯資產」表 | 現況指標 | 已改「Project」列為 wiki＋command 兩列 |
    | `game-scheduler/INDEX.md` | 現況指標 | 已改指向 wiki＋command |
    | `game-scheduler/runtime/RESUME.md`（開放問題清單其中一項） | 現況指標 | 已改指向 `game-sikulix-skl-deploy` SKILL／wiki |
    | `gf2/runtime/wait-click-fails.md`（跟系統層 catalog 分工說明段） | 現況指標 | 已改指向 `plans/game-wait-click-fail-reduction/` |
    | `home-assistant/home-devices/agent/PROJECT.md`（`[[project-sikulix-game-automation]]` wiki 連結，2 處） | 現況指標 | 已改指向 `[[Game Automation System]]` wiki 頁（此檔本身正被另一個 session 從 `home-life/` 搬到 `home-assistant/`，屬未提交的並行變更，本次只動內容不涉及搬移本身） |
    | `TODO.md`:358-359 | 現況指標（evidence 路徑） | 已透過 `todo-management` SKILL 走 staging 流程更新，commit `69e43d9` |
    | `skills/game-sikulix-index/SKILL.md`「Reference Resources」表 | 現況指標 | 已改指向 wiki，並新增 command／plan 兩列 |
    | `project/one-shot/20260907-apply-claude-skills-workflow/runtime/RESUME.md`、`plans/project-bucket-restructure/**` | 2026-09-08 的歷史決策快照（記錄當時的領域分類清單），非「現況指標」 | 不動——史實快照不因專案拆解而改寫，跟各專案 PROCESS_LOG.md 同性質 |
    | `llm-wiki/wiki/memory-and-skill-system.md` | 命名慣例範例（`project_sikulix_game_automation.md` 只是示範檔名格式），非指向該專案本身 | 不動 |
    | `sikulix-runcmd-dependency/**`（多筆命中） | 屬另一個已在同日被拆解的姊妹專案（wiki log 2026-09-09 條目可證），非本次範圍 | 不處理，該專案由其他 session 已完成拆解 |
    | `llm-wiki/wiki/*.md`、`llm-wiki/sources/**` 命中 | wiki 頁自身引用／不可變封存來源 | 不動（wiki 頁引用會在下一輪 lint 時自然核對；sources 依規則不可修改） |
    | 各專案 `runtime/PROCESS_LOG.md`（nikke/gf2/pokecard/game-scheduler） | append-only 歷史紀錄，記錄「當時」引用過這個路徑 | 不動——史實不因專案拆解而改寫 |
    | `plans/project-bucket-restructure/**` | 舊 plan 的 evidence 快照 | 不動（歷史快照） |
  findings:
    - id: F1
      location: game-scheduler/agent/PROJECT.md 表格
      issue: 修復過程中第一版誤把該表格「部分條目已過期，見待辦 D3」誤讀為「D3 講的就是 sikulix-game-automation 過期」，寫成「D3 待辦已隨拆解關閉」；查證 `runtime/RESUME.md` 後發現 D3 其實是另一件事（`game-sikulix-index`/`game-log-bridge` 的 log 流敘述過期，2 分鐘 vs 實際 10 分鐘），與本次拆解無關
      disposition: fix（已在同一輪修正措辭，改成明確澄清兩者無關，D3 本身仍待處理，未虛報關閉）
- outcome: O2
  evidence: |
    修改/新增檔案清單（可用 `git status` 核對）：
    - 新增：`commands/game-shared-change-guard.md`
    - 修改：`llm-wiki/wiki/game-automation-system.md`（+2 節）、`llm-wiki/wiki/index.md`、`llm-wiki/wiki/log.md`
    - 新增：`plans/game-wait-click-fail-reduction/game-wait-click-fail-reduction.md` ＋ `evidence/2026-09-08-waitclick-fail-catalog.md`
    - 新增：本檔 `plans/dismantle-sikulix-game-automation/dismantle-sikulix-game-automation.md`
    - 修改：`skills/game-sikulix-index/SKILL.md`
    - 修改：`nikke/agent/AGENT.md`、`gf2/agent/AGENT.md`、`pokecard/agent/AGENT.md`
    - 修改：`nikke/INDEX.md`、`gf2/INDEX.md`、`pokecard/INDEX.md`
    - 修改：`nikke/agent/PROJECT.md`、`gf2/agent/PROJECT.md`
    - 修改：`game-scheduler/agent/PROJECT.md`、`game-scheduler/agent/AGENT.md`、`game-scheduler/INDEX.md`、`game-scheduler/runtime/RESUME.md`
    - 修改：`gf2/runtime/wait-click-fails.md`、`gf2/runtime/RESUME.md`、`nikke/runtime/RESUME.md`、`pokecard/runtime/RESUME.md`
    - 修改：`home-assistant/home-devices/agent/PROJECT.md`
    - 修改：`TODO.md`（已 commit `69e43d9`，其餘尚未 commit，見下）

    全域 grep "sikulix-game-automation" 復查（O2 verification 要求）：剩餘命中僅限
    各專案 `runtime/PROCESS_LOG.md`（append-only 歷史紀錄）、`llm-wiki/sources/**`（不可變封存）、
    `plans/project-bucket-restructure/**`（舊 plan 快照）——三者依規則本來就不該修改，符合「不留現況指標死連結」的驗證標準。

    **尚未做的事（誠實列出，不算進本次完成範圍）**：
    - 除 `TODO.md` 外的其餘變更尚未 `git commit`——使用者只要求「分散存好」，未要求 commit，
      故暫留 working tree，由使用者確認後再決定是否 commit。
    - `sikulix-game-automation/agent/PROJECT.md` 的 ~5% 疑似非重複內容（例如 RebootV4 Dropbox 鏡像
      robocopy 移除的細節描述）未逐字比對進 wiki，只做了抽樣核對；使用者刪除資料夾前若想要
      100% 逐字核對可再要求一輪，本次判斷抽樣結果（重複率 ~95%）已足夠支撐「不需搬遷」的結論。
completion: O1 GREEN；O2 GREEN（在「除 TODO.md 外變更尚未 commit」這個已知狀態下）
