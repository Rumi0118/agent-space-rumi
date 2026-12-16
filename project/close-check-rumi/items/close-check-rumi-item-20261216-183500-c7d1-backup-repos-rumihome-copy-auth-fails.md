# backup-repos.ps1 的第二份副本（rumihome 共用）在這台機器因帳密不符而失敗

來源：/close-check-rumi 收尾（2026-12-16，機器 Synology 帳號）。歸屬：收尾流程本身（本專案）。

## 現象

```reverify
manual: 需連 \\rumihome.synology.me\download\claude-skills 並帶入該共用的有效認證才能驗證，白名單指令做不到
```

- 收尾步驟 2 跑 `backup-repos.ps1`：四個 repo 都成功打包覆蓋到 `\\10.17.173.1\File Storage - Rumi\temp`。
- 但 `agent-framework.tar.gz` 與 `agent-space-rumi.tar.gz` 另存到 `\\rumihome.synology.me\download\claude-skills` 兩次都失敗，錯誤是「使用者名稱或密碼不正確」。
- 另外，command 文字寫的腳本路徑是 `C:\Users\User\...`，這台機器的使用者目錄是 `C:\Users\Synology`，要改路徑才跑得動。

## 為什麼 agent 不能直接處理

那個共用需要有效帳密；帳密不能由 agent 寫進檔案或輸出，也沒有在這台機器的憑證庫裡。agent 只能回報，不能代為登入。

## 建議下一步

在這台機器對 `rumihome.synology.me` 建立一次連線認證（例如用 Windows 憑證管理員儲存），再重跑 `backup-repos.ps1`；或確認這台機器是否本來就不需要寫該共用，若是就把 command 的第二份副本條件寫成「該共用可達時才做」。
