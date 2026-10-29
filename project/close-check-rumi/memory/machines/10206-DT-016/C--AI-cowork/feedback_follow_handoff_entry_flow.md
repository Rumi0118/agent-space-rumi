---
name: feedback-follow-handoff-entry-flow
description: "接手/續做既有專案時要嚴格走入口機制（讀 MEMORY → Read handoff），不因當前 context 還在就 skip"
metadata:
  type: feedback
---

接手／續做既有專案時，即使當前 session context 還在，也要走「入口機制」而不是靠 context 快進。

**入口機制**：
1. 讀 MEMORY 找到專案 pointer（reference-* memory 條目）
2. 依 pointer 讀 handoff / process log / MAP.md
3. 依 handoff 明確指示開工

**Why**：交棒機制的價值在「跨 session 也能 work」，只在 fresh session 觸發不算真正驗證。若 handoff 本身有問題（過期、缺步驟、指令錯），只有走一遍才會發現。Context 內容和 handoff 檔案可能有隱性 drift，走一遍才會顯化。這個 preference 在 QA wiki 專案續做 Segment B 時使用者明確 correct 過——當時我以為 context 都在就直接發 tabs_context，被中止並要求走入口。

**How to apply**：
- 使用者說「繼續 <專案>」「續做 <segment>」「接手 <asset>」等接手語 → 觸發入口機制
- 不要用「我 context 都在」跳過 Read handoff
- 至少 Read 一次 handoff 檔（確認內容仍有效 & 讓使用者看到入口 work）
- 若 handoff 內容與 context 有出入 → **以 handoff 為準**（drift 從我這邊修正）
- 若專案沒 handoff 但有 MEMORY reference → 至少 Read reference + MAP.md（如專案有）
