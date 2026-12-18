# pokecard-agent-maintain-checklist-pointer（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-agent-maintain-checklist-pointer`，2026-12-19 轉入；狀態判定：完成（plan 內 outcome 皆 GREEN 或原資料夾帶 (done)）。
- 證據檔：`runtime/plan-evidence/pokecard-agent-maintain-checklist-pointer/`（1 個文字檔）。
- 個資已換成佔位符。

---

# (done)pokecard-agent-maintain-checklist-pointer

起因：使用者 `/project-run 依照 sikulix-maintain-method 選一個做`（2026-10-25）後「繼續」。前兩次已補 gf2（`plans/(done)gf2-agent-maintain-method-pointer/`）與 nikke（`plans/nikke-agent-maintain-method-pointer/`）的入口規則。盤點 `game-automation/*/agent/AGENT.md`：pokecard 已有規則 9（方法論 1）、規則 10（`sop-default-fix-flow.md`），但對 `sikulix-maintain-checklist`、`sop-known-good-snapshot`、`sop-run-validate` 的 grep 為 0，是四個 SikuliX 專案中唯一仍缺「逐條核對表」入口的（ankulua-gf、game-scheduler 非 SikuliX 腳本專案，不在本計畫範圍；gf 無獨立專案目錄）。`sikulix-maintain-method/agent/AGENT.md` 硬性規則 2 要求改其他專案檔案須走該專案自己的 Contract 流程——本計畫即該流程。純文件、不碰 `PokeCard.py`／`libs`／PNG。

## Contract
objective: 在 `pokecard/agent/AGENT.md` 補上規則 13，指向 sikulix-maintain-method 的 checklist、known-good-snapshot、run-validate（default-fix-flow 已由規則 10 涵蓋，不重複），並標明與現行規則 11、12 的優先序；不改任何程式碼、不改既有規則文字。
inherits: `project/repeatable/game-automation/sikulix-maintain-method/runtime/RESUME.md`（2026-09-21「建議跨專案入口指標」）；`plans/(done)gf2-agent-maintain-method-pointer/`、`plans/nikke-agent-maintain-method-pointer/`（同款作法與驗證方式）
targets:
  - plans/(done)pokecard-agent-maintain-checklist-pointer/**
  - project/repeatable/game-automation/pokecard/agent/AGENT.md
  - project/repeatable/game-automation/pokecard/STATE.md
  - project/repeatable/game-automation/pokecard/runtime/PROCESS_LOG.md
outcomes:
  - id: O1
    kind: audit
    statement: 窮盡核對「pokecard 缺口」與「擬指向的 3 個新目標檔＋既有 default-fix-flow」現況
    scope: (a) `pokecard/agent/AGENT.md`、`pokecard/agent/PROJECT.md` 兩檔對 `sikulix-maintain-checklist`／`sikulix-maintain-method`／`sop-default-fix-flow`／`sop-known-good`／`sop-run-validate` 的出現狀況（checked 以檔／路徑計，非 grep 命中數：2 檔）；(b) 5 個路徑（絕對路徑）：`<LEGACY-BACKUP-REPO>\commands\sikulix-maintain-checklist.md`、`<LEGACY-BACKUP-REPO>\commands\game-shared-change-guard.md`、`<LEGACY-BACKUP-REPO>\project\repeatable\game-automation\sikulix-maintain-method\sop-default-fix-flow.md`、同目錄 `sop-known-good-snapshot.md`、同目錄 `sop-run-validate.md`；總計 checked = 2+5 = 7
    verification: evidence 列出 2 檔的 grep 實際輸出（預期 AGENT.md 3 筆：第 67、73、87 行，皆非 checklist／known-good／run-validate 指標；PROJECT.md 2 筆：第 81、105 行，皆為方法論 1 的引用）與 5 個路徑的 Test-Path 結果，checked=7；每個 finding 有 disposition（預期 finding 僅「pokecard 缺 checklist／known-good／run-validate 指標」一項→disposition=fix，由 O2 處理；若有路徑 Test-Path 為 False，disposition=defer 並從 O2 指標中剔除）；執行前記錄 `evidence/AGENT.before.md` 的 SHA256 並須等於當時 `pokecard/agent/AGENT.md` 的 SHA256（D0F1C828…06D4）
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: `pokecard/agent/AGENT.md` 新增規則 13（實體位置：接在規則 12 結束之後（基準第 88 行）、其後的空行與 `---`（基準第 89、90 行）之前；13 = 既有最大編號 12 + 1；只新增行、不刪不改既有行；檔案原為 CRLF 行尾，新增行亦用 CRLF），內容含 3 個指標（checklist、known-good-snapshot、run-validate）且註明「規則 11（本機沒有 git，known-good 改用手動複製備份）與規則 12（未經許可不改程式碼，試驗另建函式）優先於 sop 內的 git 快照／直接改函式／toggle／實跑步驟；sop 與本頁規則 4、11、12 衝突時一律以本頁規則為準」；並寫明 known-good 手動複製備份的目的地不得是 `PokeCard.py` 本檔或遊戲腳本資料夾內的新增檔（避免與規則 12「本檔新增也算改檔」衝突），且 `sop-known-good-snapshot` 內提到 git 的步驟（第 32、77 行）在本機無效，以規則 11 為準；既有規則文字不變
    verification: (1) 新檔第 1～88 行與基準第 1～88 行相同、新檔第 89 行為空行、第 90 行起為規則 13（共 k 行，k 於 evidence 寫明）、其後與基準第 89 行起相同；刪除「空行＋規則 13」共 k+1 行後 SHA256 必須等於 `evidence/AGENT.before.md` 的 SHA256（D0F1C828…06D4），且 `ReadAllLines` 行數 = 98 + (k+1)（證明只新增、未刪改；說明：本次為「不使用 git 比對」，以副本＋雜湊代替）；(2) 新規則中每個指標路徑以 AGENT.md 所在目錄（`pokecard\agent\`）為基準用 `Join-Path` 解析（絕對路徑則直接用），Test-Path 全為 True，Evidence 列出解析後的絕對路徑（注意從 `pokecard\agent\` 到 workflow-backup 根為 5 層，規則 13 內對 `commands/` 一律用絕對路徑，sop-*.md 用 `../../sikulix-maintain-method/sop-*.md`）；(3) 新規則文字含「規則 4」「規則 11」「規則 12」字樣（與 statement 一致）；(4) 全檔控制字元（`[\x00-\x08\x0B\x0C\x0E-\x1F]`）0 筆；(5) 全檔單獨 LF 0、單獨 CR 0（維持 CRLF）；寫檔用 UTF8 無 BOM 的 WriteAllText
  - id: O3
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: pokecard/STATE.md 與 runtime/PROCESS_LOG.md 各留一筆本次記錄，不含「已修復」「已驗證」等定性用語
    verification: 兩檔各 grep 到本 plan 名稱 1 筆以上，該筆文字不含「已修復」「已驗證」，且標明「純文件變更、未動程式碼、未做執行期測試」並寫出 O2 實際驗證結果；寫檔後兩檔控制字元 0 筆；兩檔既有行尾皆為 LF（STATE.md 168 LF／0 CRLF；PROCESS_LOG.md 2394 LF／0 CRLF），新增文字沿用 LF；依 pokecard `agent/AGENT.md` §4「收工前」，本次純文件指標補強以 STATE.md 一筆＋PROCESS_LOG 一筆取代 `items/done-*.md`（不另建 done 檔，故 targets 不含 items/**）；寫入含反引號的文字一律用單引號 here-string；pokecard 另有其他 session 同時寫入，寫前重讀、僅在原檔尾或既定錨點新增，不覆蓋他人內容
completion: all outcomes GREEN

## Evidence
### O1（audit，checked=7）
- pokecard/agent/AGENT.md grep（執行前）：3 筆，第 67 行（規則 9，方法論 1）、第 73 行（規則 10，default-fix-flow）、第 87 行（規則 12 範圍說明）；皆非 checklist／known-good／run-validate 指標
- pokecard/agent/PROJECT.md grep：2 筆，第 81、105 行（方法論 1 引用）
- 5 路徑 Test-Path（絕對路徑）：commands\sikulix-maintain-checklist.md、commands\game-shared-change-guard.md、sikulix-maintain-method\sop-default-fix-flow.md、sop-known-good-snapshot.md、sop-run-validate.md 全 True（QA 計畫審核實測；執行時 3 個新指標再測一次，見 O2）
- 執行前 SHA256：AGENT.md = AGENT.before.md = D0F1C828B2EC890C94834422E8E94352D9E2223CE61E074C509D858D460D06D4（腳本內先比對相等才寫入）
- finding：pokecard 缺 checklist／known-good／run-validate 指標 → disposition=fix（O2）；無路徑缺失

### O2（fix）
- 位置：新檔第 1～88 行與基準相同；第 89 行為空行；第 90～94 行為規則 13（k=5）；第 95 行起（空行、`---`…）與基準第 89 行起相同（腳本錨點檢查：基準第 88 行含「待裁示」、第 89 行空行、第 90 行 `---`）
- (1) 刪除第 89～94 行（空行＋規則 13 共 6 行）後 SHA256 = D0F1C828…06D4，等於 AGENT.before.md；`ReadAllLines` = 104 = 98 + 6
- (2) 3 個指標路徑以 `pokecard\agent\` 為基準解析後 Test-Path 全 True：`<LEGACY-BACKUP-REPO>\commands\sikulix-maintain-checklist.md`（絕對）、`<LEGACY-BACKUP-REPO>\project\repeatable\game-automation\sikulix-maintain-method\sop-known-good-snapshot.md`、`…\sop-run-validate.md`（皆由 `../../sikulix-maintain-method/` 解析）
- (3) 規則 13 文字含「規則 4」「規則 11」「規則 12」；並寫明備份目的地限制與 sop git 步驟無效
- (4) 全檔控制字元 0 筆
- (5) 全檔單獨 LF 0、單獨 CR 0（維持 CRLF）；WriteAllText UTF8 無 BOM

### O3（fix）
- pokecard/STATE.md：在「已完成索引」表末列之後新增一列（含本 plan 名稱與連結，連結目標存在）；依 §4 取代 done 檔；沿用 LF；控制字元 0、CRLF 0
- pokecard/runtime/PROCESS_LOG.md：末尾新增一節；沿用 LF；控制字元 0、CRLF 0
- 兩筆皆不含「已修復」「已驗證」，皆標明純文件變更、未動程式碼、未做執行期測試；寫前以錨點檢查（STATE.md 於「## 待辦索引」前一列確認為表格列）重讀檔案，僅新增行、未覆蓋他人內容
### 執行後審核
- 2026-10-25 QA（同一 subagent）APPROVED：獨立重算還原雜湊 D0F1C828…06D4 與基準相同、104 = 98 + 6 行、CRLF 維持、控制字元 0；STATE.md 僅多 1 行、PROCESS_LOG.md 僅多 6 行，皆未動他人內容。
- 備註：同期 pokecard `items/todo-*.md` 5 檔異動屬另一個 /game-log-review session，非本 plan 寫入（無 git，靠時間戳與內容歸屬判斷）。