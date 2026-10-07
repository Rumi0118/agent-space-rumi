---
source: STATE.md
source_heading: "2026-09-12 新增待辦：2026-09-11 addendum 對「三個舊 CLI 是否已退役」的記載已與現況出現落差，需另案完整重確認"
original_date: 2026-09-12
status: todo
disposition_note: disposition: defer
---

## 2026-09-12 新增待辦：2026-09-11 addendum 對「三個舊 CLI 是否已退役」的記載已與現況出現落差，需另案完整重確認

**來源**：`state-md-full-scope-land` Contract（`07-plans/state-md-full-scope-land/`）第二輪執行過程中，qa-coverage-verifier 對已發布 Evidence 判定 REQUEST CHANGES，指出 O1 的 60 項 coverage-pass 結果中有 7 項是 Python 腳本層級強制覆寫成 RED、與獨立重跑對應 `.ps1` artifact 的實測結果不一致。針對其中 `cov-synology-agent-workspace-maintain-4`（對應下方「待辦」小節 script-steward.ps1 廢棄一項）逐一查證後，發現的落差記錄如下。

**發現的矛盾**：本檔案下方「待辦」小節（2026-09-11 之前寫入的既有記錄，見 `- [ ] script-steward.ps1 廢棄（確認 agent session 不再直接呼叫）`一行）當時的敘述前提是「script-steward.ps1 本機仍是 v1.6.0 活體、todo-management 唯一消費者」。本次（2026-09-12）直接對檔案系統查證：

- `script-steward.ps1` 在 `~/.claude/skills/`、`06-utils/claude-tools/`、`C:\ClaudeCode\work-script\`（含 `_archive`/`_retired` 子目錄）**均查無任何存在副本**，使用者本人亦於本次任務對話中明確確認「script-steward 已退役」。
- 但 `todo-management` 本身（原記載為 script-steward 的消費者）在本機 `~/.claude/skills/todo-management` 只是一個**目標路徑已不存在的失效 symlink**（連到 `03-skills/behaviors/todo-management`），且 `08-archive/` 底下能找到至少 4 份不同時間點的 `todo-management` 相關封存（`todo-management-archived-20260906.tar.gz`、`todo-management-legacy-archived-20260814.tar.gz`、`todo-management-v2.3.0-archived-20260814.tar.gz`，另有 `todo-management-retirement-*-archived-20260910.tar.gz` 兩份），顯示這一整群（script-steward／skills-manager／todo-sync／todo-management／synology-git-tools 統一入口）的整併與退役，實際上已經歷比 2026-09-11 addendum 所描述更多輪次的變動，細節無法在本 Contract 範圍內低成本完整重建。

**本次處理範圍（使用者明確裁示）**：本次僅記錄上述矛盾發現，**不在本 Contract 內重新盤點或修正下方「待辦」小節 6 個 checkbox 項目的真實現況**——該 6 項目前仍維持既有 `- [ ]`（未勾選）狀態與既有 disposition（defer），視為本次 Contract 已知、刻意延後處理的既存事實，非本次確認動作的缺陷。完整重新確認這 6 項（乃至整個 script-steward/skills-manager/todo-sync/todo-management/synology-git-tools 整併群組）的真實現況，**另開獨立任務處理**，尚未建立。

**disposition**：defer（本 Contract 範圍外；另案完整重確認尚待建立）。

---

