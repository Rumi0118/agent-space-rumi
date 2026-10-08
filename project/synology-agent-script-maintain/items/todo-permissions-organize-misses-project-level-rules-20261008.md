# 待辦：`/permissions-organize` 只稽核 user-wide，漏掉專案層 `settings.local.json` 的 allow rule

## 現象

2026-10-08 `/close-check-rumi` 步驟 6 跑 `/permissions-organize`，回報「0 項變更」；但使用者實際點過大量 allow。查證後：

- user-wide `~/.claude/settings.json` 的 `permissions.allow` = 0 條，`rule-log.jsonl` 只有 `count=0` 一筆快照，`list-stale`／`update-watermark` 因此全是 0。
- 專案層 `C:\ClaudeCode\.claude\settings.local.json` 有 432 條 allow（其中 10 條含 U+FFFD 亂碼、多條為一次性 scp／scratchpad UUID 路徑，另有多組可併成萬用字元，例如 `ssh -p 23231 root@rumi725p.synology.me *`、`scp -P 23231 *`）。
- 稽核腳本（`rule-log-tail`／`list-stale`／SessionStart 規則計數）只讀 user-wide，所以專案層 432 條從未被稽核；`permission-lifecycle-clean.ps1 -Action clean-project-rules -ProjectSettingsPath <path> -DryRun` 已存在（v1.13.0），可處理專案層，但 `commands/permissions-organize.md` 沒有呼叫它。

重驗方式：讀 `commands/permissions-organize.md`，若「執行」段未要求檢查專案層 `.claude/settings.local.json`（未出現 `clean-project-rules`），現象仍成立。

## 為什麼不能直接處理

`commands/permissions-organize.md` 是共用治理資產（slash command 定義，部署到各機器），修改需走 `/project-run`（Tier 1）；且專案層規則要刪／合併哪些涉及使用者習慣的取捨，不能在收尾時順手改。

## 建議下一步

修改 `agent-space-rumi/commands/permissions-organize.md`：user-wide 與專案層都要檢查。
1. 執行段加入：列出 user-wide 與專案層（`<cwd>/.claude/settings.local.json`，必要時含 `~/.claude/settings.local.json`）各自的 allow 條數，回報不得只看 user-wide。
2. 專案層先跑 `clean-project-rules -DryRun`，再實跑（只刪亂碼與已被 user-wide 涵蓋者）；其 consolidation 建議逐條判斷，值得保留者以 `add-rule` 寫入 user-wide，並依 §D 從專案層移除被合併的舊規則。
3. 回報格式新增「專案層」欄位（條數前後、清除、合併），邊界段改寫「寫入 user-wide；專案層僅允許移除型操作」。
4. 修完後以現況（432 條）實跑一次驗證。
