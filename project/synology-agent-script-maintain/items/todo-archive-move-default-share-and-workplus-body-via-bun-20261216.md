# archive-move 在這台機器沒有預設目的地；WorkPlus 多行留言要繞過 .cmd 殼，兩件都是固定動作可固化

來源：/close-check-rumi 收尾（2026-12-16，NANO-6307 驗證 session，機器 Synology 帳號）。歸屬：synology-agent-script 的 action 缺口，本專案。

## 現象

- `synology-agent-script archive-move -LocalPath <資料夾>` 直接報 `No archive destination: config 'archiveShareRoot' is empty and -DestShare was not given`。收尾因此要先手動試共用（`\\10.17.173.1\File Storage - Rumi\temp`、`\\snoopy...\homes\...\ScreenShot\Archived`），其中一個在 Git Bash 雙引號下反斜線被吃掉（`\\snoopy` 變 `\snoopy`），必須用單引號才通。
- WorkPlus 多行留言：`synoagentcli` 的 `.cmd` 殼會把多行 `--body` 截成第一行還回報成功，附件也不會帶上。實際做法是用 Python subprocess 直接呼叫 `bun.exe cli.js ...`，再用 `comments update` 搭配 `addAttachments`（`comments add` 則是 `--attachment-ids`）補全。這些每次寫 WorkPlus 留言都要重新摸索。

```reverify
manual: 需讀 synology-agent-script 的 action 清單與 config 預設值才能確認是否已補
```

## 為什麼 agent 不能直接處理

新增或調整 script action、改 config 預設屬於 synology-agent-script 的版本變更，要走本專案的 SPEC／測試流程；收尾規則也明定「加入待辦」與「動手解決」是兩件事，後者要使用者另外裁示。

## 建議下一步

1. `archive-move` 在 `archiveShareRoot` 為空時自動找一個可達的預設分享，或在安裝時由 bootstrap 寫入預設值。
2. 新增一個 WorkPlus 留言 action：吃本文檔案與附件清單，內部直接走 bun，寫完自動讀回核對本文行數與附件數。
