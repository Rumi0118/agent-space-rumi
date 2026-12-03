# todo-stray-jsonl-contract-review-nonconverge-20261204

## 背景

`todo-other-machines-run-test-layout-for-stray-jsonl-20261116` 的 Contract 審查連續 3 個循環（共 6 輪）第 2 題都是 no，腳本判 BLOCKED。標準 1、2、3、5 已被審查員接受，最後一輪只剩標準 4：沒給新 item 的檔名、`check_state_items_consistency.py` 的路徑與輸出檔名，也沒有判定 STATE.md 列存在的 label。

## 待處理

依該 item `## Handoff record` 的「建議下一步」重寫標準 4（固定新 item 檔名、寫死腳本路徑與輸出檔、加 `state-row` label），再重跑 Contract 審查，通過後回該 item 繼續 /project-run。
