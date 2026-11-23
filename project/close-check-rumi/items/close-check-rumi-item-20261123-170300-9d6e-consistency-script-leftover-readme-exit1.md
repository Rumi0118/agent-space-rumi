# 工具缺口：check-state-items-consistency.ps1 把 items/README.md 判為 LEFTOVER 而 exit 1

## 現象

2026-11-23 /close-check-rumi 步驟 6：對 close-check-rumi 專案跑 `check-state-items-consistency.ps1`（含 `-FixOrphan`）只輸出 `LEFTOVER: items/README.md`，無 ORPHANED／DANGLING，但 exit 1，導致「exit 0」的完成條件無法達成。`items/README.md` 是專案建立時的樣板檔（commit d4f517b），與 `archive/README.md` 同名，腳本把「同名項目已在 archive/」判為 LEFTOVER，卻未依 SKILL 所述排除 `README.md`。此為本輪之前就存在的狀態，非本輪造成。

```reverify
manual: 執行 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <close-check-rumi 專案目錄>`，輸出不再含 `LEFTOVER: items/README.md` 且 exit 0 時現象不成立（powershell 不在 reverify 白名單，無法機械重驗）。
```

## 為什麼 agent 不能直接處理

要嘛改共用腳本（project-run 的 LEFTOVER 判斷需排除 README.md 與 `_` 開頭檔），要嘛刪／搬樣板 README；前者是共用 framework 變更需另走 Contract／gate，後者會改動專案樣板，收尾流程不得順手動。

## 建議下一步

修腳本：LEFTOVER 判斷同樣排除 `README.md` 與 `_` 開頭檔，補自測；之後重跑一致性腳本確認 exit 0。
