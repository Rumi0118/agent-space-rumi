# 【高優先】/memory-consolidate 從未執行：併入 /close-check-rumi 步驟、專案併入 close-check-rumi，開始實際收集四台 MEMORY

狀態：待辦（使用者 2026-10-29 指定高優先）

## 起因

2026-10-29 發現 agent 一再犯同一個錯（shell 字串裡寫 Windows 反斜線路徑被吃掉）。本機有兩則相關記憶 `feedback_heredoc_python_mangles_escapes_use_write_tool`、`feedback_synology_git_backend_msys_path_mangling_false_success`，範圍太窄、解法是繞路（後者還建議改走原生 ssh，與「NAS 讀寫一律走 backend」矛盾），使用者裁示依簡單化原則直接刪除，已在本機（C--ClaudeCode）刪除。

其他三台電腦可能有同樣或類似的記憶，本機碰不到。`/memory-consolidate`（2026-10-22 建立）就是為這件事設計的，但 STATE 記載「尚未收集任何機器的快照」，從沒執行過。

## 使用者 2026-10-29 原話

> 我想把這個 command 的執行併入 /home/jenkins/agent-space-rumi/commands/close-check-rumi.md 裡面的步驟
> 把 /home/jenkins/agent-space-rumi/project/memory-consolidate 專案範圍歸類進 /home/jenkins/agent-space-rumi/project/close-check-rumi
> 這樣專案項目比較少我注意力比較不會被分散

## 要做的事

1. `commands/close-check-rumi.md` 加一個步驟執行 `/memory-consolidate`（每次收尾至少上傳本機快照＝`--collect-only` 的效果，並套用本機的 `_pending-removal.txt`；歸類計畫與套用的時機由該步驟定義）。
2. `project/memory-consolidate/` 併入 `project/close-check-rumi/`：README 目標／範圍、STATE、`backup/`、本 item 搬過去；`commands/memory-consolidate.md`、manifest、各處引用 `project/memory-consolidate` 的路徑一併更新（`machines/` 快照路徑也改到 close-check-rumi 底下）。
3. 本機已刪的上述兩則記憶，寫進另外三台的 `_pending-removal.txt`（這兩則在其他機器若存在，一併刪除）。
4. 四台各跑一次（經 /close-check-rumi），產出歸類計畫給使用者確認。

## 執行前要先處理的 command 缺口

- 步驟 1.3 引用 `~/.claude/projects/C--ClaudeCode/memory/feedback_agent_workspace_auto_commit_push.md`，該檔已不存在；改成只寫「agent-space-rumi 有常態授權」。
- 步驟 5「每條 MEMORY 一個 item」：出處是使用者 2026-10-22 原話（USER-PROMPT.md「之後就用一件一件待辦 ITEM 來分類這些 MEMORY」），本機約 70 則、四台合計可能上百個 item。是否改成一張計畫表，由使用者決定，不自行簡化。

## Done criteria

1. `/close-check-rumi` 的步驟含執行 `/memory-consolidate`，`project/memory-consolidate/` 已不存在、內容在 `project/close-check-rumi/` 下，repo 內不再有指向舊路徑的引用。
2. 四台電腦的快照都在 `machines/` 下，且日期不超過 14 天。
3. 上述兩則已刪記憶在其他三台已刪除或確認不存在。
