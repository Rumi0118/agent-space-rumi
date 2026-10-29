# record-command.ps1 的參數被 PowerShell 縮寫吃掉，輸出中文變成 ??

## 現象
2026-10-29：用 `record-command.ps1 -Exe <prog> ... -n -i --item` 時，`-n`、`-i`、`--item` 被當成 `-ItemPath` 的縮寫而報 ParameterAlreadyBound；程式輸出含中文（例如 `queue.py list` 的「取消」）被記成 `??`，使 /gate-qa 審查者不接受該紀錄。目前靠 wrapper `.ps1` 與先設 `[Console]::OutputEncoding` 繞過。

```reverify
manual: 需要重現該情境，無機械檢查
```

## 為什麼 agent 不能直接處理
record-command 的 `[CmdletBinding]` 允許參數縮寫，且以主控台編碼解碼子程式輸出。

## 建議下一步
讓 record-command 關閉縮寫比對（或把程式參數放在 `--` 之後）並以 UTF-8 解碼；補自測。屬 project-run 資產，走 /asset-set + /execute-division。

## State Tracker

- 2026-10-29：建立（/close-check-rumi 步驟 1 Intent 2），未開始。
