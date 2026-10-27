---
source: close-check-rumi
original_date: 2026-10-09
status: todo
---

## 2026-10-09 新增待辦（`/close-check-rumi` Intent 2）：在 NAS 專案目錄跑 `check-state-items-consistency.ps1` 的固定機械步驟

**現象**：`/project-run` 結案後必須重跑 `check-state-items-consistency.ps1`（SKILL §9），但專案實體在 NAS（`/home/jenkins/agent-workspace/asset-maintain/<project>`），NAS 沒有 pwsh，腳本只能在本機跑。本 session 每次都手工做：`ssh ... tar cf - <project>` → 本機建暫存目錄解開 → `powershell -File check-state-items-consistency.ps1 -ProjectPath <暫存>` → 看 exit code，共 5 次以上（暫存目錄還一度留在 `C:\ClaudeCode`，被 rm 攔截 hook 擋住無法刪）。
重驗方式：`ls ~/.claude/scripts ~/.claude/skills/synology-agent-script` 看是否已有此包裝動作。

**為什麼 agent 不能直接處理**：這是「新增 synology-agent-script action 或 project-run script」，屬治理資產變更，需使用者裁示放在哪個資產（synology-agent-script 新 action，或 project-run/script 加 `-RemoteHost` 參數）。

**建議下一步**：新增一個固定入口（輸入：遠端專案路徑；行為：tar 到 `$env:TEMP` 唯一子目錄 → 跑腳本 → 回傳 exit code 與輸出 → 用 `archive-move` 或 `.trash` 清暫存），讓 `/project-run` 與 `/close-check-rumi` 一行呼叫。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-nas-project-consistency-check-wrapper-20261009.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-nas-project-consistency-check-wrapper | `delegate/ts-cls-sasm-nas-project-consistency-check-wrapper/out/classify.tsv` | 待回收 |

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。
