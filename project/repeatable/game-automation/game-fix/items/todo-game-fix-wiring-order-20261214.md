# game-fix-wiring-order-20261214（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/game-fix-wiring-order-20261214`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/game-fix-wiring-order-20261214/`（1 個文字檔）。
- 個資已換成佔位符。

---

# game-fix：接入點與接入順序（兩個 item）

專案歸屬（project-run 步驟 0.5）：沿用既有 `project/repeatable/game-automation/game-fix/`（game-fix 機制本身的 item，SPEC 規則 2），不新開目錄。
不 commit（game-fix 步驟 10；remote 已移除），因此 CONTRACT I-1 的 commit 順序不適用。

## 盤點結果（2026-12-14 起草時）

- item A `todo-shared-precondition-wired-to-one-script-only-20261214.md`：程式面已由產生它的那一輪改好（`utility.py` `RunCMDNew` 的 `RemotePrep` 步驟呼叫 `RemotePrepRecover`）。剩下的是 item 的待辦「寫進流程的方式」。失誤經過第 4 點顯示當時查得到呼叫端，缺的是「這個前置屬於哪一層」的判斷。
- item B `todo-unsourced-retry-counts-not-caught-before-wiring-20261213.md`：`SKILL.md` 流程表沒有任何一列提到 simply-check，只寫在規則 6 句尾「接入主流程前」；第 6 列的迴圈是「回頭改、再回 4 跑」。兩次失誤都是先上實機／先接入、後檢查。

## 做法（非義務區）

1. **併進流程第 3 列**（不新增列）：改完程式後，跑 flow-check、`/initiative` 自檢、simply-check，三者都在上實機前完成，不論是 `XxxNew` 還是改已接入的函式；simply-check 回答行照 simply-check 既有慣例記在該遊戲 item 尾端，再單跑。
2. **第 6 列**「回頭改、再回 4 跑」改成「回 3 改、再跑 4」，迴圈內的改碼也經過第 3 列。
3. **規則 6 末句**時點改成「上實機跑與接入主流程之前」。
4. **第 3 列加一句分層判斷**：加前置或復原時，先判斷屬遠端機層還是某遊戲層；遠端機層接在共用入口（`OpenRemote`／`RunCMD`），不接在出事的那支腳本。出處：使用者 2026-12-14 三句（item A「使用者原話」）。
5. `SPEC-game-fix.md` 規則表第 6 列與 §3 流程行同步；`CHANGELOG.md` 記一筆；`requirements-raw.md` 追加本次引用而檔內沒有的原話：2026-12-14 三句，以及 2026-12-06「處理item／你的解法都要用 /initiative 以及 /simply-check 掃描」（本對話串使用者原訊息）。
6. item A 改名 `done-…`，寫入處理內容；改名後更新既有對它的引用。
7. item B 不結案，改「觀察中」，結案條件＝下一次改腳本的 `/game-fix gf2`，在第一次上實機跑之前該遊戲 item 尾端有 simply-check 回答行。同一條檢查併入既有觀察清單 `todo-game-fix-rules-observation-check-gf2-20261128.md`（gf2 跑時會回寫的那份），不另開清單。
8. `PokeCard.py` 的 `RemoteReadyNew` 與共用 `RunCMD` 前置重疊屬遊戲內容：只在 pokecard `items/todo-launch-cmd-sent-while-remote-not-on-screen-20261208*.md` 追加一段記事，不改碼。

## Contract
objective: 讓「通用前置整理只接到一支腳本」與「檢查排在上實機／接入之後」這兩種失誤在 game-fix 流程表裡有寫明的時點與判斷。
inherits: project/repeatable/game-automation/game-fix/SPEC-game-fix.md
targets:
  - skills/game-fix/**
  - project/repeatable/game-automation/game-fix/**
  - project/repeatable/game-automation/pokecard/items/todo-launch-cmd-sent-while-remote-not-on-screen-20261208*.md
  - plans/game-fix-wiring-order-20261214/**
outcomes:
  - id: O1
    kind: audit
    statement: 列出所有敘述「simply-check／initiative 何時跑」「何時接入主流程」的地方，以及所有引用兩個 item 檔名的地方
    scope: skills/game-fix/**、project/repeatable/game-automation/game-fix/**、commands/game-fix.md；枚舉產物＝Grep `simply-check|initiative|flow-check|接入主流程|shared-precondition-wired|unsourced-retry-counts` 的逐行命中清單
    verification: evidence 有命中總數與逐行清單；每一行有 disposition（history 與 done- 檔可整檔標 accept，但仍列檔名與行數）；重跑同一 Grep 的命中檔案都在清單中
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: SKILL.md 流程第 3 列要求改碼後、上實機前完成 /initiative 與 simply-check（含改已接入函式）並記回答行；第 6 列迴圈回到第 3 列；規則 6、SPEC 第 6 列、SPEC §3 時點一致
    verification: 開檔核對五處文字；沒有任何一處仍把檢查時點只寫成「接入主流程前」；照第 3→4→6 列走一輪改碼迴圈，每次上實機前都會經過檢查
  - id: O3
    kind: fix
    audit_ref: O1
    statement: SKILL.md 流程第 3 列寫明分層判斷與共用入口，SPEC §3 同步，本次引用的原話都在 requirements-raw.md，CHANGELOG.md 有紀錄
    verification: 開檔核對四檔
  - id: O4
    kind: fix
    audit_ref: O1
    statement: item A 改名 done- 並寫入處理內容，item B 標觀察中並寫明結案條件，觀察清單有該條檢查，pokecard item 有重疊記事，且沒有任何現行文件指向舊檔名
    verification: Glob 與開檔核對；Grep 舊檔名在 done-／history／PROCESS_LOG／plans 以外為零命中
  - id: O5
    kind: fix
    audit_ref: O1
    statement: game-fix 修改後通過 simply-check（agent/AGENT.md 第 5 點、SPEC §4 第 1 項）
    verification: 未參與本次修改的唯讀 subagent 依 `/simply-check game-fix` 既有的 targets 與 sources 回答，回答行逐字貼入 evidence；最後一次回答行為 `yes` 才 GREEN。答 `no` 照 simply-check「Fixing a no」處理（刪掉無出處的限制，或補使用者原話）；需要使用者裁示的，收尾時依 game-fix 規則 12 問，拿到 `yes` 前不算完成
completion: all outcomes GREEN

## Evidence

- outcome: O1
  checked: 248 行命中（修改前枚舉；skills/game-fix 99 行、project/repeatable/game-automation/game-fix 149 行、commands/game-fix.md 0 行）
  enumeration: |
    逐行原文：`evidence/o1-grep-before-edit.txt`（248 行，修改任何檔案前擷取）。行號為修改前（CHANGELOG.md 修改後整體下移）。S＝skills/game-fix，P＝project/repeatable/game-automation/game-fix。
    修改後重跑同一 Grep，命中檔案與下列清單相同，沒有清單外的檔案。
    | 檔案 | 行數 | 行號 | disposition |
    |---|---|---|---|
    | S/SKILL.md | 5 | 16 | accept（/initiative 一般時點，與本次不衝突） |
    | | | 24 | fix（F1） |
    | | | 28 | accept（晉升收尾，非檢查時點） |
    | | | 32 | accept（規則 15 限制出處，非檢查時點） |
    | | | 45 | fix（F2） |
    | S/CHANGELOG.md | 38 | 6,19,24,35,43,45,47,96,97,99,100,101,102,103,104,105,106,108,109,110,111,112,113,114,116,117,118,119,120,121,122,123,124,125,126,127,130,134 | accept（歷史紀錄，整檔） |
    | S/history/requirements-raw.md | 56 | 見逐行檔 | accept（history，整檔；本次只追加一節） |
    | P/SPEC-game-fix.md | 7 | 22 | fix（F3） |
    | | | 36 | fix（F4） |
    | | | 12,44,46,48,55 | accept（/initiative 通則、本機制自身完成標準、歷史處理紀錄） |
    | P/SPEC-game-log-review.md | 3 | 24,25,32 | accept（/game-log-review 給方案時的要求） |
    | P/SPEC.md | 2 | 28,31 | accept（本專案自身完成標準） |
    | P/README.md | 2 | 4,11 | accept（專案目標描述） |
    | P/STATE.md | 6 | 16,24,25,26,35,37 | accept（現況紀錄） |
    | P/USER-PROMPT.md | 31 | 82,97,101,123,183,193,300,302,308,327,341,349,355,367,373,385,395,398,403,413,417,420,424,428,434,448,465,472,484,492,522 | accept（使用者原話複本） |
    | P/agent/AGENT.md | 2 | 4,7 | accept（改規則時的 simply-check 要求） |
    | P/items/todo-game-fix-rules-observation-check-gf2-20261128.md | 2 | 28,31 | accept（引用 item B；檢查項另在 O4 追加） |
    | P/items/todo-unsourced-retry-counts-not-caught-before-wiring-20261213.md | 5 | 1,7,14 | accept（事實紀錄） |
    | | | 8 | accept（失誤當時的規則原文，屬事實紀錄） |
    | | | 11 | fix（F5） |
    | P/runtime/LOG_REVIEW_PROCEDURE.md | 1 | 3 | accept（搬出紀錄） |
    | P/runtime/PROCESS_LOG.md | 3 | 4,5,437 | accept（PROCESS_LOG） |
    | P/runtime/all-ledger/game-fix-20261211.json | 3 | 48,78,85 | accept（歷史帳本） |
    | P/runtime/all-ledger/nikke-20261212.json | 1 | 253 | accept（歷史帳本） |
    | P/runtime/all-ledger/nikke-20261213.json | 1 | 253 | accept（歷史帳本） |
    | P/items/done-2026-11-27-fix-details-must-persist-to-resident-docs.md | 3 | 3,15,20 | accept（done-，整檔，以下同） |
    | P/items/done-all-mode-deferred-due-item-and-never-started-20261211.md | 4 | 59,62,64,68 | accept |
    | P/items/done-all-mode-skipped-efficiency-longterm-item-20261122.md | 3 | 11,25,36 | accept |
    | P/items/done-ankulua-gf-handling-integrate-into-game-fix-20261204.md | 4 | 40,47,50,51 | accept |
    | P/items/done-ask-before-initiative-audit-of-fix-20261201.md | 16 | 1,6,7,10,16,17,21,25,34,39,40,43,45,46,49,53 | accept |
    | P/items/done-consolidate-scattered-spec-while-fixing-20261213.md | 1 | 34 | accept |
    | P/items/done-fix-plan-omitted-state-flow-rule18-20261206.md | 8 | 22,23,32,47,58,60,68,69 | accept |
    | P/items/done-force-break-exit-skips-finish-file-rerun-20261202.md | 4 | 26,27,29,30 | accept |
    | P/items/done-game-fix-start-with-game-log-review-20261211.md | 1 | 24 | accept |
    | P/items/done-game-sikulix-index-skill-stale-f7.md | 1 | 65 | accept |
    | P/items/done-log-review-started-fixing-20261124.md | 3 | 31,39,48 | accept |
    | P/items/done-log-review-suggestion-tuned-timeout-20261123.md | 7 | 1,4,5,16,26,32,33 | accept |
    | P/items/done-realtime-suggestion-unsourced-limits-20261124.md | 7 | 4,5,6,20,24,25,37 | accept |
    | P/items/done-retry-conversion-removed-restart-exit-stalled-daily-run-20261211.md | 4 | 20,25,28,29 | accept |
    | P/items/done-review-state-flow-miss-mechanism-20261208.md | 5 | 31,35,37,40,41 | accept |
    | P/items/done-single-run-toggle-left-in-production-file-evening-run-lost-20261206.md | 4 | 24,39,43,58 | accept |
    | P/items/done-skipped-observation-items-never-progress-20261211.md | 4 | 4,31,32,43 | accept |
    | P/items/done-test-leftovers-on-remote-not-cleaned-20261202.md | 1 | 33 | accept |

    檔名引用：`shared-precondition-wired` 修改前在本 plan 以外零引用（全 repo 子目錄與 auto memory）；`unsourced-retry-counts` 只在觀察清單 28、31 行與本 plan。
  findings:
    - id: F1
      location: skills/game-fix/SKILL.md:24（規則 6 末句）
      issue: 檢查時點只寫「接入主流程前」
      disposition: fix
    - id: F2
      location: skills/game-fix/SKILL.md:45（流程第 3 列；第 6 列 :47 不在 Grep 命中內，一併處理）
      issue: 流程表沒有任何一列寫 simply-check／initiative 何時跑；沒有分層判斷；第 6 列迴圈只回第 4 列
      disposition: fix
    - id: F3
      location: project/repeatable/game-automation/game-fix/SPEC-game-fix.md:22
      issue: 檢查時點只寫「接入主流程前」
      disposition: fix
    - id: F4
      location: project/repeatable/game-automation/game-fix/SPEC-game-fix.md:36
      issue: §3 流程行沒有檢查時點與分層判斷
      disposition: fix
    - id: F5
      location: project/repeatable/game-automation/game-fix/items/todo-unsourced-retry-counts-not-caught-before-wiring-20261213.md:11
      issue: 觀察條件仍寫「接入主流程之前」，沒有結案條件
      disposition: fix

- outcome: O2
  evidence: |
    - SKILL.md:45（第 3 列）：「flow-check、`/initiative` 自檢、simply-check 三者都在上實機前完成」，含另建 `XxxNew` 與改已接入函式，回答行記在該遊戲 item 尾端再單跑。
    - SKILL.md:47（第 6 列）：「沒成功就回 3 改、再跑 4」。
    - SKILL.md:24（規則 6）：「上實機與接入前的檢查見流程第 3 列。」（時點只寫在第 3 列一處；simply-check 第 1 輪指出重複後改為指向）。
    - SPEC-game-fix.md:22（規則表第 6 列）：「上實機與接入前的檢查見 §3 流程行」。
    - SPEC-game-fix.md:36（§3）：三項檢查在上實機前，「6 沒成功回 3 改、再跑 4」。
    - 走一輪：3（改碼＋三項檢查）→ 4（單跑）→ 6（沒成功）→ 3（改碼＋三項檢查）→ 4；每次上實機前都經過第 3 列。
    - Grep `接入主流程前|回 4 跑` 剩 2 行：done-retry-conversion-…-20261211.md:29（done- 紀錄）、item B:8（失誤當時的規則原文），兩者都不是現行時點敘述。

- outcome: O3
  evidence: |
    - SKILL.md:45：「加前置或復原時，先判斷屬遠端機層還是某遊戲層」，遠端機層接在共用入口（`OpenRemote`／`RunCMD`），附 2026-12-14 三句。
    - SPEC-game-fix.md:36：同一判斷，出處指 requirements-raw.md 2026-12-14 節。
    - history/requirements-raw.md 檔尾「## 2026-12-14 …」節：2026-12-14 三句與 2026-12-06 一句。
    - CHANGELOG.md 頂端「## 2026-12-14 接入點分層判斷、檢查時點移到上實機前」。

- outcome: O4
  evidence: |
    - item A 以 `mv` 改名為 `items/done-shared-precondition-wired-to-one-script-only-20261214.md`；第 3 行狀態「已完成」，尾端有「## 處理內容（2026-12-14）」。改名前以獨占方式開檔成功。
    - item B `## 狀態`：「觀察中（2026-12-14）」，含結案條件。
    - 觀察清單 `todo-game-fix-rules-observation-check-gf2-20261128.md` 檢查清單第 6 項。
    - pokecard `items/todo-launch-cmd-sent-while-remote-not-on-screen-20261208.md` 尾端「## 2026-12-14 記事」；未改任何 .py。
    - Grep `todo-shared-precondition-wired`（skills、plans、commands、work-script、knowledge、agents、TODO.md、llm-wiki、project）只命中本 plan。

- outcome: O5
  checked: 主 session 依序派三個未參與修改的唯讀 subagent 跑 `/simply-check game-fix`
  enumeration: 三輪回答行（第 1、2 輪 no、第 3 輪 yes）
  findings:
    - 第 1 輪 no，四處：AGENT.md 出處範圍句缺原話；規則 6 時點句與第 3 列重複；AGENT.md 兩點重疊；AGENT.md git 句重複。disposition: fix（補 2026-11-22 原話進 requirements-raw.md、合併、改為指向）
    - 第 2 輪 no，五處 D1–D5：出處範圍寫得比原話窄；重寫 simply-check 做法；「立刻套用」無出處；git 指向點多餘；`--all` 專案清單超出原話。disposition: fix（刪除或收窄）。同時修規則 10／19 兩個失效 item 連結
    - 第 3 輪回答行（逐字）：`simply-1 | yes | evidence: <LEGACY-BACKUP-REPO>\skills\game-fix\SKILL.md 的最基礎運作想法、積極度通則、規則 1～19、流程表、--all 節；SPEC-game-fix.md §1～§6（§2「出處」欄）；agent\AGENT.md 第 1～4 點。出處見 history\requirements-raw.md（如 72-99、227-258、289、463、526-535、572-598、605-670 行）、USER-PROMPT.md（519-530 行）、items\done-fix-plan-omitted-state-flow-rule18-20261206.md、items\done-retry-conversion-removed-restart-exit-stalled-daily-run-20261211.md | deviation: ` → SIMPLY PASS
    - 第 3 輪順帶發現（不影響判定，皆為本次修改前既有內容）：SPEC §5 指向不存在的 `items/todo-simply-check-not-passed-20261122.md`；流程第 1 列「只讀」與 game-log-review 規則 7 寫入跑的時間不一致；`--all` 是否每條重跑 log review 寫法不清。disposition: defer（不屬本次兩個 item）
  備註: AGENT.md 原第 3、4 點合併、git 點刪除後，原第 5 點現為第 4 點。
