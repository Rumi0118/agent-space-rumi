# check-state-items-consistency.ps1 把 items/README.md 與 archive/README.md 誤判為 LEFTOVER，收尾步驟 6 永遠 exit 1

## 現象

2026-11-27 /close-check-rumi 步驟 6：對 `project/close-check-rumi` 跑 `check-state-items-consistency.ps1 -FixOrphan`，新 item 的 ORPHANED 都已補列（`FIXED:`），沒有 DANGLING，但仍輸出 `LEFTOVER: items/README.md` 並 exit 1。原因：腳本的 LEFTOVER 比對把名稱去掉 `.md` 與第一個破折號前綴，`README.md` 兩邊都變成 `README`；而 `items/README.md`（進行中待辦說明）與 `archive/README.md`（封存說明）是 scaffold 各自不同的說明檔，並非搬檔殘留。此狀態在 scaffold 建立時（commit d4f517b）就存在，任何帶這兩份 README 的專案都會遇到。

```reverify
manual: command not allowed（需執行 .ps1 腳本，重驗方式：對本專案跑 check-state-items-consistency.ps1，輸出含 LEFTOVER: items/README.md 即仍成立）
```

## 為什麼 agent 不能直接處理

腳本在 agent-framework 的 project-run skill，屬共用框架資產，修改需走框架維護的 gate；收尾流程只能回報，不得自行改共用腳本或刪除 scaffold 的 README。

## 建議下一步

project-run 維護 session 在 `Get-LeftoverKey` 的比對前排除 `README.md`（與步驟 6 對 ORPHANED 的規則一致：排除 `README.md` 及 `_` 開頭檔案），並補一個測試：items 與 archive 各有不同內容的 README.md 時應 exit 0。
