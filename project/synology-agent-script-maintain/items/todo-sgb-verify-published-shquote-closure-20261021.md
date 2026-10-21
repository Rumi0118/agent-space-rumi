---
source: project-run todo-sgb-read-ref-test-spec-markers-20261021
original_date: 2026-10-21
status: todo
---

## 2026-10-21 新增待辦：backend v2.21.0 的 `verify-published` 一律失敗（`Get-ShQuote` 無法辨識）

### 觀察到的現象
`synology-git-backend.ps1 -Action verify-published -Commit <sha>`（v2.21.0，repo 內版本）以明確連線參數執行，錯誤為 `Get-ShQuote 詞彙無法辨識`，位置 `synology-git-backend.ps1:623`（`New-RemoteGitRunner` 內的 scriptblock）。

### 機制缺口
`New-RemoteGitRunner` 回傳 `{ ... Get-ShQuote ... }.GetNewClosure()`。`GetNewClosure()` 建出的動態模組看不到定義在腳本範圍的函式（`Get-ShQuote` 在第 1115 行才定義，且屬腳本範圍），scriptblock 一執行就找不到它。`verify-published` 是發布後的驗證動作，它永遠失敗，等於發布後沒有 backend 認可的驗證路徑；本次 run 只能用 `fetch-upstream-ref` 加 `git fetch origin +refs/remotes/origin/master:...` 讀上游代替。

### 方向
讓 runner 內不依賴腳本範圍函式（把 quote 函式內嵌進 scriptblock，或在 `GetNewClosure` 前把函式放進 scriptblock 可見的範圍），並在 `tests/self` 補一個會執行 `verify-published` 路徑的測試（目前沒有任何測試走到 `New-RemoteGitRunner`，所以 v2.21.0 發布時沒被攔下）。同時查 `rev-parse` 預設參數是否走同一路徑（本 run 第一次呼叫也撞到同一個錯誤）。
