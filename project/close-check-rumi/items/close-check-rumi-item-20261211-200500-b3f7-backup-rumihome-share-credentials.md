# backup-repos.ps1 複製到 \rumihome.synology.me\download\claude-skills 因帳密錯誤失敗

來源：/close-check-rumi 收尾（機器 10401-DT-010，2026-12-11）。歸屬：備份腳本 `backup-repos.ps1` 屬收尾流程本身，本專案。

## 現象

步驟 3 同步完成後執行 `backup-repos.ps1`：四個 repo 打包到 `\10.17.173.1\File Storage - Rumi\temp` 全部 OK，但 `agent-framework.tar.gz` 與 `agent-space-rumi.tar.gz` 另存到 `\rumihome.synology.me\download\claude-skills` 兩次都失敗，錯誤為「使用者名稱或密碼不正確」，腳本因此 exit 1。本機 `cmdkey /list` 沒有任何 rumihome 或 10.17.173 的已存憑證，腳本本身也不帶帳密，是以目前 Windows 登入身分連線。

```reverify
manual: 需在本機實際連線 \rumihome.synology.me\download\claude-skills 才能判斷，結果取決於當下網路與憑證，無單一機械檢查
```

## 為什麼 agent 不能直接處理

缺的是 rumihome 這個分享的帳密。帳密只有使用者持有，agent 不可猜測、也不可把密碼寫進腳本或 command 文字；用 `cmdkey` 存憑證同樣需要使用者提供帳密。

## 建議下一步

使用者在本機執行一次 `cmdkey /add:rumihome.synology.me /user:<帳號> /pass:<密碼>`（或用檔案總管連上該分享並勾選記住憑證）後，重跑 `backup-repos.ps1`，兩個 rumihome 複本顯示 OK 即結案；結案後把本 item 封存。若該分享已停用，則改由使用者裁示是否把 `backup-repos.ps1` 的 `$dest2` 複本一段移除。

## 2026-12-15 補充（/close-check-rumi 收尾，機器 Synology 帳號）

同一問題再現：`backup-repos.ps1` 四個 repo 打包到 `\\10.17.173.1\File Storage - Rumi\temp` 全部 OK，`agent-framework.tar.gz` 與 `agent-space-rumi.tar.gz` 複製到 `\\rumihome.synology.me\download\claude-skills` 仍回「使用者名稱或密碼不正確」。這次是另一台機器（Synology 帳號），表示憑證缺口不限單一機器。處理方式不變，見上方「建議下一步」。
