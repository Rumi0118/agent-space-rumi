# synology-agent-script archive-move 因本機 config `archiveShareRoot` 為空而失敗，`rc20261030` 改移到 .trash\20261103

## 現象

2026-11-03 執行 `/close-check-rumi` 步驟 1（Intent 4）：

- 本機 scratch 目錄 `C:\AI_cowork\tmp\rc20261030\`（28 MB、103 項）無法百分之百確認零價值，依收尾規則 3 改用 `synology-agent-script` 的 `archive-move` 處理。
- `archive-move` 失敗：`No archive destination: config 'archiveShareRoot' is empty and -DestShare was not given`。
- 依收尾規則 4，目錄已移到 `C:\ClaudeCode\tmp\.trash\20261103\rc20261030`，尚未封存、尚未刪除。

```reverify
manual: local path not portable
```

- 2026-11-03 稍後複查：`.trash61103
c20261030` 與 `C:\AI_cowork	mp
c20261030` 都已不存在，不知是被封存或被刪除（archive 資料夾 `agent-space-rumi/archived` 與 config 都沒有對應紀錄），`archiveShareRoot` 設定缺口本身未解，故不自動封存本 item。

## 為什麼 agent 不能直接處理

- `archiveShareRoot` 要填本機可寫的 NAS 網路分享路徑，屬機器專屬設定，agent 不知道這台電腦應該用哪個分享。
- `.trash` 內容是否可直接刪除，要等封存完成或使用者確認零價值。

## 建議下一步

1. 在本機 `synology-agent-script` 的 config 設定 `archiveShareRoot`（或日後呼叫時帶 `-DestShare`）。
2. 對 `C:\ClaudeCode\tmp\.trash\20261103\rc20261030` 重跑 `archive-move`，雜湊核對通過後本機自動清空。
3. 確認 `.trash\20261103` 已空後刪除該目錄，封存本 item。

## 2026-12-01 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：synology-agent-script 的 config archiveShareRoot 是空值，archive-move 失敗，缺口未解（trash 目錄已消失）；次要歸屬 space-install（本機 config 部署）
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）

## 2026-12-15 補充（/close-check-rumi 收尾，主機 10206-DT-016）

同一缺口在另一台機器（使用者家目錄 `C:\Users\Synology`）再次發生：`%APPDATA%\synology-agent-script\config.json` 的 `archiveShareRoot` 為空字串（程式碼預設值不會覆蓋空字串，這是刻意保留的設定），`archive-move` 失敗。本輪改帶 `-DestShare "\\10.17.173.1\File Storage - Rumi\temp\session-archive"`，封存 `nano5540`、`spec_edit` 兩個本 session 暫存目錄成功（雜湊核對通過後本機已清空）。設定缺口本身仍未解，建議下一步照上方第 1 點填入 `archiveShareRoot`。
