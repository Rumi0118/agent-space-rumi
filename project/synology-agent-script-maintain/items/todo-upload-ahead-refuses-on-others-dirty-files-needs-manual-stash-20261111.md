# git-sync-upload-ahead 遇到本機他人未提交檔案就整個拒絕，每次手打 stash 再 pop

- 建立：2026-11-11（/close-check-rumi Intent 2：不需要 LLM 介入的固定動作）
- 類型：固定動作待腳本化
- Priority：中

## 現象

2026-11-11 /auto-project-run 發佈 agent-workspace 時，本機 clone 領先 origin 15 個 commit、origin 另有 2 個 commit（分叉），工作區有他人併發的 `delegate/prm-split-*` 未提交與未追蹤檔。`git-sync-upload-ahead`（未帶 `-TempWorktree` 以外的任何處理）回 rc=1：「local commits cannot be rebased on to origin/master ... Nothing was uploaded. Clean the working tree」。實際處理是手打下列固定步驟：

1. `git stash -u -q`
2. 重跑 `git-sync-upload-ahead`（成功，上傳 4 個、刪除 1 個）
3. `git stash pop -q`
4. `git fetch -q; git rev-list --left-right --count origin/master...HEAD` 確認 `0 0`

agent-framework 另有一次類似情形（只有 `__pycache__` 未追蹤，上傳成功後回 `dirty-worktree`），需手打 `git stash -u -q; git reset -q --hard origin/master; git stash pop -q`。

## 為什麼 agent 不能直接處理

腳本本身的行為要改（先用 stash 隔離他人未提交內容再 rebase、結束後還原，或不 rebase 工作區改用暫存 worktree 上傳），屬 `synology-agent-script` 的修改，不在當下 /project-run 的 Contract 範圍；手打 stash 只是繞過。

## 建議下一步

在 `git-sync-upload-ahead` 加入：偵測到他人未提交／未追蹤檔且本地與 origin 分叉時，自動 `stash -u`、上傳、`stash pop`，失敗時保留 stash 並印出 stash 名稱；上傳成功後 `dirty-worktree` 只在 `git diff origin/master HEAD` 為空時自動對齊。加測試覆蓋分叉＋他人 dirty 兩種組合。參照 [[todo-upload-ahead-nas-toctou-and-uncommitted-wip-20261007]]。

## 追加（2026-11-12，/close-check-rumi Intent 2 再次發生）

2026-11-11 同一 session 稍後再次發佈 agent-workspace（commit 1dd706f9）：本機工作區只剩他人的 eol-only 修改（`delegate/am-sp-eol-1106/check.sh`）與他人 `*.basehash` 未追蹤檔，`rebase --autostash` 仍失敗。這次的固定步驟改為：`git worktree add C:/tmp/am-rb origin/master` → 在暫存 worktree cherry-pick 本機 commit → 匯出變更 blob 到暫存目錄並寫 map JSON → `sync-upload-ahead -TempWorktree` 上傳 → 主 clone `reset --hard origin/master`、丟棄只含 eol 差異的 autostash → `git worktree remove`。另外暫存區有 14 個檔被 CRLF 正規化成整檔 diff，需逐檔 `git hash-object -w` 以 HEAD 的換行重建 index blob。兩個步驟都不需要 LLM 判斷，適合一併納入上面的建議下一步（他人 dirty 時改走暫存 worktree 上傳）。

## 追加（2026-11-28，/close-check-rumi Intent 2 再次發生）

發布 agent-workspace commit c4bc131c 時，主 clone ahead 17／behind 32，且有他人未提交的修改，wrapper 回 `DIVERGED_DIRTY_WORKTREE`。這次手打的固定步驟：`git clone --no-checkout` 本機 clone 到 `C:/tmp/aw-pub-1128` → remote 改指 NAS → `fetch`、`checkout -B master origin/master` → 從主 clone 複製 `user.name`／`user.email`／`core.autocrlf`（缺 identity 會讓 cherry-pick 失敗）→ cherry-pick 自己的 commit → wrapper `git-sync-upload-ahead -ClonePath <暫存 clone>`，結果 verified（`bf4da5db`）。與 2026-11-12 的暫存 worktree 做法同類，都不需要 LLM 判斷，應一併納入「只發布指定 commit」的 action。

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-upload-ahead-refuses-on-others-dirty-files-needs-manual-stash-20261111.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-upload-ahead-refuses-on-others-dirty-files-needs-manual-stash-20261111-split-2 | `delegate/todo-upload-ahead-refuses-on-others-dirty-files-needs-manual-stash-20261111-split-2/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：upload-ahead 遇別人的 dirty 檔不必手動 stash 也能完成自己的發布，且不碰別人的檔

- 目標：upload-ahead 遇別人的 dirty 檔不必手動 stash 也能完成自己的發布，且不碰別人的檔。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 已裁決：（無）

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-upload-ahead-refuses-on-others-dirty-files-needs-manual-stash-20261111-split-2
- 回收前不要自行製作
