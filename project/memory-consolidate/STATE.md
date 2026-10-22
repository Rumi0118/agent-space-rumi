# STATE

## 目前進度

- 2026-10-22：`/memory-consolidate` 指令已建立並部署項目登記進 manifest。尚未收集任何機器的快照，尚無分類 item。

- 2026-10-22：原 `personal-memory` 專案併入本專案（`items/intent-4-default-archive-per-taxonomy.md` → `backup/`），`personal-memory` 目錄刪除。

## 待辦

- 一條 MEMORY 一個 item，檔名 `items/memory-consolidate-item-<YYYYMMDD>-<HHMMSS>-<4位hex>-<memory-name>.md`，由 `/memory-consolidate` 在計畫階段建立；每個 item 記來源機器、原文、建議歸宿、狀態（待決定／已歸位／保留／刪除）。
- 完成的 item 搬到 `archive/`。

### Item 索引

- （尚無）

## Blockers

- 其他三台電腦要先各跑一次 `/space-install` 取得指令，再跑 `/memory-consolidate --collect-only` 上傳快照。
