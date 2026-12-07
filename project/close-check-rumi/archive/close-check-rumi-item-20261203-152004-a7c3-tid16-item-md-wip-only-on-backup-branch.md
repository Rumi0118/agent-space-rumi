# tid16 待辦 item.md 的後續紀錄只存在備份分支 backup/pre-sync-20261203-070303-clone，master 沒有

來源：/close-check-rumi 收尾（機器 10401-DT-010，2026-12-03）。歸屬：備份分支待比對屬本專案（command 步驟 6 歸屬規則）；內容的作者專案是 synology-agent-script-maintain（tid16 item），次要歸屬見下方 `[[todo-office-sheet-tid16-fail-collect-and-prevent-20261128]]`。

## 現象

2026-12-03 /close-check-rumi 步驟 3 對齊本機 agent-space-rumi clone 時，clone 的工作樹有另一個 session 留下、尚未發布的內容。已用 `git-snapshot-backup -Align` 存成分支 `backup/pre-sync-20261203-070303-clone`（tip `2125983b`，三層都有），clone 已對齊 origin/master `d35f409b`。

和 origin/master 比對（只看本專案路徑），備份分支多出兩個檔案的內容：

- `items/todo-office-sheet-tid16-fail-collect-and-prevent-20261128/item.md`：多約 546 行（Session Log 往後的紀錄；其中有整段 initiative／skill 文字被貼進檔案，疑似紀錄時貼錯位置，需要作者確認）。
- `items/todo-office-sheet-tid16-fail-collect-and-prevent-20261128/_audit.log`：多 2 列 `exec-20261203-tid16-guided-messages COMPLETE`。

備份分支另含的 `e34c3f3d`（sgb v2.39.0 guided caller-error messages）內容，master 已有（`SKILL.md` 版本 v2.39.0、測試檔都在 master），不需要處理。

```reverify
check: git -C C:/Users/User/.claude/agent-space-rumi branch --list backup/pre-sync-20261203-070303-clone
still-true-if: contains backup/pre-sync-20261203-070303-clone
```

## 為什麼 agent 不能直接處理

這是作者 session（exec `exec-20261203-tid16-guided-messages`）的 item 後續紀錄。`_audit.log` 寫了 `COMPLETE`，但 `item.md` 多出的 546 行含疑似貼錯的整段文字，收尾 agent 無法判斷哪些要保留；整份併回可能把錯貼內容發布到 master，丟掉則可能漏掉真正的完成紀錄。

## 建議下一步

由 synology-agent-script-maintain 的 session 接手（tid16 item 的作者專案）：`git diff origin/master backup/pre-sync-20261203-070303-clone -- project/synology-agent-script-maintain/items/todo-office-sheet-tid16-fail-collect-and-prevent-20261128/` 看差異，只把有效的 Session Log 與 `_audit.log` 兩列挑進 master（去掉貼錯的 initiative 文字），發布後用 `git-delete-branches -Bundle -Branches backup/pre-sync-20261203-070303-clone` 關閉該分支。相關：[[close-check-rumi-item-20261201-155500-6f3a-space-clone-live-session-bundle-delete-contract]]（已封存，同一個 clone 的先前狀況）。
