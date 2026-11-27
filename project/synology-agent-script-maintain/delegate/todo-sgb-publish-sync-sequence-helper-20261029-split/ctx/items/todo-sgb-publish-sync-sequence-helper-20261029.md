# 發布後要手動接 merge-ff 與本機 clone 對齊，每次都是同一串固定動作

## 現象
2026-10-29 兩個 /project-run 每次發布都重複同一串：`sync-upload-ahead -TempWorktree -BaseCommit <本機 HEAD>`（手寫 map.json 與訊息檔）→ `merge-ff -BranchName origin/master` → 本機 clone `git checkout -- <路徑>`、`git pull --ff-only`；本機有新增檔還要先刪掉再 pull。session 裡寫了 `pubfiles.ps1` 才不用每次手寫 map，但它不在任何資產內。

```reverify
manual: 需要重現該情境，無機械檢查
```

## 為什麼 agent 不能直接處理
這串動作不需要 LLM 判斷，但現有 `git-sync-upload-ahead` 會去 CR、不支援 `-NoForce`／agent-space-rumi 這類 backend-only repo 的 clone 對齊。

## 建議下一步
在 synology-agent-script（或 backend）加一個動詞：給路徑清單與訊息，做發布＋merge-ff＋本機 clone 對齊，帶 `-BaseCommit` 時不帶 `-Force`；走 /asset-set + /execute-division。

## State Tracker

- 2026-10-29：建立（/close-check-rumi 步驟 1 Intent 2），未開始。
- 2026-10-30（/close-check-rumi 步驟 1 Intent 2）：再次發生且造成實害。`sync-upload-ahead -TempWorktree` 發布 agent-space-rumi commit 9006e68（published、verified 皆 true）後沒有接 `merge-ff -BranchName origin/master`，NAS 主樹停在舊 commit；另一個 session 的 `/project-run` 在 NAS `items/`、`archive/` 與本機 clone fetch 後的 `origin/master` 都找不到新 item，回頭問使用者。補跑 `merge-ff` 後才找得到。本次只記錄、不動手；建議下一步不變，另加一項：在新動詞做好之前，`sync-upload-ahead -TempWorktree` 成功時於輸出加一行提醒「NAS 主樹落後上游，請接 merge-ff」。
- 2026-11-19（/close-check-rumi 步驟 1 Intent 2）：再次發生。sgb v2.32.0 以 `sync-upload-ahead -TempWorktree` 發布 40feca68 後，手動接了 `merge-ff`，但沒對齊本機 clone；本機 sgb 是指向 clone 的 junction，所以部署仍停在 v2.31.0，直到使用者問「已經實際套用了嗎」才補 `git merge --ff-only origin/master`。建議下一步不變，新動詞要包含本機 clone 對齊（有他人未提交修改時只 ff、不動那些檔）。

## 合併（2026-11-27，/auto-project-run review-3）

理由：同一個發布序列 helper 一次涵蓋多檔 write／remove／publish 與收尾上傳。以下 item 併入本項，各自要處理的內容：

- [todo-sgb-multi-file-write-remove-publish-single-action-20261029](../archive/merged-sgb-multi-file-write-remove-publish-single-action-20261029.md)：固定動作：寫入既有檔再發布要手動串 aside 備份→read→還原→write→publish→fetch/reset，應包成單一 action
- [todo-closeout-upload-helper-script-20261029](../archive/merged-closeout-upload-helper-script-20261029.md)：收尾時「單檔上傳＋STATE 補列」固定動作寫成 helper script
