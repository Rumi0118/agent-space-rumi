# 【高優先】/memory-consolidate 從未執行：併入 /close-check-rumi 步驟、專案併入 close-check-rumi，開始實際收集四台 MEMORY

狀態：待辦（使用者 2026-10-29 指定高優先）

## 起因

2026-10-29 發現 agent 一再犯同一個錯（shell 字串裡寫 Windows 反斜線路徑被吃掉）。本機有兩則相關記憶 `feedback_heredoc_python_mangles_escapes_use_write_tool`、`feedback_synology_git_backend_msys_path_mangling_false_success`，範圍太窄、解法是繞路（後者還建議改走原生 ssh，與「NAS 讀寫一律走 backend」矛盾），使用者裁示依簡單化原則直接刪除，已在本機（C--ClaudeCode）刪除。

其他三台電腦可能有同樣或類似的記憶，本機碰不到。`/memory-consolidate`（2026-10-22 建立）就是為這件事設計的，但 STATE 記載「尚未收集任何機器的快照」，從沒執行過。

## 使用者 2026-10-29 原話

> 我想把這個 command 的執行併入 /home/jenkins/agent-space-rumi/commands/close-check-rumi.md 裡面的步驟
> 把 /home/jenkins/agent-space-rumi/project/memory-consolidate 專案範圍歸類進 /home/jenkins/agent-space-rumi/project/close-check-rumi
> 這樣專案項目比較少我注意力比較不會被分散

> 改成一張計畫表就好，不用每則一個 item

## Plan

### A. `/memory-consolidate` 簡化（`commands/memory-consolidate.md`）

1. 步驟 5：拿掉「每條 MEMORY 建一個 item、更新 STATE Item 索引、逐件搬 archive」，改成只輸出一張計畫表（每則一列，欄位維持現有：來源機器、name、類型、建議歸宿、動作、信心），寫進一個固定檔（例如 `project/close-check-rumi/memory/PLAN.md`），每次執行覆寫。衝突、缺快照、待你決定、預期異動數照舊附在表後。
2. 步驟 1.3：刪掉已不存在的 `feedback_agent_workspace_auto_commit_push.md` 引用，只寫「agent-space-rumi 有常態授權」。
3. 所有 `project/memory-consolidate/` 路徑改為併入後的新路徑（見 C）。

### B. 併入 `/close-check-rumi`（`commands/close-check-rumi.md`）

1. 新增一個步驟執行 `/memory-consolidate`，放在步驟 2（四 repo 三層同步）之前，讓快照 commit 在同一輪被同步；後面步驟順延，文內所有「步驟 N」引用一併改號。
2. 這個步驟只做不需要使用者回覆的部分：套用本機 `_pending-removal.txt` → 上傳本機快照 → 更新計畫表。`--apply`（寫入歸宿、刪 MEMORY）需要使用者確認計畫，不在收尾中執行；計畫表有待確認列時，依收尾步驟的待辦記錄規則落地一筆，提醒使用者另跑 `/memory-consolidate --apply`。
3. 開頭的步驟總述與步驟 7 回報的涵蓋範圍同步更新。

### C. 專案併入（`project/memory-consolidate/` → `project/close-check-rumi/`）

1. `README.md` 目標與範圍併入 close-check-rumi README：目標第 3 條「每一條 MEMORY 有一個 item 可追蹤」改為「每一條 MEMORY 的歸類決定都列在計畫表」；範圍加上 `/memory-consolidate` 指令維護、快照、計畫表、`backup/`。
2. 檔案搬到 `project/close-check-rumi/memory/`：`machines/`（尚無）、`backup/`、計畫表；`STATE.md` 的進度紀錄併入 close-check-rumi STATE；`USER-PROMPT.md` 內容附加到 close-check-rumi USER-PROMPT（註明來源專案）。
3. 本 item 改名為 close-check-rumi 命名規則（`items/close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4hex>-<slug>.md`）搬到 close-check-rumi，並在其 STATE 待辦表最上方列為【高優先】。
4. `project/memory-consolidate/` 整個移除。manifest 的 `memory-consolidate` command 項不變（command 路徑沒動）。
5. repo 內非 archive 檔案中指向 `project/memory-consolidate` 的引用全部改到新路徑；`archive/` 下的歷史紀錄不改。

### D. 執行

1. 在本機（10401-DT-010，C--ClaudeCode）跑一次 `/memory-consolidate`，上傳快照。
2. 其他三台下次跑 `/close-check-rumi` 時就會上傳快照；本機已刪的兩則若在其他機器也有，由計畫表的歸類（過期／刪除）處理，不另寫跨機刪除清單（使用者 2026-10-29：「這件事情很難驗證／就不寫了／等各機器跑到 close-check-rumi 應該就會處理到了」）。四台到齊後產出計畫表給使用者確認，再跑 `--apply`。

## Done criteria

1. `commands/memory-consolidate.md` 步驟 5 只產一張計畫表，不建 item；不再引用不存在的記憶檔。
2. `commands/close-check-rumi.md` 有執行 `/memory-consolidate`（套用刪除清單、上傳快照、更新計畫表）的步驟，位於四 repo 同步之前，全文步驟編號與引用一致。
3. `project/memory-consolidate/` 不存在；內容在 `project/close-check-rumi/` 下；repo 內非 archive 檔案沒有指向舊路徑的引用；close-check-rumi 的一致性檢查 exit 0。
4. 本機快照已在 `machines/` 下。
5. （跨機，本 run 範圍外，可在結案後由各機收尾自然完成）四台快照到齊、計畫表交使用者確認。
