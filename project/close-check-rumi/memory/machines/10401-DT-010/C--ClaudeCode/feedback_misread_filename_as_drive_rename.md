---
name: misread-filename-as-drive-rename
description: 「檔名不太對 請參考其他的檔案」在 E9 link URL context 是指文字裡的檔名，不是要 rename Drive 檔案
metadata: 
  node_type: memory
  type: feedback
  originSessionId: de11ef2b-009f-4972-a3ab-ecbd4e9583f1
  modified: 2026-08-24T04:07:24.654Z
---

使用者說「檔名不太對 請參考其他的檔案」並附上 Panasonic 資料夾連結時，是在說 E9 Checklist 位置欄位的**路徑文字**裡的檔名格式不對，要我去參考同資料夾的其他 checklist 檔名格式。

這不是要我 rename 實際的 Drive 檔案。

**Why:** 使用者只說「我只是要你去改連結網址，怎麼會跑去改檔名」，明確指出這是誤解。把 E9 路徑文字中的 filename 和 Drive 檔名搞混了。

**How to apply:** 當任務是「修 E9 Checklist 位置的連結文字」且使用者說「檔名不太對」，只更新 E9 cell 裡的文字，不動 Drive 檔名。只有使用者明確說「rename 這個檔案」才去 drive_rename。
