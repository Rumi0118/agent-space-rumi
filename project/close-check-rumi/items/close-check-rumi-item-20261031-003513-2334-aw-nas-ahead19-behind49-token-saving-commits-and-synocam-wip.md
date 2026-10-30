# agent-workspace NAS 主樹分岔擴大到 ahead 19／behind 49：token-saving session 00:29–00:30 新增兩筆未推送 commit，synocam fisheye probe WIP 仍在寫

## 現象

2026-10-31 00:31 執行 `/close-check-rumi` 步驟 3，對 NAS `/home/jenkins/agent-workspace` 做 `git fetch origin` 後的狀態：

- `HEAD=efe84814`，`origin/master=40200931`，`git rev-list --left-right --count HEAD...origin/master` 的結果是 `19	49`。
- 跟上一輪的 [[close-check-rumi-item-20261030-190155-c42b-aw-nas-ahead17-behind48-wiki-note-commit-4ba76421-unpushed]]（ahead 17／behind 48）比較，NAS 端多了兩筆本機獨有 commit，都是 token-saving session 剛寫的：
  - `211987a5`，2026-10-31 00:29:57：`token-saving: add todo item for local-queue Handoff cancel-only-for-current-run`
  - `efe84814`，2026-10-31 00:30:09：`token-saving STATE: index row for local-queue Handoff cancel item`
- 其餘 17 筆獨有 commit 仍未推送，最早一筆是 `65ad5caf`（2026-10-30 11:02）。範圍包括 token-saving Contract 修訂、bytecode item 封存、`4ba76421` wiki-save inbox 筆記等。上游同期新增 49 筆。
- 工作區的未提交內容共 23 條，判斷都是 peer WIP：
  - `M synocam/synocam-web-ui-autotest/runtime/items/todo-phase4-fc600-fisheye-probe/attribution.md`：mtime 2026-10-31 00:31:12，比這次檢查只早 15 秒，顯示仍在寫。
  - `M .../todo-phase4-fc600-fisheye-probe/item.md`：mtime 2026-10-30 14:55。
  - 同目錄未追蹤檔：`attr_analyze_ui.py`、`attr_replay_ui.py`、`replay_ui_falsify.md`（10-30 15:57）、`f12_falsify.md`（15:49）、`attr_replay_U.{json,out}`、`attr_replay_U_analysis.txt`、`manual_restore_20261030.out`（17:59）。
  - `synocam/synocam-web-ui-autotest/runtime/round-2026102{7a,8a..8g,9a..9d}/ci.pid`（10-27～10-29）與 `runtime/round-20261030a/`（10-30 09:53）。
  - 根目錄 `home/`（10-29 21:23）。
- 這一輪沒有 commit、push、stash、checkout、reset 或 `pull --rebase` 任何東西。

```reverify
check: nas git -C /home/jenkins/agent-workspace status -sb
still-true-if: contains ahead
check: nas git -C /home/jenkins/agent-workspace status --porcelain
still-true-if: contains todo-phase4-fc600-fisheye-probe
```

## 為什麼 agent 不能直接處理

- 依 `/close-check-rumi` 步驟 3「他人併發未提交內容一律不碰」：
  - `attribution.md` 在檢查前 15 秒還在被寫。
  - token-saving 的兩筆 commit 是 1–2 分鐘前才產生，代表該 session 仍在運作。
  - 判斷不到時一律視為「可能還在寫」。
- NAS 與上游分岔，必須 rebase 或 merge 才能推送。工作區有 peer WIP 時不能 `pull --rebase`，因為 autostash 會動到這些檔案。要把 19 筆獨有 commit 疊到上游 49 筆之上，可能有衝突，需要人判斷。
- 這不是本 session 的工作，本 session 也無法確認 token-saving、synocam 兩個 session 何時結束。

## 建議下一步

1. 先確認 token-saving session 與 synocam fisheye probe session 都已結束（`attribution.md` 的 mtime 不再變動，`ps` 中沒有相關測試程序）。
2. 由該專案 owner 決定 synocam 的未追蹤檔與 `ci.pid` 如何處理：
   - 要保留的，commit 進 item 或封存到 `archived/`。
   - `ci.pid` 等執行期殘留可以刪除。
   - 根目錄 `home/` 先確認內容再決定。
3. 工作區乾淨後，在 NAS 執行：
   - `git -C /home/jenkins/agent-workspace fetch origin`
   - `git -C /home/jenkins/agent-workspace rebase origin/master`，有衝突就逐一解。
   - `push origin master`
   - 推送後確認 `status -sb` 不再顯示 ahead／behind。
4. 推送完成後，本 item 與 [[close-check-rumi-item-20261030-190155-c42b-aw-nas-ahead17-behind48-wiki-note-commit-4ba76421-unpushed]]、[[close-check-rumi-item-20261030-155100-e0c4-aw-nas-diverged-7-unique-commits-peer-wip-20261030-1544]] 可以在下一輪由 reverify 判為 RESOLVED，屆時一併封存。
