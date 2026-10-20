---
source: agent-observation
original_date: 2026-10-16
status: done
priority: 一般
---

## 2026-10-16 新增待辦：user-wide settings.json 重複註冊兩個 permission-lifecycle PreToolUse hook，execution-log 每筆寫兩次

**現象**（2026-10-16 做 D 實驗時讀 `~/.claude/settings.json` 發現）：`hooks.PreToolUse` 有兩個項目，都跑 `hook-pretooluse-block.ps1`：
1. `powershell.exe -NonInteractive -File "%USERPROFILE%\.claude\hooks\permission-lifecycle\hook-pretooluse-block.ps1"`（舊的 hooks 目錄）
2. `powershell -NoProfile -ExecutionPolicy Bypass -File "...\.claude\skills\permission-lifecycle\hooks\hook-pretooluse-block.ps1"`（現行位置，由 ensure-hooks 註冊）

**影響**：
- 每次工具呼叫跑兩次 hook，所以 execution-log 每筆都重複寫兩次。主 item `todo-permissions-organize-uncheckable-command-prompts-20261014` 的「範圍外觀察」就是這個現象，原因找到了。
- analyze 的計數因此加倍。
- 舊目錄 `~/.claude/hooks/permission-lifecycle/` 裡的舊 .ps1 副本，也是 `tests/self/test-deploy.ps1` 一直失敗（「no code files in data dir (found 6)」）的原因。

**建議處理**：
- 移除舊註冊（第 1 項）和舊目錄裡的 .ps1 副本，資料檔保留。
- 確認 ensure-hooks／`/space-verify` 能偵測到這種舊路徑殘留，避免其他電腦也有同樣問題。
- 處理後重跑 test-deploy。
- 其他電腦可能也有相同殘留，要逐台確認。

## 2026-10-16 處理結果
- `install/script/ensure-hooks.ps1` 新增：現行（skills）註冊存在時，移除指向舊 data dir（`hooks\permission-lifecycle\hook-*.ps1`）的重複註冊（SessionStart／PreToolUse／UserPromptSubmit 三個事件都有）；data dir 內的舊 *.ps1 搬到 `archive\stale-code-<時間>\`（不刪除）。`-Check` 唯讀回報 `STALE_REGISTRATION`／`STALE_CODE_COPIES` 並 exit 1，`/space-verify` 文件已補。改動前 settings.json 備份成 `.bak-ensure-hooks-*`。
- 本機結果：SessionStart 5→4、PreToolUse 2→1、UserPromptSubmit 2→1，其餘欄位不變；6 個舊 *.ps1 已搬走；`test-deploy` PASS。
- 其他電腦：pull 後跑 `/space-install` 即自動清除；新設定要重開 session 才生效。
