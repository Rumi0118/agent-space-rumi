---
status: todo
original_date: 2026-10-22
source: /auto-project-run 2026-10-22 第 7 輪（盤點 STATE.md 時發現）
---

# STATE.md 有 15 筆待辦列落在「## 範疇」節之後的表外區塊，`-FixOrphan` 會繼續往那裡加

## 觀察到的現象

- 2026-10-22（NAS `f33e284`）本專案 `STATE.md` 檔尾、`## 範疇` 節文字之後，有 15 列 `| [標題](items/<檔>) | pending |` 兩欄格式的列，不在 `## 待辦索引表` 裡（該表是「日期／摘要／檔案」三欄）。15 列連到的 item 檔都存在。
- 最早一批是 2026-10-08 起各 session 補登的索引列；最新一列 `todo-fixorphan-flat-history-collides-with-section12-20261022` 是 `386ee9a` 由 `check-state-items-consistency.ps1 -FixOrphan` 加的。
- 原因：`-FixOrphan`（agent-framework `skills/project-run/script/check-state-items-consistency.ps1` 第 66–103 行）把新列插在「整份檔案最後一個含 `](items/` 的表格列」之後；本專案最後一個這種列就在檔尾區塊，所以新列一直加到表外，區塊自我延續。
- 結果：`## 待辦索引表（43 項）` 的計數與實際不符（表內 49 列，另有 15 列在表外）；只讀待辦表盤點的流程（/auto-project-run、人工檢視）會漏看這 15 項。`check-state-items-consistency.ps1` 只看連結是否存在，所以 exit 0，抓不到。

## 機制缺口

- STATE.md 沒有「待辦列只能在待辦索引表內」的機械檢查；consistency 腳本只比對連結。
- `-FixOrphan` 用「最後一個 item 列」決定插入位置，不認表頭，也不照目標表的欄位格式。這個 2026-10-22 剛結案的機制（[[todo-item-created-without-state-row-20261021]]，現在是 `archive/done-item-created-without-state-row-20261021/`）因此會把每筆新補的列都放到表外。

## 讓問題不再出現的方向（待 Plan 決定）

- `-FixOrphan` 改成插進「待辦索引表」（依表頭辨識，例如 `## 待辦索引表` 節內最後一列），並照該表欄位格式產生列；找不到表頭時報錯，不要猜位置。修改位置在 agent-framework 的 project-run 腳本，需走該 repo 的發布規則。
- consistency 檢查加一項：連到 `items/` 的列出現在待辦索引表之外時回報（例如 `MISPLACED:`）。
- 本專案一次性收斂：把檔尾 15 列搬進待辦索引表（補日期／摘要欄），更新表頭計數。
- 與 [[todo-archive-item-helper-header-mismatch-20261021]] 同屬「helper 不認本專案 STATE.md 表頭」，可一起訂 STATE.md 表格的標準格式。

## 追加（2026-10-22，/auto-project-run 第 8 輪）

- 立項後立即復發：`e3ff27c`（close-check-rumi Intent 2）新增 `todo-execute-division-context-helper-20261022`，它的索引列 `| [todo-execute-division-context-helper-20261022](…) | pending |` 又落在檔尾表外區塊；同一 commit 封存 `todo-local-queue-no-output-fetch-20261021` 時移除了一筆表外列，所以表外仍是 15 列。
