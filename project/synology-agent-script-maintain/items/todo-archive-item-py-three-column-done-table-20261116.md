# archive_item.py 不支援「日期｜摘要｜檔案」三欄索引表，結案時印 `done index: header not found`

## 背景

- 來源：`archive/done-permission-lifecycle-test-layout-stray-jsonl-at-skill-root-20261116` 結案（2026-11-16）。`skills/project-run/script/archive_item.py` 對本專案 STATE.md 的已完成表（表頭 `| 日期 | 摘要 | 檔案 |`，沒有「項目」欄）兩次都印 `done index: header not found`，且沒有改任何檔；那次改用該腳本的函式手動等效完成。
- 原因：`find_done_header` 只認有項目欄的表（日期＋項目＋說明、項目＋摘要＋檔案、或項目＋檔案兩欄），`append_done_row` 對沒有項目欄的表回 `no item column`。

## 待處理

- 讓 `archive_item.py` 能對「日期｜摘要｜檔案」表寫入已完成列（日期、摘要含日期與結案依據、檔案欄連結），並在 `tests/self` 加對應案例。
