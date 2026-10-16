# permissions 稽核 [NO RULE] 高頻 pattern 不加 rule 清單（2026-10-15，audit 68 之後）

## 現象

`/permissions-organize`（2026-10-15）`analyze` 的 [NO RULE] 高頻項目中，下列沒有加 rule：

- `cd <repo 路徑> && <命令>` 複合命令（524、211、194、168、155、99 次）：詞幹是 `cd`，屬可執行任意內容的複合命令。
- `ssh -i ~/.ssh/id_ed25519 -p 23231 root@rumi725p.synology.me ...`（316 次，參數順序與既有 `ssh *` 不同形）與 `export MSYS_NO_PATHCONV=1` 換行接 `powershell -File ...`（280 次）：多行或含動態命令字串。
- `powershell.exe -NoProfile -Command "& '...'"`（783 次）：`-Command` 可執行任意內容。
- 另有 [UNCHECKABLE] 11106 筆（`$變數` 6785、`cd` 前綴 2493），Claude Code 本身無法在執行前檢查，加 rule 也不會停止詢問。

已處理：新增 `Bash(powershell.exe -NoProfile -File *synology-git-backend.ps1*)`（固定腳本）；移除 4 條 stale rule（`tar -tzf *`、`where *`、`tasklist //FI *`、`file *`）。專案層 `C:\ClaudeCode\.claude\settings.local.json` 有 1698 條，`clean-project-rules` 沒有可移除項目，整併建議全是任意執行詞幹或一次性路徑，不合併。

重驗方式：`permission-lifecycle-clean.ps1 -Action analyze` 重新檢視 [NO RULE] 前 25 項，上列模式是否仍高頻。

## 為什麼 agent 不能直接處理

這些詞幹可執行任意內容，依 permission-lifecycle §C-3 不合併成萬用字元；帶動態參數又沒有對應腳本，稽核中不即興造腳本。

## 建議下一步

由使用者決定要不要把 `cd <repo> && git/grep/...` 這類固定組合改成 `git -C <repo> ...` 寫法（可被既有 `git -C` rule 涵蓋），或在日常指令改用不含 `cd` 前綴與 `$變數` 的形式，降低 [UNCHECKABLE] 與 [NO RULE] 量。

**解決（2026-10-16）**：根因是 analyze 沒有時間窗（每輪重算整份 exec-log，上一輪處理過的同一批又浮現）、以整段指令而非實際執行的那一段判斷涵蓋、command 允許「不加規則＋寫待辦」這種不收斂的結局。permission-lifecycle v1.21.0（agent-space-rumi `ea3f0a5`）改為：只算上次稽核 watermark `ts` 之後的紀錄、逐段（`cd X &&`／`export` 前綴各自一段）列出未涵蓋詞幹、資料目錄的 `accepted-prompts.json` 記錄「接受維持確認」的詞幹、SKILL §C-3 封閉決策表讓每一行在當輪就有結局；v1.21.1 修 accept-pattern 連續寫入巢狀化。2026-10-16 實跑：裁決 26 行（加 13 條 rule、accept 4 個詞幹、1 行暫存目錄視為退役），第二輪 `[NO RULE]` 0 筆。本項不需再處理，待使用者同意後移至 `archive/`。
