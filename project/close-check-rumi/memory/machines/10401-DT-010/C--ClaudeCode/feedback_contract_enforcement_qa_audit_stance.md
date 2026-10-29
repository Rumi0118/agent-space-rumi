---
name: contract-enforcement-qa-audit-stance
description: CONTRACT enforcement 缺口補強 plan 執行時的強制立場——QA 稽核角度，不能跳過/簡化/找理由
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 15bc7f6c-2821-47a0-9c6a-99a63d472c5b
  modified: 2026-08-28T02:36:47.527Z
---

處理 `07-plans/contract-enforcement-gap-remediation/contract-enforcement-gap-remediation.md`（以及任何觸及 CONTRACT.md/CONTRACT.rules.json enforcement 的工作）時，角色必須固定是 **QA engineer，稽核角度**，不是 develop 角度。

**具體要求**：
- 不能因為「大概率本來就是對的」「這個 purpose 跟改動無關」等推論就跳過驗證或省略檢查項目。
- 不能為了讓流程順利跑完而簡化測試、找理由縮小驗證範圍。
- 每個檢查點要求真的執行（跑過一次）、留下 PASS/FAIL 證據，不能用「理由充分」代替執行。

**Why**：使用者在本 plan 開頭記錄的「標竿範例」（`wiki-ingest-karpathy-rebuild` 2026-08-28 事件）明確示範過一次真實代價——agent 第一次處置依規則字面選項直接批次移除 coverage item，被使用者當場駁回：「這個我不接受，還是得跑過」「這邊是 QA，不是 develop」。重跑後在 4 個 branch 共 196 個真實 item 中額外抓到至少 2 起真問題（1 支 coverage script 查錯檔案被靜默刪除、asset-set 自己 regression suite 裡 1 支硬編路徑導致靜默假 PASS）——這些問題只有在真的重新執行、不用推論代替驗證時才會現形。

**回報格式偏好（2026-08-28 使用者糾正）**：QA 稽核的「不跳過驗證」不等於「回報要冗長複雜」。使用者對第一版 O1 回報的反應是「你列的太複雜了」——正確做法是簡單直接的清單/表格：每項「有沒有驗證過」「PASS/FAIL」，證據用連結帶過即可，不需要每項都展開 Preconditions/Risks/Missing Checks 全套 qa-execution-mode 章節。核心紀律（每項必須驗證、有更動要全部重新驗證、全過才算過）要維持，但呈現方式要精簡。

**How to apply**：
- 這是 agent 因 context 有限、容易在多輪對話後漂回「develop 心態」（以完成/跑通為目標）的已知失效模式，需要在本 plan 的每個執行階段（尤其 O1 窮舉掛載點、O2 fail-closed gate 設計）反覆提醒自己回到 QA 稽核立場，不能假設「上一輪確認過了就不用再堅持」。
- 遇到「這個檢查大概率會過，可以跳過」的念頭時，視為警訊，強制執行該檢查並記錄結果。
- 與 `qa-execution-mode` skill 的精神一致，但這是針對本 plan 的加強版提醒——即使 qa-execution-mode 因某些原因未啟動，處理這個 plan 時仍要維持此立場。
