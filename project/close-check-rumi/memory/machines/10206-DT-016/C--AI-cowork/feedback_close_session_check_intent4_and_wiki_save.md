---
name: feedback-close-session-check-intent4-and-wiki-save
description: /close-session-check Intent 4（Local leftover）處理順位；以及做完整個 /close-session-check 後要接著跑 /wiki-save
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 4a9da68d-e2c9-41ef-92ac-c5a88bab5b44
  modified: 2026-09-11T18:36:34.180Z
---

**Intent 4 | Local leftover 的處理順位**：
1. 有價值的內容 → 依 `TAXONOMY.md` 封存到 synology git（不是隨手丟 tmp）；`archive-plan` verb 的正確兩步用法見 [[intent-4-default-archive-per-taxonomy]]
2. 封存完成後，本地檔案直接刪除（不留 archive 副本，見 [[feedback-delete-no-archive]]）
3. 遇到刪除動作被 permission-lifecycle hook 擋下、且使用者當下沒有明確要求正式封存的情況 → 把該內容移到 tmp 資料夾，不強行繞過 hook、也不當場逼問使用者

**Why**：使用者在 2026-09-11 這次 session 明確給出這個處理順位，取代之前臨場判斷（例如直接問使用者要不要刪、或放著不管）。核心精神：先判斷「有沒有價值」決定要不要走 TAXONOMY 封存，而不是預設一律刪除或一律留著。

**How to apply**：往後每次 `/close-session-check` 的 Intent 4 段落，列出項目時就依此順位分類建議動作（封存 / 刪除 / 移至 tmp），不要臨場想別的處理方式。

---

**`/close-session-check` 收尾後自動接續 `/wiki-save`**：

當 `/close-session-check` 四個 Intent 都已被使用者處理完畢（不再有待決定項目）時，主動執行 `/wiki-save`，不需要使用者再額外提醒。

**Why**：使用者希望 session 收尾是一條龍——先掃四個 Intent、使用者處理完，再把本次 session 值得留下的踩雷/決策沉澱進個人 wiki，不要漏掉最後這一步。

**How to apply**：`/close-session-check` 輸出的待決定項目全部被使用者回覆處理（或回覆「沒有要處理的」）之後，下一步直接呼叫 `/wiki-save`，不用再問「要不要順便存 wiki」。
