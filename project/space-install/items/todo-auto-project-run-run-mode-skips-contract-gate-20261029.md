# /auto-project-run run 模式沒寫 Contract、沒跑 gate-qa 就在共享 repo commit

## 現象（2026-10-29 /auto-project-run review，agent-workspace-maintain）

2026-10-29 一個 run 模式 session（commit `11e14b37`～`f0cc7a6b`，agent-workspace）跑了 agent-workspace-maintain 的 14 項，每項都以 `## 待裁決` 結束，其中多項的實作已經在 agent-framework／agent-knowledge 本機 clone commit，但沒有 Contract、也沒跑 `/gate-qa`：

- agent-framework 本機 clone `ahead 8, behind 2`（`b45bb0c`、`82b862f`、`53d6d89`、`7d914ae`、`172189d`、`dfca7d1`、`ce8a096`；`5b7b834` 不是這個 session 的），沒有 push。
- agent-knowledge 本機 clone `ahead 1`（`6872fc7`），沒有 push。
- 待裁決反覆問「是否接受不走 Contract／gate-qa 結案」（bullet-41、deploy-item-batch-check、deployed-copy-orphan-detection、stale-background-git-pull-ref、install-direction-item6、selftest-baseline-reds 等）。
- 本機 commit 讓 agent-framework clone 的 sync-status 變 DIVERGED，擋住 `/framework-install`（todo-deployed-commands-drift-install-blocked-by-dirty-clone 的待裁決 (1)）。

## 推測的機制缺口

- `/project-run` 的完成條件是 `/gate-qa` 全部「是」（`agent-framework/commands/project-run.md` Completion criteria），問使用者只能在讀完 item 之後、`start` 標記之前；`/auto-project-run` run-4 規定這時把問題寫進待裁決、不打 start、跳到 run-6。run 模式卻先動手實作、commit，再把「要不要接受略過 gate-qa」寫成待裁決，等於把治理流程變成可選項。
- run 模式沒有規定在共享治理 repo（agent-framework、agent-knowledge）commit 前要先過 gate-qa，也沒有規定沒 push 的 commit 如何交接，所以留下的本機 commit 會擋到其他流程。

## 讓問題不再出現的方向

- run-4 補一句：要在 `start` 前停下的 item，不實作、不 commit；開跑後就照 `/project-run` 跑到 gate-qa 結果或 non-convergence／BLOCKED，不在待裁決問「是否略過 gate-qa」。
- 在共享治理 repo 的 commit 只在 gate-qa 通過後才交給 review 問 push；這之前的本機 commit 要在 item 寫明 commit id 與 clone 狀態。

## 涵蓋的症狀

agent-workspace-maintain 的上述 7 項待裁決（見 `/home/jenkins/agent-workspace/asset-maintain/agent-workspace-maintain/items/`）。

## 範疇移出（2026-11-27）

- 原專案：/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain
- 判定不在範圍的依據：本專案 STATE.md「## 範疇」：只負責 synology-agent-script 與 synology-git-backend 的邊界協調、本機安裝／Junction／設定檔遷移與退役舊資產交接；要改的是 /auto-project-run command 與 skill/auto-project-run；space-install README 明列由它負責（2026-10-28 使用者裁示納入）。
- 移往：/home/jenkins/agent-space-rumi/project/space-install
