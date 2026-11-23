# agent-framework：保留 backup/pre-sync-20261123-144330-clone（他人 framework-lifecycle 內容，吸收率 9%）

## 現象

2026-11-23 /close-check-rumi 步驟 3：agent-framework 的 `backup/pre-sync-20261123-144330-clone`（tip `df9c7667`，作者 rumilu，2026-11-20 16:25，主題 `framework-lifecycle: DEAD_JUNCTION takeover, self-replace consent via temp copy ... (v0.14.5; wiki-pull hook 0.2.1)`）三層（clone／NAS／上游）已 SYNCED，但 `branch-absorb.py` 回報只有 5/52 行已在 master（9%）；與 master 的差異為 41 個檔案（+1059/-1547，含 local-queue 等，部分是 master 較新而分支落後造成的反向差異）。`git merge-tree --write-tree master <branch>` 無衝突，但合併會把 master 較新的刪除／改動與分支舊內容混在一起，無法確認是否回退他人新工作。

```reverify
check: git -C C:/Users/rumilu/.claude/agent-framework branch --list backup/pre-sync-20261123-144330-clone
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

這是別的 session 在 clone 上的未發布 WIP 備份，是否已被 master 上較新版本取代、哪些行仍有價值，只有該作者（framework-lifecycle v0.14.5 那條線）能判斷；盲目合併可能回退 master 上 local-queue 的新改動，盲目刪除可能丟失 DEAD_JUNCTION takeover 邏輯。收尾無人可裁示，故保留分支不動。

## 建議下一步

framework-lifecycle 的作者 session 對照 `git diff master...backup/pre-sync-20261123-144330-clone -- skills/framework-lifecycle` 取出仍需要的變更，cherry-pick 到新分支並發布；其餘確認無價值後，以 `git-delete-branches -Bundle -Branches backup/pre-sync-20261123-144330-clone` 結案（會先存 bundle 再刪）。
