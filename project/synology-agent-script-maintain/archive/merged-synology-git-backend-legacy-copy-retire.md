# 退役 ~/.claude/scripts 內舊版 synology-git-backend 副本

**狀態**：待辦
**Priority**：Medium
**來源**：2026-10-08 處理 `todo-background-git-pull-followups` 第 3 點時確認

## 內容

現行本機有兩份 `synology-git-backend.ps1`：

| 路徑 | 行數 | 版本標記 | sha256 前 8 碼 |
|---|---|---|---|
| `~/.claude/agent-space-rumi/skill/synology-git-backend/synology-git-backend.ps1`（`~/.claude/skills/synology-git-backend` 對應） | 2340 | 較新 | c338dc84 |
| `~/.claude/scripts/synology-git-backend/synology-git-backend.ps1` | 603 | `1.6.0` | 12d2ad3e |

兩者早已不相同，舊副本是 2026-08-07 安裝的殘留。auto memory 的「synology-git-backend-tool」「reference-sync-tool」仍指向 `~/.claude/scripts/...` 舊路徑，且 allow rule 可能指向舊路徑。

## 要解決什麼

先確認有哪些 allow rule／文件／腳本仍引用舊路徑，決定遷移到 `~/.claude/skills/synology-git-backend` 後退役舊副本，並修正 memory 與 allow rule 的路徑。注意：本機 `~/.claude/scripts` 不在 repo 內，刪除舊副本須使用者同意；allow rule 屬 permission-lifecycle 管轄。

## 追記（2026-10-19）

機制連結：本項是 [[todo-asset-retirement-reference-sweep]] 涵蓋的症狀之一。2026-10-19 重驗：`~/.claude/scripts/synology-git-backend/` 仍存在，現象仍成立。

## 移出紀錄（2026-10-29 /auto-project-run review-1 負責範圍檢查）

- 原專案：`agent-workspace/asset-maintain/agent-workspace-maintain`
- 判定依據：退役對象 `~/.claude/scripts/synology-git-backend` 是 synology-git-backend 的舊部署副本，由 synology-agent-script-maintain 負責（其 `TARGET.md` 與「退役中舊資產交接」）；MEMORY 指向舊路徑的部分由 `/memory-consolidate` 處理。
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`
- 關聯：與該專案 [todo-backend-v2130-other-deployment-copies-sync-20261007](todo-backend-v2130-other-deployment-copies-sync-20261007.md) 第 20 行（本機 runtime 複製仍是 1.6.0）重疊，下一輪該專案 review 決定是否合併。

## 合併（2026-11-27，/auto-project-run review-3）

- merged：併入 [todo-backend-v2130-other-deployment-copies-sync-20261007](../items/todo-backend-v2130-other-deployment-copies-sync-20261007.md)；理由：同一件事：其他部署副本要同步或退役。
