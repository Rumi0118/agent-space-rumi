# /space-verify 步驟 1：以 `powershell -File` 帶 `-IgnorePatterns @(...)` 陣列時 sync-status 誤回 UNREACHABLE

## 現象
- 2026-10-28 `/close-check-rumi` 步驟 4 執行 `/space-verify`。把 `sync-status.ps1 -ClonePath <clone> -IgnorePatterns @('*.basehash', ...)` 包在 `& powershell -NoProfile -File ...` 裡呼叫，結果回 `UNREACHABLE`，但 `git fetch` 與 `git ls-remote` 都正常。
- 改成在同一個 PowerShell 行程內直接 `& <script> -IgnorePatterns @(...)`，結果回 `OK`，12 個部署項目全 OK，3 個 hook 皆 REGISTERED。
- 只帶單一字串 `-IgnorePatterns '*.basehash'` 時，經 `powershell -File` 也回 `OK`。
- 原因推測：經 `-File` 的子行程時陣列被攤平成多個位置參數，`sync-status.ps1` 內某個後續步驟（例如 `git status` 解析）因此失敗，被一律歸成 `UNREACHABLE`。
- 本輪沒有任何檔案被修改；這只影響 verify 的判讀，結果是誤報網路不通。

```reverify
manual: 需在有網路的環境以 powershell -File 帶陣列參數實跑 sync-status.ps1 才能重現，不屬 items 目錄內的白名單唯讀指令
```

## 為什麼 agent 不能直接處理
- 修的是 agent-framework 的 `skills/framework-lifecycle/script/sync-status.ps1`（共用腳本，三台機器與 `/framework-verify`、`/space-verify` 都依賴），屬資產維護，要走該資產的 project-run 流程與自測，不是收尾步驟範圍。
- `/space-verify` command 文字本身要求「額外帶一組固定參數」，沒有指定呼叫方式；是否要把呼叫範例或錯誤分類（把「參數解析失敗」與「真的連不上」分開）寫進 command，需要資產 owner 決定。

## 建議下一步
1. 在 `framework-lifecycle` 對應專案開 item：讓 `sync-status.ps1` 在 `git ls-remote` 成功、後續步驟失敗時回報不同於 `UNREACHABLE` 的狀態或明確錯誤訊息，並補一個「經 `powershell -File` 帶多個 `-IgnorePatterns`」的自測。
2. `/space-verify` command 的步驟 1 補一句建議呼叫方式（同行程直接呼叫腳本，或用逗號串成單一字串）。
