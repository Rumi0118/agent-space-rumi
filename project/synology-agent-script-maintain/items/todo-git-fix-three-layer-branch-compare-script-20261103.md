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
