# permissions-organize 2026-10-15：`[NO RULE]` 皆為 cd／ssh／python 結構，未加 rule；Write(C:\ClaudeCode\**) 12x 未加

## 現象

- analyze：17 個 recurring `[NO RULE]` 樣式，皆為 `cd <路徑>; …`／`cd … && …`、`S=…` 變數開頭、`python - <<EOF`、`ssh -p 23231 root@… '<任意遠端指令>'`。Wildcard 建議 9 條（`Bash(ssh -p 23231 root@rumi725p.synology.me *)` 55x、`Bash(cd /c/ClaudeCode/fw-checks; *)` 32x、`Bash(cd ~/.claude; *)` 23x、`Bash(python - *)` 16x 等）及 `Write(C:\ClaudeCode\**)` 12x/12 檔。
- 盤點：user-wide 0 條，`~/.claude/settings.local.json` 1 條，`C:\ClaudeCode\.claude\settings.local.json` 505 條；`clean-project-rules -DryRun` 無亂碼、無已被涵蓋者可移除；stale 無；whitelist-log 無資料；deny-log 僅有破壞性刪除與 Force 旗標的阻擋。
- 與 [[todo-permissions-organize-uncheckable-command-prompts-20261014]] 同源：這些 cd 複合命令與 `$` 變數結構多半屬「無法事先檢查」，加 rule 擋不掉。

重驗方式：`powershell -NoProfile -File ~/.claude/skills/permission-lifecycle/script/permission-lifecycle-clean.ps1 -Action analyze`，看 `--- Recurring (>= 5) patterns with NO allow rule` 計數與上述樣式是否仍在。

## 為什麼 agent 不能直接處理

`cd`、`python -`、`ssh … '<任意指令>'` 屬 command 規定的「可執行任意內容」詞幹，一律不合併萬用字元；`Write(C:\ClaudeCode\**)` 涵蓋整個工作根（含各 repo 與設定檔），範圍是否可接受屬使用者取捨。

## 建議下一步

1. 處理上述 uncheckable item（偵測／改寫建議／預防規則）後再重跑 analyze，看計數是否下降。
2. 使用者決定是否接受 `Write(C:\ClaudeCode\**)`，或改窄到 `C:\ClaudeCode\tmp\**` 等固定暫存目錄並要求 agent 只寫該處。
