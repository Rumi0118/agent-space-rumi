---
name: feedback-edit-fullwidth-halfwidth-char
description: "Edit tool 的 old_string 撞 String not found，第一嫌疑是全形/半形 unicode 字元差（`：` vs `:` / `。` vs `.` / `，` vs `,`）"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: beb620ec-6048-409a-ad95-84256f47c55a
  modified: 2026-08-06T17:54:17.810Z
---

Edit tool 對 old_string 做 exact byte-match：全形冒號 `：`（U+FF1A）跟半形冒號 `:`（U+003A）是**完全不同的字元**，一個字打錯整段 Edit 就 fail with "String to replace not found in file"。

**Why**：2026-08-07 session 對 todo-management CHANGELOG.md 跑 Edit，old_string 打成 `action 名 flat 化:` 半形冒號，實際檔案是 `action 名 flat 化：` 全形冒號——Edit 拋 `String to replace not found` 卡住整個流程；且我在 old_string 前多打了空行也可能觸發，但實際根因是這一個 unicode 差異。SKILL 內文寫中文時使用者/前手常用全形符號，我打字容易切換到半形。

**How to apply**：
- Edit old_string 內含中文段落時，一律**先 Read tool 拿當前實際內容再複製到 old_string**，不要憑記憶輸入
- Edit 撞 String not found 的第一診斷步驟：把 old_string 跟實際檔案內容做 char-by-char 比對，特別看：
  - 冒號 `:` vs `：`
  - 句號 `.` vs `。`
  - 逗號 `,` vs `，`
  - 括號 `(` `)` vs `（` `）`
  - 破折號 `—` vs `-` vs `–`
  - 引號 `"` vs `「」` vs `“”`
- 使用 replace_all 前先確認實際檔案裡的 target 字元格式
