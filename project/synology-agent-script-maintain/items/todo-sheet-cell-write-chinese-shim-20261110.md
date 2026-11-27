# 試算表單格寫入（含中文）每次都要手繞 synoagentcli shim，容易截斷

- 建立：2026-11-10（/close-check-rumi Intent 2：不需要 LLM 介入的固定動作）
- 類型：固定動作待腳本化
- Priority：低

## 現象

2026-11-09 處理 synocam 成果檢查（試算表第 43 列）時，要把含中文的多行字串寫進線上試算表單格。直接用 PATH 上的 `synoagentcli office spreadsheet values update ... --values-json '<中文>'`（shim）中文會被截斷；改成每次手寫一支 Python，用 `subprocess` 直接呼叫 `bun.exe` 加 `synoagentcli` 的 `dist/cli.js`，再用 `json.dumps(..., ensure_ascii=False)` 組 `--values-json`。寫完還要另外 `office export --format ms --ms-extension xlsx` 匯出、用 openpyxl 讀回確認，兩段都是固定步驟，只有試算表 id、sheet 名、範圍、內容會變，沒有 LLM 判斷。

## 建議下一步

在 `synology-agent-script` 加一個 action（例如 `sheet-cell-write`）：輸入試算表 id 或 URL、sheet 名、A1 範圍與內容檔（UTF-8），內部用 bun 直呼 cli.js 避開 shim，寫完自動匯出並讀回比對，不符則回非 0。是否動手與 action 名稱，由使用者另行裁示（本項只記錄這個固定動作存在）。

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sheet-cell-write-chinese-shim-20261110.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-sheet-cell-write-chinese-shim-20261110-split | `delegate/todo-sheet-cell-write-chinese-shim-20261110-split/out/` | 待回收 |

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-sheet-cell-write-chinese-shim-20261110-split
- 回收前不要自行製作
