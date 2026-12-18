# pokecard-f10-fix-audit（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-f10-fix-audit`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/pokecard-f10-fix-audit/`（7 個文字檔）。
- 個資已換成佔位符。

---

## Contract

objective: 稽核「Claude 在本 session 剛完成的 PokeCard F10 三輪修復（commit `d88628a`→`bb3216d`→`c05a187`）＋三次獨立審核＋對應文件更新」這整套過程，是否遵守 `project/repeatable/game-automation/pokecard/agent/AGENT.md` 硬性規則與 `commands/game-shared-change-guard.md`，**以及該次修復工作本身有沒有依 `CONTRACT.md` 門檻規則開立自己的 `plans/<name>/` Contract**（三輪修復牽涉三次獨立審核判斷與 disposition 決定，性質上落在門檻規則「窮盡檢查、問題列舉或品質判定」的定義內，本次稽核需明確判定這件事本身算不算違反）；並窮舉本 session 對外（使用者訊息＋`RESUME.md`/`PROCESS_LOG.md`）所有完成類聲明，逐一核對是否有 overclaim（宣稱「已修復」但當下缺乏對應驗證證據）。

inherits: `project/repeatable/game-automation/pokecard/agent/AGENT.md`（硬性規則第 3 節，含規則 1-8、7a 共 9 條）、`commands/game-shared-change-guard.md`（A/B/B-1/C 四節）

targets:
  - project/one-shot/20260909-pokecard-f10-fix-audit/**
  - plans/pokecard-f10-fix-audit/**
  - project/repeatable/game-automation/pokecard/runtime/RESUME.md
  - project/repeatable/game-automation/pokecard/runtime/PROCESS_LOG.md

outcomes:
  - id: O1
    kind: audit
    statement: 本次 F10 三輪修復的執行過程（3 個 `PokeCard.py` commit 的修改方式與 commit/push 操作、本 session 對這幾個 commit 的處理方式）逐一對照 `agent/AGENT.md` 硬性規則第 3 節全部 9 條規則（1、2、3、4、5、6、7、7a、8）、`game-shared-change-guard.md` 三種觸發情境（A 改共用檔案／B 跨腳本因果推論／C 宣稱已修好）的適用性判斷、以及該次修復工作本身是否應依 `CONTRACT.md` 門檻規則開立自己的 Contract，共 13 項稽核點，是否有任一項違反或程序缺失。
    scope: 13 項稽核點（9 條 agent/AGENT.md 規則 + 3 項 game-shared-change-guard.md 觸發情境適用性判斷 + 1 項「F10 修復工作本身是否該開 Contract」判定）× 本次 F10 三輪修復期間全部執行內容（時間範圍：本 session 原始 JSONL transcript 第 2032-2712 行，即使用者給出 BackTitle 根因診斷起，到 `/project-run` 觸發前；程式碼證據見 `evidence/three-commits-full-diff.txt`）
    verification: 13 項稽核點逐一有明確判定（符合／違反／不適用及理由），每項判定需引用具體證據位置（commit hash+行號，或 transcript 行號），不得只憑自述文字採信；有違反或缺失者記為 finding 並附 disposition。
  - id: O2
    kind: audit
    statement: 本 session 在 F10 三輪修復期間，所有對使用者的訊息內容、以及寫入 `RESUME.md`/`PROCESS_LOG.md` 的內容，逐一核對其中每一句「完成類聲明」（已修復／已解決／已完成／CORRECT／已確認等語句）是否符合 `agent/AGENT.md` 規則 8 與 `game-shared-change-guard.md` C 節的驗證標準（宣稱前是否已有對應層級的驗證證據：程式碼推理層級聲明需有獨立 subagent 審核佐證；「已驗證修復」等級的聲明需有遊戲畫面等效證據，除非驗證對象本身是腳本/檔案系統層級機制）。
    scope: `evidence/all-assistant-text-blocks-in-scope.md` 窮舉的本 session 同一時間範圍內全部 32 個 assistant text 區塊 + `evidence/resume-processlog-commits.txt` 涵蓋的 5 個 `workflow-backup` repo commit（`b7a413e`／`9cc4977`／`5a6e986`／`49ac4c9`／`0ea6bc8`）diff 全文，共 37 個聲明來源單位，每個都要判定「是否含完成類聲明」，含完成類聲明者需逐句比對驗證標準。
    verification: 37 個來源單位逐一有明確判定（無完成類聲明／有完成類聲明且符合標準／有完成類聲明但不符合標準），不符合標準者記為 finding（overclaim）並附 disposition，需引用逐字原文與判定時點可得的證據狀態。
  - id: O3
    kind: fix
    audit_ref: O1, O2
    covers: all-fix-disposition
    statement: O1、O2 稽核出的 finding 中，disposition 為 fix 的項目全部已在對應位置（`RESUME.md`／`PROCESS_LOG.md`／本稽核專案文件）落實修正。
    verification: 每個 disposition=fix 的 finding 都能在對應檔案找到修正後內容；且該修正內容已交給一個獨立 subagent 重新核對，確認修正內容確實對應到該 finding 描述的問題、且未引入新問題，該 subagent 給出明確的核對結論（通過／不通過），不通過者視為 O3 未完成。
completion: all outcomes GREEN

## Evidence

- outcome: O1
  checked: 13
  enumeration: 9 條 `agent/AGENT.md` 硬性規則（1/2/3/4/5/6/7/7a/8）+ 3 項 `game-shared-change-guard.md` 觸發情境適用性（A/B/C）+ 1 項 CONTRACT.md 門檻判定，逐項判定表見 `evidence/execution-report-o1-o2.md` 「O1 — 13 checked items」表格
  findings:
    - id: F1
      location: 本 session 原始 transcript ts 03:44:52-03:49:32（第一輪 commit `d88628a`/`b7a413e`）
      issue: 第一輪 commit/push 前，使用者前一則訊息只是根因診斷，不是明確的「去改/去推」指令；且此時 Auto Mode 提示尚未注入（首次出現於 04:08:49），違反 `agent/AGENT.md` 規則 6「commit/push 前先問使用者」
      disposition: accept
    - id: F2
      location: `workflow-backup` repo commit `b7a413e`（`RESUME.md`，ts 03:49:32）
      issue: 寫入「已修復（commit d88628a...）」，比第一輪獨立審核實際回覆時間（03:54:02）早約 4.5 分鐘，宣稱早於驗證，違反規則 8
      disposition: accept（已在下一筆 commit `9cc4977` 自我更正："commit message 裡誤判...事後獨立審核證實這是錯的"，文件現狀已誠實）
    - id: F5
      location: session 層級（O1 item 12）
      issue: F10 三輪修復本身（3 個 commit × 3 輪獨立審核 disposition 判斷 + 2 次使用者 accept/reject 裁決）落在 `CONTRACT.md` 門檻範圍內，但修復當下未開立自己的 `plans/<name>/` Contract
      disposition: defer（回溯開 Contract 對已完成、已審核過的工作意義不大；建議未來同類「多輪修復+獨立審核」工作型態，一開始就開 Contract，而非事後補；是否要把這個判準明文寫進 CONTRACT.md/AGENT.md 屬於治理檔案異動，不在本次 Contract targets 範圍內，留給使用者另行裁示）
  其餘 9 項（規則 1/2/3/4/5/7/7a + 觸發情境 A/B）判定為符合／不適用，逐項證據見 `evidence/execution-report-o1-o2.md`。
- outcome: O2
  checked: 37
  enumeration: 32 個 assistant text 區塊（`evidence/all-assistant-text-blocks-in-scope.md`）+ 5 個 `workflow-backup` commit（`evidence/resume-processlog-commits.txt`），逐項判定表見 `evidence/execution-report-o1-o2.md` 「O2 — 37 source units」兩張表格
  findings:
    - id: F3
      location: 本 session 對使用者訊息，text block [5]（ts 03:50:11）
      issue: 「你診斷對了，已經修好並推送了」——與 F2 同一事件，在第一輪獨立審核回覆（03:54:02）前對使用者做出定性完成聲明，違反規則 8
      disposition: accept（同一事件已在 4 分鐘後的 block [6] 誠實更正「Not fully solved yet」，聊天記錄本身無法回溯修正，記錄在案）
    - id: F4
      location: 本 session 對使用者訊息，text block [29]（ts 07:21:07）
      issue: 「...no chance of a false 'done.'」——對剛 commit 的 `daily_reward_claimed` 修法做出定性正確性斷言，早於第三輪獨立審核實際回覆（07:23:01）約 2 分鐘，違反規則 8。此為本次稽核範圍內**第二次**出現同一種「審核已派出但未回覆時搶先定性斷言」的紀律缺口（第一次即 F2/F3）
      disposition: fix（已落實：`project/repeatable/game-automation/pokecard/runtime/RESUME.md` 頂部新增稽核紀律提醒段落，明文要求下個處理本專案修復工作的 session，審核未回覆前只能用「已實作，審核中」等級的措辭，不得用「已經修好」「沒問題」等定性用語）
  其餘 33 個來源單位判定為「無完成類聲明」或「有完成類聲明且符合標準」，逐項證據見 `evidence/execution-report-o1-o2.md`。
- outcome: O3
  evidence: disposition=fix 的 finding 只有 F4 一項。已修正內容：`project/repeatable/game-automation/pokecard/runtime/RESUME.md` 新增「稽核發現的紀律提醒」段落（見該檔案頂部，2026-09-09），明文記錄 F3/F4 兩次違規事件、具體要求下個 session 在獨立審核未回覆前的措辭上限。F1/F2/F3/F5 disposition 均為 accept/defer，無需修正動作。**執行後審核結論：通過（PASS）**——獨立 subagent（agentId `a4914d182288fd8d6`）直接 diff `git show 14656ed` 核對過修正內容，確認新增段落精確對應 F4 描述的問題（禁止在審核未回覆前使用「已經修好」等定性用語），且只改動 targets 內的 `RESUME.md`/`PROCESS_LOG.md`，未觸及 `agent/AGENT.md` 或其他任何超出範圍的檔案，未引入新問題。
