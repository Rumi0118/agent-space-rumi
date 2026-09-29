# permission-lifecycle

## 功能

管理 Claude Code permission rule 的完整生命週期，避免 allow 提示中斷工作。

| 子系統 | 機制 | 效果 |
|--------|------|------|
| 破壞性操作 hard-deny + 白名單放行 | PreToolUse hook 硬強制 + 行為規範 + 白名單通道（v1.7.0） | 破壞性操作在到達 allow-once/always 提示前就被 deny，Claude 改走替代路徑；每次 deny 記到 `deny-log.jsonl`；明確安全的例外（scratchpad 清檔、git clean -fdX）由 `$Whitelist` 陣列放行並記 `whitelist-log.jsonl` |
| 每日快照 | SessionStart hook | 記錄每天 rule 清單到 `rule-log.jsonl`；rule 成長 ≥ 30 條時寫 `pending-audit.json` |
| 無 rule 重複指令偵測 & Wildcard 合併建議 | PreToolUse 記 log + UserPromptSubmit 分析（v1.4.0） | 找出「重複無 rule」的指令；主動建議可合併成 wildcard 的組合並產出 TODO |

> v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。

## 使用方法

### 日常使用（不需手動操作）

- **SessionStart**：比對 rule 數量與 watermark，delta ≥ 30 就寫 `pending-audit.json`；今天沒快照過就記今日 rule 清單。
- **PreToolUse**：先檢查 destructive pattern；命中則掃 `$Whitelist`（v1.7.0），命中 whitelist 則寫 `whitelist-log.jsonl` 放行、否則寫 `deny-log.jsonl` 並輸出 deny JSON；同時把每次 Bash/PowerShell 請求記進 `execution-log.jsonl`。
- **UserPromptSubmit**：每天最多一次，exec-log ≥ 200 筆才做分析。有 wildcard 合併候選就列 wildcard 建議；沒候選才 fallback 到個別 ruleless pattern（≥ 5 次）。同時處理 `pending-audit.json` signal。**輸出請 Claude 透過 `todo-management` SKILL 加 `[maintenance]` TODO**。

### 收到提醒 / 稽核 TODO 時

1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
2. 跑 `analyze-execution-log.ps1` 看 `[NO RULE]` 的重複 pattern + `=== Wildcard Consolidation Suggestions ===` 區段
3. 決定：加 wildcard rule / 加個別 rule / 包成 work-script / 保持現狀
4. 對 stale rule（最近 20 筆快照沒出現）→ 從 `settings.json` 移除
5. 更新 watermark；若因 pending-audit 觸發，刪除 `pending-audit.json`
6. **檢查 `whitelist-log.jsonl`**（v1.7.0）——若某條 `whitelistReason` 頻率遠高於預期或有非預期命令被放行，回頭改 hook 內 `$Whitelist` Pattern 收緊。

## 目錄結構

sync-mode 預設位置（跟著 NAS 同步就會自動落成這個結構；實際絕對路徑各機器不同）：

```
~/.claude/skills/permission-lifecycle/         ← SKILL 文件（SKILL/README/CHANGELOG/PURPOSE）
~/.claude/hooks/permission-lifecycle-hook/     ← 執行檔與 state 檔
  ├── hook-session-start.ps1                   ← SessionStart hook
  ├── hook-pretooluse-block.ps1                ← PreToolUse hook（hard-deny + whitelist 放行 + 記 log）
  ├── hook-userpromptsubmit-analysis-check.ps1 ← UserPromptSubmit hook（重複指令提醒）
  ├── lib-analysis.ps1                         ← 共用分析函式庫（hook + analyzer 共用）
  ├── analyze-execution-log.ps1                ← 手動詳細分析報告
  ├── rule-log.jsonl                           ← 每日 rule 清單快照（自動生成）
  ├── execution-log.jsonl                      ← 每次 Bash/PowerShell/Edit/Write 請求（自動生成，v1.5.0 起）
  ├── deny-log.jsonl                           ← 每次 hard-deny 事件（自動生成，v1.6.0 起）
  ├── whitelist-log.jsonl                      ← 每次 whitelist 放行事件（自動生成，v1.7.0 起）
  ├── watermark.json                           ← 上次稽核的 rule 數量基準（稽核後手動更新）
  ├── analysis-check-state.json                ← 提醒 hook 的成長 gate 狀態（自動生成）
  ├── pending-audit.json                       ← rule 成長超標旗標（SessionStart 寫，Claude 稽核後刪）
  └── analysis-reminded-YYYY-MM-DD.flag        ← 每日去重旗標（提醒每天最多一次）
```

完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。

## 限制

- 只追蹤 user-level rules（`~/.claude/settings.json`），不追蹤 project-level `settings.local.json`。
- pattern↔rule 比對用 `-like` 通配符 + tool 分離（跟 Claude Code 真實 matcher 一致），仍可能有邊際誤判，稽核需人工判斷。
- hook 原理上無法區分 allow-once 與 always-allow（PreToolUse 在權限提示前執行），故「重複指令偵測」是代理訊號，非精確計次。
- 破壞性 pattern 比對會先剝引號內容以去誤判，代價是把危險指令整段塞進引號的極端情況會漏擋（行為規範為主防線）。
- **Wildcard 合併建議只做 suffix wildcard**（v1.4.0）：對「中間變化、頭尾固定」的中間 wildcard（如 `Bash(scp * host:/path)`）目前不建議，需人工判斷。
- Signal B 觸發後 `pending-audit.json` 由 Claude 稽核完後手動刪除；忘了刪不會壞事，下次 SessionStart 若仍超標會覆寫。
- **Destructive whitelist 是硬編碼陣列**（v1.7.0），要新增條目請改 `hook-pretooluse-block.ps1` 頂端 `$Whitelist` 並走 asset-governance workflow bump minor；不做動態 UI、不做互動式編輯器。

## 安裝提醒

套用到本機後，請先解決本資產與本機既有 hooks 設定（特別是 `settings.json` 的 `hooks` 區塊）之間的矛盾，再開始使用。

Script 內部路徑用 `$PSScriptRoot` 自我定位（v1.4.1 起），跨機器移動時**不需**修改 `.ps1` 內容；`settings.json` 裡的 hook command 仍需寫該機器的實際絕對路徑（由當機的 `$env:USERPROFILE` / `$HOME` 現場算），這一部分無法自動化。
