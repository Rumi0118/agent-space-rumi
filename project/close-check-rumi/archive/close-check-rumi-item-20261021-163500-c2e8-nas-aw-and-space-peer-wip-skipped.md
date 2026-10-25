# 2026-10-21 收尾：NAS 上 agent-workspace 與 agent-space-rumi 的他人未提交內容已跳過

## 現象
close-check-rumi 步驟 2 時 NAS 工作區狀態：
- `/home/jenkins/agent-workspace`（HEAD `26ce9db5` = 上游）：synocam-web-ui-autotest 執行期檔案 4 個已修改（`round-20261017c/watchdog.log`、`round-20261018/watchdog.log`、`round-20261020b/items/todo-b-class-criteria-review.md`、`round-20261021a/items/todo-b-class-criteria-diff-r16-vs-todo.md`）與 `round-20261018c`～`round-20261021c` 底下十餘個未追蹤項目（ci.pid、watchdog.log、synoci_run*.log、rc/ 等）。不是本 session 產生，synocam 測試輪次仍可能在跑。
- `/home/jenkins/agent-space-rumi`（HEAD `d166b0e` = 上游）：`project/close-check-rumi/STATE.md` 已修改（新增 d5f1 一列＋兩列順序調整，最後修改 15:41）、未追蹤 `project/close-check-rumi/archive/merged-close-check-rumi-item-20261021-102000-d5f1-aw-wip-local-diverged-framework-dirty-install-refused.md`（10:11）與 `project/synology-agent-script-maintain/items/todo-claude-allow-click-add-button-image-script-20261021.md`（10:11）。歸屬是更早的收尾 session，但 STATE.md 的 15:41 修改歸屬不明，判不準視為可能還在寫。

```reverify
check: nas git -C /home/jenkins/agent-space-rumi status --short
still-true-if: contains d5f1
```

## 為什麼 agent 不能直接處理
規則「他人併發未提交內容一律不碰」：不 commit、不 push、不 stash／checkout，也不能 `pull --rebase`（autostash 會動到它們）。本 session 的新 item 因此改用 TempWorktree 發布，避開這份髒的 STATE.md；這兩個未提交 item 與 STATE 修改仍留在主樹。

## 建議下一步
原 session（或使用者）確認 STATE.md 的修改與兩個 item 是完整成品後，在 NAS 端用 `git commit --only -- <路徑>` 提交並 push；上游 STATE.md 已被本次 TempWorktree 發布改過，主樹那份需人工合併。synocam 檔案由 synocam 該輪負責 session 在輪次結束後提交或丟棄。

補充：因主樹 STATE.md 為他人未提交修改，`sync-upload-ahead -TempWorktree` 以「重疊」拒絕含 STATE.md 的發布。本輪因此只發布兩個新 item 檔（STATE.md 索引列之後由 `-FixOrphan` 補），沒有封存已重驗為現象不成立的 `close-check-rumi-item-20261021-125500-c9e4-…` 與 `…-150500-c5f2-…`（封存會讓其 STATE 列懸空），留待 STATE.md 可寫時封存。
