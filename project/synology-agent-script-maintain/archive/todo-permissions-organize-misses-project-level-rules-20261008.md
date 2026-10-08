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

## QA（Tier 3 逐條驗收，2026-10-08）

| # | 結果 | 證據 |
|---|---|---|
| 1 | PASS | command「執行」第 1 點首項「先盤點兩層 allow rule 條數」，列出 `~/.claude/settings.json`、`<專案根>/.claude/settings.local.json`、`~/.claude/settings.local.json` |
| 2 | PASS | 第二項「專案層整理」：先 `clean-project-rules ... -DryRun`，確認後實跑 |
| 3 | PASS | 同項：`add-rule` 寫 user-wide 後重跑 `clean-project-rules`；`cd`/`rm`/`sed -i`/`python -c`/`powershell -Command`/`export`/`tee` 只回報不合併；一次性路徑不合併 |
| 4 | PASS | 回報格式新增「allow rule 條數」「專案層清除」兩列 |
| 5 | PASS | 邊界段改為只寫 user-wide、專案層僅移除型操作，與 SKILL §C-3 約束段及 §D 一致 |
| 6 | PASS | 僅 `commands/permissions-organize.md` 一檔變動（commit 2ea7499）；frontmatter、既有範疇記錄、「以 SKILL 為準」原則保留；無 U+FFFD、無硬編碼單機路徑 |
| 7 | PASS | 對專案層 `settings.local.json` 實跑 `clean-project-rules -DryRun`：列出亂碼 10 條與 consolidation 建議，執行前後 md5 相同（未寫入） |

另已以 deploy-item `-Op create -ItemId permissions-organize` 部署到本機 `~/.claude/commands/`，與 repo 版 diff 為空。

**刻意未做**：未實跑清理那 432 條規則——合併哪些屬使用者習慣取捨，留給下次 `/permissions-organize`（現在會照新流程處理兩層）。DryRun 已確認 10 條亂碼可安全移除。

## State Tracker

- 目前階段：QA 完成、已結案
- 已完成：Contract／Plan／Execute（2ea7499）／QA／部署
- 下一步：無

## Session Log

- 2026-10-08：建立待辦；Tier 3；改 command；QA 7/7 PASS；結案封存。
