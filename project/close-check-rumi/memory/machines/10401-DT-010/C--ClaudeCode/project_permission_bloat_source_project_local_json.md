---
name: project-permission-bloat-source-project-local-json
description: rule-log 觀察到 delta 暴增（46->679）的真正原因是專案層級 settings.local.json 塞了 633 條一次性字面規則，不是 user-wide 出問題
metadata: 
  node_type: memory
  type: project
  originSessionId: 518345c0-b550-4ddc-ac76-275c5a355c9a
  modified: 2026-09-05T04:42:31.733Z
---

2026-09-05 稽核發現：`~/.claude/settings.json`（user-wide）一直很乾淨（穩定在 51 條，無 stale）。真正把 `pending-audit.json` delta 推到 633 的，是 `C:\ClaudeCode\.claude\settings.local.json`（專案層級）——裡面大量規則是「把整條指令連同唯一參數（commit message、host key、路徑）都字面寫死」，例如每次 synology-git-backend.ps1 呼叫、每次 ssh/scp 都各自變成一條規則。這類規則因為參數每次不同，幾乎不會再命中，等於白長規則數，卻不會真正減少 allow 跳窗。

**Why**：[[permission-lifecycle]] 的 hook-session-start 本來就會把 user-wide 和這個硬編碼的專案路徑一起算進 delta（見 SKILL §Limitations），但清理動作（add-rule/remove-rule）永遠只寫 user-wide（§D 政策）——所以看到 delta 很大時，第一步應該先查是不是這個專案檔案在灌水，而不是急著去 user-wide 找 stale。

**How to apply**：下次看到 delta 異常大，先分別數 user-wide 和 `C:\ClaudeCode\.claude\settings.local.json` 的 allow count 對照，再決定要不要處理專案層級（通常這類一次性規則沒有清理必要，因為關掉它們不影響未來——它們本來就不會再命中；真正該做的是找 exec-log 裡「同一個工具反覆用、只是參數不同」的 pattern，把它整併成 wildcard 寫回 user-wide）。已依此在此次稽核加了 18 條規則（已知內部腳本 12 條 + 固定 NAS host 的 ssh/scp 6 條），user-wide 從 51 條加到 69 條。
