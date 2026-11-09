# 備份分支 5a3e／e5f6 所指的 13 個 commit 現已無分支引用（只剩 dangling object），內容是否需要尚未裁示

## 現象

2026-11-09 /close-check-rumi 步驟 6 重驗時發現：[[close-check-rumi-item-20261029-113000-5a3e-run-closeout-commits-unpublished-in-backup-branches-qa18-gap]] 與 [[close-check-rumi-item-20261030-013200-e5f6-framework-backup-pre-sync-20261030-005111-9-local-only-commits]] 所指的備份分支 `backup/pre-sync-20261029-105924`、`backup/pre-sync-20261030-005111` 在本機 agent-framework 已不存在（reverify 因此判 RESOLVED），但 commit 7199aeb、d187d3e、049881e、a6c865c 與 2b94075、ce8a096、dfca7d1、172189d、7d914ae、53d6d89、82b862f、5b7b834、b45bb0c 都沒有進 origin，目前不被任何分支包含，物件仍留在本機 object store（`git cat-file -e` 成功），gc 後會消失。這兩筆 item 談的是「內容要不要經 NAS 重做」的價值裁示，不是單純分支存在與否，所以沒有封存。本機目前仍有的備份分支是 `backup/pre-sync-20261102-110252`、`20261102-140700`、`20261103-015241`、`20261103-063331`、`20261105-164024`、`20261109-111500` 與 `wip/local-queue-max-minutes-20261102`，另見 [[close-check-rumi-item-20261109-112500-c3f7-gitfix-0001-leftover-backup-branches-and-allow-click-notes]]。

```reverify
check: git -C C:/Users/User/.claude/agent-framework branch --list backup/pre-sync-20261030-005111
still-true-if: empty
```

## 為什麼 agent 不能直接處理

這些 commit 是否仍有價值要比對 NAS 現況與使用者意圖（5a3e 的 qa-18 缺口、e5f6 的 framework-install 步驟 3.5／orphan-scan 等），屬價值裁示；本機 clone 是唯讀鏡像，不得自動發布。

## 建議下一步

1. 已於 2026-11-09 在本機 agent-framework 建立 10 個 `keep/dangling-<sha>` 分支（涵蓋全部 13 個 commit，不會被 gc）；這些是本機獨有分支，尚未也不得自動發布。
2. 逐 commit `git show` 判斷，需要的經 NAS 端 sgb write／publish 重做，不需要的才刪 `keep/*` 分支；之後封存 5a3e、e5f6 兩筆。
