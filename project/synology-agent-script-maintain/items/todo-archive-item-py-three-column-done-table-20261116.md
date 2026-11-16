# archive_item.py 不支援「日期｜摘要｜檔案」三欄索引表，結案時印 `done index: header not found`

## 背景

- 來源：`archive/done-permission-lifecycle-test-layout-stray-jsonl-at-skill-root-20261116` 結案（2026-11-16）。`skills/project-run/script/archive_item.py` 對本專案 STATE.md 的已完成表（表頭 `| 日期 | 摘要 | 檔案 |`，沒有「項目」欄）兩次都印 `done index: header not found`，且沒有改任何檔；那次改用該腳本的函式手動等效完成。
- 原因：`find_done_header` 只認有項目欄的表（日期＋項目＋說明、項目＋摘要＋檔案、或項目＋檔案兩欄），`append_done_row` 對沒有項目欄的表回 `no item column`。

## 待處理

- 讓 `archive_item.py` 能對「日期｜摘要｜檔案」表寫入已完成列（日期、摘要含日期與結案依據、檔案欄連結），並在 `tests/self` 加對應案例。

## 追加（2026-11-16，/auto-project-run review-3，execute-item-tdd-maintain 觀察到的同類症狀）

同一個 `find_done_header` 的另一種表頭也認不得，而且不是報錯而是**寫錯表**：execute-item-tdd-maintain 的 `STATE.md` 已完成表表頭是 `| 項目 | 結案依據 | 檔案 |`（有項目欄、結案依據欄，但沒有日期欄也沒有摘要欄），不符合 five／three／two 任一形狀；待辦表 `| 項目 | 摘要 | 檔案 |` 符合 three，於是 `archive_item.py` 把已完成列寫進**待辦索引表**。該專案 2026-11-12～11-16 累積了 21 列 done／merged 列錯放在待辦索引表（本輪手動移回已完成表），本輪封存 `merged-baseline-red-project-run-selftest-no-personal-command-20261113` 時又重現一次。

要處理的機制：已完成表的辨識要涵蓋「項目＋結案依據＋檔案」與本 item 原本的「日期＋摘要＋檔案」，且找不到已完成表時應報錯不寫，不可退回到待辦表（待辦表的形狀與已完成表相同時，以表格所在的標題段「已完成」區分）。`tests/self` 加這兩種表頭的案例。

## 再次重現（2026-11-16，execute-item-tdd-maintain review-7）

- 封存 todo-selftest-runner-outside-repo-string-literals-redflags-20261116 時同樣把 merged 列寫進待辦表，已手動移到已完成表。
