# 把單一檔案推上游、不動 dirty／落後的 NAS working tree，每次都手打一串 git plumbing

- 建立：2026-11-03（/close-check-rumi Intent 2：不需要 LLM 介入的固定動作）
- 類型：固定動作待腳本化
- Priority：中

## 現象

2026-11-03 /close-check-rumi 的 /wiki-save 要把一份 inbox note 寫進 agent-workspace，但 NAS 端 `/home/jenkins/agent-workspace` 落後上游 109 個 commit，工作區還有 60 筆他人併發 WIP（依「他人併發未提交內容一律不碰」不能 stash／checkout／pull）。一般 commit+push 走不通，所以在 NAS 端手打下列固定步驟，只把該檔案推上 `origin/master`（結果 commit `58dda7ce`）：

1. `git fetch origin`
2. `GIT_INDEX_FILE=<暫存 index> git read-tree origin/master`
3. `git hash-object -w <檔案>`，再 `git update-index --add --cacheinfo 100644,<blob>,<路徑>`
4. `git write-tree`，再 `git commit-tree <tree> -p origin/master -m <msg>`
5. `git push origin <sha>:refs/heads/master`，最後刪掉暫存 index

整串都是機械步驟，只有檔案路徑與 commit message 會變；沒有 LLM 判斷。NAS working tree 落後或 dirty 時，sgb 現有 action 都不能用（見 [[todo-sgb-push-files-leftovers-block-tempworktree-realign-20261102]]），所以下一次 wiki-save 或收尾還會再遇到。

## 建議下一步

做成 `synology-git-backend` 的一個 action（例如 `push-files-onto-upstream`）：輸入 repo、一或多個「本機檔案 → repo 路徑」與 message，在 NAS 端用暫存 index 以 `origin/<branch>` 為 parent 建 commit 並 push，不碰 NAS working tree 與 HEAD。push 被拒（上游前進）時重新 fetch 再建一次，有次數上限。檔案已在上游且內容相同時不建 commit，直接回報。是否動手、放在哪個 action 名稱，由使用者另行裁示（本項只記錄這個固定動作存在）。
