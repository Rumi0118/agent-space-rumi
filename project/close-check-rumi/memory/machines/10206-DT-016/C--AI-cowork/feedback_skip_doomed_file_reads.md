---
name: feedback-skip-doomed-file-reads
description: 重構/遷移類任務規劃時，即將被刪除的檔案不預先讀進 context——除非其內容決定新結構
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a724366d-7744-47e2-8b0d-1d74b4c22501
  modified: 2026-08-09T05:51:30.306Z
---

# 重構/遷移時不讀將刪檔

進行檔案結構重構（例如 asset-set 4 檔規範遷移、SKILL 檔案分家、退役合併）時，Read 動作前先問：**「這個檔在重構完成後還存在嗎？」**

- 存在 → 值得讀（新結構的一部分或參考來源）
- 不存在（將刪 / 將被吸收 / 將被替換）→ **除非其內容決定新結構**，否則跳過。git history 是備份，不用預先把內容拉進 context

**Why**：2026-08-09 delegation-maintenance 用 asset-set 重構時，我讀了 README.md（109 行）與 CHANGELOG.md（93 行）——兩份都要刪、內容也已在 PURPOSE / SKILL 覆蓋。約 200 行浪費 context，且對決策零貢獻。

**How to apply**：
- 開工前列「保留 / 刪除 / 新建」三欄
- Read 動作限縮在「保留」欄的既有檔
- 「刪除」欄只有在其內容需要遷移到新檔時才讀（此時邊讀邊挪）
- 若不確定內容是否需要遷移，看 index/入口檔（例如 PURPOSE / SKILL）通常已涵蓋，無需深入

**反例**：如果「刪除」欄的內容尚未被涵蓋在「保留」欄任一檔，那該讀——不然遷移會遺失內容。判準是內容 vs. 涵蓋，不是「檔存在 vs. 檔會刪」。

相關：[[feedback-batch-edits]] 是「動手時」的效率鐵則；本條是「規劃時」的效率鐵則。
