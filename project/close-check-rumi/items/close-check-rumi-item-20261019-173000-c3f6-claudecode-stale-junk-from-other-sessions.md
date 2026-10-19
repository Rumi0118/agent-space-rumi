# C:\ClaudeCode 內有來源不明的殘留檔／怪名目錄（非本 session 產生）

## 現象
1. 2026-10-19 收尾清理時發現 `C:\ClaudeCode` 下有他人 session 留下的殘留，本 session 未動：`tmp-ts`、`prl-tw`、名為 `tmp-pr$(basename asset-maintain` 的目錄（shell 未展開變數造成）、`ak-readmes$d.md`、`ak-readmes$fname.md`、`C:ClaudeCodetmphash-*.txt`（反斜線被吃掉的路徑）、10 月 2–18 日間的多個舊暫存檔、`token-saving-架構狀況.md`。
2. 重驗方式：`ls -la /c/ClaudeCode | grep -E 'tmp-ts|prl-tw|ak-readmes|tmp-pr|hash-|token-saving'`；無輸出即現象不成立。

## 為什麼 agent 不能直接處理
無法確認是否仍被其他 session／排程依賴，也無法百分之百確認零價值；其中部分檔名含特殊字元，刪除指令易誤傷。依規定不確定者應用 archive-move，但這些不是本 session 產物，不宜代為處理歸屬。

## 建議下一步
- 逐項看內容，零價值者移到 `C:\ClaudeCode\tmp\.trash\<日期>\`，可能有價值者用 `synology-agent-script` 的 `archive-move`。
- 怪名檔案（含 `$`、缺反斜線）用 `ls -b` 確認實際名稱後再處理。
