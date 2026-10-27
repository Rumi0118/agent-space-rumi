---
source: close-check-rumi 收尾（session be23d32d，todo-gate-maintain-loop-prone-question-check 第 1–4 輪）
original_date: 2026-10-16
status: todo
---

## gate reviewer 派工的兩個固定動作包成 action

**現象**：跑 `/gate-maintain`（以及 `/gate-*`）派局外 reviewer 時，每一輪都手寫同樣兩段：

1. **派工前藏檔、完成後還原**：為了讓 reviewer 看不到 item、STATE 和舊輪暫存目錄，每輪都要把 `item.md*`、`STATE.md*`、`C:\ClaudeCode\tmp_item*` 手動 `mv` 到 `%TEMP%\hold-item<N>\`，reviewer 結束後再逐一搬回。漏搬或搬錯目錄就會讓 reviewer 看到預期答案，或讓後續 backend `write` 找不到 baseline。
2. **從 session jsonl 抽 background agent 的 `<result>`**：要把 reviewer 答案逐字寫進 item，每輪都重寫一段 Python，在 `~/.claude/projects/<proj>/<session>.jsonl` 裡找含 `<task-id>…</task-id>` 的 task-notification，再取 `<result>…</result>`。第 4 輪第一次還寫錯，抽到了腳本自己的字串。

重驗方式：在 `synology-agent-script` 的 SKILL.md 用 grep 搜 `hold`／`task-result` 這類 action 名稱；沒有對應 action，現象就仍成立。

**為什麼 agent 不能直接處理**：要在 synology-agent-script 新增 action，屬於改動治理資產，需要使用者裁示範圍和命名；收尾流程只能記錄。

**建議下一步**：在 synology-agent-script 加兩個 action：
- `hide-paths -Paths -HoldDir` 加上對應的 `restore-paths`：搬移和還原時核對檔案數與 hash；
- `task-result -SessionJsonl -TaskId -Out`：只取最長的那段 `<result>`，用 UTF-8 寫出。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-gate-reviewer-hide-and-task-result-actions-20261016.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-gate-reviewer-hide-and-task-result-actio | `delegate/ts-cls-sasm-gate-reviewer-hide-and-task-result-actio/out/classify.tsv` | 待回收 |

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。
