# item 96：【預防方向】permission-lifecycle 資料目錄單一化並將 runtime 產物排除於版控

**優先權**：中

來源：2026-10-08 逐條處理 items/ 時的「先想怎麼讓問題不要出現」步驟，彙整 item 69、76、80、87、88、91、93 的共同根因。

## 現象

hook 目錄、repo skill 目錄、junction 三處各有一份資料／腳本，DATA_DIR 以 $PSScriptRoot 父目錄解析在 junction 下會指到 clone；watermark.json 這類 runtime 產物未被 .gitignore，造成 /space-verify 長期 DIRTY；Signal B 計數口徑（user-wide vs 聯集）不一致導致 pending-audit 每次誤報。

## 為什麼 agent 不能直接處理

修腳本與 hook 屬 governed asset，需 /asset-set；.gitignore 的 watermark.json 項目是低風險，本輪已處理。

## 建議下一步

預防方向：
1. 資料目錄固定為 `~/.claude/hooks/permission-lifecycle/`，腳本以環境變數或明確路徑解析，不依賴 $PSScriptRoot 父目錄。
2. runtime 產物（watermark.json、rule-log、pending-audit.json）一律列入 .gitignore。
3. 規則數計算抽成單一函式，update-watermark 與 SessionStart hook 共用。
4. 暫存目錄路徑的候選 rule 在 analyze 階段直接過濾。
