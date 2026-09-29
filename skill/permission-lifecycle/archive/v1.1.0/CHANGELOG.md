## v1.1.0 — 2026-07-23

修正問題分類、加執行 log 機制、加 SKILL 自動驗證安裝。

原因（使用者）：
「Allow-once 攔截如果有辦法攔截就有辦法自己記數了」
「能夠在 HOOK 記錄到一定數量的時候觸發分析要求」
「安裝提醒讓 Claude 自動啟用的部分做好」

**Changed**:
- SKILL.md：重新架構 A/B/C/D/E，加「載入時必做：驗證安裝」、新增分類總表、Section B（主動 allow rule）、Section C（執行 log 分析）

**Added**:
- hook-pretooluse-block.ps1：新增 Job 2，記錄 Bash/PowerShell 執行到 execution-log.jsonl
- hook-userpromptsubmit-analysis-check.ps1：執行 log 累積 100 筆時每日提醒一次
- analyze-execution-log.ps1：頻率統計 + 對照 allow rules + 標記 NO RULE

**設計決策**：allow-once 計數無效，改累積所有執行 log；分析觸發走 UserPromptSubmit（注入 Claude context），不依賴 TODO

---

## v1.0.1 — 2026-07-23  追加 Cowork 版本打包。  原因（使用者原話節錄）：「這個 SKILL 我要做成可以匯出的 COWORK SKILL」  **Added**: - `cowork/SKILL-cowork.md`：精簡版行為規範，去除 Code 專屬路徑與 hook 安裝說明，保留 Script Gateway + 操作邊界規範 + 通用原則 - `cowork/permission-lifecycle.zip`：可上傳至 Claude Customize → Skills 分頁的 zip 包（bsdtar 打包，正斜線路徑）  ---  ## v1.0.0 — 2026-07-23  建立。  原因（使用者原話節錄）： 「想辦法讓 allow rule 不要跳出來中斷我的工作，並且運行要有整理記錄」 「要硬強制，加一個 PreToolUse hook 攔截並輸出錯誤訊息讓 Claude 換路徑」  **Added**: - `SKILL.md`：Script Gateway SOP + Allow-once 行為規範（危險操作清單）+ 稽核流程 - `PURPOSE.md`、`README.md`、`CHANGELOG.md`：標準資產文件 - `hook-session-start.ps1`：SessionStart hook，每日快照 + 稽核提醒（累積 10 條觸發） - `hook-pretooluse-block.ps1`：PreToolUse hook，硬攔截破壞性 Bash 操作與系統路徑寫入 - `settings.json` 整合：SessionStart hook 與 PreToolUse hook 註冊  **設計決策**： - 單機設計，watermark 本機存放（不依賴 workflow-backup） - Session-based staleness，每日快照去重 - 行為規範優先（Claude 主動迴避），hook 作硬保底
