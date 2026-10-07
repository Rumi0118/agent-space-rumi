# todo：`check-state-items-consistency.ps1` 對 README.md 的 ORPHANED 判定需裁示

來源：2026-10-07 `/project-run` 收尾重跑一致性檢查時的觀察。

## 現象

腳本現行版本已排除 `README.md`（`-ine 'README.md'`），本專案實測是否仍有 `items/README.md`、`archive/README.md` 的 ORPHANED，需在輪到本 item 時重跑確認；若仍有，代表 deployed 副本與 repo 版本不一致。

## 為什麼 agent 不能直接處理

腳本屬 `project-run` 治理資產，修改要走 `/asset-set` + `/execute-division`；採哪種修法（腳本排除 README.md vs STATE.md 補索引列）是使用者的決定。

## 建議下一步

1. 重跑 `check-state-items-consistency.ps1 -ProjectPath <本專案>`，確認是否仍有 ORPHANED。
2. 有的話：比對 deployed 與 repo 兩份腳本，向使用者提出修法選項。
