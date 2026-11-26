# 2026-11-26/27 收尾同步留下的 backup 分支，以及 Part A 步驟 9 對舊備份分支尚未吸收／結案

## 現象

2026-11-27 /close-check-rumi 步驟 3（10202-DT-005）四個 repo 三層都已 SYNCED，`git-sync-branches` 回報 `missing_count=0`、`mismatch_count=0`。本輪新建的備份分支：
- agent-framework `backup/pre-sync-20261126-162701`（本機 `__pycache__` 殘留）
- agent-knowledge `backup/pre-sync-20261126-162954-clone`（他人 WIP：`claude-allow-click` 與 `public/`）
- agent-knowledge `backup/pre-sync-20261126-163015-clone`（同一輪第二次快照）
- agent-workspace `backup/pre-sync-20261126-162550`（`__pycache__` 與一份 wiki 筆記副本，該筆記已另發布到 inbox）

另有本輪未逐一檢視吸收率的舊分支：agent-knowledge 的 `backup/pre-sync-20261123-065320-clone`、`backup/sync-local-clone-20261125113514`／`114221`／`145335`／`160409`、`pyr-tmp`；agent-space-rumi 的 `backup/pre-sync-20261118-180806-clone`、`20261119-023042-clone`、`20261119-051111-clone`、`20261124-075348-clone`。agent-workspace 在 NAS 端的舊備份分支也未檢視（本機沒有 clone）。

```reverify
check: git -C C:/Users/rumilu/.claude/agent-knowledge branch --list backup/pre-sync-20261126-162954-clone
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

本輪收尾要先完成三層對齊，步驟 9 的吸收率測量（`branch-absorb.py`）與逐 commit 歸屬判斷（誰的作品、是否完成）需要比對作者 session 的狀態；`claude-allow-click`／`public/` 是他人未完成內容，歸屬不明時不得自行併入或刪除。

## 建議下一步

在有時間的 session 對 agent-knowledge、agent-space-rumi、agent-framework 各跑 `python script/branch-absorb.py <clone>`：100% 的用 `git-delete-branches -Branches` 結案；未滿 100% 且 `git merge-tree --write-tree` 乾淨、作者已完成者併入 master 後結案；衝突者用 `git-delete-branches -Bundle` 存 bundle 結案。`claude-allow-click`、`public/` 請原作者 session 取回；`__pycache__` 備份分支可直接 bundle 結案。
