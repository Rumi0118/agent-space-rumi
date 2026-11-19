# check-state-items-consistency 把 items/README.md 判成 LEFTOVER（基準線已紅）

## 背景

2026-11-19 `/project-run` 收尾（item sgb-sync-local-clone-and-record-note）跑 `check-state-items-consistency.ps1 -ProjectPath project/synology-agent-script-maintain`，唯一輸出 `LEFTOVER: items/README.md`（exit 1）。`items/README.md` 與 `archive/README.md` 同名，是資料夾說明檔而不是 item；檔案自 78ae3d3 就在，不是該 run 造成。

## 待辦

判斷是檢查腳本應排除 README.md（誤判），還是兩個 README 其中之一該改名；修好後該檢查對本專案 exit 0。
