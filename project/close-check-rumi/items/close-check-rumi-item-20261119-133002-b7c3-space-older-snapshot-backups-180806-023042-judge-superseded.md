# 2026-11-19 /git-fix：agent-space-rumi 兩條較早的 sgb v2.33.0 快照備份分支，branch-absorb 無法證明已吸收，需判斷是否可用 bundle 關閉

## 現象

2026-11-19 /git-fix Part A step 9 後，agent-space-rumi 除 master 外仍保留 4 條分支（本輪前為 6 條）。其中兩條是 sgb v2.33.0 作業前後自動建立的快照備份：

- `backup/pre-sync-20261118-180806-clone`（tip acadeac）
- `backup/pre-sync-20261119-023042-clone`（tip d1f4faa）

兩條三層都有（`git-sync-branches` missing=0、mismatch=0）。`branch-absorb.py` 對快照型分支回報 0/0（沒有可比對的 authored commit，見 [[close-check-rumi-item-20261117-104511-4422-branch-absorb-backup-only-branch-reported-100-percent]]），所以無法機械證明內容已在 master。依內容推測它們是 v2.33.0 發布前的工作樹快照，v2.33.0 已由 17953da 發布，大概率被取代，但這是推測，未逐檔核對。

```reverify
check: git -C C:/Users/Synology/.claude/agent-space-rumi branch --list backup/pre-sync-20261118-180806-clone
still-true-if: contains backup/pre-sync-20261118-180806-clone
```

## 為什麼 agent 不能直接處理

快照分支的內容可能含其他 session 當時未發布的檔案；git-fix 規則要求「無法證明已吸收就不刪」，且 `-Bundle` 關閉雖可還原，但是否值得關閉要先逐檔比對 master，這屬於需要判斷的內容審查，不是機械步驟。

## 建議下一步

1. 對兩條分支各跑 `git diff --stat origin/master <branch>` 與 `git diff origin/master <branch> -w --ignore-cr-at-eol`，確認差異只有 v2.33.0 之前的舊版本內容。
2. 都已被取代 → 用 `git-delete-branches -Bundle -Branches backup/pre-sync-20261118-180806-clone,backup/pre-sync-20261119-023042-clone` 關閉，並把 bundle 路徑記進 [[close-check-rumi-item-20261119-021603-3dbd-gitfix-10206-bundles-and-concurrent-resurrected-branches]]。
3. 單獨一台機器執行，避免多機同時跑造成分支復活（成因見 [[close-check-rumi-item-20261111-150434-ea9b-bundle-closed-branches-resurrected-by-prunestale]]）。
