# 高頻 [NO RULE]：以 `cd <路徑>; ...` 開頭的複合命令（2026-10-08 20:40）

## 現象
- `/permissions-organize` 的 analyze 顯示本輪 `[NO RULE]` 高頻 pattern 皆為 `cd <repo或tmp路徑>; <指令>`（15x `cd /c/ClaudeCode/agent-workspace/...`、9x `cd ~/.claude/agent-space-rumi/project/close-check-...`、8x `cd ~/.claude/agent-knowledge/synology-office/...`、6x/5x `cd /c/ClaudeCode/fw-checks; powershell|python - <<EOF`）。這些每次由使用者點「允許一次」處理，未新增 allow rule。
重驗方式：`powershell -NoProfile -File ~/.claude/skills/permission-lifecycle/script/permission-lifecycle-clean.ps1 -Action analyze` 看這些 `cd ...` pattern 是否仍標 `[NO RULE]`。

## 為什麼 agent 不能直接處理
- 規則要求 `cd`、`python -c`／heredoc 這類 stem 不得以萬用字元合併（等同放行任意指令），且路徑是一次性／scratchpad；用 `Bash(cd *)` 會授權任意後續指令，屬安全取捨，需使用者裁示。

## 建議下一步
- 改用不需 `cd` 的寫法（絕對路徑加 `git -C`、`ssh` 單行、`powershell -File <絕對路徑>`），就會被既有規則涵蓋；或使用者明確決定接受哪些 repo 路徑的 `Bash(cd <固定repo路徑>; *)` 窄規則後再 add-rule 到 user-wide。
