# gf2-agent-maintain-method-pointer（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/gf2-agent-maintain-method-pointer`，2026-12-19 轉入；狀態判定：完成（plan 內 outcome 皆 GREEN 或原資料夾帶 (done)）。
- 證據檔：`runtime/plan-evidence/gf2-agent-maintain-method-pointer/`（1 個文字檔）。
- 個資已換成佔位符。

---

# (done)gf2-agent-maintain-method-pointer

起因：使用者 `/project-run 依照 sikulix-maintain-method 選一個做`（2026-10-25）。盤點 `gf2/items/todo-*.md` 14 項皆為「觀察中」、根因未定，沒有「有把握」的程式碼修法，且改 `GF2.py` 需使用者許可（`gf2/agent/AGENT.md` 規則 9）。所選項目改為**純文件**缺口：`sikulix-maintain-method/runtime/RESUME.md`（2026-09-21）已建議「pokecard／nikke／gf2／gf 各自的 `agent/AGENT.md` 之後可自行加入指向 `commands/sikulix-maintain-checklist.md` 的入口指標」；`pokecard` 的 AGENT.md 已有（規則 9、10，指向 `sikulix-maintain-method/agent/PROJECT.md` 與 `sop-default-fix-flow.md`）；`nikke` 僅在第 66 行順帶提到 `sop-default-fix-flow.md`（優先序說明，非入口指標）；兩者都沒有 `commands/sikulix-maintain-checklist.md` 的指標；`gf2` 對這三者 grep 為 0（同日 10-22 本專案因此漏讀修改規範，被使用者指正「明明修改都有規範」）。

## Contract
objective: 在 `gf2/agent/AGENT.md` 補上指向 sikulix-maintain-method 修改規範（checklist／default-fix-flow／known-good／run-validate）的入口規則，並標明與現行規則 6、9 的優先序；不改任何程式碼、不改既有規則文字。
inherits: `project/repeatable/game-automation/sikulix-maintain-method/runtime/RESUME.md`（2026-09-21「建議跨專案入口指標」）
targets:
  - plans/(done)gf2-agent-maintain-method-pointer/**
  - project/repeatable/game-automation/gf2/agent/AGENT.md
  - project/repeatable/game-automation/gf2/STATE.md
  - project/repeatable/game-automation/gf2/runtime/PROCESS_LOG.md
outcomes:
  - id: O1
    kind: audit
    statement: 窮盡核對「gf2 缺口」與「擬指向的 7 個目標檔」現況
    scope: (a) `gf2/agent/AGENT.md`、`gf2/agent/PROJECT.md` 兩檔中對 `sikulix-maintain-checklist`／`sikulix-maintain-method`／`sop-default-fix-flow` 的出現次數（checked 以檔／路徑計，非 grep 命中數：2 檔）；(b) 擬指向的 7 個路徑：`commands/sikulix-maintain-checklist.md`、`commands/sikulix-maintain-method.md`、`commands/game-shared-change-guard.md`、`sikulix-maintain-method/sop-default-fix-flow.md`、`sop-known-good-snapshot.md`、`sop-run-validate.md`、`sikulix-maintain-method/agent/PROJECT.md`（7 路徑）；總計 checked = 2+7 = 9
    verification: evidence 列出 2 檔的 grep 實際輸出與 7 個路徑的 Test-Path 結果，checked=9；每個 finding 有 disposition（預期 finding 僅「gf2 缺指標」一項→disposition=fix，由 O2 處理；若有路徑 Test-Path 為 False，disposition=defer 並從 O2 指標中剔除該路徑）；另於執行前記錄 `evidence/AGENT.before.md` 的 SHA256 並須等於當時 `gf2/agent/AGENT.md` 的 SHA256（目前 24054544…85C7）
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: `gf2/agent/AGENT.md` 新增一條規則 10（實體位置：接在規則 8 之後、§4「收工前」之前；編號 10 = 既有最大編號 9 + 1；只新增行、不刪不改既有行），內容含 4 個指標（checklist、default-fix-flow、known-good-snapshot、run-validate）且註明「規則 6（無 git→改手動複製備份）與規則 9（未經許可不改程式碼、試驗另建函式）優先於 sop-default-fix-flow 的 git 快照／直接改函式／toggle 步驟」；既有規則 1~9 與其餘各行文字不變
    verification: (1) 新檔刪除「`^10\.` 起至該規則結束的連續行（含其前後為隔開而加的空行）」後，SHA256 必須等於 `evidence/AGENT.before.md` 的 SHA256（24054544…85C7），且新檔行數 = 51 + 被刪區塊行數（證明只新增、未刪改）；說明：本次為「不使用 git 比對」（規則 6，遊戲資料夾不用 git），以副本＋雜湊代替；(2) 新規則中 4 個指標路徑 Test-Path 全為 True；(3) 新規則文字含「規則 6」「規則 9」字樣；(4) 新增區塊與全檔無控制字元（`[\x00-\x08\x0B\x0C\x0E-\x1F]` 0 筆）
  - id: O3
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: STATE.md 與 runtime/PROCESS_LOG.md 各留一筆本次記錄，且不含「已修復」「已驗證」等定性用語
    verification: 兩檔各 grep 到本 plan 名稱 1 筆以上，該筆文字不含「已修復」「已驗證」，且同時標明「純文件變更、未動程式碼、未做執行期測試」並寫出 O2 實際驗證結果
completion: all outcomes GREEN

## Evidence
### O1（audit，checked=9）
- gf2/agent/AGENT.md grep `sikulix-maintain-checklist|sikulix-maintain-method|sop-default-fix-flow`（執行前）：0 筆
- gf2/agent/PROJECT.md 同 pattern：0 筆
- 7 路徑 Test-Path：checklist／method／game-shared-change-guard／sop-default-fix-flow／sop-known-good-snapshot／sop-run-validate／sikulix-maintain-method/agent/PROJECT.md 全 True
- 執行前 SHA256：AGENT.md = AGENT.before.md = 24054544859384E65BD053F4A28D2AC3F06625B0A8B80869A7BAFC02D70285C7
- finding：gf2 缺指標 → disposition=fix（O2）；無路徑缺失

### O2（fix）
- 新增規則 10，位置：規則 8 之後、`---` 之前（新檔第 63 行為空行、第 64～69 行為規則 10）
- (1) 刪除「規則 10 前空行＋規則 10 共 7 行」後，SHA256 = 24054544…85C7，等於 AGENT.before.md（完全還原）。計畫原寫「基準 51 行」為筆誤；實測基準為 71 行，新檔 78 行 = 71 + 7，結論（只新增、未刪改）不變
- (2) 4 個指標路徑（相對 gf2/agent/ 解析）Test-Path 全 True
- (3) 規則 10 文字含「規則 6」「規則 9」
- (4) 全檔控制字元 0 筆

### O3（fix）
- STATE.md 新增列（含本 plan 名稱 1 筆）、runtime/PROCESS_LOG.md 新增節；兩筆皆不含「已修復」「已驗證」，皆標明純文件變更、未動程式碼、未做執行期測試
- 過程註記：第一次寫入 PROCESS_LOG 時 PowerShell 雙引號 here-string 的反引號產生 2 個 BEL 控制字元，已發現並以單引號 here-string 重寫該節，重掃 0 筆
### 執行後審核
- 2026-10-25 QA（同一 subagent）APPROVED：獨立重算還原雜湊相同、4 指標路徑可解析、三檔控制字元 0 筆。
- 備註：執行期間 gf2/runtime/wait-click-fails.md 與 ankulua-gf、nikke 的 STATE／items／PROCESS_LOG 另有異動，屬同時進行的 /game-log-review 作業，不是本 plan 的寫入（以時間戳與內容判斷，無 git 可驗證）。