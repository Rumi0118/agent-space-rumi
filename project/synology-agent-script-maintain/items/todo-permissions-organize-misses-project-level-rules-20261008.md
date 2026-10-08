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

## Tier 判定

Tier 3。風險篩：只改 agent-space-rumi 個人 repo 的單一 command 檔（非 agent-framework 共用治理檔）、git 可完整回復，不是「難以回復」；規劃複雜度篩：單一檔案、一步可決定，不需書面計畫文件。

## Contract

- 範圍：只改 `commands/permissions-organize.md`；不改 `permission-lifecycle` SKILL 與腳本（`clean-project-rules` 已存在）。
- 目標：`/permissions-organize` 同時稽核 user-wide 與專案層 allow rule，回報不再只反映 user-wide。
- **驗收條件**：
  1. `commands/permissions-organize.md` 的「執行」段要求先列出 user-wide `~/.claude/settings.json` 與專案層（`<專案根>/.claude/settings.local.json`、`~/.claude/settings.local.json`）各自的 allow 條數，兩層都要檢查。
  2. 專案層處理使用 `clean-project-rules`，且明訂先 `-DryRun` 再實跑。
  3. consolidation 建議的處理規則：值得保留者以 `add-rule` 寫入 user-wide 後再跑 `clean-project-rules` 移除被涵蓋者；且明訂排除可執行任意內容或破壞性的詞幹（如 `cd`、`rm`、`sed -i`、`python -c`、`powershell -Command`），這類只回報不合併。
  4. 「完成後回報」格式新增專案層欄位（條數前後、清除、合併）。
  5. 「邊界」段改寫：唯一寫入對象為 user-wide；專案層只允許 `clean-project-rules` 的移除型操作，並與 permission-lifecycle §C-3／§D 一致。
  6. 檔案其餘內容（frontmatter、範疇變更記錄、單一定義來源的原則）保持不變，且不硬編碼單機路徑。
  7. 以現況專案層檔案實際跑 `clean-project-rules -DryRun` 成功列出報告（命令列寫法與 command 內一致），未寫入任何 settings 檔。

## Plan

單一檔案 `commands/permissions-organize.md` 的原地修改：(a) 「執行」第 1 點在讀現況前加入兩層盤點與專案層 `clean-project-rules` 流程（含合併防護清單）；(b) 回報格式加專案層欄位；(c) 邊界段第 1 條改寫。範疇變更記錄加一行 2026-10-08 說明。

## State Tracker

- 目前階段：Plan 完成，進入 Execute
- 已完成：待辦記錄（d4b4f2e）、Contract、Plan
- 下一步：改 command → QA 逐條驗收

## Session Log

- 2026-10-08：建立待辦；Tier 3；Contract／Plan 寫入。
