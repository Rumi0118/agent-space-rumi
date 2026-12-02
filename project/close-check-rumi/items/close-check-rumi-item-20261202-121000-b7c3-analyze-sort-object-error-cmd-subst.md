# analyze-execution-log.ps1 在 [UNCHECKABLE] 段印出 Sort-Object 錯誤，cmd-subst 類別的範例行遺失

## 現象

2026-12-02 `/close-check-rumi` 步驟 7（機器 10206-DT-016）執行 `permission-lifecycle-clean.ps1 -Action analyze`，輸出（存於 `C:/ClaudeCode/tmp/analyze-out.txt` 第 47-54 行）在 `[UNCHECKABLE]` 段的 `cd-git` 類別之後出現 `Sort-Object : The WriteObject and WriteError methods cannot be called from outside the overrides of the BeginProcessing ... analyze-execution-log.ps1:130 char:64`，緊接的 `cmd-subst` 類別（4x）沒有任何 `e.g.` 範例行。各類別筆數仍正確，只有範例行不完整。出錯的是第 130 行 `Group-Object { Get-PatternKey -Entry $_ } | Sort-Object ...`（Group-Object 的 scriptblock 內呼叫 `Get-PatternKey` 對 cmd-subst 的指令拋錯）。

```reverify
manual: needs rerun of permission-lifecycle-clean.ps1 -Action analyze and a look at stderr; no read-only whitelist command can rerun it
```

## 為什麼 agent 不能直接處理

- analyze 腳本是治理資產（permission-lifecycle），改它要走版本升級與 `tests/self`，不在收尾流程的權限內。
- 尚未查明 `Get-PatternKey` 對含 `$(...)` 的 cmd 拋錯的確切原因，收尾中不臨場改腳本。

## 建議下一步

- 以 permission-lifecycle 維護流程重現（對含 `$(...)` 的 exec-log 項目呼叫 `Get-PatternKey`），修正後加一條 `tests/self` 迴歸，bump minor version 並發布 agent-space-rumi。
