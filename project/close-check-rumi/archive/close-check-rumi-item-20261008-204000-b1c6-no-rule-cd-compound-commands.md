# 高頻 [NO RULE]：以 `cd <路徑>; ...` 開頭的複合命令（2026-10-08 20:40）

## 現象
- `/permissions-organize` 的 analyze 顯示本輪 `[NO RULE]` 高頻 pattern 皆為 `cd <repo或tmp路徑>; <指令>`（15x `cd /c/ClaudeCode/agent-workspace/...`、9x `cd ~/.claude/agent-space-rumi/project/close-check-...`、8x `cd ~/.claude/agent-knowledge/synology-office/...`、6x/5x `cd /c/ClaudeCode/fw-checks; powershell|python - <<EOF`）。這些每次由使用者點「允許一次」處理，未新增 allow rule。
重驗方式：`powershell -NoProfile -File ~/.claude/skills/permission-lifecycle/script/permission-lifecycle-clean.ps1 -Action analyze` 看這些 `cd ...` pattern 是否仍標 `[NO RULE]`。

## 為什麼 agent 不能直接處理
- 規則要求 `cd`、`python -c`／heredoc 這類 stem 不得以萬用字元合併（等同放行任意指令），且路徑是一次性／scratchpad；用 `Bash(cd *)` 會授權任意後續指令，屬安全取捨，需使用者裁示。

## 建議下一步
- 改用不需 `cd` 的寫法（絕對路徑加 `git -C`、`ssh` 單行、`powershell -File <絕對路徑>`），就會被既有規則涵蓋；或使用者明確決定接受哪些 repo 路徑的 `Bash(cd <固定repo路徑>; *)` 窄規則後再 add-rule 到 user-wide。

## 處理結果（2026-10-08，/project-run，Tier 2）
- 裁定：不新增 `Bash(cd *)` 類 allow rule。分析腳本以整串命令做 `-like` 比對（`Test-CommandCovered`），`Bash(cd /c/ClaudeCode/*)` 會把 `cd X; 任意指令` 整串判為已涵蓋，掩蓋真正沒有規則的後半段，等於廢掉稽核。
- 行為面解法：日後改用 `git -C <絕對路徑>`、`powershell -File <絕對路徑>`、單行 `ssh`，不以 `cd` 開頭，既有規則即可涵蓋。
- 過程中發現並修正的實際缺陷：`permission-lifecycle-clean.ps1 -Action add-rule` 在 user-wide settings.json 沒有 `permissions`/`allow`（僅有 hooks）時拋 property-not-found，現已自動建立；permission-lifecycle v1.18.1，agent-space-rumi commit `5195d1b`，新測試 `tests/self/test-add-rule.ps1` PASS，run-all 僅剩既有的 test-deploy 2 個 FAIL。
- 後續：分析腳本改為依 `;`／`&&`／`||`／`|` 切段（尊重引號）逐段判斷涵蓋，記為 `project/synology-agent-script-maintain/items/todo-analysis-compound-command-segment-coverage-20261008.md`。
