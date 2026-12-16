# git-sync-branches -PruneStale 把已 bundle 關閉的分支還原回三層

2026-11-12 由 /close-check-rumi 步驟 1（Session 收尾要求第 1 條：不需要 LLM 介入的固定動作）記錄；來源 close-check-rumi item `close-check-rumi-item-20261111-150434-ea9b-bundle-closed-branches-resurrected-by-prunestale.md` 的「建議下一步」。

## 現象

- 2026-11-10 已用 `git-delete-branches -Bundle` 關閉的分支，2026-11-11 在三層復活（ea9b 記錄 framework 18、space 3）。
- 2026-11-12 /close-check-rumi 步驟 3 跑 `git-sync-branches -PruneStale` 後再次出現，例如 agent-framework `backup/pre-sync-20261102-110252`、`_sync-asset-archive-9dd15a5`、`pr-range-evidence`，agent-space-rumi `backup/pre-item51-option3-reset-20261004-121135`；`/home/jenkins/git-bundles/<repo>/` 下已有同 sha 的 bundle。
- 推測：某台機器的 clone 留有這些分支的 remote-tracking ref，`-PruneStale` 依「tip 不在本地分支、patch 不在 master → restored as a local branch and synced」把它推回 NAS 與上游。

## 要做的事

`synology-agent-script` 的 `git-sync-branches -PruneStale` 在還原之前，先查 `/home/jenkins/git-bundles/<repo>/<branch 的 / 換成 __>-<sha12>.bundle` 是否存在且 sha 相同；存在就只刪本地 tracking ref、不還原，並在結果 JSON 標 `state: bundled-skip`。加測試覆蓋（有 bundle → 不還原；無 bundle → 照舊還原）。

## 完成後

各機器跑一次 `/git-fix` 清掉殘留 tracking ref；close-check-rumi item ea9b 可依其 reverify 封存。

## 機制連結（2026-11-27，/auto-project-run review-3）

- 相關：[todo-git-fix-three-layer-branch-compare-script-20261103](todo-git-fix-three-layer-branch-compare-script-20261103.md)。

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-prunestale-resurrects-bundled-branches-20261112.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-prunestale-resurrects-bundled-branches-20261112-split | `delegate/todo-prunestale-resurrects-bundled-branches-20261112-split/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：prune-stale 不再把已打包的分支復活

- 目標：prune-stale 不再把已打包的分支復活。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 已裁決：（無）

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-prunestale-resurrects-bundled-branches-20261112-split
- 回收前不要自行製作

## 2026-12-16 併入 ea9b（review-2）

併入 [close-check-rumi-item-20261111-150434-ea9b](../archive/merged-close-check-rumi-item-20261111-150434-ea9b-bundle-closed-branches-resurrected-by-prunestale.md)：同一個機制缺口（prune-stale 把已 bundle 的關閉分支重新還原）。ea9b 的要求本 item 都已涵蓋。ea9b 記錄的 2026-11-19 再發生（framework 17 條、space 3 條）併入此處作事實紀錄。
