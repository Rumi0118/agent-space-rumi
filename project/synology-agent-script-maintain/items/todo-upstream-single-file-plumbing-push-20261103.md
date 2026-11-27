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

## 2026-11-06 再發生（/auto-project-run review-6，agent-workspace）

- NAS 主樹有他人併發未提交的 `synocam/synocam-web-ui-autotest/runtime/` 58 筆修改，上游已前進（只動 `asset-maintain/token-saving/`）。
- wrapper `git-sync-upload-ahead` 把 31 個檔 scp 上 NAS 後失敗，throw 訊息被 `Invoke-Backend` 截在 600 字，只看得到 `OK upload` 行，看不到真正原因；直接呼叫 backend `publish` 才看到 `NOISE_REFUSED`。
- 改用 backend `publish -IgnoreNoise` 只 commit 自己的路徑：NAS 端 commit `5fd7377d` 成功，但因主樹有範圍外修改而略過 pull --rebase，push 被拒（`PUSH_FAILED_COMMIT_KEPT`）。
- backend `rebase-continue`（v2.18.1 註解說會用 publish 的 `pull --rebase --autostash`）實際指令是 `git pull --rebase origin master`，沒有 `--autostash`，遇他人未提交修改直接 `cannot pull with rebase: You have unstaged changes`。
- wrapper `git-sync-upload-ahead -TempWorktree` 以 NAS 為比較對象，本機對齊 NAS 後回報 `no locally-ahead commits`，沒有 action 能把 NAS 上未 push 的 commit 推上游。
- 結果：`5fd7377d` 停在 NAS 主樹（其他電腦經 backend 讀 NAS 看得到），上游 git.synology.inc 尚未有；下一次能 pull --rebase 的 publish 會一起帶上。

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-upstream-single-file-plumbing-push-20261103.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-upstream-single-file-plumbing-push-20261103-split-2 | `delegate/todo-upstream-single-file-plumbing-push-20261103-split-2/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：能用 plumbing 推單一檔案到上游，不受工作樹狀態影響

- 目標：能用 plumbing 推單一檔案到上游，不受工作樹狀態影響。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 已裁決：（無）

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-upstream-single-file-plumbing-push-20261103-split-2
- 回收前不要自行製作
