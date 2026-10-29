---
name: feedback-ps1-utf8-json-read
description: "PS 5.1 Get-Content -Raw 讀 BOM-less UTF-8 JSON 遇 CJK 會截斷；必須用 [IO.File]::ReadAllText"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 864af732-ef7a-43a2-996a-47d3b02cd37f
  modified: 2026-08-17T18:45:53.184Z
---

PowerShell 5.1 的 `Get-Content -Raw` 在 BOM-less UTF-8 JSON 檔遇到 CJK 內容時，會用系統 ANSI codepage（CP950）解讀，導致 CJK 字元截斷，JSON 解析後欄位遺失。

讀 JSON 一律改用：
```powershell
$content = [IO.File]::ReadAllText($path, [Text.Encoding]::UTF8)
$obj = $content | ConvertFrom-Json
```

**Why:** execute-item coverage-pass.ps1 bootstrap 時發現：用 `Get-Content -Raw` 讀 purpose snapshot（含 CJK 內容的 JSON），todo-management 從 17 個 bullet 縮水成 15，asset-set 從 27 縮水成 11，導致 coverage-pass 只生成 24 個 cov-* items 而非 41 個。改用 `[IO.File]::ReadAllText` 後正確還原全部 bullet。

**How to apply:** 任何讀取可能含 CJK 的 JSON / JSONL 檔，禁用 `Get-Content -Raw`，改用 `[IO.File]::ReadAllText(path, [Text.Encoding]::UTF8)`。此規則也適用於讀 execute-item context JSON、TODO JSON、任何 SKILL/KNOWLEDGE 相關結構化資料。
