# todo：把不屬於本專案的 9 個 item 搬到各自對應的專案

來源：2026-10-07 `/project-run` 開頭盤點，使用者已裁示「搬到對應資產的專案」，尚未執行。

## 現象

`items/` 中約有 9 個 item 的範圍不屬於 `synology-agent-script-maintain`（需重新盤點確認清單）。

## 為什麼 agent 不能直接處理

跨專案搬移會動到兩邊 STATE.md 與其他專案的 items，需逐項確認目標專案；此為已裁示但未執行的待辦。

## 建議下一步

1. 重新盤點並列出每個 item 的目標專案。
2. 搬移並更新兩邊 STATE.md 索引，兩邊各重跑 `check-state-items-consistency.ps1`。

## 2026-10-27 結案（/auto-project-run 第 13 輪）

替代證據：2026-10-27 `/auto-project-run` 第 13 輪負責範圍檢查已逐項搬移（清單見本專案 STATE.md 已完成表當日列與該輪輸出），兩邊 `check-state-items-consistency.ps1` 都通過。
