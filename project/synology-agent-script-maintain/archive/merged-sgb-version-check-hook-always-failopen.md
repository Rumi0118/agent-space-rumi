# synology-git-backend 的 version-check hook 因缺 identity.local.json 永遠 fail-open

**狀態**：待辦
**Priority**：Low
**來源**：2026-10-08 獨立 QA 處理 `todo-background-git-pull-followups` 時發現

## 內容

`agent-space-rumi/skill/synology-git-backend/hooks/hook-pretooluse-version-check.ps1` 第 92-93 行：只有在 `..\identity.local.json` 存在時才對遠端做版本檢查，不存在即 `Emit-Allow`；註解標為 deferred。本機沒有該檔，也沒有流程會建立它，所以遠端版本檢查實際上從不執行。

## 要解決什麼

決定要實作（提供建立 identity.local.json 的方式）還是移除這段死路徑，並更新 SKILL／README 的相關描述。

## 追記（2026-10-19）

機制連結：本項是 [[todo-asset-retirement-reference-sweep]] 涵蓋的症狀之一（`identity.local.json` 退役後檢查前提未更新）；`hook-pretooluse-version-check.ps1:92` 仍檢查該檔，現象仍成立。

## 移出紀錄（2026-10-29 /auto-project-run review-1 負責範圍檢查）

- 原專案：`agent-workspace/asset-maintain/agent-workspace-maintain`
- 判定依據：`hook-pretooluse-version-check.ps1` 屬 `synology-git-backend`（住在 agent-space-rumi），由 synology-agent-script-maintain 負責（其 `TARGET.md`：synology-git-backend／synology-agent-script／permission-lifecycle 分工）；本專案 `STATE.md`「範疇」段只涵蓋 agent-framework／agent-knowledge／agent-workspace。
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`
- 關聯：與該專案 [todo-sgb-spec-hooks-alignment-20261020](todo-sgb-spec-hooks-alignment-20261020.md) 第 13 行「version-check hook：決定註冊並修 fail-open，或退役」重疊，下一輪該專案 review 決定是否合併。

## 合併（2026-11-27，/auto-project-run review-3）

- merged：併入 [todo-sgb-spec-hooks-alignment-20261020](../items/todo-sgb-spec-hooks-alignment-20261020.md)；理由：同一份 SPEC 與 hooks 對齊工作（version-check hook 的 fail-open 是其中一條）。
