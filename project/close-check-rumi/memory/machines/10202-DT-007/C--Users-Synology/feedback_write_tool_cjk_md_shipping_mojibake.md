---
name: feedback-write-tool-cjk-md-shipping-mojibake
description: Windows Write tool 對含 CJK 的 .md 檔案 authoring 會產生 UTF-8-valid 但 semantically-random 的 mojibake，本機 rendering 可能容忍但 shipping 到 remote 後別台機器讀出亂碼；需 byte-verify after Write。
metadata: 
  node_type: memory
  type: feedback
  originSessionId: c0de4944-845e-4b17-a819-3779365f8791
  modified: 2026-08-07T17:49:42.201Z
---

Windows 環境（CP950 locale）Write tool 對含大量 CJK 的 `.md` authoring 有 encoding 陷阱：檔案寫入時 CJK 字元被錯誤轉碼——bytes 仍是 valid UTF-8、但 codepoints 落在 PUA 區間（U+E000–U+F8FF）或錯亂的 CJK 子集，成為 mojibake。本機某些 renderer 容忍會顯示成合理中文，但 shipping 到 remote / clone 到別台機器後讀出亂碼。

**Why**：2026-08-08 修 delegation-maintenance v1.1.0 時發現 v1.0.0 promoted 版本的 README/PURPOSE/CHANGELOG 三檔內容幾乎每個中文字都是 mojibake（U+96FF 雿、U+8F3B 輻、U+E705 等亂碼），SKILL.md 內部 `本機實體位置` 三處也被替換成 `祆撖阡?雿蔭` 類 PUA-mixed 序列。已 shipping 到 remote commit f027171、影響任何 clone 該版的機器。修正動作：v1.1.0 完全重寫三檔、SKILL.md 手動 patch 三處 CJK + 38 個章節標記由 U+79AE `禮` 修回 U+00A7 `§`。

**How to apply**：
- 產出含 CJK 的 SKILL / README / PURPOSE / CHANGELOG / doc 後、進 asset-governance Step 13 validate-staging 前，**必做 CJK sanity spot-check**：
  - `[IO.File]::ReadAllText(<path>, [Text.UTF8Encoding]::new($false))` 讀回
  - Regex 找 first CJK sequence，取 codepoint
  - 若 codepoint 在 U+E000–U+F8FF（PUA）或非常見的 CJK 子集（例如 U+9xxx 系列出現在該是 U+4F7F/U+8AAA 的位置），判定 mojibake
- 發現 mojibake **不要**用 Write tool 重寫（會複製 bug）——改用 PowerShell `[IO.File]::WriteAllText(<path>, <content>, [Text.UTF8Encoding]::new($false))` 直寫 bytes；heredoc `@"..."@` 內的 CJK 在 PowerShell terminal input 通常保 UTF-16 correct，寫檔會落成正確 UTF-8
- asset-governance Step 11 self-sufficiency-check 可加一條 boolean audit `cjk_bytes_verified` 供 zh-* 語言的資產宣告；未來若成常態考慮進 SKILL body
- **Edit tool 不受此 bug 影響**（it edits raw bytes not through the encoding path）；小改用 Edit、整檔重寫走 PowerShell WriteAllText

**適用範圍**：Windows CP950 locale + Claude Code Write tool + 大量 CJK 內容。Windows 英文 locale 或非 CJK 內容不觸發；macOS/Linux Write tool 未實測但同源 tool 可能同樣有問題（未證實）。相關但不同的既有 feedback：
- `[[feedback-ps1-utf8-bom-required]]`：.ps1 CJK 需 BOM 才能被 CP950 環境 PowerShell parse——這是**執行時**問題、本 feedback 是**authoring 時**問題
- `[[feedback-ps-getcontent-raw-ets-wrapper]]`：Get-Content -Raw ETS wrapper——input-side encoding 話題不同
