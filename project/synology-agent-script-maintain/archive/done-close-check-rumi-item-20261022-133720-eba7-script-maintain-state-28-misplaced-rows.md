# synology-agent-script-maintain 的 STATE.md 仍有 28 列索引在待辦表外，consistency 腳本 exit 1

## 現象
- 2026-10-22 收尾時，agent-framework 的 `project-run` v3.8.1（e9fd0f7）已在 `check-state-items-consistency.ps1` 加上 `MISPLACED:` 檢查：連到 `items/` 的列如果不在有表頭和分隔線的表格內，就回報並以 exit 1 結束。
- 對 `agent-space-rumi/project/synology-agent-script-maintain` 跑這支腳本，結果有 28 筆 `MISPLACED`，exit 1。這些列大多是 `| [todo-...](items/...) | pending |` 兩欄格式，放在 `## 範疇` 節之後的表外區塊；`## 待辦索引表` 本身是「日期／摘要／檔案」三欄。
- 本輪已處理的部分（b521768）：
  - 只把本輪新增的 `todo-solidify-jenkins-build-trigger-poll-20261022` 那一列，用三欄格式搬進待辦索引表，並把表頭計數從 45 改成 46。
  - 另外把 close-check-rumi 自己 STATE.md 的 139 列表外列合併回待辦表。sort 比對只少一行空白，該專案的 consistency 已 exit 0。
- 重驗方式：在本機鏡像 fetch 後執行 `check-state-items-consistency.ps1 -ProjectPath <鏡像>\project\synology-agent-script-maintain`，看 MISPLACED 是否歸零。下方 check 只偵測其中兩欄 `[todo-` 形式的列（目前 16 列），所以另附 manual。

```reverify
check: nas grep -F [todo- /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/STATE.md
still-true-if: nonempty
manual: 其餘 MISPLACED 形式要在本機鏡像跑 check-state-items-consistency.ps1 才看得到
```

## 為什麼 agent 不能直接處理
- 這 28 列的一次性收斂，已經是該專案既有待辦 `todo-state-pending-rows-outside-pending-table-20261022` 的「讓問題不再出現的方向」第 3 點，標明「待 Plan 決定」，而且要和 `todo-archive-item-helper-header-mismatch-20261021` 一起訂 STATE.md 的標準表格格式。
- 從兩欄轉成三欄時，每列都要補日期和摘要，這是逐列撰寫，不是純搬移。在收尾流程裡代為處理，會搶先完成那個 Plan 的範圍。

## 建議下一步
- 由 synology-agent-script-maintain 以 `/project-run` 處理 `todo-state-pending-rows-outside-pending-table-20261022`：先定標準格式，再把 28 列搬進待辦索引表、補齊三欄、更新計數，最後跑 consistency 確認 exit 0。
- 該 item 寫的「15 列」已經過時，實際是 28 列（含 `[todo-` 以外的形式），處理時以腳本輸出為準。

## 2026-10-25 /auto-project-run 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：`~/.claude/commands/close-check-rumi.md`（本專案核心文件）：本專案負責收尾流程、三層同步、本機 clone 與暫存環境；本項要修改的是別的專案所維護的資產；對照 `project/synology-agent-script-maintain/STATE.md`「範疇」：該專案維護 synology-agent-script 與 synology-git-backend 的邊界、本機安裝與設定；本項要改的是 synology-git-backend／其 action 或該專案自己的 STATE
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）

## 2026-10-27 結案（/auto-project-run 第 13 輪）

替代證據：2026-10-27 第 13 輪對本專案跑 `check-state-items-consistency.ps1`，搬移前後都是 rc=0，沒有 MISPLACED。
