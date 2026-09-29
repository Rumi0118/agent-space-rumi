# permission-lifecycle

## 功能

管理 Claude Code permission rule 的完整生命週期，避免 allow 提示中斷工作。

| 子系統 | 機制 | 效果 |
|--------|------|------|
| Script Gateway | SOP + Claude 行為規範 | 把重複 Bash 操作引導進 `work-script/`，靠 blanket rule 一次涵蓋 |
| Allow-once 攔截 | PreToolUse hook 硬攔截 + 行為規範 | 破壞性操作被 hook 擋下，Claude 改走替代路徑 |
| 每日快照 | SessionStart hook | 記錄每天 rule 清單到 `rule-log.jsonl` |
| 稽核提醒 | SessionStart hook | 累積超閾值（預設 10 條）自動加 TODO |

## 使用方法

### 日常使用（不需手動操作）

Hooks 自動在每個 session 開始時：
1. 比較目前 rule 數量與上次 audit 的 watermark
2. 超過 10 條新增 → 加 TODO 提醒稽核
3. 今天尚未快照 → 記錄今日 rule 清單到 `rule-log.jsonl`

PreToolUse hook 自動攔截破壞性操作（`rm -rf`、`git reset --hard` 等）。

### 收到稽核 TODO 時

1. 開啟 Claude Code，呼叫 `permission-lifecycle` SKILL
2. 依 SKILL.md 的「C. 稽核流程」步驟執行
3. 找出 stale rules（最近 20 筆快照沒出現的 rule）
4. 手動更新 `~/.claude/settings.json`，移除不再用的 rule
5. 更新 watermark

## 目錄結構

```
~/.claude/skills/permission-lifecycle/   ← SKILL 本體
C:\ClaudeCode\work-script\permission-lifecycle\
  ├── hook-session-start.ps1            ← SessionStart hook
  ├── hook-pretooluse-block.ps1         ← PreToolUse 攔截 hook
  ├── rule-log.jsonl                    ← 每日 rule 清單快照（自動生成）
  └── watermark.json                    ← 上次稽核的 rule 數量基準（稽核後手動更新）
```

## 限制

- 只追蹤 user-level rules（`~/.claude/settings.json`），不追蹤 project-level `settings.local.json`
- Staleness 判斷基於「rule 存不存在快照裡」，不是「rule 有沒有實際被觸發」
- SessionStart hook 依賴 `todo-manager.ps1` 存在；不存在時靜默略過，不加 TODO 但快照仍會記錄

## 安裝提醒

套用到本機後，請先解決本資產與本機既有 hooks 設定（特別是 `settings.json` 的 `hooks` 區塊）之間的矛盾，再開始使用。

已安裝的 hook script 路徑若在不同機器上不同，請更新 `settings.json` 內對應的 command 路徑。
