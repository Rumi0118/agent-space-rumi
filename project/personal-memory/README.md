# personal-memory-Rumi

## 這是什麼

存放使用者（Rumi）指定要備份進 repo 的個人 MEMORY 條目全文快照，供跨機／跨 session 查閱。每則 MEMORY 存成 `items/<slug>.md`，內容為使用者要求存檔當下的條目原文，不做摘要或改寫。

## 使用方式

- 使用者指定「把某個 MEMORY 存進來」時，建立或更新對應的 `items/<slug>.md`。
- `slug` 沿用該 MEMORY 在其來源（如 `close-session-check/SKILL.md` KNOWLEDGE INDEX、本機 MEMORY 檔）裡的條目名稱。
- 每個 item 檔案開頭記錄來源出處與存檔日期，本體逐字保留原文。
- 這是備份/查閱用途，不是該 MEMORY 的權威本體——若來源之後更新，此處不會自動同步，需使用者再次要求存檔才更新。
