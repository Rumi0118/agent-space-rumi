# `check-state-items-consistency.ps1 -FixOrphan` 無法處理 close-check-rumi `STATE.md` 的待辦索引表（標題列沒有連結欄），收尾時只能手動補列

## 現象

2026-10-29 `/close-check-rumi` 步驟 6：對 `project/close-check-rumi` 執行 `check-state-items-consistency.ps1 -ProjectPath <專案> -FixOrphan`，兩個新 item 為 ORPHANED，腳本回：

`ERROR: -FixOrphan found no link column in the header of the table for items/close-check-rumi-item-20261029-223500-…md; STATE.md is unchanged`

原因：腳本會挑「已經有 `](items/` 列」的那張表，再用標題列判斷各欄種類（`Get-ColumnKind`），要求其中有 `link` 欄。close-check-rumi 的 `STATE.md` 待辦索引表標題是 `| 項目 | 狀態 |`，「項目」被歸為 `summary`、「狀態」歸為 `status`，沒有 `link` 欄（連結是寫在「項目」格的 Markdown 連結裡）。同一份腳本對 `synology-agent-script-maintain` 的表就能成功補列（同輪 `FIXED: items/todo-deploy-item-check-all-manifest-items-20261029.md`）。這個行為來自本輪 pull 進來的 agent-framework 版本（`skills/project-run/tests/self/self-test-check-state-items-consistency-fixorphan-columns.ps1` 為新增的自測）。

收尾時因此改為手動在該表最後一列後面照既有格式補兩列（`| [標題](items/….md) | pending |`），補完後不帶 `-FixOrphan` 的一致性檢查 exit 0。

```reverify
manual: 把 close-check-rumi 的 STATE.md 待辦索引表標題加上連結欄、或讓 FixOrphan 接受「項目格內含 Markdown 連結」的表之後，再用一個臨時 ORPHANED 檔案跑 -FixOrphan，看是否 FIXED；這需要寫入檔案，不在 reverify 白名單內。
```

## 為什麼 agent 不能直接處理

- 修法有兩條：改 `check-state-items-consistency.ps1` 的欄位判斷（agent-framework 的 `project-run` 治理資產），或改 close-check-rumi `STATE.md` 的表頭格式（會動到全部既有列與其他 session 正在讀寫的索引）；兩者都超出收尾流程的範圍，且 STATE.md 同時有 peer session 在寫。
- 手動補列雖然讓一致性檢查通過，但 `/close-check-rumi` 步驟 6 寫的是「索引列由腳本新增，不手動編輯」，所以這次屬於規則內不得不的例外，需要使用者決定要不要把它變成正式做法。

## 建議下一步

1. 優先改腳本：在 `Get-ColumnKind` 之外加一條「`summary` 欄的儲存格已含 `[...](items/...)` 就視為連結欄」的判斷，並補一個自測，使 `| 項目 | 狀態 |` 這種表也能 `-FixOrphan`。
2. 修好後移除本項，並確認 close-check-rumi 的待辦索引表再次 ORPHANED 時能自動補列。
