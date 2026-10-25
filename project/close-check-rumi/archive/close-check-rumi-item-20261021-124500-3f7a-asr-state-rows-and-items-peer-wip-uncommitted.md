# agent-space-rumi 內他人未提交的 STATE.md 列與待辦檔已跳過（gate-qa-round 收尾）

## 現象
本 session 收尾同步時，NAS 端 `/home/jenkins/agent-space-rumi` 仍有非本 session 產生的未提交內容，依「他人併發未提交內容一律不碰」全部跳過，未 commit／stash／reset：
- 已修改：`project/close-check-rumi/STATE.md`（多出 3 列：10:10 收尾待辦、synocam r18 五項裁示、aw peer WIP r18；mtime 12:14）、`project/synology-agent-script-maintain/STATE.md`（多出 1 列 todo-claude-allow-click-add-button-image-script-20261021；mtime 12:14）
- 未追蹤：`project/close-check-rumi/archive/merged-close-check-rumi-item-20261021-102000-d5f1-aw-wip-local-diverged-framework-dirty-install-refused.md`、`project/synology-agent-script-maintain/items/todo-claude-allow-click-add-button-image-script-20261021.md`（mtime 皆 10:11）、`skill/close-check-rumi-scan/script/__pycache__/`
判斷依據：HEAD 75b48b7（12:19，訊息寫明「STATE index left to next run, peer WIP on STATE.md」）是另一個 session 的提交，該 session 自己也沒有提交這些檔案；STATE.md 修改距今不到 30 分鐘，作者 session 是否結束、內容是否完整無法由 git log 對應，依規則判不準視為可能還在寫。本 session 自己新增的兩個待辦與其 STATE 索引列，以只含本 session 內容的 commit 發布（不夾帶上列他人內容）。

## 為什麼 agent 不能直接處理
無法確認作者 session 是否已結束；commit 這些檔案會把可能半寫入的內容一併發布，且 STATE.md 是共享索引，覆蓋或 reset 會遺失他人的列。

## 建議下一步
下一輪 close-check-rumi（或原作者 session）確認這些列與兩個待辦檔內容完整後，以 `git commit --only` 提交；`__pycache__/` 屬可丟棄產物，確認後刪除或加入 .gitignore。

```reverify
check: nas git -C /home/jenkins/agent-space-rumi status --short
still-true-if: nonempty
```
