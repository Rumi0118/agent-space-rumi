# check-state-items-consistency.ps1 不認得 `runtime/items`、`runtime/archive` 目錄結構

## 現象
- synocam-web-ui-autotest 專案的 item 放在 `runtime/items/` 與 `runtime/archive/`，STATE.md 連結為 `runtime/items/<name>/item.md`。`agent-framework/skills/project-run/script/check-state-items-consistency.ps1` 只掃 `<project>/items/` 與 `<project>/archive/`，所以對該專案的 ORPHANED／DANGLING 完全看不到。
- 2026-10-23 在 rc56 報告 item（`done-todo-rc56-report-mechanism-section-coverage`）收尾時，這支腳本無法使用，只能用 backend `list` 手動對照 STATE.md 的 33 條連結，結果無 DANGLING。
- 同一個專案另有 `todo-archive-tooling-runtime-items-layout`，由另一個 session 處理封存工具對 runtime 結構的支援；consistency 腳本是否在該 item 範圍內尚未確認。

```reverify
check: nas grep -F runtime/ /home/jenkins/agent-framework/skills/project-run/script/check-state-items-consistency.ps1
still-true-if: empty
```

## 為什麼 agent 不能直接處理
- 腳本屬 agent-framework 共享治理檔，改動需要既有授權；本 session 的 Contract 範圍只含 rc56 報告，改腳本屬範圍外。
- 另一個 session 正在處理同專案的封存工具 item，同時改相關腳本會與其併發。

## 建議下一步
- 先確認 `todo-archive-tooling-runtime-items-layout` 的範圍是否包含 consistency 腳本；若不含，在該專案另開 item，讓腳本能解析 `runtime/items` 與 `runtime/archive`（連結與實際檔案兩邊），並補 tests/self。
