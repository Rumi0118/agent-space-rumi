# agent-workspace NAS 主樹 ahead 26／behind 102，60 筆他人 WIP 未提交，本輪只以臨時 worktree 推上自己的 4 檔，未完全同步

## 現象

2026-11-03 00:20 執行 `/close-check-rumi` 步驟 3：

- NAS `/home/jenkins/agent-workspace` 主樹 `master` HEAD=`77905975`，與 `origin/master`（`6134bdcc`）分歧：ahead 26、behind 102，merge-base `37ff0b37`（2026-10-30 10:13）。
- 主樹 ahead 的 commit 多數在上游已有同名對應（例如主樹 `e3bccad1` ↔ 上游 `16c314b9`「wiki-save: close-check-rumi permissions-organize note」），表示其他 session 以臨時 worktree cherry-pick 推送，主樹本身沒有對齊。
- 本 session 自己的 4 檔（synocam `agent/DECISION.md`、`runtime/items/todo-p3-test_0011.md`、`todo-p3-test_0012.md`、wiki inbox `session-20261103-001500-synocam-bc800z-exposure-daynight-d027-d028.md`）先在主樹 `git commit --only` 成 `77905975`，再於臨時 worktree `/tmp/aw-cc-20261103`（detach 在 origin/master）cherry-pick 成 `6134bdcc` 推上上游，md5 核對一致，worktree 已移除。
- 主樹 `git status --porcelain` 仍有 60 筆他人或歸屬不明的未提交異動，全部跳過未碰：
  - `asset-maintain/asset-maintenance/`：`STATE.md`、14 個 items、2 個 archive、15 個 `delegate/`（`am-sp-8be2-1102/`、`am-sp-baseline-1102/` 等）
  - `synocam/synocam-web-ui-autotest/`：`STATE.md`、`runtime/items/INDEX.md`、`todo-phase4-fc600-fisheye-probe/` 內多檔、`todo-phase4-test_0073-audio-output-volume/`、多個 round 目錄的 `ci.pid`、`round-20261030a`、`round-20261102a`、`round-20261102b`
  - 根目錄 `home/`
- mtime 範圍 2026-10-27 20:14（`runtime/round-20261027a/ci.pid`）～ 2026-11-02 17:32（`runtime/round-20261102b/`）；查詢時 NAS 無 pytest／synocam python／ci.sh 程序在跑。判斷依據：檔案非本 session 所寫，無法由 git log／STATE 確認作者 session 已結束且內容完整，依規則視為可能還在寫。
- 相關既有項目：[[close-check-rumi-item-20261102-234500-e2b2-nas-aw-peer-wip-ahead24-behind94-not-synced]]、[[close-check-rumi-item-20261102-111518-2ee5-aw-nas-ahead24-behind80-synocam-wip-blocks-realign]]。

```reverify
check: nas git -C /home/jenkins/agent-workspace status --porcelain
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

- 主樹有他人併發未提交內容，`pull --rebase`／stash／reset 都會動到它們，收尾流程規定一律不碰。
- `realign-main-tree` 在主樹還有上游沒有的 commit 時會回 `LOCAL_COMMITS_NOT_SUPERSEDED`，要先逐一判定 26 個 ahead commit 是否已被上游同名 commit 取代，需人工核對。
- asset-maintenance 的 delegate 目錄與 synocam round 目錄是否仍有 session 在用，本 session 無法判定。

## 建議下一步

1. 確認 asset-maintenance 與 synocam 兩個專案目前沒有 session 在跑後，由各自的負責 session 把自己的 WIP commit 或丟棄（`ci.pid` 等執行期檔可加進 `.gitignore`）。
2. 主樹乾淨後，逐一比對 26 個 ahead commit 與上游同名 commit 的 tree 差異；全部已被取代就用 backend `realign-main-tree` 對齊到 `origin/master`，有未取代的先以臨時 worktree cherry-pick 推上去。
3. 對齊完成後封存本 item 與上列兩個相關項目。
