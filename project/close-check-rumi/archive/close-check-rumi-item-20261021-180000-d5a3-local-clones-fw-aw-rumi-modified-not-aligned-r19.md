# 本地 clone（framework／agent-workspace／agent-space-rumi）因本地異動無法對齊 NAS（2026-10-21 收尾）

## 現象
本次收尾（主項 `todo-project-run-unblock-all-remaining` 已結案並推上游 agent-workspace `40b56da5`）執行步驟 2 時，三層同步結果如下：
- NAS 端四個 repo 與上游 `git.synology.inc` 的 HEAD 一致：framework `8f50628`、knowledge `1c1f6a6`、agent-workspace `67c7381`（本輪由 `merge --ff-only` 快轉）、agent-space-rumi `81d7edb`。
- NAS agent-workspace、agent-space-rumi 的工作樹有他人 WIP（synocam autotest 執行期檔案；agent-space-rumi 的 `project/close-check-rumi/STATE.md`、`project/synology-agent-script-maintain/STATE.md`、2 個未追蹤 item、`__pycache__`），全數跳過，未 commit、未 stash。
- 本地 clone 無法對齊（有本地異動，依規則不強制清除）：
  - `agent-framework`：落後 origin 7 個 commit；已修改 `commands/gate-qa.md`、`skills/gate/SKILL.md`、`skills/gate/tests/self/self-test-no-names-unmet-requirement.ps1`、`skills/project-run/SKILL.md`、`skills/project-run/tests/self/self-test-contract-review-and-nonoverlap-stop.ps1`。
  - `agent-workspace`：本地獨有 13 個 commit、落後 363 個；已修改 `asset-maintain/project-running-maintain/CONTRACT-PLAN-EXECUTE-QA-SPEC.md`；備份分支 `backup/pre-sync-20261016-1400` 已存在。
  - `agent-space-rumi`：落後 6 個 commit；已修改 `skill/synology-git-backend/` 的 README.md、SKILL.md、USER-PROMPT.md、synology-git-backend.ps1、tests/self/synology-git-backend-rebase-continue-v2180.ps1；未追蹤 `skill/synology-git-backend/tests/merge-ff.tests.ps1`、`tests/self/synology-git-backend-merge-ff-v2190.ps1`、`skill/close-check-rumi-scan/script/__pycache__/`。
- `agent-knowledge` 本地 clone 乾淨且與 NAS 一致。
前述 agent-space-rumi 的 NAS 檔案與本地修改，與 [[close-check-rumi-item-20261021-125500-c9e4-local-space-clone-sgb-v2190-peer-wip-active]]、framework 者與 [[merged-close-check-rumi-item-20261021-105500-f1a2-local-fw-dirty-gate-and-project-run-edits]]、aw 者與 [[merged-close-check-rumi-item-20261021-020350-ea86-aw-synocam-wip-and-local-aw-clone-diverged]] 為同一批；本項只補本輪（r19）的最新計數與檔案清單，不重複判斷。

補記：NAS agent-space-rumi 的 `project/close-check-rumi/STATE.md` 有他人未提交異動，與本項上傳範圍重疊，依規則不碰，因此本項（及 STATE 中尚無索引列的另 6 個 r19 前後 item）的 STATE.md 索引列未補，待該 WIP 的作者 session commit 後以 `check-state-items-consistency.ps1 -FixOrphan` 補列即可；本項檔案本身已落地。

## 為什麼 agent 不能直接處理
本地 clone 是唯讀鏡像，但這些修改內容（gate／project-run 文字、synology-git-backend 腳本、spec）無法確認是否已由 NAS 端等價落地：強制 `checkout -B` 或 `reset` 會丟失可能只存在本機的編輯；步驟 2 規則要求本地有異動時不強制覆蓋、只列清單。NAS 端 WIP 的作者 session 是否結束無法由 git log 確認，依規則判不準視為可能還在寫。

## 建議下一步
1. 逐 repo 比對本地修改與 NAS 上游：`git diff origin/master -- <檔案>`；內容已含在上游者 `git stash`（或封存後）再 `git merge --ff-only origin/master`；尚未落地者在 NAS 端重做後再對齊。
2. agent-workspace 本地獨有 13 個 commit：確認備份分支 `backup/pre-sync-20261016-1400` 涵蓋後再 `checkout -B master origin/master`。
3. NAS 端他人 WIP：由原作者 session 收尾 commit，或確認為可丟棄產物後清理。

```reverify
check: git -C C:/Users/User/.claude/agent-framework status --short
still-true-if: nonempty
check: git -C C:/Users/User/.claude/agent-space-rumi status --short
still-true-if: nonempty
```
