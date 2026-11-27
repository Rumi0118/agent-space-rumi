# 被中斷的 backend 呼叫留下的遠端鎖要等約 10 分鐘才會失效

## 現象
2026-10-29：一次 `sync-upload-ahead` 因呼叫端 PowerShell 錯誤被中斷，遠端 mutex 留在 `/home/jenkins/agent-space-rumi`，之後所有發布都回 `LOCK_TIMEOUT`（owner 為本機已不存在的 pid，age 從 107 秒長到 600 秒以上）才被 steal，期間約 10 分鐘無法發布。

```reverify
manual: 需要重現該情境，無機械檢查
```

## 為什麼 agent 不能直接處理
鎖只靠 heartbeat 逾時 600 秒判定過期；同機器的 owner pid 已不存在時仍要等。

## 建議下一步
owner 的 host 與本機相同且 pid 不存在時，可立即視為過期（仍須原子 steal 並寫 audit）；補離線測試。屬 synology-git-backend，走 /asset-set + /execute-division。

## State Tracker

- 2026-10-29：建立（/close-check-rumi 步驟 1 Intent 2），未開始。
