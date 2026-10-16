# permissions-organize：高頻 `[NO RULE]` 皆為 `cd X && ...` 前綴指令，不能加規則

**現象**：2026-10-15 `/permissions-organize` 的 analyze（52073 筆）列出 8 個重複 ≥5 次且無 allow rule 的模式，皆以 `cd <路徑> && ...` 或 `export MSYS_NO_PATHCONV=1` 開頭（最高 750x、451x、403x、322x、292x、228x、179x、164x），內容多為 agent-workspace／agent-framework 下的腳本與 grep。

**重驗方式**：在 `~/.claude/hooks/permission-lifecycle/script` 執行 `powershell -NoProfile -File permission-lifecycle-clean.ps1 -Action analyze`（需數分鐘），看「Recurring patterns with NO allow rule」是否仍以 `cd`／`export` 開頭。

**為什麼 agent 不能直接處理**：stem 是 `cd`／`export`，屬 SKILL 規定的「執行任意內容」類，不可合併成萬用規則；也沒有對應的單一腳本可包。

**建議下一步**：改寫呼叫習慣：用絕對路徑、`git -C <dir>`，或把多步邏輯寫成腳本後只對該腳本絕對路徑加一條窄規則。另 analyze 在本機耗時超過 2 分鐘（需放背景），可另評估是否加快。

**解決（2026-10-16）**：根因是 analyze 沒有時間窗（每輪重算整份 exec-log，上一輪處理過的同一批又浮現）、以整段指令而非實際執行的那一段判斷涵蓋、command 允許「不加規則＋寫待辦」這種不收斂的結局。permission-lifecycle v1.21.0（agent-space-rumi `ea3f0a5`）改為：只算上次稽核 watermark `ts` 之後的紀錄、逐段（`cd X &&`／`export` 前綴各自一段）列出未涵蓋詞幹、資料目錄的 `accepted-prompts.json` 記錄「接受維持確認」的詞幹、SKILL §C-3 封閉決策表讓每一行在當輪就有結局；v1.21.1 修 accept-pattern 連續寫入巢狀化。2026-10-16 實跑：裁決 26 行（加 13 條 rule、accept 4 個詞幹、1 行暫存目錄視為退役），第二輪 `[NO RULE]` 0 筆。本項不需再處理，待使用者同意後移至 `archive/`。
