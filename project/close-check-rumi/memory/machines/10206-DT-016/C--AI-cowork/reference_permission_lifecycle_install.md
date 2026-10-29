---
name: reference-permission-lifecycle-install
description: permission-lifecycle 三支 hook 在本機的安裝位置——settings.json 呼叫、hook 檔存放、artefact 產物
metadata: 
  node_type: memory
  type: reference
  originSessionId: 15079f8c-3360-4fe5-8829-702b78f90db0
  modified: 2026-10-02T04:28:15.797Z
---

## 本機安裝路徑

```
C:\Users\Synology\.claude\hooks\permission-lifecycle\
```

（2026-08-02 從 NAS ClaudeConfig pull 後更新；舊路徑 `permission-lifecycle-hook\` 已停用）

v1.4.1 起 `.ps1` 檔案內 `$SCRIPT_DIR = $PSScriptRoot`（PowerShell built-in），**不寫死絕對路徑**——`settings.json` 呼叫時只要指向安裝目錄下對應 `.ps1`，script 自動 self-derive 相對於自己的位置。

## 目錄內容

| 檔案 | 用途 |
|---|---|
| `hook-session-start.ps1` | SessionStart hook：每日快照 + 稽核旗標 |
| `hook-pretooluse-block.ps1` | PreToolUse hook：破壞性硬 deny + exec-log 記錄 |
| `hook-userpromptsubmit-analysis-check.ps1` | UserPromptSubmit hook：Signal A + B 提醒 |
| `lib-analysis.ps1` | 共用函式庫 + `$PL_*` 全域門檻常數 |
| `analyze-execution-log.ps1` | 手動跑的詳細分析報告 |
| `rule-log.jsonl` | 每日 rule 快照（產物） |
| `execution-log.jsonl` | 每次 Bash/PowerShell 請求（產物） |
| `watermark.json` | 稽核基準（產物） |
| `analysis-check-state.json` | UserPromptSubmit hook 狀態（產物） |
| `pending-audit.json` | Signal B 稽核旗標（產物，稽核完刪除） |
| `analysis-reminded-<date>.flag` | 每日提醒去重旗標（產物） |
| `CHANGELOG.md` / `README.md` | 執行副本自己的文件（跟 SKILL 版本文件不是同一份） |

## settings.json 對應段落

三個 hook 都在 `~/.claude/settings.json` 的 `hooks` 段，command 走 PowerShell `-File` 指向本目錄：

```json
"SessionStart":       "C:\\Users\\Synology\\.claude\\hooks\\permission-lifecycle\\hook-session-start.ps1"
"PreToolUse":         "C:\\Users\\Synology\\.claude\\hooks\\permission-lifecycle\\hook-pretooluse-block.ps1"
"UserPromptSubmit":   "C:\\Users\\Synology\\.claude\\hooks\\permission-lifecycle\\hook-userpromptsubmit-analysis-check.ps1"
```

## 相關

- SKILL 版本文件：`C:\Users\Synology\.claude\skills\permission-lifecycle\`（跟本目錄的 README/CHANGELOG **不是同一份**——SKILL 資料夾是給 Claude 讀的規格；本目錄是執行 runtime）
- **【2026-10-02 更新】遠端 canonical 已搬家**：claude-skills repo 已退役（清空至只剩 `.git`/`.gitignore`）。經由 `agent-space-rumi` 的 `install/manifest/install-items.json` 確認，canonical 現在是 `/home/jenkins/agent-space-rumi` repo 下的 `skill/permission-lifecycle/`，本機 junction 目標即由此而來（非上方「執行 runtime」那份複製檔，是 skill 規格來源）。舊的 `git@git.synology.inc:snq/agent-workspace.git`（branch `Rumi`）→ `skills/tools/permission-lifecycle/` 這條路徑已失效，不要再用。
- 換機器 checklist（已更新）：clone `agent-space-rumi` → 跑它自己的 `install/space-install.md` 安裝流程（manifest 驅動，`type: hook` 項目會自動複製檔案到安裝路徑 + 註冊 `settings.json`）→ 不需再手動複製 `skills/tools/permission-lifecycle/`，流程已 manifest 化。

**（歷史，已失效）舊 2026-09-17 遷移記錄**：曾記錄 canonical 搬到 `git@git.synology.inc:snq/agent-workspace.git` 的 `Rumi` branch，`rumilu/claude-skills` 不再更新——這整套 claude-skills 時代的說法現已被上方 2026-10-02 的新四庫架構取代，保留僅供對照，不再代表現況。
