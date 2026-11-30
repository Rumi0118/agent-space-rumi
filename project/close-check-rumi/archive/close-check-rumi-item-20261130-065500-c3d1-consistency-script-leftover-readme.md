# check-state-items-consistency.ps1 的 LEFTOVER 檢查誤報 items/README.md（腳本未排除 README）

## 現象

2026-11-30 /close-check-rumi 步驟 6 對本專案跑 `check-state-items-consistency.ps1 -FixOrphan`，其餘（ORPHANED／DANGLING）皆已處理，但仍輸出 `LEFTOVER: items/README.md` 並 exit 1。原因：`Get-LeftoverKey` 把 `README.md` 去掉副檔名後得到 key `README`（無前綴 dash 可去），`archive/README.md` 同 key，於是判定 items 內檔案已在 archive 有同名。兩個 README 都來自腳手架 commit `d4f517b`（內容不同：items 的是進行中說明、archive 的是封存說明），並非任何 item 的殘留。腳本全文沒有任何 README／底線檔的排除邏輯，與 command 文件「排除 `README.md` 與 `_` 開頭檔案」的描述不符。

```reverify
check: grep -c -i readme C:/Users/Synology/.claude/agent-framework/skills/project-run/script/check-state-items-consistency.ps1
still-true-if: contains 0
```

## 為什麼 agent 不能直接處理

- 腳本屬 agent-framework 的 `skills/project-run/`，本機 framework clone 目前非乾淨（SessionStart 報 DIRTY），且修改共用治理資產須走該專案流程，不在本次收尾範圍。
- 繞法（改名／刪除腳手架 README）會破壞所有專案共用的 `_template` 結構，屬價值判斷。

## 建議下一步

在 `check-state-items-consistency.ps1`（及 Python 對應版 `check_state_items_consistency.py`）的 LEFTOVER 掃描與 ORPHANED 掃描中，跳過 `README.md` 與 `_` 開頭檔案，補一個測項（items 與 archive 同有 README.md 時 exit 0），並由 project-run 的維護專案發布。
