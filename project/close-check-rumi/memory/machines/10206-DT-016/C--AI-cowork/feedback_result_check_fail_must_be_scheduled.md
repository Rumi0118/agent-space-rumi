---
name: feedback-result-check-fail-must-be-scheduled
description: 成果檢查的 FAIL 不可用「沿用」「本輪未重判」帶過，必須排成下一輪的修正工作項，直到重判 PASS
metadata:
  node_type: memory
  type: feedback
  originSessionId: 54febce9-82eb-4517-aacb-9805b0f322ae
  modified: 2026-10-19T03:25:47.065Z
---

成果檢查（如 RESULT-CHECK）本身只檢查不修正。所以每個 FAIL 項目都要由規劃者明確排進某一輪的修正範圍，並在修正後重判；回報時不可寫「沿用上次結果」來掩蓋一個已知 FAIL。

**Why:** 2026-10-19 synocam-web-ui-autotest：第 3 項（I～N 欄不得有日期歷程）自 2026-10-16 起 67 列 FAIL，之後每輪只寫「本輪未重判」，我還回報「試算表沒改過，沿用 r8」，使用者在 N8 看到大量歷程才發現從沒修。使用者原話：「成果檢查應該要把這些都修正好才對，為什麼沒有改好」。

**How to apply:** 每輪寫成果檢查結論時，列出每一項的「目前 FAIL 數 → 哪一輪修 → 修完重判」；沒排進任何一輪的 FAIL 就是漏項。相關：[[feedback-dont-bounce-work-as-decision]]。
