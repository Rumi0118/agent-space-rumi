# nikke-agent-maintain-method-pointer（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/nikke-agent-maintain-method-pointer`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/nikke-agent-maintain-method-pointer/`（1 個文字檔）。
- 個資已換成佔位符。

---

# nikke-agent-maintain-method-pointer

起因：使用者 `/project-run 依照 sikulix-maintain-method 選一個做`（2026-10-25，第 2 次）。上一次已為 gf2 補入口（`plans/(done)gf2-agent-maintain-method-pointer/`）；該計畫 QA 審核時查出 `nikke/agent/AGENT.md` 同樣缺口：對 `sikulix-maintain-checklist`／`sikulix-maintain-method` grep 為 0，僅第 66 行順帶提到 `sop-default-fix-flow.md`（規則 10 的優先序說明，非入口指標）。`sikulix-maintain-method/runtime/RESUME.md`（2026-09-21）建議各專案「自行加入」入口指標；`sikulix-maintain-method/agent/AGENT.md` 硬性規則 2 要求改其他專案檔案須走該專案自己的 `/project-run` Contract 流程——本計畫即該流程。純文件、不碰 `Nikke.py`／`libs`／PNG。

## Contract
objective: 在 `nikke/agent/AGENT.md` 補上指向 sikulix-maintain-method 修改規範（checklist／default-fix-flow／known-good／run-validate）的入口規則 11，並標明與現行規則 9、10 的優先序；不改任何程式碼、不改既有規則文字。
inherits: `project/repeatable/game-automation/sikulix-maintain-method/runtime/RESUME.md`（2026-09-21「建議跨專案入口指標」）；`plans/(done)gf2-agent-maintain-method-pointer/`（同款作法與驗證方式）
targets:
  - plans/nikke-agent-maintain-method-pointer/**
  - project/repeatable/game-automation/nikke/agent/AGENT.md
  - project/repeatable/game-automation/nikke/STATE.md
  - project/repeatable/game-automation/nikke/runtime/PROCESS_LOG.md
outcomes:
  - id: O1
    kind: audit
    statement: 窮盡核對「nikke 缺口」與「擬指向的 7 個目標檔」現況
    scope: (a) `nikke/agent/AGENT.md`、`nikke/agent/PROJECT.md` 兩檔中對 `sikulix-maintain-checklist`／`sikulix-maintain-method`／`sop-default-fix-flow` 的出現狀況（checked 以檔／路徑計，非 grep 命中數：2 檔）；(b) 擬指向的 7 個路徑：`commands/sikulix-maintain-checklist.md`、`commands/sikulix-maintain-method.md`、`commands/game-shared-change-guard.md`、`sikulix-maintain-method/sop-default-fix-flow.md`、`sop-known-good-snapshot.md`、`sop-run-validate.md`、`sikulix-maintain-method/agent/PROJECT.md`（7 路徑）；總計 checked = 2+7 = 9
    verification: evidence 列出 2 檔的 grep 實際輸出（預期各 1 筆：AGENT.md 第 66 行優先序提及、PROJECT.md 第 221 行標題內的方法論名稱，皆非入口指標）與 7 個路徑的 Test-Path 結果，checked=9；每個 finding 有 disposition（預期 finding 僅「nikke 缺入口指標」一項→disposition=fix，由 O2 處理；若有路徑 Test-Path 為 False，disposition=defer 並從 O2 指標中剔除）；執行前記錄 `evidence/AGENT.before.md` 的 SHA256 並須等於當時 `nikke/agent/AGENT.md` 的 SHA256（05321131…F07E）
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: `nikke/agent/AGENT.md` 新增規則 11（實體位置：接在規則 8 結束之後、其後的 `---` 之前；11 = 既有最大編號 10 + 1；只新增行、不刪不改既有行；檔案原為 CRLF 行尾，新增行亦用 CRLF），內容含 4 個指標（checklist、default-fix-flow、known-good-snapshot、run-validate）且註明「規則 9（現在沒有 git，改用 known-good 快照／手動備份）與規則 10（未經許可不改程式碼、試驗另建函式）優先於 sop-default-fix-flow 的 git 快照／直接改函式／toggle 步驟」；既有規則 0~10 與其餘各行文字不變
    verification: (1) 新檔刪除「規則 11 前的空行＋規則 11 的連續行」後，SHA256 必須等於 `evidence/AGENT.before.md` 的 SHA256（05321131…F07E），且新檔行數 = 87 + 被刪區塊行數（證明只新增、未刪改；說明：本次為「不使用 git 比對」，以副本＋雜湊代替）；(2) 新規則中 4 個指標路徑（相對 `nikke/agent/` 解析或絕對路徑）Test-Path 全為 True；(3) 新規則文字含「規則 9」「規則 10」字樣；(4) 全檔控制字元（`[\x00-\x08\x0B\x0C\x0E-\x1F]`）0 筆；(5) 新增區塊與既有行同為 CRLF（全檔不含單獨 LF）
  - id: O3
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: nikke/STATE.md 與 runtime/PROCESS_LOG.md 各留一筆本次記錄，不含「已修復」「已驗證」等定性用語
    verification: 兩檔各 grep 到本 plan 名稱 1 筆以上，該筆文字不含「已修復」「已驗證」，且標明「純文件變更、未動程式碼、未做執行期測試」並寫出 O2 實際驗證結果；寫檔後兩檔控制字元 0 筆（寫入含反引號的文字一律用單引號 here-string）
completion: all outcomes GREEN

## Evidence
### O1（audit，checked=9）
- nikke/agent/AGENT.md grep（執行前）：1 筆，第 66 行（規則 10 的 `sop-default-fix-flow.md` 優先序提及，非入口指標）
- nikke/agent/PROJECT.md grep：1 筆，第 221 行（標題內的方法論名稱，非入口指標）
- 7 路徑 Test-Path：checklist／method／game-shared-change-guard／sop-default-fix-flow／sop-known-good-snapshot／sop-run-validate／sikulix-maintain-method/agent/PROJECT.md 全 True（QA 計畫審核另行實測）
- 執行前 SHA256：AGENT.md = AGENT.before.md = 05321131E9CCC6B3E24207F45A506AF01EE42AD32BFF35E78B4A0D38B8FCF07E（腳本內先比對相等才寫入）
- finding：nikke 缺入口指標 → disposition=fix（O2）；無路徑缺失

### O2（fix）
- 規則 11 位置：新檔第 78 行為空行、第 79～84 行為規則 11（共 7 行）；新檔第 1～77 行與基準相同；新檔第 85 行起與基準第 78～87 行相同（腳本逐行 Compare-Object 皆空）
- (1) 刪除上述 7 行後 SHA256 = 05321131…F07E，等於 AGENT.before.md；新檔 94 行 = 87 + 7
- (2) 4 個指標路徑 Test-Path 全 True（3 個相對 nikke/agent/ 解析至 game-automation/sikulix-maintain-method/，1 個絕對路徑）
- (3) 規則 11 文字含「規則 9」「規則 10」，並加「規則 2、4、9、10」衝突時以本頁為準（採 QA 建議 1）
- (4) 全檔控制字元 0 筆
- (5) 全檔單獨 LF 0、單獨 CR 0（維持 CRLF）；以 WriteAllText UTF8 無 BOM 寫入

### O3（fix）
- nikke/STATE.md：在 2026-09-29 稽核段之後新增一段（含本 plan 名稱），CRLF 沿用原行尾，控制字元 0、單獨 LF 0
- nikke/runtime/PROCESS_LOG.md：末尾新增一節。該檔既有內容以 LF 為主（約 1259 個 LF、僅少量 CRLF），故新節改用 LF 以與多數一致；控制字元 0
- 兩筆皆不含「已修復」「已驗證」，皆標明純文件變更、未動程式碼、未做執行期測試