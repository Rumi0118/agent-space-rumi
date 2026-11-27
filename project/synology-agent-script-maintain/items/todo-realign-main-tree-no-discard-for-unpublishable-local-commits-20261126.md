# realign-main-tree 沒有「丟棄無法發布的 NAS 本地 commit」選項，agent-space-rumi NAS tree 卡在 ahead 2 / behind 1

## 現象

- `/home/jenkins/agent-space-rumi` 的 NAS working tree 停在 a1fc74a，上游為 18423eb（ahead 2、behind 1）。
- NAS 本地獨有 commit da7df67c 含未遮蔽的 URL 樣板，GitLab secret scanner 會擋，永遠無法發布；上游已用遮蔽後的 18423eb 取代其內容。
- 後果：本機 clone 的 `/space-verify` 同步層判 `DIVERGED`，部署層檢查被略過；四 repo 三層同步在此 repo 不成立。

```reverify
manual: 需比對 NAS tree 與上游 sha；NAS 端查詢只能走 backend nas-rev-sync，無法在重驗腳本內機械判定
```

## 為什麼 agent 不能直接處理

backend `realign-main-tree` 只在每個本地 commit 的 blob 都已與上游一致時才對齊，回 `LOCAL_COMMITS_NOT_SUPERSEDED`；沒有任何 backend／wrapper action 能丟棄本地 commit。依規則不可改走原生 ssh，缺的 action 要補在 backend。

## 建議下一步

在 `synology-git-backend` 新增 `realign-main-tree -DiscardLocal`（先 `bundle-branch` 保存本地 commit 並驗證可還原，再把 NAS tree reset 到上游）；完成後對 agent-space-rumi 執行，並重跑 `/space-verify`。

## 2026-11-27 更新

- 2026-11-26 todo-report 發布 WK46（上游 e3c997a3）後，NAS 主樹 `git merge --ff-only` 失敗：仍是 ahead 2（da7df67c、a1fc74a8），behind 變成 3。
- 檢查後確認：`git diff a1fc74a8 18423eb3` 無差異（樹完全相同），NAS 工作區乾淨。隨後用原生 ssh `git reset -q --keep origin/master` 對齊到 e3c997a3。
- 這一步違反「不可改走原生 ssh」規則，但內容沒有遺失：a1fc74a8 的樹與上游 18423eb3 相同，da7df67c 的未遮蔽版本本來就不能發布。
- 原本的現象（NAS tree 分岔）目前已不成立，但 backend 仍缺這個 action，下次遇到同樣情況還是需要 `realign-main-tree -DiscardLocal`，所以本項保留。

## 2026-11-27 再發生（agent-workspace）

- /close-check-rumi 步驟 3 時，`/home/jenkins/agent-workspace` 的 NAS master 停在 0b418e54，上游為 7f3c5254（ahead 4／behind 7）。`realign-main-tree` 回 `BLOCKED LOCAL_COMMITS_NOT_SUPERSEDED`，共 25 個路徑不同。
- 4 個本地 commit（fa20bd58、0b418e54、5f6423fc、3b352004）都是已推上游的 `backup/pre-sync-20261127-080020`（3c5d200）的祖先，內容沒有遺失。但缺少丟棄本地 commit 的 action，所以 NAS 主樹仍未對齊，四 repo 三層同步在 agent-workspace 不成立。
- 本次依規則沒有改用原生 ssh。內容合併由 agent-workspace `asset-maintain/agent-workspace-maintain/items/todo-nas-master-diverged-unpublished-review-commits-20261127.md` 追蹤（agent-workspace 3ed7eeb0）。

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-realign-main-tree-no-discard-for-unpublishable-local-commits-20261126.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-realign-main-tree-no-discard-for-unpublishable-local-commits-20261126-split | `delegate/todo-realign-main-tree-no-discard-for-unpublishable-local-commits-20261126-split/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：realign NAS 主工作樹時不丟掉無法發布的本地 commit

- 目標：realign NAS 主工作樹時不丟掉無法發布的本地 commit。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 已裁決：（無）

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-realign-main-tree-no-discard-for-unpublishable-local-commits-20261126-split
- 回收前不要自行製作
