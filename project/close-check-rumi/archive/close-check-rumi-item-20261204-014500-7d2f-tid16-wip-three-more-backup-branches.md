# tid16 待辦 item.md 被另一個 session 持續改寫，又留下三個備份分支（172909／173830／013900-commit）尚未併入 master

來源：/close-check-rumi 收尾（機器 10401-DT-010，2026-12-04）。歸屬：備份分支與 clone 對齊屬本專案（command 步驟 6 歸屬規則）；內容的作者專案是 synology-agent-script-maintain（tid16 item），次要歸屬 [[todo-office-sheet-tid16-fail-collect-and-prevent-20261128]]。延續 [[close-check-rumi-item-20261203-152004-a7c3-tid16-item-md-wip-only-on-backup-branch]]（070303 分支，同一個檔案）。

## 現象

2026-12-03 起，另一個 session 持續改寫 agent-space-rumi 本機 clone 內的 `project/synology-agent-script-maintain/items/todo-office-sheet-tid16-fail-collect-and-prevent-20261128/item.md`（檔案最後修改時間距收尾檢查只差數秒），還在 clone 內留下一個本地 commit。收尾依 git-fix 備份後對齊，三層都已 SYNCED，clone 已對齊 origin/master `b2c70d1b`：

- `backup/pre-sync-20261203-172909-clone`（tip `b0d0744b`）：該 item.md 的 40 行改動；其獨有的 31 行新增中有 28 行不在 master。
- `backup/pre-sync-20261203-173830-clone`（tip `9225ef6c`）：item.md 的未提交改動（約 48 行新增）。
- `backup/pre-sync-20261204-013900-clone-commit`（tip `e14601ef`）：clone 內的本地 commit「tid16 item: per-row FAIL list, criterion 1 amend, per-disposition initiative lines」。

對齊之後 clone 的 item.md 又立刻被改成未提交狀態，表示該 session 仍在寫。四個備份分支（含 070303）都含這份檔案的不同階段內容，且皆尚未併入 master。

```reverify
check: git -C C:/Users/User/.claude/agent-space-rumi branch --list backup/pre-sync-20261204-013900-clone-commit
still-true-if: contains backup/pre-sync-20261204-013900-clone-commit
```

## 為什麼 agent 不能直接處理

這是仍在進行的 session 的 WIP。收尾 agent 無法判斷哪個階段的內容是最終版，也不能代它挑選；若整份併入可能把中間版本發布到 master，丟掉則會漏掉真正的紀錄。備份分支的 tip 彼此不是線性祖先，要人工合併。

## 建議下一步

由 synology-agent-script-maintain 的 tid16 session 完成後，以最新的 `backup/pre-sync-20261204-013900-clone-commit` 與 clone 內未提交內容為準，用 `git diff origin/master <branch> -- project/synology-agent-script-maintain/items/todo-office-sheet-tid16-fail-collect-and-prevent-20261128/` 挑出有效段落發布到 master。該 session 之後改成直接在 master 的乾淨 clone 上寫，才不會每次收尾都被對齊。
