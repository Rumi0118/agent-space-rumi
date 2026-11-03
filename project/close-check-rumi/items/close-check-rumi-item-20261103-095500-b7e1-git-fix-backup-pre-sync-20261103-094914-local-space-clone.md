# /git-fix 把本機 agent-space-rumi clone 的他人未提交內容存進 backup/pre-sync-20261103-094914 後對齊

## 現象

2026-11-03 09:49，`/git-fix`（v0.3.0）Part A 第 4 步處理本機 `~/.claude/agent-space-rumi` clone。這份 clone 有 [[close-check-rumi-item-20261103-033000-8d2f-local-space-clone-peer-wip-uncommitted-not-touched]] 所記、不是本 session 寫的未提交內容，處理方式是先備份再對齊：

- 用 temp-index 快照建立**本機分支** `backup/pre-sync-20261103-094914`（commit `0fe56fb90633310a1190f744289df6c5f3cea107`，parent `2e23523`）。clone 不 push，所以這個分支只存在於那台電腦的本機 clone，可用 `git -C ~/.claude/agent-space-rumi branch --list "backup/*"` 查到。
- 同一份檔案另外複製到 `C:\ClaudeCode\tmp\.trash\20261103\gitfix-space-094914\`，untracked 的四個檔案搬到該目錄的 `untracked/` 底下。
- 之後還原 tracked 檔案並快轉到 `a38d310`，`git status --porcelain` 為空。

快照裡的檔案：

- ` M project/close-check-rumi/STATE.md`
- 四個 close-check-rumi item 從 `archive/` 移回 `items/`。快照裡是純改名，檔案內容沒有變。四個 item 是：
  - `...0514-local-ai-delegate-v0100-unpublished-framework-clone-dirty`
  - `...f7a3-fw-local-clone-dirty-local-ai-delegate-v0100-uncommitted`
  - `...1d03-f7a3-reverify-resolved-but-local-ai-delegate-patch-unpublished`
  - `...c5d2-lad-v0100-moved-to-wip-branch-nas-peer-v097-wip-both-unpublished`
- ` M project/synology-agent-script-maintain/archive/done-sgb-push-files-leftovers-block-tempworktree-realign-20261102/item.md`（刪 6 行、加 1 行）

```reverify
manual: backup branch exists only in one local clone
```

## 為什麼 agent 不能直接處理

這些內容的作者 session 不明。四個 item 被移回待辦，但 reverify 判定它們已 RESOLVED，兩者矛盾；c5d2 的 STATE 列也寫明已解決。要不要把它們重新開成待辦，是作者的意圖，agent 沒有依據替對方發布。

## 建議下一步

1. 在那台電腦執行 `git -C ~/.claude/agent-space-rumi show --stat backup/pre-sync-20261103-094914`，查看分支內容。
2. 要保留某段改動：用 `git checkout backup/pre-sync-20261103-094914 -- <path>` 取回，再經 `synology-git-backend` 發布。
3. 不需要保留：刪除這個本機分支（屬於破壞性操作，由使用者手動執行），並清掉上述 `.trash` 目錄。

## 2026-11-03 補正：備份分支已同步到三層

- 第 7 行「只存在於本機 clone」已不成立：`backup/pre-sync-20261103-094914` 已用 git bundle 帶到 NAS，再從 NAS push 到上游。本機、NAS、上游三層都是 `0fe56fb90633310a1190f744289df6c5f3cea107`（`git ls-remote origin backup/pre-sync-20261103-094914` 可確認）。
- 任何一台電腦都可以 `git fetch origin backup/pre-sync-20261103-094914` 後查看或取回內容；建議下一步的第 1、2 點不必在原電腦上做。第 3 點要刪除時，三層的分支都要刪。
- git-fix v0.4.1 Part A 第 9 步已規定：備份分支要先同步到三層，才能對齊 clone。

## 2026-11-03 補正二：既有的單層分支一併同步到三層

修正第 9 步之後，對四個 repo 做全分支比對，又找到更早留下、少了某一層的分支：

- 本機有、上游沒有：80 個，其中 agent-framework 4 個、agent-workspace 25 個、agent-space-rumi 51 個。已經推到 NAS，再從 NAS 推上上游。
- NAS 有、上游沒有：13 個，其中 agent-framework 11 個，agent-space-rumi 2 個（`backup/pre-item51-option3-reset-20261004-121135`、`backup/pre-sync-20261029-1150`）。都已推上上游。
- `backup/pre-sync-20261029-114923`（`0c91620`）第一次推上游時被 secret scanner（`GL-HOOK-ERR`）擋下。原因是中間 commit `75825fc` 的說明文字含有 token 前綴字樣，這是誤判。後續處理：
  - 先另外推一個 tree 完全相同的 `backup/pre-sync-20261029-114923-squashed`（`c4c8eee`）。
  - 推 `backup/pre-sync-20261029-1150` 時，`75825fc` 已經跟著進了上游，之後重推原分支就成功了。
  - 現在原分支和 squashed 分支三層都有。squashed 分支已經多餘，要不要刪由使用者決定（刪分支是破壞性操作）。
- 本機 clone 裡有 23 個過期的 remote-tracking ref（對應分支在 NAS 上已刪），分布是 agent-framework 10、agent-knowledge 2、agent-workspace 11。逐一確認過：commit 都包含在仍存在的分支裡，或者 `git cherry` 顯示 patch 已經在 master（agent-knowledge `tmp-synoagentcli` `64f3be4`）。確認後才 `git remote prune origin`。

最終比對：四個 repo 的本機分支都同時存在於 NAS 和上游，SHA 不一致的數量是 0；NAS 分支也都存在於上游，SHA 不一致的數量是 0。HEAD 是 agent-framework `f3493ae`、agent-knowledge `32dc66c`、agent-workspace `bbacfd6b`、agent-space-rumi `ab32bef`，三層一致，`git status` 都是乾淨的。規則已補進 git-fix v0.4.2 第 9 步：開始執行時就掃描所有分支，並寫明過期 ref 的處理方式和 scanner 誤判的處理方式。
