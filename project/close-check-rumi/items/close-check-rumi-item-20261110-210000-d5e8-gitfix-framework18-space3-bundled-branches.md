# 2026-11-10 git-fix：agent-framework 18 條、agent-space-rumi 3 條衝突分支以 bundle 關閉（無保留分支）

## 現象

2026-11-10 /close-check-rumi 步驟 3 用 `/git-fix` Part A step 9 處理分支。吸收率低於 100% 的分支，用 `git merge-tree --write-tree` 測過都和較新的 master 衝突，所以用 `git-delete-branches -Bundle` 關閉：NAS 上的 tip 存成 bundle、fetch 進 scratch repo 驗證可還原，三層才刪除。本次沒有任何進行中分支被保留，四個 repo 結束時都只剩 master（`branch_count=1`、`missing=0`、`mismatch=0`）。2026-11-09 的 [7e81](close-check-rumi-item-20261109-113030-7e81-gitfix-six-branches-bundled-three-in-progress-kept.md) 所列的 6 個 bundle 與三條保留分支，本次已併入下表：保留的兩條 framework 分支 `backup/pre-sync-20261109-111500` 與 `wip/local-queue-max-minutes-20261102` 現在也已 bundle 關閉。

agent-framework（bundle 目錄 `/home/jenkins/git-bundles/agent-framework/`，檔名為 `<分支名把 / 換成 __>-<sha12>.bundle`；括號為已被 master 吸收的比例）：

| 分支 | tip | 吸收率 |
|---|---|---|
| backup/pre-sync-20261102-110252 | af4b1bea2a32 | 2% |
| backup/pre-sync-20261102-140700 | 4f455e16cd95 | 90% |
| backup/pre-sync-20261103-015241 | f20bcab2400c | 88% |
| backup/pre-sync-20261103-063331 | 06c0e37c9341 | 90% |
| backup/pre-sync-20261105-164024 | 5187b873d3d3 | 91% |
| backup/pre-sync-20261109-111500 | 89cdd805bfe4 | 86% |
| keep/dangling-172189d | 172189df6870 | 43% |
| keep/dangling-2b94075 | 2b9407563e2c | 41% |
| keep/dangling-53d6d89 | 53d6d8926f62 | 47% |
| keep/dangling-5b7b834 | 5b7b83493ae6 | 92% |
| keep/dangling-7d914ae | 7d914ae39787 | 43% |
| keep/dangling-82b862f | 82b862fb0af4 | 48% |
| keep/dangling-a6c865c | a6c865cecfd2 | 46% |
| keep/dangling-ce8a096 | ce8a0965e92e | 41% |
| keep/dangling-dfca7d1 | dfca7d1b3f21 | 42% |
| _sync-asset-archive-9dd15a5 | 9dd15a5b2d85 | 67%（project-systematize SKILL.md、USER-PROMPT.md 與一個測試檔衝突） |
| pr-range-evidence | f501dff8ab92 | （project-run README、SKILL、USER-PROMPT 衝突） |
| wip/local-queue-max-minutes-20261102 | 600b49e280fb | 無人認領的 WIP（2026-11-02 存下，24 檔、+1622 行，commands/README.md、local-item.md、gate SKILL.md 衝突） |

agent-space-rumi（bundle 目錄 `/home/jenkins/git-bundles/agent-space-rumi/`）：

| 分支 | tip | 吸收率 |
|---|---|---|
| backup/pre-item51-option3-reset-20261004-121135 | 310bc50e82f7 | 89%（18 個檔案已不在 master） |
| backup/pre-sync-20261029-142546 | ef1621ddc730 | 85% |
| backup/pre-sync-20261103-002519 | 83aadf63b5a5 | 75%（3 個檔案已不在 master） |

另有 space `backup/pre-sync-20261109-072125-clone` 吸收率 100%（stop-guard hook 內容已在 master），依規則直接刪除、沒有做 bundle。

```reverify
check: git -C C:/Users/Synology/.claude/agent-framework branch -a --list *wip/local-queue-max-minutes-20261102*
still-true-if: empty
check: git -C C:/Users/Synology/.claude/agent-space-rumi branch -a --list *backup/pre-sync-20261103-002519*
still-true-if: empty
```

## 為什麼 agent 不能直接處理

bundle 裡的 commit 和 master 後來的修改動到同一批行，直接合併可能把較新的內容蓋回舊版；哪些舊內容還有價值、哪些該丟，需要有人判斷。`wip/local-queue-max-minutes-20261102` 的原作者 session 已結束、無人認領，不能由 agent 擅自決定要併或丟。`keep/dangling-*` 是先前 git-fix 為孤兒 commit 留下的保險分支，吸收率 41–92%，是否還有用也要人判斷。

## 建議下一步

1. 需要某條分支的內容時，在 scratch repo 跑 `git fetch <bundle> <branch>:<branch>`，用 `git diff master...<branch>` 挑出要的部分，走 /asset-set + /execute-division 併入。
2. 確認都不需要後，把 `/home/jenkins/git-bundles/` 底下對應 bundle 用 `archive-move` 移到 NAS 封存區，然後把本 item 與 7e81 都封存。
3. 優先看 `wip/local-queue-max-minutes-20261102`（`--max-minutes` 功能，可能是 local-queue 還想要的行為）與 `backup/pre-sync-20261102-110252`（吸收率 2%，含 delegate.sh WIP 與 local-queue v0.8.4）。
