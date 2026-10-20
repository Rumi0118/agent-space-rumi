---
狀態: 待辦
日期: 2026-10-20
來源: 使用者撰寫（原檔名 items/new-spec.md，2026-10-20 依命名慣例改名，以下原文逐字保留）
規格: ../Synology-git-backend-SPEC.md
---

# synology-git-backend 依 Synology Git Publish Contract 改成固定發布流程

請在既有專案中落實 `Synology Git Publish Contract`。

### 工作目標

解決 Agent 每次 Git commit/push 都需要反覆嘗試 action、切換指令、處理 permission prompt、猜測發布狀態及重複驗證的問題。

目標是讓既有 `synology-git-backend` 提供固定、可驗證、可恢復的發布流程，降低不必要的操作及 token 消耗。

### 執行要求

1. 先閱讀目標專案的 `README.md`，確認完成條件。
2. 稽核 `synology-git-backend.ps1`、`SKILL.md`、相關測試、permission hooks、呼叫端及 repo 實際發布拓撲。
3. 特別調查：
   - `sync-upload-ahead -DryRun` 是否真的有預演效果。
   - `publish -Paths`、`-IgnoreNoise`、`-Force` 的實際範圍與安全差異。
   - 已 checkout 的非 bare repo、雙跳發布及各 repo transport 的差異。
   - 權限 hook 與 SKILL 規定的合法呼叫形式是否一致。
   - 發布成功、部分成功、回應遺失及重試時，是否會產生重複 commit 或錯誤成功訊息。
   - 是否存在可由固定契約取代的重複診斷與人工決策。
4. 先提出已證實的缺陷、對應證據、最小修正方案及驗收測試，再開始修改。
5. 優先修正既有 action、結果格式、錯誤處理、呼叫契約及測試。只有證明既有能力不足時，才新增最小必要能力。
6. 不得只增加自然語言規則而不測試程式行為；不得另建平行發布引擎或重複狀態管理系統。
7. 不得把 `-Force` 當通用解法、不得假設 `-DryRun` 有效，也不得為了通過發布而清理、覆寫、stash、reset 或提交其他 Agent 的變更。
8. 不得擴大 permission allow rules 來消除提示。權限拒絕時應先確認合法呼叫形式及拒絕原因。
9. 修改後同步更新必要文件與測試，執行相關回歸測試，並以實際證據驗收。
10. 不要為了驗證而擅自發布到真實遠端、操作其他 Agent 的檔案或執行破壞性動作。需要授權時先停止並提出明確請求。

### 完成條件

- 有一套明確的發布生命週期、action 選擇規則、停止條件及完成條件。
- Dry-run 的真實行為已被證實，且若宣稱為預演，就有零副作用保證。
- 範圍外變更不會被意外提交或修改。
- 權限拒絕及發布失敗不再引發無限嘗試。
- 發布結果能區分完整成功、已同步、阻擋、失敗及部分成功。
- 重試前會先查明實際狀態，避免重複提交。
- 關鍵行為有自動化測試，文件、實作及 hooks 一致。

請依照專案既有 Contract → Plan → Execute → QA 流程執行；Contract 與 QA 不可省略，Plan 與 Execute 的工作量依任務複雜度決定。

先完成只讀稽核及計畫，再依計畫實作。若發現原規格與實際架構衝突，先列出證據與最小修正建議，不得自行擴大範圍。

最終回報只需包含：已證實的根因、實際修改、測試結果、尚未解決的阻擋，以及是否已完成真實發布驗證。不得把未執行的驗證描述成已通過。

## 追記（2026-10-20）：文件整理與後續範圍

- 規格本文：專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract，基準 v2.17.1），已登記為本專案核心參照文件。
- 本項之後的工作：(1) 只讀稽核＋計畫（含上方「特別調查」各點），先提已證實缺陷、證據、最小修正與驗收測試；(2) 依 SPEC 修改 `synology-git-backend`；(3) 比照 `agent-framework/commands/gate-maintain.md` 建立「每次修改 synology-git-backend 都檢查是否符合 SPEC」的檢查。
- 可能被本項涵蓋的既有待辦（本項落地後逐一重驗，能結案者結案，不在此先行判定）：
  - [[todo-publish-helper-filemap-message-baseline-20261019]]
  - [[todo-sync-upload-ahead-eol-20261019]]
  - [[todo-sync-upload-ahead-long-deletepaths-and-failed-run-basehash-20261018]]
  - [[todo-upload-ahead-nas-toctou-and-uncommitted-wip-20261007]]
  - [[todo-upload-ahead-squash-messages-and-lone-cr-20261016]]
  - [[todo-publish-local-framework-commit-via-sync-upload-ahead-20261018]]
  - [[todo-publish-changed-files-wrapper-and-allow-rule-sync-20261016]]
  - [[todo-governed-asset-publish-closing-sequence-20261016]]
  - [[todo-nas-item-file-publish-wrapper-20261008]]
  - [[todo-backend-read-before-write-guard-and-rename-state-one-commit-20261016]]
  - [[todo-backend-merge-ff-action-20261015]]
  - [[todo-backend-v2130-test-gaps-and-remove-commit-scope-20261007]]
  - [[todo-backend-v2130-other-deployment-copies-sync-20261007]]
  - [[todo-remote-run-workscript-nonbare-push-20260911]]
  - [[todo-agent-framework-push-sidebranch-bare-name-20261003]]
  - [[todo-agent-framework-sidebranch-push-ff-merge-20261011]]
  - [[todo-command-template-read-edit-write-publish-flow-20260923]]
  - [[todo-ssh-heredoc-backtick-silent-corruption-20260930]]
  - [[todo-backlog-backend-roundtrip-breaks-newline]]
