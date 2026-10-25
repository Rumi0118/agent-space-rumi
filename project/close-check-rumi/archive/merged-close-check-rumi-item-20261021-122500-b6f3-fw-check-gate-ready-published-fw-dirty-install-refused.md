# check-gate-ready 已發布；本機 agent-framework 仍被他人未提交修改擋住 install；本機 agent-workspace clone 無法對齊

## 現象
1. 本 session 在乾淨 clone 完成 project-run v3.6.0（`check-gate-ready.ps1`、自測、SKILL §18／§16 (d)、`commands/gate-qa.md`／`commands/project-run.md` 第 3 步），commit `66133dc`、`e458855`。收尾時已由 NAS 端 `git merge --ff-only` 並 push 上游：NAS＝上游＝本機 agent-framework 的 master＝`e458855`，三層一致。
2. 本機 `C:\Users\User\.claude\agent-framework` 仍有另一個 session 未提交的 5 個檔案（`commands/gate-qa.md`、`skills/gate/SKILL.md`、`skills/gate/tests/self/self-test-no-names-unmet-requirement.ps1`、`skills/project-run/SKILL.md`、`skills/project-run/tests/self/self-test-contract-review-and-nonoverlap-stop.ps1`），`sync-status.ps1` 回 `DIRTY`，`/framework-install` 依流程拒絕執行，`/framework-verify` 的部署層檢查因此未跑；`~/.claude/commands` 的 gate-qa.md／project-run.md 先前已手動與工作區位元組一致，`check-gate-maintain.ps1` maintain-1 OK。這 5 個檔案的修改尚未進 NAS／上游，已發布的 master 與本機工作區內容不同。
3. 本機 `agent-workspace` clone：相對上游領先 13 個舊 commit（2026-10-16 的 Plan／Contract 紀錄，`b47c9b6` 等）、落後 339 個，另有 1 個未提交檔案 `asset-maintain/project-running-maintain/CONTRACT-PLAN-EXECUTE-QA-SPEC.md`（mtime 2026-10-17），因工作區髒，步驟 2 的備份＋對齊無法執行。既有 `close-check-rumi-item-20261021-020350-ea86-aw-synocam-wip-and-local-aw-clone-diverged.md` 已記同一現象。
4. 本 session 自己留下的 `check-gate-ready` 已知限制與後續（寫在 agent-workspace `project-running-maintain/items/todo-gate-qa-round-can-not-finish.md` 的「完成紀錄（④）」）：修復後未派第二次局外審查；cov-asset-set-34/40 在 master 前進後未重跑；maintain-3（qa-19「including its deployed copies」）與投影片 build.js 未同步 §18。

```reverify
check: nas git -C /home/jenkins/agent-framework log --oneline -1 --format=%h
still-true-if: nonempty
manual: 本機 agent-framework 工作區是否仍有他人未提交修改，以及本機 agent-workspace clone 是否已對齊，需人工判斷
```

## 為什麼 agent 不能直接處理
- 第 2 點：那 5 個檔案屬另一個 session 的未提交修改，歸屬與完整性無法由 agent 確認；規則禁止 stash／checkout／reset 或覆蓋，`framework-install` 對 `DIRTY` 也是拒絕。
- 第 3 點：對齊需覆蓋或搬走工作區的未提交檔案與 13 個舊 commit，這批內容是否仍有價值要由原作者判斷。
- 第 4 點：屬後續品質工作，需要另開一輪 project-run／局外審查。

## 建議下一步
- 另一 session 完成並提交那 5 個檔案（經 NAS 端 commit＋push）後，本機跑 `/framework-install`，再 `/framework-verify` 確認 `OK`。
- 本機 agent-workspace：原作者確認 13 個舊 commit 與 `CONTRACT-PLAN-EXECUTE-QA-SPEC.md` 的修改是否仍需要（需要則經 NAS 端重做），之後建 `backup/pre-sync-<時間戳>` 分支並 `checkout -B master origin/master` 對齊。
- 下一輪 project-run 能用時，對 `todo-gate-qa-round-can-not-finish.md` 補總檢查，並處理第 4 點的後續。

## 2026-10-25 /auto-project-run 判定：merged（併入別的 item）

併入 [close-check-rumi-item-20261022-130700-d1a7-local-fw-orphan-5files-reappear-identical-to-stash.md](../items/close-check-rumi-item-20261022-130700-d1a7-local-fw-orphan-5files-reappear-identical-to-stash.md)。本機 af clone 同一批 5 檔未提交改動擋住 install；aw 部分已由 d3f1 承接。
