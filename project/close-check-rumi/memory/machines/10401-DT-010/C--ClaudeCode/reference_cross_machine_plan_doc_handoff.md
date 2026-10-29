---
name: reference-cross-machine-plan-doc-handoff
description: 大型多階段 impl 跨機器/跨 session 接力的 PLAN doc 手冊格式；本次 asset-governance v2.0.0 Deferred 實作實戰驗證成立
metadata: 
  node_type: memory
  type: reference
  originSessionId: 59df19a5-cafc-477c-8816-81cad683dd7c
  modified: 2026-08-06T07:27:30.657Z
---

跨機器/跨 session 接力大型 impl 用 **PLAN doc pattern**：把 PLAN 存在 shared git repo（例如 [[reference-synology-git-connection]] 的 `07-plans/<name>.md`——**2026-08-06 起是 `07-plans/`**，來源 top-level dirs 於 commit `ad47b28` 整體右移一位，原本記的 `06-plans/` 已過期，接手前以 repo 實際目錄為準，不要假設固定編號），任何機器/任何 agent 都能從該檔獨立接手任何一階段。

**PLAN doc 必備結構**：

- §0 使用本文件（接手 SOP）：pull latest → 找 Not-Started stage → 更新 status → 執行 → commit → push；含檢查清單（環境驗證命令 + 失敗處理）
- §1 路徑約定（machine-neutral placeholders：`${SKILL_HOME}` / `${SETTINGS_JSON}` / `${SHARED_GIT_ROOT}`）
- §2 **State Tracker** 表：一列一 stage，欄位 = 名稱 / Status（⬜/🟡/✅/🔴）/ Owner / 完成日期 / Blocking
- §3 **Session Log**（append-only，每次接手新增一條）：date / machine / stages worked / outcome / handoff notes
- §4-N 每 stage 一節：目標 + 逐步指令 + evidence + 完成後動作
- §Appendix：權威 spec / 定案依據 / delta 摘要

**硬規則**：
- 禁依賴 MEMORY（下一台機器沒有）
- 禁依賴本機 state 檔（`_state/*.json` 只是 workflow 執行狀態）
- 禁跳階段
- 禁改設計（發現問題寫 Session Log blocker、停下等 user 裁決）

**Why**：本次 `asset-governance v2.0.0 → v2.0.1` 實戰（PLAN doc `06-plans/asset-governance-v2.0.0-deferred-impl.md`）2026-08-01 早上 fable-5 起手、9:34 交接 opus-4.7 raykuo、6 個 Stage 全跨 session 完成、12 個 Session log entries 記錄接力過程；證明 pattern 成立。

**How to apply**：下次遇到「單 session 做不完的大型多階段 impl」時（例：跨檔案的 script rewrite、多 batch 的內容生成、需要跨機器驗證的實作），別直接開工——先寫 PLAN doc 到 shared repo，然後任何機器/session 從那接手。單機單 session 能收工的小 task 不必套用這個 pattern。
