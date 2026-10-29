---
name: feedback-token-spend-not-self-observable
description: 主 session 無法自我讀取當前累積 token spend；量 token 節省類需求要靠外部 monitor
metadata: 
  node_type: memory
  type: feedback
  originSessionId: ea1b963b-466b-492e-8d9d-5ff8b94d94b4
  modified: 2026-08-07T17:01:54.118Z
---

主 session 無 API 可讀取「本 session 目前累積花了多少 token」。任何「量 token 節省 / 對比 baseline / 顯示成本」類需求，主模型只能陳述架構層變化（例如「沒喚起 subagent、沒載入 registry SKILL」），不能報實際數字。

**Why**: 2026-08-08 跑 delegation-simplify Phase 6 T1-T4 dispatch 測試時，delegation-maintenance SKILL §3.7 spec 寫「compare token spend to the pre-migration baseline (~16K/session)」。實際跑完 4 個 test，主模型只能觀察 dispatch pattern（哪個工具被喚起）但無法查閱累積 token；「4/4 dispatch PASS」和「省了多少 token」是兩件事。

**How to apply**:
- 收到「量 token spend / 對比 baseline / 顯示 session 成本」類需求 → 先明說主模型無法自檢
- 建議用外部工具：[Claude] usage-monitor（本 repo TODO 群下有多條開發項）或其他 vision+OCR 監控
- 「架構意圖已達成」（沒喚起 heavy subagent、沒載入不必要 SKILL）可作為 proxy signal，但要明說這只是架構層對比、非實際 token 對比
- 撰寫類似 spec 時避免「compare token spend」這種要求主模型自檢的驗收條件；改成「驗證 dispatch pattern」+「outside monitor 量」兩步驟
