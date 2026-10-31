# 2026-10-25 收尾：本機 agent-workspace clone 仍領先 13／落後 729 且 SPEC 有未提交修改，無法對齊

## 現象
本輪 `/close-check-rumi`（起因為 `todo-self-test-runner-reads-outside-repo-false-green` 收尾，已發布 agent-workspace `ac8bdc3f`）實測：
- agent-framework（`9cbe46c`）、agent-knowledge（`c59e5f7`）、agent-workspace（`ac8bdc3f`）、agent-space-rumi（`8d40ba2`）：NAS 與上游 HEAD 一致、`status` 乾淨、無未推送 commit。
- 本機 clone：agent-framework、agent-knowledge 已與上游一致；agent-space-rumi 原落後 5 commit，工作樹乾淨，已 `merge --ff-only` 追平。
- 本機 `~/.claude/agent-workspace`：領先 `origin/master` 13 個本地獨有 commit（`b47c9b64` 往前，Contract v12／Plan v3 與 gate 紀錄，2026-10-16），落後 729 commit，`asset-maintain/project-running-maintain/CONTRACT-PLAN-EXECUTE-QA-SPEC.md` 有未提交修改（M，19+/23-，檔案 mtime 2026-10-17 13:48）。工作樹有未提交異動，依規則不強制對齊、不建備份分支覆蓋。
- 與 [[merged-close-check-rumi-item-20261022-155000-3c8e-local-aw-clone-diverged-ahead13-behind502-dirty-and-nas-aw-peer-unpushed]] 同一現象，落後數由 502 增為 729；該 item 的 reverify 路徑寫成 `C:/Users/rumilu/...`，在本機判成 ERROR，本 item 補上本機可執行的檢查。
- 另：`framework-verify` 部署層有 `local-ai-delegate-setup: SETUP_STALE`，已由 `framework-install` 重跑 setup（connection ok、smoke PASS），複查為 OK，不另列待辦。

```reverify
check: git -C C:/Users/User/.claude/agent-workspace status --short
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理
13 個獨有 commit 與未提交的 SPEC 修改是否仍有價值（上游 729 commit 內可能已含 SPEC 新版），需要使用者價值裁示；工作樹有未提交內容，規則禁止強制覆蓋或清除。

## 建議下一步
- 使用者裁示本機 13 個獨有 commit 與 SPEC 未提交修改的去留：要保留者經 NAS 端重做，其餘用 `archive-move`／備份分支封存後把本機對齊到 `origin/master`。
- 裁示完成後，把 3c8e 與本 item 一併封存。

## 2026-10-25 /auto-project-run 合併

以下 item 併入本項，已封存為 merged-；本項處理時一併涵蓋：

- [merged-close-check-rumi-item-20261021-163500-b1d7-local-aw-clone-13-unpublished-commits-and-dirty-spec.md](../archive/merged-close-check-rumi-item-20261021-163500-b1d7-local-aw-clone-13-unpublished-commits-and-dirty-spec.md)：本機 aw clone 13 個未發布 commit 與 SPEC 未提交修改
- [merged-close-check-rumi-item-20261022-130800-e2b8-local-aw-clone-diverged-stale-13-ahead-466-behind.md](../archive/merged-close-check-rumi-item-20261022-130800-e2b8-local-aw-clone-diverged-stale-13-ahead-466-behind.md)：本機 aw clone 分歧（13 ahead／466 behind）
- [merged-close-check-rumi-item-20261022-155000-3c8e-local-aw-clone-diverged-ahead13-behind502-dirty-and-nas-aw-peer-unpushed.md](../archive/merged-close-check-rumi-item-20261022-155000-3c8e-local-aw-clone-diverged-ahead13-behind502-dirty-and-nas-aw-peer-unpushed.md)：本機 aw clone 分歧且 dirty；NAS 部分已消失
- [merged-close-check-rumi-item-20261023-120000-4d6c-local-aw-clone-diverged-dirty-13-ahead-593-behind-backup-0023.md](../archive/merged-close-check-rumi-item-20261023-120000-4d6c-local-aw-clone-diverged-dirty-13-ahead-593-behind-backup-0023.md)：本機 aw clone 分歧且 dirty、backup 分支 0023
- [merged-close-check-rumi-item-20261024-110759-c1ee-local-aw-clone-diverged-behind697-dirty-and-ai-delegate-setup-unreachable.md](../archive/merged-close-check-rumi-item-20261024-110759-c1ee-local-aw-clone-diverged-behind697-dirty-and-ai-delegate-setup-unreachable.md)：本機 aw clone 分歧 behind697；delegate setup 部分已於 2026-10-25 check OK
- [merged-close-check-rumi-item-20261021-020350-ea86-aw-synocam-wip-and-local-aw-clone-diverged.md](../archive/merged-close-check-rumi-item-20261021-020350-ea86-aw-synocam-wip-and-local-aw-clone-diverged.md)：本機 aw clone 分歧；NAS synocam WIP 部分已消失
- [merged-close-check-rumi-item-20261018-021900-b6d2-synocam-round-20261018-wip-skipped-and-local-aw-diverged.md](../archive/merged-close-check-rumi-item-20261018-021900-b6d2-synocam-round-20261018-wip-skipped-and-local-aw-diverged.md)：本機 aw clone 分歧且 SPEC 未提交；NAS synocam WIP 部分已消失
- [merged-close-check-rumi-item-20261018-112100-b7c2-sync-round-20261018-local-af-dirty-aw-diverged-synocam-wip.md](../archive/merged-close-check-rumi-item-20261018-112100-b7c2-sync-round-20261018-local-af-dirty-aw-diverged-synocam-wip.md)：本機 aw clone 分歧；本機 af 10 檔他人修改（同一台機器的 clone 問題）；NAS WIP 部分已消失
- [merged-close-check-rumi-item-20261016-142427-1811-agent-workspace-local-clone-backup-and-unpublished-run26.md](../archive/merged-close-check-rumi-item-20261016-142427-1811-agent-workspace-local-clone-backup-and-unpublished-run26.md)：本機 aw clone backup 分支 pre-sync-20261016-1400 去留；`.trash/20261016` 在 `C:\ClaudeCode\tmp\.trash` 已不存在

## 本地佇列

（2026-10-25 /auto-project-run 加入）

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/close-check-rumi/items/close-check-rumi-item-20261025-090000-d3f1-local-aw-clone-ahead13-behind729-spec-dirty-unalignable.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ccr-cls-d3f1 | delegate/ccr-cls-d3f1/out/classify.tsv | 待回收 |

## State Tracker

- 2026-10-25：分類 task `ccr-cls-d3f1` 已上本地佇列，回收前不要自行製作。

## 2026-10-29 22:40 追加（10401-DT-010 /close-check-rumi 步驟 3）

- 本機 clone 現況 `master...origin/master [ahead 13, behind 1190]`，未提交修改仍只有 `asset-maintain/project-running-maintain/CONTRACT-PLAN-EXECUTE-QA-SPEC.md`（19 增 23 刪，mtime 2026-10-17 13:48）。獨有 commit 首尾為 `b47c9b64`、`28ed9f08`（最新 commit 時間 2026-10-16 17:18）。
- 工作區不乾淨，依步驟 3 不建備份分支、不 `checkout -B`，`git merge --ff-only` 失敗後停下。NAS 主樹本輪已 `merge-ff` 到上游 `231ac359`。
