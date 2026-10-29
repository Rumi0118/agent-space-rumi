---
name: feedback-rule-objection-as-item-not-ask-bypass
description: 對規則有意見時另開 item 記錄待日後審查；不得向使用者提出「要不要授權跳過/降級規則」的選項
metadata:
  node_type: memory
  type: feedback
  originSessionId: 128f62c6-b538-460e-a888-a29111f2ac21
  modified: 2026-10-09T19:59:08.141Z
---

使用者原話（2026-10-10）：「對規則有意見就另外記錄 item / 之後再來審查判定規則是不是合理 / 不要慫恿我命令你去違反規則」

起因：/project-run 卡在結構性 Blocker（execute-item tests/self、§11 無 STATE.md）後，我在回報裡列了「是否限縮範圍改判 Tier 2 避開 Blocker」「是否補 STATE.md」「是否以 agent-workspace commit 代替」等選項，等於誘導使用者下令繞過規則。

**Why:** 規則合理與否要另外審查；在執行當下把繞過規則包裝成選項丟給使用者，會讓規則在沒經審查的情況下被個案破例。

**How to apply:**
- 遇到規則做不到或覺得不合理 → 照規則停下，在規則所屬的維護專案（例如 project-run 相關規則 → agent-workspace `asset-maintain/project-running-maintain/items/` + STATE.md 待辦索引）另開 item，只記觀察、證據、影響、待審查的問題。
- 回報時只說「卡在哪條規則、已記錄成哪個 item」，不提供「授權跳過/降級/改判」選項。
- 相關：[[feedback-no-self-granted-rule-exceptions]]
