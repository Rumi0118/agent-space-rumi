---
source: 2026-10-07 wiki-deploy-gap /project-run 發布 agent-workspace 時兩度遇到（見 close-check-rumi item 78）
original_date: 2026-10-07
status: todo
---

## `synology-git-backend` 發布在 NAS 工作樹有他人未提交檔案且落後上游時失敗，缺一個安全 fallback

**現象**：`sync-upload-ahead` 在 NAS commit 成功後，`pull --rebase` 因他人未提交檔案（unstaged／staged）失敗，回報 `FAIL step: pull --rebase`，commit 留在 NAS 本地、未推上游。本次連續兩輪都如此。

**本次人工做法（固定步驟，不需 LLM 判斷）**：在 NAS 上 `git fetch` → `git worktree add --detach /tmp/<wt> origin/master` → 在暫時 worktree `git cherry-pick <我的 commit>` → `git push origin HEAD:master` → `git worktree remove --force`。他人未提交檔案完全不被碰；NAS 本地 master 之後會多出內容相同的 commit，下次 pull --rebase 會當重複跳過。

**建議方向**：在 `synology-git-backend` 加一個 action 或讓 publish 在 `pull --rebase` 因 dirty 失敗時自動走上述 fallback，只在確認 incoming 變更與 dirty 檔案無重疊時才做；加測試與稽核紀錄。範圍：`synology-git-backend`。
