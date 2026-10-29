---
name: feedback-ps1-utf8-bom-required
description: 這台機器（CP950 Traditional Chinese）上含 CJK 字元的 .ps1 檔必須寫 UTF-8 BOM，否則 PowerShell 5.1 parse 錯誤崩壞
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 47806c7c-4b1b-4f96-b6d0-5d584c0f3413
  modified: 2026-07-31T04:52:55.602Z
---

含 CJK 字元的 PowerShell `.ps1` 檔在這台機器（CP950 Traditional Chinese）**必須寫 UTF-8 with BOM**，否則 PS 5.1 會把 UTF-8 CJK bytes 用 CP950 解碼、語法錯亂到 parse fail。

**Why**：Windows PowerShell 5.1 讀 `.ps1` 沒 BOM 時用系統 ANSI codepage（本機 CP950）。UTF-8 CJK bytes（3 bytes/字）解成 CP950 會產生亂碼字符，一旦這些亂碼落在 string literal 或 heredoc 邊界，就把 `"` `(` 對消掉，parser 從那行整段炸掉。實際發生於 2026-07-31 建 todo-manager v4，Write 工具預設不加 BOM，line 317 `$block.Add("  原文：")` 被誤讀導致 line 318 parse fail「Missing ')' in method call」。

**How to apply**：
- 產生 `.ps1` 檔（含 CJK 註解或字串）時，用 `[System.IO.File]::WriteAllText($p, $content, [System.Text.UTF8Encoding]::new($true))` — 那個 `$true` 是 emitBOM。
- 若已用 Write 工具寫過（無 BOM），用同一段程式碼 re-write 加 BOM，不用重編內容。
- 純 ASCII `.ps1` 沒 BOM 也 OK（PS 讀 CP950 對 ASCII bytes 無影響），但為避免將來加 CJK 忘記回頭補 BOM，建議 CJK 相關工作一律加 BOM 保險。
- 檢查：`[System.IO.File]::ReadAllBytes($p)[0..2]` 應為 `ef bb bf`。

**適用範圍**：
- 本機 CP950 環境下所有 `.ps1` 寫入場景
- `synology-git-backend.ps1` v1.0.0 也是 UTF-8 no-BOM 寫的，但目前 code 路徑不觸發 CJK 字串解析（CJK 都在 comment），暫未爆——若未來加 CJK string literal 就會炸。次要 followup：把它也補 BOM。

**與其他 memory 的關係**：
- [[reference-synology-git-commit-gotchas]] 提過 BOM 對 commit message 的影響（不同場景），本 memory 專講 script 本體。
