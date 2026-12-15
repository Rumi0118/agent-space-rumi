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

## 2026-12-15 補充

- 再次發生，這次 owner 在**別台機器**：`10206-DT-016` 的 pid 11820（queue sheet 第 4083 列，心跳停在 09:23:55）與 pid 4324（第 4095 列，心跳停在 09:41:55）sheet 心跳已停，NAS 鎖還在，擋住 `10202-DT-005` 的 agent-workspace 發布約 30 分鐘（6 次 `LOCK_TIMEOUT`；第 4092／4097／4101 列的 `CUT_IN:10206-DT-016:11820:...`／`CUT_IN:10206-DT-016:4324:...` 是 NAS 鎖持有者）。那兩個 process 是否被殺掉，未在 10206-DT-016 上確認。
- 「建議下一步」的「同 host 且 pid 不存在即視為過期」不涵蓋這種跨機器的情況；跨機器時只能靠心跳逾時，或比對 queue sheet 該 token 的心跳。
- 相關：sheet 前列與 NAS 鎖持有者分開顯示、SHEET_DOWN 後原列不關閉，記在 [todo-sgb-queue-sheet-orphan-rows-and-lock-timeout-owner-20261215](todo-sgb-queue-sheet-orphan-rows-and-lock-timeout-owner-20261215.md)。
