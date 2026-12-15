---
name: feedback-report-section-content-placement
description: "WorkPlus/structured report sections must each hold their own actual content, never a cross-reference pointer to content housed in another section"
metadata:
  node_type: memory
  type: feedback
  originSessionId: f877567c-67de-426c-b952-d62e309eaa19
  modified: 2026-12-14T02:22:33.317Z
---

寫 WorkPlus 六段式驗證留言（或任何有命名區塊的結構化報告）時，每個區塊必須放「屬於它自己」的實際內容，不可用一句指向其他區塊的話代替（例如 `[Extended verification]` 寫「見上方 [Verification steps]...」）。

**Why:** 使用者在 NANO-6278 草稿審查時明確糾正：「這樣寫不對，該是哪一個區塊就放哪個區塊，改一下，而且以後不要再發生」——這是明確、可類推到未來所有同類報告的規則，不是一次性修正。

**How to apply:** 下筆前先判斷每段內容「本質上屬於哪個區塊」再放進去，而不是先寫完整段敘事再補一句指標性文字串連。例如：必要步驟的逐步執行結果 → `[Verification steps]`；超出必要步驟之外的延伸調查／補充驗證（根因排查、額外邊界測試等）的實際內容 → `[Extended verification]`；範圍認定／與負責人確認的結論 → 依內容性質放進 `[Extended verification]` 或 `[Test result]` 的理由說明，而非另立一個指標性章節。寫完後自我檢查：有沒有任何區塊只有一句話在「指向」別處，而不是自己的內容。
