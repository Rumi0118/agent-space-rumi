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

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：被中斷的呼叫留下的鎖不再擋發布 10 分鐘

- 目標：被中斷的呼叫留下的鎖不再擋發布 10 分鐘。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 已裁決：（無）

## State Tracker

- 2026-10-29：建立（/close-check-rumi 步驟 1 Intent 2），未開始。
- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-sgb-lock-left-by-killed-call-blocks-publish-10min-20261029-split
- 回收前不要自行製作

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-lock-left-by-killed-call-blocks-publish-10min-20261029.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-sgb-lock-left-by-killed-call-blocks-publish-10min-20261029-split | `delegate/todo-sgb-lock-left-by-killed-call-blocks-publish-10min-20261029-split/out/` | 待回收 |
