# 待辦：`agent-space-rumi` 本機 Windows clone `core.autocrlf=true` 造成每次 close-check-rumi 同步都出現假性 CRLF/LF diff 噪音

## 來源

`/close-check-rumi` 2026-10-02 步驟 2 同步 `agent-space-rumi` 四個 repo 時發現（見
`close-check-rumi` 專案 [[item-50-local-clone-reconcile-blocked]]）：本機 clone
（`C:\Users\User\.claude\agent-space-rumi`）`git status` 回報 10 個 `M` 檔，逐檔比對後其中 6 個
（`synology-git-backend.ps1`／其 `SKILL.md`／`USER-PROMPT.md`，`synology-agent-script.ps1`／其
`SKILL.md`／`USER-PROMPT.md`）用 `git diff -b`（忽略換行符號）核對完全無差異——純粹是本機工作區
檔案用 CRLF 換行、而 NAS／上游版本是 LF，沒有任何語意內容差異。

## 現象

檢查本機 clone 設定：`git config --get core.autocrlf` 回傳 `true`，且 repo 根目錄沒有
`.gitattributes` 檔案規範換行符號策略。這代表每次在本機用任何工具（含 Claude Code 的 Edit 工具）
寫入或簽出檔案，Git 都會把 LF 自動轉成 CRLF 寫到工作目錄；只要本機 clone 的 HEAD 與
`origin/master` 之間有任何檔案重新簽出或編輯過的機會，就會重新產生這批假性 `M`，讓
`close-check-rumi`／`sync-status.ps1` 的 `DIRTY` 判斷持續被這些噪音污染，難以單靠「忽略已知噪音
pattern」的 `-IgnorePatterns` 機制排除（因為受影響的是任意追蹤檔案的內容本身，不是固定檔名）。

## 建議修法（機械式、不需 LLM 判斷）

二擇一，皆為標準 Git 設定調整，無需人工逐案判斷：

1. 在本機 clone 執行 `git config core.autocrlf false`（或 `input`），讓簽出時保留原始 LF；
   或
2. 在 repo 根目錄新增 `.gitattributes`，內容至少包含 `* text=auto eol=lf`，統一整個 repo 的
   換行符號策略，所有 clone（不限本機這一份）都受益，不必依賴每個開發機器各自記得設定
   `core.autocrlf`。

兩者皆只需執行一次；執行後需要重新 `git checkout` 一次受影響的檔案（例如 `git add --renormalize .`
或等效操作）才會讓既有工作區內容套用新規則——這一步本身屬於「改寫工作區內容」，是否由 agent
執行或由使用者執行，由使用者裁示；本待辦僅記錄「應該修」這個機械式判斷，不涉及是否現在就動手做。

## 狀態

待使用者裁示是否、以及由誰（agent 或使用者本人）執行上述設定變更。
