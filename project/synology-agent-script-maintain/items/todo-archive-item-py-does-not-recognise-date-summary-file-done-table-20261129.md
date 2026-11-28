# archive_item.py 認不得本專案的已完成表（日期 | 摘要 | 檔案）

來源：2026-11-29 /auto-project-run 結案 backend-v2130-other-deployment-copies-sync-20261007 時，`python archive_item.py <root> <slug> <basis>` 印 `done index: header not found`。

原因：`skills/project-run/script/archive_item.py` 的 `find_done_header_at` 只認 日期+項目+說明、項目+摘要+檔案、項目+檔案 三種欄位組合；本專案已完成表是 日期 | 摘要 | 檔案（沒有「項目」欄），所以找不到標題。

本次作法：以 git mv 搬資料夾到 archive/done-<slug>/，手動移 STATE.md 列並改標題計數，check-state-items-consistency 通過。

待處理：讓 archive_item.py 認得 日期+摘要+檔案 三欄表（或本專案表頭改成它認得的格式），屬 project-run 工具缺口。

## 執行指示

### 2026-11-29

在 project-run 的 archive_item.py 補上 日期+摘要+檔案 欄位組合的辨識與測試，跑 tests 全綠後結案。
