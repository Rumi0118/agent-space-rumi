# C:\ClaudeCode\bl（本機暫存目錄）被占用，無法搬進 .trash\20261204

來源：/close-check-rumi 收尾（機器 10202-DT-005，2026-12-04）。歸屬：本機暫存／`.trash` 待清理屬本專案（command 步驟 6 歸屬規則）。

## 現象

`C:\ClaudeCode\bl`（內含 `fw3`、`fw4`、`fw6` 等本 session 做 spec-check／initiative／simply-check 改動時的工作複本，約 58 個項目）要依收尾要求 4 搬到 `C:\ClaudeCode\tmp\.trash\20261204\` 時，`mv` 回「Device or resource busy」；收尾結束前重試兩次仍相同。內容已全部發布到 agent-framework（發布 commit `362f5cc`），本機複本無保留價值，但目錄被某個行程占用（疑為編輯器、檔案總管預覽或殘留的 git／python 行程）。

```reverify
check: ls -d C:/ClaudeCode/bl
still-true-if: exit0
```

## 為什麼 agent 不能直接處理

收尾 agent 無法確認哪個行程占用目錄，強行結束行程可能中斷使用者正在使用的其他視窗；規則 3 要求「無法確認零價值或刪除受阻」改走 `archive-move` 或 `.trash`，兩條路都因占用而失敗，需占用解除後才能執行。

## 建議下一步

下個 session 開頭先關閉占用的行程或視窗，再執行 `mv C:/ClaudeCode/bl C:/ClaudeCode/tmp/.trash/<當日>/bl`；仍被占用時，改用 `synology-agent-script` 的 `archive-move` action（壓縮→NAS→雜湊核對→清空本機）。完成後 `reverify.py` 會自動標為 RESOLVED 並封存。
