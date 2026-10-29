---
name: feedback-contract-review-literal-convention-check
description: 審 Contract 時，target path 若引用既有慣例檔（如 wiki-save 的檔名格式），要實際 grep 慣例字串核對，不能只憑印象目測
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 5a68f051-d7c4-4d13-a0b2-fa737e0130b5
  modified: 2026-09-06T09:04:21.317Z
---

Contract 起草／審核階段，若某個 target path 或 outcome statement 聲稱遵循某份既有規範檔的慣例（例如 `wiki-save` SKILL.md 規定 inbox 檔名格式含 `-HHMMSS`），審核者要實際打開那份規範檔、把字面格式跟 target 字串逐字核對，不能只憑印象覺得「看起來對」就放行。

**Why**：`ask-chatgpt-web-knowledge-retire` 專案的 Contract 連過 4 輪 QA 審核（每輪都很仔細核對 path 字串是否跟 `targets` 一致），卻沒人發現 inbox 檔名本身違反 `wiki-save` 自己規定的 `session-<YYYYMMDD-HHMMSS>-<主題>.md` 格式（少了 `-HHMMSS`）。原因是審核焦點放在「Contract 內部一致性」（verification 裡的 path 是否等於 targets 裡的 path），沒有另外一步「Contract 引用的外部慣例是否真的被滿足」。這兩者是不同的檢查維度，容易漏掉後者。

**How to apply**：起草或審核 Contract 時，凡 outcome statement 提到「依照 X 的慣例」，額外加一步：實際開 X 檔案，把慣例的字面格式（例如檔名 pattern、frontmatter 欄位順序）跟本次要用的實際字串並排比對，而不是憑對 X 的記憶或印象判斷「應該有照做」。這步可以直接寫進 Contract 的某個 audit outcome 裡，變成可稽核的一步，而不是審核者腦內默默核對。

發現此類 gap 若已成既定事實且改動成本大於效益（如本例：改檔名純屬 churn），可判定為 non-blocking 教訓記錄，不必因此重做整個專案。
