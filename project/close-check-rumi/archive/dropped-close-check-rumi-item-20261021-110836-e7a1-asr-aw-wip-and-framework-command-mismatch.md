# NAS 上 agent-workspace／agent-space-rumi 有他人未提交 WIP、已部署的 project-run-local 指令與 repo 不一致

## 現象
1. NAS `/home/jenkins/agent-workspace` 工作樹有他人未提交異動：`synocam/synocam-web-ui-autotest/agent/` 的 AGENT／DECISION／LESSONS／PROJECT、`runtime/items/todo-agent-docs-stale.md`、數個 `runtime/round-*/` 的 watchdog.log 與 todo 檔，另有未追蹤的 `__pycache__/`、`ci.pid`、`round-20261019b/rc/`。最後修改約 2026-10-21 11:00，同一時段有 synocam 測試 session 在跑，判斷為進行中的 WIP（既有 item a1c7 已記同一批）。
2. NAS `/home/jenkins/agent-space-rumi` 有他人未提交：`project/close-check-rumi/STATE.md`、`project/synology-agent-script-maintain/STATE.md`、一個 close-check-rumi item（d5f1）與一個 synology-agent-script-maintain todo；以及 reverify.py 在 NAS 上被執行產生的 `skill/close-check-rumi-scan/script/__pycache__/`。
3. `/framework-verify` 部署層：`project-run-local-command` 為 `MISMATCH`（agent-framework repo 已更新，已部署的 `~/.claude/commands/project-run-local.md` 還是舊版）。同步層本輪為 OK，其餘 39 項 OK；agent-knowledge-clone 本來 OUT_OF_DATE，已 fast-forward 後為 OK。
4. 本輪未對 close-check-rumi `STATE.md` 補本 item 的索引列（該檔有他人未提交異動，依規則不碰）；之後該檔 WIP 提交後須跑 `check-state-items-consistency.ps1 -FixOrphan`。

## 為什麼 agent 不能直接處理
1. 第 1、2 項是別的 session 還在寫的檔案，歸屬與完整性無法確認；commit、stash、`pull --rebase` 都會動到它們。
2. 第 3 項是 token-saving 的 todo-project-run-local-command 另一個 session 的成果；本 session 被指示不得碰 project-run-local，貿然 install 會把未完成工作部署出去。
3. 第 4 項的 STATE.md 有他人未提交異動，寫入會與其衝突。

## 建議下一步
- 等 synocam 測試與 todo-project-run-local-command 的 session 結束後，由其擁有者 commit／push；之後在 NAS 上跑 `/framework-install`（或 deploy-item create project-run-local-command）與 `-FixOrphan`。
- NAS 的 `__pycache__/` 無人使用時移到 NAS 端 trash，或把它加進 `.gitignore`（走治理流程）。
- 相關：[[close-check-rumi-item-20261021-130000-a1c7-aw-r17-synocam-wip-and-large-run-artifacts-uncommitted]]、[[dropped-close-check-rumi-item-20261021-101900-c4f2-fw-peer-wip-and-space-pyc]]。

```reverify
check: nas git -C /home/jenkins/agent-workspace status --porcelain
still-true-if: nonempty
manual: confirm the peer sessions have finished and project-run-local-command deploy check is OK
```

## 2026-10-25 /auto-project-run 判定：dropped（前提已不成立）

2026-10-25 實測 NAS `/home/jenkins/agent-workspace`、`/home/jenkins/agent-space-rumi` 的 `git status -sb` 皆為 `## master...origin/master`，無未提交異動、無未推 commit，item 記載的 NAS 他人 WIP／未推 commit／落後現象已不存在；第 3 點 `project-run-local-command` MISMATCH：`agent-framework/commands/project-run-local.md` 已不存在（/project-run-local 已退役、由 /local-item 取代），前提不成立。
