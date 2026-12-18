# project-run v4.0.2 在「沒有 agent-knowledge clone」的機器上遇到的問題（給來源修復）

日期：2026-12-17　機器：家用機 <HOME-MACHINE>（Windows 10, PowerShell 5.1）　run：`/project-run 挑一個 item 處理 game-fix`
使用者目標：沒有 agent-knowledge 也可以運作。本檔只列 project-run 本身的問題，只陳述事實與證據。

## 環境事實
- 本機有 `<USER-HOME>\.claude\agent-framework\`（skills\project-run v4.0.2）；沒有 agent-knowledge、agent-space-rumi 的 clone。

## 問題

### P1（阻塞）流程 SPEC `contract-plan-execute-qa-spec` 沒有檔案
- 引用處：`skills/project-run/SKILL.md`（section 14）、`README.md:12`、`commands/project-run.md:36`。
- 現象：fresh agent 在 agent-framework、agent-knowledge、agent-space-rumi、workflow-backup 都找不到此檔；section 14 要求總檢查用 SPEC §4.2 的 qa-1..qa-6，六題內容讀不到，六題全 no（`record-gap: no-spec`），run 只能 BLOCKED。
- 修法：讓流程 SPEC（至少 §4.2）隨 agent-framework 發佈，使沒有 agent-knowledge 也讀得到。

### P2 `check-gate-ready.ps1` inv-2 找不到 execute-item 的稽核行
- 現象：不帶 `-AuditLog` 時只找 `~/.claude/executions/_audit.log` 與 item 資料夾的 `_audit.log`（`check-gate-ready.ps1:126-127`）；`close-context.ps1` 實際寫到 `executions\_default\_audit.log`，inv-2 回報 COMPLETE 行對不上，加 `-AuditLog` 才通過。

### P3 `record-gate-round.ps1` 把 reviewer 文字內的 ` | ` 當欄位分隔
- 現象：reviewer 的 deviation 含 ` | `，回報 `INVALID: an answer line must have 4 fields`（`record-gate-round.ps1:209`），整輪未記錄；主 session 只能改寫 reviewer 原文後才記得進去，與「逐字記錄」衝突。

### P4 inv-6 baseline 判斷
- 現象：baseline 段寫「所有 baseline 檢查 green（無 red）」被判缺；需出現 `red|green` 後接數字（`check-gate-ready.ps1:298`）。該專案沒有 tests/self、沒有 STATE.md，SKILL section 13 point 5 沒說這種情況怎麼寫。

## 修好後驗收
- 在沒有 agent-knowledge、agent-space-rumi 的機器上，總檢查的 reviewer 只靠 agent-framework 就讀得到 qa-1..qa-6 的題目。

## 證據位置
- 稽核行：`<USER-HOME>\.claude\executions\_default\_audit.log`
- 該 run 的記錄：`<LEGACY-BACKUP-REPO>\project\repeatable\game-automation\game-scheduler\items\done-scheduler-paused-overnight-1216-20261217.md`（`## Final check log`）
