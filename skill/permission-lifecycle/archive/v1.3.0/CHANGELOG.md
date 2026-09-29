## v1.3.0 — 2026-07-24

把「偵測到應加 rule / 應稽核」的提示從當下對話催促，改為透過 `todo-management` SKILL 加 TODO 讓使用者之後統一處理。

原因（使用者原話）：

> 幫我把 permission-lifecycle 的偵測到數量足夠要加 rule 的要求
> 改加到 TODO 去

背景：舊 `todo-manager.ps1` 腳本已於 2026-07-24 隨 `todo-management` SKILL v2.0.0 改版而封存/刪除，Hook 1 原本直接呼叫該腳本已失效；Hook 3 的「建議加 rule」訊息會在對話中打斷手邊工作，兩者都改走 TODO 路由。

**Changed**：
- `hook-session-start.ps1`：Job 2 從「呼叫 `todo-manager.ps1` 加 TODO」改為「寫入 `pending-audit.json` 稽核旗標」。SessionStart hook 無法輸出到 Claude context，改由 UserPromptSubmit hook 讀旗標統一觸發。
- `hook-userpromptsubmit-analysis-check.ps1`：輸出訊息語意從「建議加 rule 或包 script」改為「請透過 `todo-management` SKILL 加 TODO 條目（分類 `[maintenance]`）」。同時同一輸出併入 Signal A（重複無 rule pattern）與 Signal B（pending-audit.json 存在），任一觸發即提示。
- SKILL.md：C-1 / C-2 章節說明、C-3 稽核步驟第 5 步、Hook 1 / Hook 3 參考表同步更新。

**Added**：
- `pending-audit.json` 狀態檔（`{ts, currentCount, watermark, delta, threshold}`）作為 SessionStart 與 UserPromptSubmit hook 之間的傳遞旗標。
- Signal B 稽核完成後由 Claude 刪除 `pending-audit.json`（SKILL 內明列步驟）。

**Removed**：
- `hook-session-start.ps1` 對 `C:\ClaudeCode\work-script\todo-manager\todo-manager.ps1` 的呼叫（該腳本已刪除）。
- 舊 Hook 3 輸出訊息「Suggest adding an allow rule or wrapping them in a work-script」改寫。

**設計決策**：
- **SessionStart 不能輸出到 context**，所以走「檔案旗標 + UserPromptSubmit hook 讀取」的間接路徑，比讓 SessionStart 直接改 TODO.md 檔案更符合 `todo-management` SKILL 的 MEMORY-driven 抽象（不寫死目標路徑、支援 remote-git / local-folder / skill-link 三種型別）。
- **Daily flag 共用**：兩個 signal 共用一組 daily flag，避免同天重複提醒；若使用者未處理，下次 SessionStart 若仍超標會重新寫 `pending-audit.json`，隔天 daily flag 過期後會再提醒。
- **Signal B 由 Claude 刪除旗標**：hook 不自動刪除，因為 hook 無法確認 Claude 實際加了 TODO。改由 Claude 加完後照 SKILL C-3 步驟 5 刪。

**遷移說明**：
- 無使用者可見動作。下次 session 開始後兩個 hook 自動用新邏輯。
- 若目前 `pending-audit.json` 已存在（來自舊版 hook？不會，舊版沒寫），無影響。
- Cowork 打包若有部署，需重新打包 zip 才會生效（見 asset-governance 或 `meta-cowork-skill-manage`）。本次未重新打包，待另行處理。

---

## v1.2.1 — 2026-07-24

修 coverage heuristic 的 tool-aware + wildcard 兩個嚴重錯誤，並拉長 execution-log 命令截斷長度讓分析看得到路徑後段。

原因（使用者情境）：v1.2.0 上線後真實使用中偵測到——(1) `PowerShell | & ssh ...` 被 `Bash(ssh *)` rule 跨 tool 子字串誤覆蓋成 `[ok]`（實際 harness 分 tool，會跳 prompt）；(2) 新加的 `Bash(powershell*-File*scratchpad*.ps1*)` rule 反而被誤判為 `NO RULE`，因為 heuristic 剝掉 `*`、且 log 截斷 120 字時還沒到 `scratchpad/*.ps1` 位置。

**Changed**:
- `lib-analysis.ps1`：新增 `Test-CommandCovered` 取代舊 `Test-PatternCovered` 的比對邏輯。新版做兩件事：(a) 匹配 rule 的 tool 前綴（Bash 對 Bash，PowerShell 對 PowerShell，不跨）；(b) 用 PowerShell `-like` 保留 `*` 通配符（跟 Claude Code 真實 matcher 一致），不再剝 `*`。舊 `Test-PatternCovered` 保留為 legacy wrapper 但已不建議使用。
- `Get-RulelessPatterns` 與 `analyze-execution-log.ps1`：coverage 檢查改用 group 內第一筆 **原始 command**（不再用截斷後的 pattern key），避免 rule 通配符落在截斷之後就失效。
- `hook-pretooluse-block.ps1`：log 命令截斷從 120 → 300 字，讓 heuristic 看得到路徑後段的判別 token。

**設計決策**：
- **Heuristic 對齊真實 harness 語義**：真實 Claude Code permission matcher 用 `-like` 通配符 + tool 分離，我的 heuristic 之前兩者都錯，導致 v1.2.0 分析報告同時有 false positive（cross-tool 誤蓋）與 false negative（有 rule 卻標 NO_RULE）。這次全部對齊。
- **Legacy API 保留但不推薦**：`Test-PatternCovered` 保留避免外部誤用中斷，但內部改呼叫新函式並嘗試兩種 tool（best-effort，因為 pattern 不帶 tool 前綴是 lossy 的）。
- **舊 log 資料不重跑**：截斷從 120→300 只影響新寫入的 log，v1.2.0 產生的舊 log 短資料照用（heuristic 對 truncated 資料還是可能誤報 NO_RULE，但那只是分析階段的雜訊，不影響 hook 攔截）。

**遷移說明**：無使用者可見動作。下一次 session 開始後所有 hook 自動用新邏輯。舊 execution-log.jsonl 資料不必清空。

---

## v1.2.0 — 2026-07-23

把「計次」修正為誠實可行的「無 rule 重複指令偵測」，修 PreToolUse hook 誤判與輸出格式，並把 hook 完整說明寫進 SKILL。

原因（使用者原話節錄）：
「permission-lifecycle的計次功能做好，allow once 要能經由 hook 確實攔截到次數然後計次，接著次數夠觸發提醒作 script」
「hook 內容也要寫進 SKILL 裡面 不然只讀 SKILL 根本不知道 HOOK 在做什麼 還得要順便在 SKILL 裡面寫完整 HOOK 要放哪裡怎麼做 現在寫法太簡略 Sonnet 5 根本看不懂」
「都修正 並且依照 synology git 上面的 meta-cowork-skill-manage 和 asset-governance 運作」

**Changed**:
- `hook-userpromptsubmit-analysis-check.ps1`：觸發條件從「log 總量 − watermark ≥ 100」（無意義總量計數）改為「某指令 pattern 重複 ≥ 3 次且無對應 allow rule」，提醒訊息列出具體 pattern。加每日 flag + 成長 gate 兩道便宜前置檢查。
- `hook-pretooluse-block.ps1`：(1) 危險 pattern 比對前**先剝掉引號內容**，修掉「指令只是提到 rm -rf / git reset --hard 就被誤擋」的 bug（實測撞到）。(2) 輸出格式從 legacy `{"decision":"block"}` 遷移到文件建議的 `hookSpecificOutput.permissionDecision="deny"`。
- `analyze-execution-log.ps1`：改 dot-source `lib-analysis.ps1`；標記細分為 `[ok]`／`[NO RULE]`（重複且無 rule）／`[one-off]`；移除舊 watermark footer。
- `SKILL.md`：新增「Hook 完整參考」（每 hook 六欄：目的／觸發／完整邏輯／位置／I/O 契約／產物）與「從零安裝」（可複製 settings.json 區塊 + 驗證指令）；B 正名為「破壞性操作 hard-deny」、C 正名為「無 rule 重複指令偵測」；加命名誠實聲明。
- `README.md`：同步新命名、新增 hook 與 script、更新目錄結構與限制。

**Added**:
- `lib-analysis.ps1`：共用分析函式庫（`Get-ExecEntries`／`Get-AllowRules`／`Get-PatternKey`／`Test-PatternCovered`／`Get-RulelessPatterns`），只定義函式、載入無副作用，hook 與 analyzer 共用，pattern↔rule 比對邏輯只有一份。

**設計決策（關鍵誠實記錄）**：
- **字面「allow-once 計次」不可行**：PreToolUse hook 在權限提示**之前**執行，任何 hook 都無法得知使用者按了 allow-once 還是 always-allow（本次實測驗證）。故改用可行代理：「重複出現卻無對應 allow rule 的指令」＝「一直被手動放行」的最佳可觀測近似。
- **legacy block 格式實測仍有效**（2026-07 版），但改用文件建議的 `hookSpecificOutput` 以防未來移除。
- **quote-strip 取捨**：去誤判的代價是「危險指令整段塞進引號」的極端情況會漏擋；行為規範（§B）為主防線，hook 為保底，此取捨可接受。
- **DRY**：pattern↔rule heuristic 抽進 `lib-analysis.ps1`，避免 hook 與 analyzer 飄移。
- cowork 變體只有行為規範、無 hook/計次內容，本次三修正皆 CLI-only，**cowork zip 不需重打包**。

**遷移說明**：舊的 `execution-log-watermark.json` 已不再使用（提醒 hook 改用 `analysis-check-state.json`），可留著無害。

---

## v1.1.0 — 2026-07-23

修正問題分類、加執行 log 機制、加 SKILL 自動驗證安裝。

原因（使用者原話節錄）：
「Allow-once 攔截如果有辦法攔截就有辦法自己記數了」
「能夠在 HOOK 記錄到一定數量的時候觸發分析要求」
「安裝提醒讓 Claude 自動啟用的部分做好」

**Changed**:
- SKILL.md：重新架構分類，加分類總表、主動 allow rule 說明、執行 log 分析章節

**Added**:
- `hook-pretooluse-block.ps1`：新增 Job 2，記錄 Bash/PowerShell 執行到 `execution-log.jsonl`
- `hook-userpromptsubmit-analysis-check.ps1`：執行 log 累積 100 筆時每日提醒一次
- `analyze-execution-log.ps1`：頻率統計 + 對照 allow rules + 標記 NO RULE

**設計決策**：allow-once 計數無效，改累積所有執行 log；分析觸發走 UserPromptSubmit（注入 Claude context），不依賴 TODO

---

## v1.0.1 — 2026-07-23

追加 Cowork 版本打包。

原因（使用者原話節錄）：「這個 SKILL 我要做成可以匯出的 COWORK SKILL」

**Added**:
- `cowork/SKILL-cowork.md`：精簡版行為規範，去除 Code 專屬路徑與 hook 安裝說明，保留 Script Gateway + 操作邊界規範 + 通用原則
- `cowork/permission-lifecycle.zip`：可上傳至 Claude Customize → Skills 分頁的 zip 包（bsdtar 打包，正斜線路徑）

---

## v1.0.0 — 2026-07-23

建立。

原因（使用者原話節錄）：
「想辦法讓 allow rule 不要跳出來中斷我的工作，並且運行要有整理記錄」
「要硬強制，加一個 PreToolUse hook 攔截並輸出錯誤訊息讓 Claude 換路徑」

**Added**:
- `SKILL.md`：Script Gateway SOP + Allow-once 行為規範（危險操作清單）+ 稽核流程
- `PURPOSE.md`、`README.md`、`CHANGELOG.md`：標準資產文件
- `hook-session-start.ps1`：SessionStart hook，每日快照 + 稽核提醒（累積 10 條觸發）
- `hook-pretooluse-block.ps1`：PreToolUse hook，硬攔截破壞性 Bash 操作與系統路徑寫入
- `settings.json` 整合：SessionStart hook 與 PreToolUse hook 註冊

**設計決策**：
- 單機設計，watermark 本機存放（不依賴 workflow-backup）
- Session-based staleness，每日快照去重
- 行為規範優先（Claude 主動迴避），hook 作硬保底
