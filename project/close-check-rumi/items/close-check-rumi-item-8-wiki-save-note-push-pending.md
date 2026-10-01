# wiki-save 通盤回顧筆記已 commit 但 push 卡在 rebase 需要乾淨工作樹（非分類器擋下，是 git 層級失敗）

## 現象

依 Session 收尾要求規則 5(b)，Intent 1-4 掃描輸出後立刻對整段對話做通盤回顧並 `/wiki-save`。
透過 `synology-git-backend -Action publish -IgnoreNoise`（`-IgnoreNoise` 本身這次**沒有**被 Auto
Mode classifier 擋下，與 [[close-check-rumi-item-6-script-maintain-publish-blocked]] 的情況不同）
成功建立 commit `aad5efd`（`wiki-save: project-run wiki-save deploy sync + close-check-rumi
hook/classifier caveats`），但緊接著的 `git pull --rebase origin` 失敗：

```
error: cannot pull with rebase: You have unstaged changes.
error: please commit or stash them.
FAIL step: pull --rebase
```

## 為什麼這是新項目、不是 item 6 的重複

- item 6：`-IgnoreNoise` 這個旗標本身被 Auto Mode classifier 以「Safety Bypass Flag」理由直接擋下，
  commit 從未發生。
  本項：`-IgnoreNoise` 順利放行、commit 已經真的建立，失敗點是**之後** `git pull --rebase` 這個
  git 本身對乾淨工作樹的硬性要求，跟其他 session（該次 clone）遺留的未 staged 檔案衝突——這是
  git 層級的前提條件失敗，不是分類器擋下。

## 為什麼 Claude 不能直接處理

1. `-Action status` 確認過該 commit（`aad5efd`）已存在於遠端 host 的本機分支上（`=== unpushed
   commits ===` 有列出），**沒有遺失**——依 `synology-git-backend.ps1` 自身的設計哲學（push 失敗
   只是警告，之後任何人任何一次成功 push 都會順便把它帶上去），這不是急迫的資料遺失風險。
2. 造成 `pull --rebase` 失敗的未 staged 檔案疑似是**其他 session 正在進行中的工作**（該 clone 同時
   有其他 session 在動），依 [[feedback_ignore_peer_session_changes_outside_my_task]] 不應該主動
   stash/commit/丟棄別人的未完成內容來清出乾淨工作樹。
3. 重試 `publish` 本身不是安全的作法：目標檔案相對於剛建立的 commit 已無 diff，第二次呼叫會在
   `git commit -F ... -- <path>` 這步就先失敗（「nothing to commit」），根本到不了可跳過的
   `-SkipRebase` 那一步——沒有乾淨的「只 push 已經 commit 好的內容」動作可用。

## 建議下一步

使用者確認該 clone 上其他 session 的未 staged 檔案是否可以安全地 stash 或 commit 掉；清出乾淨
工作樹後，任何後續的 `publish`（不需特別針對這個 commit）都會自動把 `aad5efd` 一併帶上 push。

## 2026-10-01 已解決

重新查核 `agent-workspace` repo（`root@rumi725p.synology.me:/home/jenkins/agent-workspace`）：
工作樹乾淨（`nothing to commit, working tree clean`），`git fetch origin` 後確認分支與
`origin/master` 完全同步（`Your branch is up to date with 'origin/master'`），且
`origin/master` 的歷史裡已包含 `aad5efd`。

如本項目原本預期：其他 session 之後某次 `publish` 清出乾淨工作樹，順帶把 `aad5efd` 一併帶上
push，不需使用者介入處理當時卡住的未 staged 檔案。關閉。
