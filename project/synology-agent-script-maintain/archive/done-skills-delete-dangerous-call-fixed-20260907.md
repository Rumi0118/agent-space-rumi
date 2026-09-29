---
source: STATE.md
source_heading: "2026-09-06 新增待辦：F-O1-1 `synology-agent-workspace.ps1` 的 `skills-delete` 仍為危險三段式呼叫，需重新設計成原子操作 —— 已於 2026-09-07 完成"
original_date: 2026-09-06
status: done
---

## 2026-09-06 新增待辦：F-O1-1 `synology-agent-workspace.ps1` 的 `skills-delete` 仍為危險三段式呼叫，需重新設計成原子操作 —— 已於 2026-09-07 完成

**完成摘要（2026-09-07）**：依 `07-plans/skills-delete-atomic-remove-commit/skills-delete-atomic-remove-commit.md` Contract（`/project-run` 流程，QA subagent 審核核准）執行，下方待辦 5 條全數落實：新增原子 `remove-commit` action（`03-skills/tools/synology-git-backend/`、`06-utils/claude-tools/` 兩個 git-tracked 部署點，以及 `C:\Users\User\.claude\tools\synology-git-backend\synology-git-backend.ps1` 本機 seed copy 三處同步）取代原本獨立的 `write`→`remove`→`publish` 三段式呼叫，`Do-SkillsDelete` 改為呼叫單一 `remove-commit`（`-Paths` 帶入封存路徑）；端到端驗證涵蓋 happy path（單一 commit 同時含刪除與封存新增）、idempotent 重複呼叫、push-失敗只警告、併發搶鎖、以及第三方併發修改原路徑不影響 `remove-commit` 完成等情境。**真實端到端測試過程中發現並修正兩個原設計沒抓到的真實 bug**（taxonomy 檢查對目錄路徑誤判、noise-guard 對目錄 pathspec 誤判為 scope 外雜訊——皆已修正並重新驗證，詳見 Contract commit `003731a`/`5e7e16b` 與 Evidence 段落）；既有 17 個既有 action 逐項回歸稽核（含 3 項共用元件真實回歸呼叫）全數 PASS，無回歸。完整 Evidence（逐 target `git merge-base --is-ancestor` 可達性 + `git show` 逐字 diff）見該 Contract檔案的 `## Evidence` 段落。

下方原始待辦五條與 disposition: defer 記錄保留原樣不覆寫，僅供歷史對照（該次 defer 判斷本身正確，本條目是被 defer 出去的獨立任務，現已完成）。

**來源**：`20260830-sgb-lock-closure-decision` Contract（`07-plans/20260830-sgb-lock-closure-decision/20260830-sgb-lock-closure-decision.md`，round4 QA 核准，commit `69b9b35`）O1 全樹稽核發現（finding `F-O1-1`），O2 判定 disposition: defer。

**現象**：`03-skills/tools/synology-agent-workspace/script/synology-agent-workspace.ps1` 的 `skills-delete` 函式（172/177/212/215/218 行）內部依序呼叫 `list`→`list`→`write`（212）→`remove`（215）→`publish`（218），三個獨立的 mutating 動作（write/remove/publish）之間各自獨立取放鎖，中途任一步驟失敗（例如 remove 成功但 publish 失敗、或 process 在某一步之間被中斷）都會讓 remote 工作樹停在不一致的中間狀態，沒有任何回滾機制。

**為何本次 Contract 判定 defer（非本 Contract 範圍內低成本可完成）**：Contract O2 明確要求「若評估結論是遷移非本 Contract 範圍可完成之低成本工作，方可判 defer，且須附上為何」——評估結論是：`skills-delete` 要改成原子操作，必須先決定「刪除語意」本身怎麼設計，不是把三個既有呼叫包一層 try/catch 就能解決，需要另開 Contract 走 `/asset-set` + `/execute-division`，不適合在收尾任務裡臨時塞入。

**設計參考**：`synology-git-backend.ps1` 已有的 `write-commit` action（`07-plans/synology-agent-workspace-atomic-write-commit/` Contract 完成，見本檔案上方「新增『單檔原子讀取-比對-覆寫-commit』動作」段落）是同一類問題（多 session 併發、跨呼叫邊界的一致性）已驗證過的解法模式——「fetch 最新內容→比對 baseline→套用新內容→寫入→commit(+push) 一次呼叫全包」。`skills-delete` 的原子化應該參考同一個模式，設計一個新的 remote-side 動作（例如 `skills-delete-commit`，或評估擴充既有 `remove`/`write-commit` 使其原生支援刪除場景），而不是繼續在呼叫端組合三個獨立 action。

**待辦**：
1. 決定新動作命名與介面（比照 `write-commit` 的介面慣例：單一資源為單位，衝突偵測失敗直接 hard-fail 交還呼叫端，不自動重試/自動合併）。
2. 在 `synology-git-backend.ps1`（remote 兩個 git-tracked 部署點 `03-skills/tools/synology-git-backend/`、`06-utils/claude-tools/`）新增該動作，或評估擴充既有 `write-commit`/`remove` 使其原生支援刪除語意。
3. 改寫 `synology-agent-workspace.ps1` 的 `skills-delete` 函式呼叫新動作，移除現行三段式 `write`→`remove`→`publish` 組合呼叫。
4. 端到端驗證：至少涵蓋 happy path，以及刻意中斷中間步驟（模擬 process 中途被中止）確認不會留下不一致的中間狀態、或至少能被下一次呼叫正確偵測並拒絕。
5. 走正式 `/project-run` 流程（Contract → QA subagent 審核 → 執行 → 執行後審核），不要原地直接改 governed script。

**disposition: defer**（本次 `20260830-sgb-lock-closure-decision` Contract 評估後判定超出範圍，見該 Contract O2 段落理由）。

---

