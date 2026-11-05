# agent-workspace 的 NAS 主樹有 3 個未推上游的 commit（含本輪一個重複的 wiki-save commit），需處理

## 現象

2026-11-06 /close-check-rumi 的 wiki-save 發布時，`push-files`／`publish` 因上游已前進而 `PUSH_FAILED_COMMIT_KEPT`，commit 6f202d43 留在 NAS 主樹；改用 `sync-upload-ahead -TempWorktree` 發布到上游（2a12e354，已 verify-published OK）。結果 `/home/jenkins/agent-workspace` 主樹仍有 3 個未推 commit：6f202d43（本 session，內容與上游 2a12e354 重複）、63462ce4 與 5fd7377d（其他 session 的 commit，內容未判斷）。

```reverify
manual: NAS 主樹未推 commit 清單需用 synology-git-backend status 對 agent-workspace 查看，腳本無法機械重驗
```

## 為什麼 agent 不能直接處理

63462ce4、5fd7377d 是其他 session 的未發布內容，依「他人併發內容不碰」不能丟棄或改寫；6f202d43 與它們同在一條未推歷史上，單獨移除要改寫 NAS 主樹歷史。

## 建議下一步

下一輪 /git-fix Part A 對 agent-workspace 處理：先備份到 `backup/pre-sync-*` 分支，再把主樹對齊 origin/master；確認 6f202d43 內容（wiki inbox 筆記）已在上游後即可捨棄。
