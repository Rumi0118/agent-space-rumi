---
name: reference-allow-rules-added-by-lifecycle
description: settings.json 中透過 permission-lifecycle 分析後主動加入的 blanket allow rule 索引，含加入原因，供未來 audit 時判斷是否仍需保留
metadata: 
  node_type: memory
  type: reference
  modified: 2026-07-29T18:13:36.205Z
  originSessionId: c2b530dc-9034-4f5d-b680-8bde3c7bc4fa
---

以下 allow rule 是透過 [[reference-claude-skills-host]] 所指的 permission-lifecycle SKILL 分析發現「重複出現、無對應 rule」後主動加入 `~/.claude/settings.json` 的 `permissions.allow`。稽核時見到這些 rule 不要直接當 stale 移除——先看這裡的 rationale。

**目前 rule 數：30（watermark 2026-07-30）**

---

## `Bash(*AppData/Local/Temp/claude*)`
- 加入日期：2026-07-30
- 觸發資料（2004 筆 log）：Bash tool 存取 session scratchpad 的 `tail`/`cat`/變數賦值累積 61x+ 無 rule（例：`F="/c/Users/Synology/AppData/Local/Temp/claude/C--..."` 61x、`tail -n N /c/Users/...` 多個 variant 共 78x）。
- 涵蓋操作：Bash tool 對 `AppData/Local/Temp/claude` 底下的所有操作（讀 scratchpad 檔案、tail、cat、變數賦值等）。
- 保留判準：只要 Claude 還在用 session scratchpad 就保留。

## `Bash(tail *)`
- 加入日期：2026-07-30
- 觸發資料：`tail -n 20 *` 24x、`tail -n 10 *` 21x、`tail -n 15 *` 15x、`tail -n 5 *` 18x → 四個 variant 共 78x 無 rule，analyzer 建議合併。
- 涵蓋操作：所有 `tail` 命令，主要是讀 log / 讀 scratchpad 暫存檔尾端。
- 保留判準：長期常用的讀取操作，保留。

## `Bash(cat *)`
- 加入日期：2026-07-30
- 觸發資料：exec-log 29x/28v，wildcard 合併建議。
- 涵蓋操作：所有 `cat` 讀檔命令。
- 保留判準：唯讀操作，保留。

## `Bash(echo *)`
- 加入日期：2026-07-30
- 觸發資料：exec-log 36x/28v，wildcard 合併建議。
- 涵蓋操作：所有 `echo` 輸出命令。
- 保留判準：無副作用，保留。

## `Bash(find *)`
- 加入日期：2026-07-30
- 觸發資料：exec-log 22x/22v，wildcard 合併建議。
- 涵蓋操作：所有 `find` 搜尋命令。
- 保留判準：唯讀操作，保留。

## `Bash(sleep *)`
- 加入日期：2026-07-30
- 觸發資料：exec-log 19x/14v，wildcard 合併建議。
- 涵蓋操作：所有 `sleep` 等待命令。
- 保留判準：無副作用，保留。

## `PowerShell(Add-Type -AssemblyName *)`
- 加入日期：2026-07-30
- 觸發資料：exec-log 41x/21v，wildcard 合併建議（最高頻 [NO RULE] 之一）。
- 涵蓋操作：PowerShell 載入 Windows 標準 assembly（System.Windows.Forms、System.Drawing 等），主要是 claude-usage-monitor / claude-allow-click 開發時使用。
- 保留判準：只要還在開發使用 Windows Forms 相關功能就保留。

## `PowerShell(Get-ChildItem *)`
- 加入日期：2026-07-30
- 觸發資料：exec-log 19x/18v，wildcard 合併建議。
- 涵蓋操作：所有 PowerShell 目錄列舉操作。
- 保留判準：唯讀操作，保留。

## `PowerShell(& powershell -ExecutionPolicy Bypass -File "C:\Users\Synology\.claude\scripts\**)`
- 加入日期：2026-07-30
- 觸發資料：exec-log 16x/16v 無 rule，`& powershell -ExecutionPolicy Bypass -File "C:\Users\Synology\.claude\scripts\asset-governance\asset-governance-workflow.ps1" -Action *`。
- 涵蓋操作：`~/.claude/scripts/` 底下所有 script 的執行（包含 asset-governance、以及未來可能加入的其他 script）。
- 為什麼是 rule 而不是包 script：這些本來就已經是 script，Script Gateway 已完成，缺的只是 allow rule。
- 保留判準：只要 `~/.claude/scripts/` 底下還有 script 在使用就保留。

## `Edit(C:\ClaudeCode\projects\**)` / `Write(C:\ClaudeCode\projects\**)`
- 加入日期：2026-07-30
- 觸發資料：path cluster 報 claude-usage-monitor 專案多個子目錄各有 2+ 筆 distinct file 且累積 10x+（src/widget 26x/3f、src-tauri/src/core 12x/9f 等）；CHANGELOG.md 23x 無 rule。
- 涵蓋操作：`C:\ClaudeCode\projects\` 底下所有專案的 Edit 與 Write（含 claude-usage-monitor 及未來專案）。
- 為什麼用專案目錄 wildcard：同一 session 可能橫跨多個子目錄，逐目錄加 rule 效率低、且下次切到其他專案仍會觸發 prompt。
- 保留判準：只要 `C:\ClaudeCode\projects\` 還在活躍開發就保留。

---

## 已移除的 rule

### `Bash(cd *scratchpad*)` — 移除於 2026-07-30
- 原加入日期：2026-07-24
- 移除原因：`PowerShell(*scratchpad*)` 及新增的 `Bash(*AppData/Local/Temp/claude*)` 已完整涵蓋 scratchpad 存取，此條為冗餘子集。
- 執行日誌驗證：top 25 patterns 未出現，確認不活躍。

### `Bash(powershell*Get-FileHash*)` — 移除於 2026-07-30
- 加入日期不詳（未記錄原始 rationale）
- 移除原因：top 25 patterns 未出現，執行日誌無近期命中，判定 stale。

### `Bash(powershell*Test-Path*)` — 移除於 2026-07-30
- 加入日期不詳（未記錄原始 rationale）
- 移除原因：同上，top 25 未出現，判定 stale。

---

## 2026-07-30 稽核紀錄

- 執行日誌：2004 筆（2026-07-23 起），exec-log gate（200 筆）通過，分析有效。
- **移除** 3 條 stale rule：`Bash(cd *scratchpad*)`、`Bash(powershell*Get-FileHash*)`、`Bash(powershell*Test-Path*)`。
- **新增** 11 條：Bash（tail/cat/echo/find/sleep/AppData-Temp）、PowerShell（Add-Type-AssemblyName/Get-ChildItem/assets-scripts）、projects Edit/Write。
- Watermark 更新：22（2026-07-28）→ 30（2026-07-30）。
- 待處理：Rust build env（`$env:PATH=.cargo...cargo *`）32x 無 rule，決議包成 work-script，本輪跳過。

---

## 2026-07-27 稽核紀錄

- **移除** `Bash(powershell*force-workflow-build*.ps1*)` 與 `Bash(pwsh*force-workflow-build*.ps1*)`：路徑含 `work-script`，是 `Bash(*work-script*)` 的嚴格子集。
- **建立首個 `watermark.json`**（count=18）。
- 稽核後：`[NO RULE]` 4 → 1、wildcard 候選 2 → 0。allow rule 17 → 18。
- 注意兩個已知假訊號：`Get-PatternKey` 截斷 50 字造成漏判；`Edit(C:\Users\Synology\**)` 過廣不可採納。

---

## 2026-07-24 整理紀錄

- 23 條精簡為 16 條（Bash util 合一、force-workflow-build 折疊、Read 移除）。
- 新增 `PowerShell(& ssh *)`、`PowerShell(*scratchpad*)`、`Bash(cd *scratchpad*)` 等。
- 新增 `Bash(powershell*-File*scratchpad*.ps1*)`：Claude 常把 ad-hoc script 寫到 scratchpad 再執行。
