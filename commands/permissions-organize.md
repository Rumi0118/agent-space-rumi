---
description: 照 permission-lifecycle §C-3 稽核並整理 allow rule，完成後輸出固定格式回報。用法：`/permissions-organize`
---

# /permissions-organize

依 `permission-lifecycle` SKILL 的 §C-3 稽核流程整理 allow rule 清單，完成後輸出固定格式回報。

**範疇變更記錄（2026-10-05）**：原先的第二段（delegation-maintenance §禮5 健康檢查）與第三段
（MEMORY 同步）已自本 command 移除——第二段的關注點已併入 `agent-framework/commands/close-session-check.md`
的 Intent 2（Token-saving opportunities：consolidate into script/skill/command）；第三段因 MEMORY
不利跨機協作，不再做。本 command 現在只做第一段。

**範疇變更記錄（2026-10-08）**：原先只稽核 user-wide，漏掉專案層 `settings.local.json`（實例：user-wide 0 條、專案層
432 條卻回報 0 項變更）。現在 user-wide 與專案層兩層都檢查。

## 執行

1. 載入 `permission-lifecycle` SKILL 後，依其 §C-3「稽核工作流程」逐步執行：
   - **先盤點兩層 allow rule 條數**：user-wide（`~/.claude/settings.json`）與專案層（`<專案根>/.claude/settings.local.json`，
     另含 `~/.claude/settings.local.json`），各自讀 `permissions.allow` 的條數並寫進回報。**不得只看 user-wide**：
     `rule-log-tail` / `list-stale` / `update-watermark` 只反映 user-wide，user-wide 為 0 條時它們全是 0，
     不代表沒有規則要整理（2026-10-08 實例：user-wide 0 條、專案層 432 條，曾誤報「0 項變更」）。
   - **專案層整理**（每個存在且有 allow 的專案層檔案）：先 `clean-project-rules -ProjectSettingsPath "<path>" -DryRun`，
     確認後再不帶 `-DryRun` 實跑（只做移除型操作：亂碼規則、已被 user-wide 涵蓋者）。其「Consolidation suggestions」
     逐條判斷：值得保留者以 `add-rule` 寫入 user-wide，再重跑 `clean-project-rules` 移除被涵蓋的舊規則；
     詞幹為可執行任意內容或破壞性的（如 `cd`、`rm`、`sed -i`、`python -c`、`powershell -Command`、`export`、`tee`）
     一律只回報、不合併成萬用字元；含 session UUID／scratchpad／一次性暫存路徑的規則視為一次性，不合併。
   - 讀現況（`rule-log-tail` / `list-stale` / `analyze`）
   - 判斷 stale rule，逐一 DryRun 確認後執行 `remove-rule`
   - **`[NO RULE]` 高頻 pattern 逐項處理，不得只在回報提一句**（使用者點「允許一次」的操作不會進任何
     settings 檔，hook 看不到選擇，`execution-log.jsonl` 的 `analyze` 輸出是唯一代理指標）：固定 CLI 或已有腳本
     者 DryRun 後 `add-rule` 寫入 user-wide；詞幹為可執行任意內容或破壞性者（沿用上方不合併清單）不加規則；
     帶動態參數又沒有對應腳本／工具者不在稽核中即興造腳本。**凡不加規則者，一律依三段式（現象／為什麼
     不能直接處理／建議下一步）寫成待辦**（落地位置依當下專案的待辦機制，例如 `/close-check-rumi` 步驟 5），
     「加 rule」與「寫成待辦」二選一，不得留空
   - **檢查 whitelist-log 與 deny-log**（SKILL §C-3 步驟 6／7，判準以 SKILL 為準）：
     `whitelist-log-tail`、`whitelist-log-groups`、`deny-log-tail`
   - 結尾動作：`update-watermark`；若 `pending-audit.json` 存在則 `clear-audit-flag`
2. 步驟與腳本 action 的完整定義、參數、判準，一律以 `permission-lifecycle` SKILL §C-3 為準，本
   command 不重複列出，避免兩份文件各自漂移（這正是前一版本遺留的兩個 stale bug 的根因：寫死的
   單機路徑、引用已退役工具——重複維護同一份資訊在兩處，遲早有一處沒跟著更新）。
3. 全部完成後輸出下方固定回報格式。

## 完成後回報

```
## /permissions-organize 完成回報

- allow rule 條數（user-wide / 專案層，整理前 -> 後）：<n / n -> n / n>
- 專案層清除（亂碼、已被 user-wide 涵蓋）：<list or 無>
- `[NO RULE]` 處理（每項：已加 rule / 已寫成待辦 <路徑> / 無此類）：<list or 無>
- stale rule 移除：<list or 無>
- 新增 allow rule：<list or 無>
- wildcard 合併：<list or 無>
- whitelist-log（依 reason 分組筆數、是否過寬）：<摘要 or 無資料>
- deny-log（最近阻擋筆數與內容摘要）：<摘要 or 無資料>
- watermark：updated
- audit flag：<cleared / not present>

---
以上共 N 項變更。
```

## 邊界

- **新增／合併的 rule 只寫入 user-wide `~/.claude/settings.json`**（依 permission-lifecycle §D）；專案層
  `.local.json` 只允許 `clean-project-rules` 的移除型操作，不新增、不合併規則進專案層
- **稽核範圍必須完整**：user-wide、專案層 `settings.local.json`、`~/.claude/settings.local.json`、exec-log 的
  `[NO RULE]`、whitelist／deny log 五處都要有對應回報行；任一處「無資料」也要明寫，不得省略該行
- **stale rule 的判準**：最近 20 筆快照都沒出現（`-Since 20`）
- **本 command 只做 permission-lifecycle §C-3 的稽核與整理**；delegation-maintenance 健康檢查已
  整合進 `agent-framework/commands/close-session-check.md`；MEMORY 同步因不利跨機協作，不在本
  command 範圍
- **hook script 實體路徑不在本 command 硬編碼**——各機器路徑可能不同，解法見 permission-lifecycle
  SKILL §C-3 的 `<permission-lifecycle-hook-script>`（即 permission-lifecycle skill 目錄本身；資料目錄固定，見 SKILL）
