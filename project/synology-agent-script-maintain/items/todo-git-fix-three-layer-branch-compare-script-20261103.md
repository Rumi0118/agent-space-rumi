# git-fix 的三層分支比對每次都手打 for-each-ref／ls-remote／join 迴圈

- 建立：2026-11-03（/close-check-rumi Intent 2：不需要 LLM 介入的固定動作）
- 類型：固定動作待腳本化
- Priority：中

## 現象

2026-11-03 `/git-fix` v0.4.1 → v0.4.2 期間，要確認四個 repo（agent-framework、agent-knowledge、agent-workspace、agent-space-rumi）每個分支在三層（本機 clone／NAS working tree／上游 git.synology.inc）都有、SHA 也一樣。這段過程中，下列固定步驟在 git-bash 和 NAS ssh 上手打了五次以上：

1. 本機：`git for-each-ref --format='%(objectname) %(refname:short)' refs/heads | sort -k2`
2. NAS：同一行指令，加上 `git ls-remote origin 'refs/heads/*' | sed 's#refs/heads/##' | sort -k2`
3. 用 `join -1 2 -2 2 -v1` 算出各層缺少的分支，再用 `join ... | awk '$2!=$3'` 算出 SHA 不一致的分支
4. 對缺少的分支執行 `git push origin refs/heads/<b>:refs/heads/<b>`：本機推到 NAS，再從 NAS 推上游；被拒時抓 `GL-HOOK-ERR`
5. 本機執行 `git remote prune --dry-run origin` 列出過期追蹤 ref，用 `git for-each-ref --contains <sha> refs/remotes/origin` 排除過期 ref 本身，再用 `git cherry master <sha>` 確認內容仍在其他分支，最後才 `git remote prune origin`

整串都是機械步驟，只有 repo 清單和本機 clone 路徑會變（agent-workspace 的 clone 在 `C:/ClaudeCode/agent-workspace`，其他三個在 `~/.claude/<repo>`），不需要 LLM 判斷。git-fix v0.4.2 的 Part A 第 9 步和 Completion 第 3 點規定每次執行都要做這件事，所以每次 `/git-fix` 和 `/close-check-rumi` 都會再遇到。

```reverify
manual: 確認 synology-agent-script 或 git-fix 是否已有三層分支比對腳本
```

## 建議下一步

做成腳本，可以是 `synology-agent-script` 的一個 action（例如 `git-sync-branch-audit`），或 git-fix 附帶的 `script/branch-audit.ps1`。

- 輸入：四個 repo。
- 輸出：每個 repo 三層的分支數、各層缺少的分支、SHA 不一致的分支，以及過期追蹤 ref 的處理結果（內容已在其他分支的就 prune；沒有的就列出來，不 prune）。
- 加 `-Fix` 參數時，依 clone → NAS → upstream 的順序補推缺少的分支，被 secret scanner 擋下的分支另外列出。
- exit code：0 表示三層一致；1 表示還有缺少或 SHA 不一致的分支。

要不要動手、要放在哪個 asset，由使用者另行決定。本項只記錄這個固定動作存在。

## 裁決

- [x] 要不要動手、放哪個 asset
  裁決（2026-11-03）：wrapper 的分支同步 action 現在就補

## 結果（2026-11-03）

- synology-git-backend v2.29.0：新增 `branch-heads`（唯讀，列 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，NAS 與上游補成同一 SHA）；live 測試 `tests/branch-sync.tests.ps1` B1–B9 綠。
- synology-agent-script v1.5.0：新增 `git-sync-branches -RepoName -ClonePath -RemoteRoot [-Branches a,b]`，三層逐分支補推／補抓並回報 `missing_count`、`mismatch_count`、`stale_tracking`；live 測試 `tests/git-sync-branches.tests.ps1` G1–G3 綠。
- git-fix v0.4.5：Part A 步驟 9 與 Completion 第 3 點改成呼叫 `git-sync-branches`。發布 agent-space-rumi `1ec384a`。
- 實跑：agent-space-rumi 78 個分支、agent-framework 68 個分支，三層 missing 0、mismatch 0。
- 未涵蓋：過期追蹤 ref（`stale_tracking`）只回報，`--contains`／`git cherry` 確認後再 prune 仍照 git-fix 步驟 9 手動做。agent-knowledge、agent-workspace 尚未實跑。

## 結果（2026-11-03，wrapper v1.6.0）

- 過期追蹤 ref：`git-sync-branches -PruneStale` 在本機分支含其 tip 或 `git cherry` 無未併入 commit 時刪除，否則補建本機分支並同輪三層同步；git-fix v0.5.0 步驟 9 已改用。agent-space-rumi 實跑：80 個分支 missing 0／mismatch 0，prune 5 條。
- 仍未涵蓋：agent-knowledge、agent-workspace 尚未實跑。

## 機制連結（2026-11-27，/auto-project-run review-3）

- 相關：[todo-prunestale-resurrects-bundled-branches-20261112](todo-prunestale-resurrects-bundled-branches-20261112.md)（三層分支比對的結果要能分辨已 bundle 的分支）。

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-git-fix-three-layer-branch-compare-script-20261103.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-git-fix-three-layer-branch-compare-script-20261103-split | `delegate/todo-git-fix-three-layer-branch-compare-script-20261103-split/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：四個 repo 都能做三層分支比對

- 目標：四個 repo 都能做三層分支比對。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：先對照現況驗收：已做到的部分附版本／commit 證據；有缺的才補做，補完跑 /gate-qa 後結案。 剩 agent-knowledge、agent-workspace 未實跑，實跑通過即算完成。
- 已裁決：（無）

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-git-fix-three-layer-branch-compare-script-20261103-split
- 回收前不要自行製作
