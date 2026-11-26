# check-state-items-consistency 的 LEFTOVER 把 items/README.md 與 archive/README.md 誤判為重複，exit 恆為 1

## 現象
對任何由 `_template` 建立、`items/` 與 `archive/` 各有一份 `README.md` 的專案（例如 close-check-rumi），`check-state-items-consistency.ps1 -ProjectPath <dir> -FixOrphan` 一律輸出 `LEFTOVER: items/README.md` 並 exit 1，即使沒有任何 ORPHANED／DANGLING。LEFTOVER 以去掉第一個破折號前綴的檔名為鍵，兩份 README 鍵同為 `README`。兩份 README 內容不同（說明 items 與 archive 各自用途），不是已封存的殘留。2026-11-27 close-check-rumi 步驟 6 因此無法取得 exit 0。

```reverify
check: grep -n -i readme C:/Users/rumilu/.claude/agent-framework/skills/project-run/script/check-state-items-consistency.ps1
still-true-if: exit-nonzero
```

## 為什麼 agent 不能直接處理
腳本屬 agent-framework 治理資產（project-run），修改需走該 skill 的維護流程與 tests；改兩份 scaffold README 的檔名則違反 asset-set 專案樣板。收尾 session 無權在這裡定案哪一邊改。

## 建議下一步
在 `Get-LeftoverKey` 的比對迴圈中略過 `README.md`（與 `_` 開頭檔案，和 ORPHANED 的排除一致），補一個 tests 案例（items 與 archive 各一份 README 時不得輸出 LEFTOVER），經 project-run 維護流程發布到 agent-framework。
