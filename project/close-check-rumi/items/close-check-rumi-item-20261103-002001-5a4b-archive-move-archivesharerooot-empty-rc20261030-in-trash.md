# synology-agent-script archive-move 因本機 config `archiveShareRoot` 為空而失敗，`rc20261030` 改移到 .trash\20261103

## 現象

2026-11-03 執行 `/close-check-rumi` 步驟 1（Intent 4）：

- 本機 scratch 目錄 `C:\AI_cowork\tmp\rc20261030\`（28 MB、103 項）無法百分之百確認零價值，依收尾規則 3 改用 `synology-agent-script` 的 `archive-move` 處理。
- `archive-move` 失敗：`No archive destination: config 'archiveShareRoot' is empty and -DestShare was not given`。
- 依收尾規則 4，目錄已移到 `C:\ClaudeCode\tmp\.trash\20261103\rc20261030`，尚未封存、尚未刪除。

```reverify
check: test -d C:/ClaudeCode/tmp/.trash/20261103/rc20261030
still-true-if: exit0
```

## 為什麼 agent 不能直接處理

- `archiveShareRoot` 要填本機可寫的 NAS 網路分享路徑，屬機器專屬設定，agent 不知道這台電腦應該用哪個分享。
- `.trash` 內容是否可直接刪除，要等封存完成或使用者確認零價值。

## 建議下一步

1. 在本機 `synology-agent-script` 的 config 設定 `archiveShareRoot`（或日後呼叫時帶 `-DestShare`）。
2. 對 `C:\ClaudeCode\tmp\.trash\20261103\rc20261030` 重跑 `archive-move`，雜湊核對通過後本機自動清空。
3. 確認 `.trash\20261103` 已空後刪除該目錄，封存本 item。
