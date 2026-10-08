# close-check-rumi-item-20261008-150000-f2a6：【預防方向】item 在別的 session 已被解決卻仍留在 items/，造成重複請使用者裁示

## 現象

2026-10-08 這輪逐條核對 items/，78（跨 repo inbox）、84（slides ORPHANED/DANGLING）、90（claude-md-section 未發布）、b7c2（victim.zip）四筆，其問題都已被後續 session 或使用者動作解掉，但沒人回頭關閉 item，留在待裁示清單。

## 預防方向

- `/close-check-rumi` 在向使用者呈現待審條目之前，對每筆 pending item 先重驗其「現象」是否仍成立（檔案是否還在、檢查腳本是否 rc=0、commit 是否已發布），已不成立者自行 rename-then-archive，不列入審核清單。
- 寫 item 時在「現象」附上一行可機械重驗的指令或檢查對象（例如要跑的 check 腳本、要看的路徑），讓日後重驗不必重新理解脈絡。
- 這是對 close-check-rumi.md 治理檔的改動建議，需走 asset-set + execute-division，本 item 只記方向，未改檔。

## 結果

本輪已手動依此方法重驗並封存 78、84、90，b7c2 補註「victim.zip 已不存在」。
