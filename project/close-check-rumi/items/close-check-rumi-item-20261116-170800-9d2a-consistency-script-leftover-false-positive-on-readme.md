# 2026-11-16 步驟 6：check-state-items-consistency.ps1 把 items/README.md 與 archive/README.md 誤判為 LEFTOVER，-FixOrphan 永遠 exit 1

## 現象

對 close-check-rumi 專案跑 `check-state-items-consistency.ps1 -ProjectPath <本專案> -FixOrphan`，其他檢查（ORPHANED 已補列、無 DANGLING）都過，但固定印 `LEFTOVER: items/README.md` 並 exit 1。原因：`Get-LeftoverKey` 把檔名去掉第一個 dash 段與 `.md` 當鍵，`README.md` 在 items/ 與 archive/ 各有一份（建專案時從 `_template` 複製，內容不同、都是說明檔），鍵相同被當成「已封存卻殘留在 items/」。ORPHANED 判斷明文排除 `README.md`，LEFTOVER 判斷沒有同樣的排除。此狀況自 2026-09-30 專案建立起就存在，因此「須 exit 0」的收尾條件在本專案永遠達不到。

```reverify
manual: 跑 check-state-items-consistency.ps1 -ProjectPath <本專案> （不加 -FixOrphan），看是否仍印 LEFTOVER: items/README.md
```

## 為什麼 agent 不能直接處理

腳本屬 agent-framework 的 project-run，是共用治理資產，改它要走該專案的 item／contract 流程與使用者既有授權；刪掉任一份 README.md 則違反 asset-set 專案形狀（`items/`、`archive/` 各有說明檔）。本輪收尾也不該為了讓 exit 變 0 去動其中任一方。

## 建議下一步

在 `Get-LeftoverKey` 迴圈處（`$itemNames` 篩選）排除 `README.md`（與 ORPHANED 判斷一致），並補一筆 tests/self 測試：items/ 與 archive/ 各有 README.md 時不印 LEFTOVER。修好後本 item 可由 reverify 轉 RESOLVED 封存。
