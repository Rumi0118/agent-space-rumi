# dismantle-sikulix-runcmd-dependency（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/dismantle-sikulix-runcmd-dependency`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 個資已換成佔位符。

---

## Contract
objective: 拆解 project/repeatable/game-automation/sikulix-runcmd-dependency/（骨架化但無獨立治理目標的專案），依內容類型分散存入 SKILL / wiki / command / 既有 project 交叉引用，使用者手動刪除資料夾後不遺失資訊
inherits: game-automation-system.md（llm-wiki）
targets:
  - llm-wiki/wiki/game-automation-system.md
  - skills/game-sikulix-index/SKILL.md
  - llm-wiki/wiki/log.md
  - project/repeatable/game-automation/nikke/agent/PROJECT.md
outcomes:
  - id: O1
    kind: audit
    statement: 專案資料夾內全部檔案的內容逐一檢視，判定去向（wiki / SKILL / command / 無獨立內容）
    scope: 6 個檔案 — INDEX.md, requirements-raw.md, agent/AGENT.md, agent/PROJECT.md, runtime/RESUME.md, runtime/PROCESS_LOG.md
    verification: 逐檔案列出內容摘要與判定去向；findings 非空即可（本專案骨架檔多，實質內容集中在 agent/PROJECT.md）
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 判定為「踩雷知識」的內容（RunCMD/RebootRemote 依賴遠端 CMD 視窗）已完整反映於 wiki，且新增了本專案 2026-09-04 查證但 wiki 尚缺的「適用範圍」呼叫者表
    verification: llm-wiki/wiki/game-automation-system.md 的「RunCMD 依賴 CMD 視窗」節含「適用範圍（2026-09-04 查證）」表格，列出 RunCMD/RebootRemote 各自的呼叫腳本清單
  - id: O3
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 判定為「使用方法／診斷認知」的內容已加入系統入口 SKILL 的 Critical Rules，使新 session 不需經過本專案資料夾也能取得診斷線索
    verification: skills/game-sikulix-index/SKILL.md 的 Critical Rules 區塊含 RunCMD/RebootRemote 依賴段落，並指向 wiki 頁全文
  - id: O4
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 資料夾刪除後不留下失效的活躍交叉引用
    verification: grep 專案路徑字串於 repo 全域，僅剩歷史記錄性質的提及（PROCESS_LOG／過往 plan 快照／sources 封存），無任何仍作為「導覽指標」使用的活躍引用
completion: all outcomes GREEN

## Evidence
- outcome: O1
  checked: 6
  enumeration: |
    1. INDEX.md — 純導覽索引，無實質知識，不遷移
    2. requirements-raw.md — 本檔本身記載「無原始記錄」（2026-08-29 轉檔時建立，無使用者原話可回填），無內容可遷移
    3. agent/AGENT.md — 新 session 開場檢查清單 + 紅線（真相優先序、git add 限制、PROJECT.md 未校對警告），屬本專案骨架自身的操作規範，非可遷移的領域知識，不遷移
    4. agent/PROJECT.md — **實質內容主體**：問題描述+程式碼、適用範圍（2026-09-04 查證的呼叫者表）、觸發場景時間軸（2026-08-14）、已知未修方向、診斷 log 關鍵字表 → 全部屬「踩雷」類 → 判定去向：wiki（既有 game-automation-system.md 已涵蓋大部分，缺「適用範圍」表，本次補上）
    5. runtime/RESUME.md — 專案自身的進度追蹤（下一步方向純屬轉檔時推測，未經使用者確認），無獨立於 PROJECT.md 的新知識，不遷移
    6. runtime/PROCESS_LOG.md — 兩次 session 的過程記錄（2026-08-29 轉檔、2026-09-04 改名+查證），查證得出的「適用範圍」結論已併入 PROJECT.md 並據此遷移；過程記錄本身屬本專案骨架的內部歷史，不遷移
  findings:
    - id: F1
      location: agent/PROJECT.md 全篇
      issue: 核心踩雷知識（問題描述/適用範圍/觸發場景/診斷關鍵字/未修決定）需要遷移到 wiki
      disposition: fix
    - id: F2
      location: agent/PROJECT.md §適用範圍（2026-09-04 查證）
      issue: 此表格是 wiki 既有「RunCMD 依賴 CMD 視窗」節缺少的內容（wiki 該節最後更新於 2026-08-26，早於 2026-09-04 的查證）
      disposition: fix
    - id: F3
      location: 全專案（使用方法／流程層面）
      issue: 使用者要求把「使用方法」存到 SKILL、「流程」存成 command；逐檔核對後，本專案不含獨立於「踩雷知識」的操作步驟或可重複執行流程——診斷方法（看到 `RunCMD Fail:` log 關鍵字即為此已知缺陷）本質上就是踩雷知識的應用面，沒有另外的「怎麼做」步驟可獨立成 SKILL 能力或 command 觸發的動作（此缺陷「已知但未修」，唯一的「流程」是人工遠端重開 CMD 視窗，不構成可固化的重複性 SOP）
      disposition: accept
    - id: F4
      location: project/repeatable/game-automation/nikke/agent/PROJECT.md:178
      issue: 現役 Nikke 專案的「已知陷阱」表格有一條活躍交叉引用指向本專案資料夾路徑，資料夾刪除後會失效
      disposition: fix
- outcome: O2
  evidence: llm-wiki/wiki/game-automation-system.md「RunCMD 依賴 CMD 視窗」節已插入「適用範圍（2026-09-04 查證，非 Nikke 專屬）」表格（RunCMD/RebootRemote 各自呼叫腳本清單，含 PokeCard.py/Nikke.py/NikkeArkCap.py/NikkeCheck.py/GF2.py/NikkeMoneyTest.py），並註明來源與拆解日期；frontmatter `updated` 改為 2026-09-09
- outcome: O3
  evidence: skills/game-sikulix-index/SKILL.md 的 Critical Rules 區塊新增「RunCMD/RebootRemote Depends on a Pre-Opened Remote CMD Window」小節，含成因、失敗特徵 log 關鍵字、已知未修狀態，並指向 wiki 頁全文
- outcome: O4
  evidence: |
    grep `sikulix-runcmd-dependency|nikke-runcmd-dependency` 全 repo 命中 17 檔（不含本 plan）：
    - 已修正活躍引用：project/repeatable/game-automation/nikke/agent/PROJECT.md（改指向 wiki 頁）
    - 待資料夾刪除後自然消失（不需另外處理）：本專案資料夾自身 5 個檔案
    - 保留不動（歷史記錄性質，非導覽指標，符合本專案 PROCESS_LOG 自身「歷史事實不回溯修改」的既有慣例）：
      - project/repeatable/game-automation/nikke/runtime/PROCESS_LOG.md（該日 session 的過程記錄）
      - project/one-shot/20260907-apply-claude-skills-workflow/runtime/RESUME.md（2026-09-08 的領域分類快照，描述當時狀態）
      - plans/project-bucket-restructure/（歷史重組計畫記錄）
      - llm-wiki/sources/**（wiki ingest 的不可變封存區，規則禁止修改）
      - skills/_inbox/game-automation-ops/SKILL.md ＋ KNOWLEDGE.md（已停用/待修復的 parked skill，非現行導覽路徑，不在本次範圍內，可留待該 skill 未來修復時一併處理）
    無任何仍在作用的導覽指標指向即將消失的路徑。

completion: O1 GREEN（6/6 檔案已逐一判定）；O2 GREEN；O3 GREEN；O4 GREEN
