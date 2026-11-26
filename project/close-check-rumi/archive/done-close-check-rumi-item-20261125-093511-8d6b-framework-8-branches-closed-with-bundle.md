# agent-framework 8 支分支以 -Bundle 關閉，未吸收內容待原 session 決定是否合併

來源：2026-11-24 /close-check-rumi 步驟 3（git-fix Part A step 9，`git-delete-branches -Bundle`）。

## 現象

以下 8 支分支 `git merge-tree` 會衝突或內容未吸收，已用 `-Bundle` 存成 bundle（fetch 到暫存 repo 驗證可還原後）才在三層刪除。bundle 位置：`/home/jenkins/git-bundles/agent-framework/`。

| 分支 | tip | 已吸收比例 |
|---|---|---|
| `_sync-asset-archive-9dd15a5` | 9dd15a5b2d85 | 65% |
| `backup/pre-sync-20261102-110252` | af4b1bea2a32 | 2% |
| `backup/pre-sync-20261102-140700` | 4f455e16cd95 | 87% |
| `backup/pre-sync-20261103-015241` | f20bcab2400c | 83% |
| `backup/pre-sync-20261103-063331` | 06c0e37c9341 | 85% |
| `backup/pre-sync-20261105-164024` | 5187b873d3d3 | 59% |
| `backup/pre-sync-20261109-111500` | 89cdd805bfe4 | 73% |
| `backup/pre-sync-20261123-144330-clone` | df9c76674ac4 | 9% |

bundle 檔名規則：`<分支名，/ 改成 __>-<sha12>.bundle`。其中 df9c7667「framework-lifecycle DEAD_JUNCTION takeover v0.14.5」可以乾淨合併進 master，但目前 master 沒有這個 commit。

```reverify
check: git -C C:/Users/Synology/.claude/agent-framework log --oneline --grep=DEAD_JUNCTION
still-true-if: empty
```

## 為什麼 agent 不能直接處理

這些內容是其他 session 的成果，修改的是 governed asset（framework-lifecycle SKILL 與腳本等），合併要走 /asset-set + /execute-division。其餘 7 支會跟 master 後來的修改衝突，手動合併可能蓋掉較新的內容，需要原 session 判斷。

## 建議下一步

1. df9c7667：由 framework-lifecycle 維護 session 用 `git fetch /home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261123-144330-clone-df9c76674ac4.bundle <ref>:refs/heads/rescue-df9c` 取回，再走 asset-set + execute-division 合進 master（v0.14.5 DEAD_JUNCTION takeover）。
2. 其餘 7 支：由原 session 逐支比對未吸收的行數，判斷已被後續 master 修改取代就刪掉 bundle，仍需要的部分以 cherry-pick 經治理流程合進 master。
