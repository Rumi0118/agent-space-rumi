# permission-lifecycle

## 功能

管理 Claude Code permission rule 的完整生命週期，避免 allow 提示中斷工作。

| 子系統 | 機制 | 效果 |
|--------|------|------|
| Script Gateway | SOP + Claude 行為規範 | 把重複 Bash 操作引導進 `work-script/`，靠 blanket rule 一次涵蓋 |
| 破壞性操作 hard-deny | PreToolUse hook 硬強制 + 行為規範 | 破壞性操作在到達 allow-once/always 提示前就被 deny，Claude 改走替代路徑 |
| 每日快照 | SessionStart hook | 記錄每天 rule 清單到 `rule-log.jsonl`；超標加稽核 TODO |
| 無 rule 重複指令偵測 | PreToolUse 記 log + UserPromptSubmit 分析 | 找出「重複出現卻無 allow rule」的指令並提醒（allow-once 的可行代理，非精確計次） |

## 使用方法

### 日常使用（不需手動操作）

- **SessionStart**：比對 rule 數量與 watermark，超標加 TODO；今天沒快照過就記今日 rule 清單。
- **PreToolUse**：硬 deny 破壞性操作（`rm -rf`、`git reset --hard` 等）；同時把每次 Bash/PowerShell 請求記進 `execution-log.jsonl`。
- **UserPromptSubmit**：每天最多一次，若有指令 pattern 重複 ≥ 3 次且無 allow rule，注入提醒並列出該 pattern。

### 收到提醒 / 稽核 TODO 時

1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
2. 跑 `analyze-execution-log.ps1` 看 `[NO RULE]` 的重複 pattern → 加 rule 或包成 script
3. 對 stale rule（最近 20 筆快照沒出現）→ 從 `settings.json` 移除
4. 更新 watermark

## 目錄結構

```
~/.claude/skills/permission-lifecycle/        ← SKILL 文件（SKILL/README/CHANGELOG/PURPOSE）
C:\ClaudeCode\work-script\permission-lifecycle\
  ├── hook-session-start.ps1                   ← SessionStart hook
  ├── hook-pretooluse-block.ps1                ← PreToolUse hook（hard-deny + 記 log）
  ├── hook-userpromptsubmit-analysis-check.ps1 ← UserPromptSubmit hook（重複指令提醒）
  ├── lib-analysis.ps1                         ← 共用分析函式庫（hook + analyzer 共用）
  ├── analyze-execution-log.ps1                ← 手動詳細分析報告
  ├── rule-log.jsonl                           ← 每日 rule 清單快照（自動生成）
  ├── execution-log.jsonl                      ← 每次 Bash/PowerShell 請求（自動生成）
  ├── watermark.json                           ← 上次稽核的 rule 數量基準（稽核後手動更新）
  └── analysis-check-state.json                ← 提醒 hook 的成長 gate 狀態（自動生成）
```

完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。

## 限制

- 只追蹤 user-level rules（`~/.claude/settings.json`），不追蹤 project-level `settings.local.json`。
- pattern↔rule 比對為寬鬆子字串 heuristic，可能誤判覆蓋或漏判，稽核仍需人工判斷。
- hook 原理上無法區分 allow-once 與 always-allow（PreToolUse 在權限提示前執行），故「重複指令偵測」是代理訊號，非精確計次。
- 破壞性 pattern 比對會先剝引號內容以去誤判，代價是把危險指令整段塞進引號的極端情況會漏擋（行為規範為主防線）。
- SessionStart hook 依賴 `todo-manager.ps1`；不存在時靜默略過（不加 TODO，但快照仍記錄）。

## 安裝提醒

套用到本機後，請先解決本資產與本機既有 hooks 設定（特別是 `settings.json` 的 `hooks` 區塊）之間的矛盾，再開始使用。所有 script 內與 `settings.json` 的路徑均為本機值，換機器需一併調整。
