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
