---
description: 照 permission-lifecycle §C-3 稽核並整理 allow rule，完成後輸出固定格式回報。用法：`/permissions-organize`
---

# /permissions-organize

依 `permission-lifecycle` SKILL 的 §C-3 稽核流程整理 allow rule 清單，完成後輸出固定格式回報。

**範疇變更記錄（2026-10-05）**：原先的第二段（delegation-maintenance §禮5 健康檢查）與第三段
（MEMORY 同步）已自本 command 移除——第二段的關注點已併入 `agent-framework/commands/close-session-check.md`
的 Intent 2（Token-saving opportunities：consolidate into script/skill/command）；第三段因 MEMORY
不利跨機協作，不再做。本 command 現在只做第一段。

## 執行

1. 載入 `permission-lifecycle` SKILL 後，依其 §C-3「稽核工作流程」逐步執行：
   - 讀現況（`rule-log-tail` / `list-stale` / `analyze`）
   - 判斷 stale rule 與 `[NO RULE]` 高頻 pattern，逐一 DryRun 確認後執行 `remove-rule` / `add-rule`
   - 結尾動作：`update-watermark`；若 `pending-audit.json` 存在則 `clear-audit-flag`
2. 步驟與腳本 action 的完整定義、參數、判準，一律以 `permission-lifecycle` SKILL §C-3 為準，本
   command 不重複列出，避免兩份文件各自漂移（這正是前一版本遺留的兩個 stale bug 的根因：寫死的
   單機路徑、引用已退役工具——重複維護同一份資訊在兩處，遲早有一處沒跟著更新）。
3. 全部完成後輸出下方固定回報格式。

## 完成後回報

```
## /permissions-organize 完成回報

- stale rule 移除：<list or 無>
- 新增 allow rule：<list or 無>
- wildcard 合併：<list or 無>
- watermark：updated
- audit flag：<cleared / not present>

---
以上共 N 項變更。
```

## 邊界

- **所有 rule 寫回 user-wide `~/.claude/settings.json`**，不寫 project-level `.local.json`（依
  permission-lifecycle §D）
- **stale rule 的判準**：最近 20 筆快照都沒出現（`-Since 20`）
- **本 command 只做 permission-lifecycle §C-3 的稽核與整理**；delegation-maintenance 健康檢查已
  整合進 `agent-framework/commands/close-session-check.md`；MEMORY 同步因不利跨機協作，不在本
  command 範圍
- **hook script 實體路徑不在本 command 硬編碼**——各機器路徑可能不同，解法見 permission-lifecycle
  SKILL §C-3 的 `<permission-lifecycle-hook-script>`（即 permission-lifecycle skill 目錄本身；資料目錄固定，見 SKILL）
