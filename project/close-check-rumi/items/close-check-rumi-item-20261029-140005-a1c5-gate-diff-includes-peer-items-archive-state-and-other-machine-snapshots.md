# gate 的 diff 清單混入他人 item、archive、STATE 與他機快照（非產品）

## 現象

`diff-paths` 對起始 commit 的清單含 peer session 的 item、archive 項目、STATE 檔與另一台機器的 MEMORY 快照，審查者需自行區分哪些屬本 run 產品。

來源：2026-10-29 run memory-consolidate-and-merge-project（7c3e）gate-qa 第 5 輪 note。

```reverify
manual: needs human judgment
```

## 建議下一步

評估讓 gate 題目或工具支援以 Contract 範圍路徑過濾。
