# git-fix 的「不動 working tree 把 dirty 內容快照成 backup/pre-sync-* 分支」每次都手打一串 git plumbing

- 建立：2026-11-03（/close-check-rumi Intent 2：不需要 LLM 介入的固定動作）
- 類型：固定動作待腳本化
- Priority：中

## 現象

2026-11-03 依新版 git-fix（agent-space-rumi 3556151）把他人未提交內容存成備份分支時，在 NAS agent-workspace 與本地 agent-framework、agent-workspace clone 各手打一次同一串步驟（產生上游 `backup/pre-sync-20261103-013500`、本地 `backup/pre-sync-20261103-014349`）：

1. `GIT_INDEX_FILE=<暫存 index> git read-tree HEAD`，再 `GIT_INDEX_FILE=<暫存 index> git add -A`
2. `git write-tree`，再 `git commit-tree <tree> -p HEAD -m <msg>`
3. `git update-ref refs/heads/backup/pre-sync-<YYYYMMDD-HHMMSS> <sha>`
4. NAS 端：`git push origin backup/pre-sync-<ts>`，再 `git ls-remote origin` 確認；本地 clone 不 push
5. `git checkout HEAD -- <tracked paths>`，untracked 檔移到 trash，刪掉暫存 index

只有 repo 路徑與時間戳會變，沒有 LLM 判斷；git-fix SKILL Part A 步驟 2／4／5 每次遇到他人 WIP 都要重做。

```reverify
manual: 確認 synology-git-backend 或 synology-agent-script 是否已有一個 action 完成上述 1-5 步（快照成 backup/pre-sync-* 分支並還原 working tree）；有就算已解決
```

## 為什麼 agent 不能直接處理

做成哪個工具的 action、命名、是否同時處理還原與 trash 搬移，屬於工具設計取捨，需使用者裁示；本項只記錄這個固定動作存在。

## 建議下一步

在 `synology-git-backend`（NAS 端，含 push 與 ls-remote 確認）與 `synology-agent-script`（本地 clone，不 push）各加一個 action，例如 `snapshot-backup-branch`：輸入 repo 與要備份的範圍，輸出分支名、sha、檔案清單，可選擇接著還原 working tree。完成後 git-fix SKILL 步驟 2／4 改成呼叫該 action。相關：[[todo-upstream-single-file-plumbing-push-20261103]]。

## 補充（2026-11-03，git-fix v0.4.3）

- 第 4 步「本地 clone 不 push」已過時：git-fix v0.4.1 起本機備份分支也要推到 NAS 與上游，v0.4.2 步驟 9 再要求所有只存在於部分層的分支（不限本次建立的）以相同 SHA 補推到缺少的層（clone -> NAS -> 上游）。
- synology-agent-script 與 synology-git-backend 目前都沒有「把任意分支從 clone 推到 NAS、再由 NAS 推到上游並 ls-remote 確認」的 action（backend 只有 `delete-branch`、`fetch-upstream-ref`），所以步驟 9 只能走原生 ssh，與「NAS 讀寫一律走 synology-git-backend」衝突。2026-11-03 agent-framework 本機有 42 條 `backup/*` 分支，上游只有 1 條。
- `git-sync-upload-ahead` 每次發布都在本機留下一條 `backup/pre-sync-<UTC 時間>` 分支、不推上去（例：2026-11-03 發布 agent-space-rumi `b552eca` 留下 `backup/pre-sync-20261103-021718`），照 v0.4.2 步驟 9 每次都會變成待同步分支。
- 建議下一步：本項 action 一併涵蓋「分支三層同步」（輸入 repo 與分支清單，逐條推到缺少的層並回報三層 SHA）；`git-sync-upload-ahead` 的本機備份分支改為成功發布且內容已在上游時不留，或同樣推三層。做好後 git-fix 步驟 9 改成呼叫該 action。

## 補充（2026-11-03，wrapper v1.5.0）

- 「分支三層同步」已由 synology-agent-script `git-sync-branches`（backend `branch-heads`／`push-branch`）涵蓋，git-fix v0.4.5 步驟 9 已改呼叫；詳見 [[todo-git-fix-three-layer-branch-compare-script-20261103]]。`git-sync-upload-ahead` 留下的本機備份分支用它補推三層即可。
- 本項剩下的部分：不動 working tree 的快照（上述 1-5 步）仍是手打 plumbing。

## 裁決

- [x] 做成哪個 action、是否同時還原
  裁決（2026-11-03）：好，第 2、3 項現在就補

## 結果（2026-11-03）

- synology-git-backend v2.30.0：`snapshot-backup [-Align]`（NAS 工作樹快照到 `backup/pre-sync-<ts>`，推上游並兩端確認；`-Align` 留 tar 副本後還原工作樹）；live 測試 `tests/snapshot-archive.tests.ps1` 綠。
- synology-agent-script v1.6.0：`git-snapshot-backup [-Align]`（本機 clone 快照到 `backup/pre-sync-<ts>-clone`，推 NAS 與上游並確認；`-Align` 副本放 `C:\ClaudeCode\tmp\.trash\`）；live 測試 `tests/git-archive-snapshot.tests.ps1` 綠。
- git-fix v0.5.0：Part A 步驟 1–5 改呼叫上述 action，不再走 NAS 原生 ssh。發布 agent-space-rumi `d78b6b8`。

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-git-fix-snapshot-backup-branch-20261103.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-git-fix-snapshot-backup-branch-20261103-split | `delegate/todo-git-fix-snapshot-backup-branch-20261103-split/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：git-fix 的 snapshot 備份分支能力完整可用

- 目標：git-fix 的 snapshot 備份分支能力完整可用。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：先對照現況驗收：已做到的部分附版本／commit 證據；有缺的才補做，補完跑 /gate-qa 後結案。
- 已裁決：（無）

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-git-fix-snapshot-backup-branch-20261103-split
- 回收前不要自行製作
