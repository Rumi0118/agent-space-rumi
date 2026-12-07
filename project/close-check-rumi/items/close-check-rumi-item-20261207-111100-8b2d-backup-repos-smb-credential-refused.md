# backup-repos.ps1 複製到 \rumihome.synology.me\download\claude-skills 被拒（帳號或密碼錯誤）

來源：/close-check-rumi 收尾（機器 10202-DT-005，2026-12-07）。歸屬：`backup-repos.ps1` 屬 close-check-rumi-scan，即本專案。

## 現象

步驟 3 同步完成後跑 `backup-repos.ps1`，exit 1：四個 repo 的 `<repo>.tar.gz` 覆蓋到 `\10.17.173.1\File Storage - Rumi\temp` 成功，但 `agent-framework.tar.gz` 與 `agent-space-rumi.tar.gz` 另存到 `\rumihome.synology.me\download\claude-skills` 時兩個檔都被拒絕，訊息為使用者名稱或密碼錯誤。

```reverify
manual: needs credential (SMB share needs an authenticated session; no read-only local check)
```

## 為什麼 agent 不能直接處理

這是 SMB 連線的憑證問題，憑證由使用者持有，agent 不能猜測、也不應寫入檔案；NAS 上沒有可替代的合規路徑。

## 建議下一步

使用者在本機重新登入該分享（例如在檔案總管輸入一次憑證並勾選記住，或更新 Windows 認證管理員中 `rumihome.synology.me` 的項目）後，重跑 `backup-repos.ps1 < /dev/null`；成功即可封存本項。
