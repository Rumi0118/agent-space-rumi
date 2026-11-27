# agent-workspace 三條備份分支以 bundle 關閉，NAS 樹用 ssh 重設到 origin/master（realign 沒有備份後接受的選項）

## 現象

2026-11-27／28 `/git-fix` 對 agent-workspace：

- NAS 工作樹原本領先上游 6、落後 22，另帶他人 session 的 17 個 staged 檔案；已以 `snapshot-backup -Align` 備份後重設。
- `realign-main-tree` 回 `LOCAL_COMMITS_NOT_SUPERSEDED`（commit 的 patch 已在上游，但上游後來又改過同一批檔案），沒有「已備份、接受對齊」的動作；改成對乾淨的樹用 ssh 重設到 `origin/master`，舊 HEAD 在 bundle 內。
- 三條備份分支以 `git-delete-branches -Bundle` 關閉，bundle 在 Jenkins 主機：
  - `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261127-075014-c9fe6a20774c.bundle`
  - `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261127-080020-3c5d200dbc1c.bundle`
  - `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261127-154109-4caa918d5cea.bundle`
- agent-space-rumi 的 `backup/pre-sync-20261127-154657-clone`（`6b90f8a0`）以 absorb 100% 刪除、未做 bundle；35 個 untracked 檔案在 `C:\ClaudeCode\tmp\.trash\20261127\agent-space-rumi-untracked`（2026-11-28 的 session 收尾又把 `C:\ClaudeCode\tmp-item` 搬到 `tmp\.trash\20261128\tmp-item`）。
- 四個 repo 三層 HEAD 一致、`git-sync-branches` 皆 1 / 0 / 0。

```reverify
check: nas ls /home/jenkins/git-bundles/agent-workspace
still-true-if: contains backup__pre-sync-20261127-154109-4caa918d5cea.bundle
```

## 為什麼 agent 不能直接處理

`0b418e54`（autotest review）與後續編輯改到同一批行，要逐行判斷較新的一邊，需要 autotest 專案自己的 session；自動合併可能蓋掉新內容。`realign-main-tree` 缺備份後接受的選項，是 synology-agent-script-maintain 的事。

## 建議下一步

1. autotest session 依 `synocam/synocam-web-ui-autotest/runtime/items/todo-git-fix-closed-backups-20261127.md` 取出 `4caa918d5cea` 的 bundle 檢查有無遺漏的寫回。
2. synology-agent-script-maintain 依 `project/synology-agent-script-maintain/items/todo-git-fix-realign-accept-backed-up-and-longpath-20261128.md` 補 `realign-main-tree` 的備份後接受選項、長路徑與 untracked 搬移 action；另見 [[close-check-rumi-item-20261127-231600-d4a2-sgb-realign-accept-backed-up-action-request]]。
