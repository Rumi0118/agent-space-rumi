# backup-repos.ps1 把 agent-framework／agent-space-rumi 多存一份到 rumihome 時認證失敗

來源：/close-check-rumi 收尾（2026-12-15，機器 User 帳號）。歸屬：收尾流程本身（backup-repos.ps1），本專案。

## 現象

```reverify
manual: 重跑 backup-repos.ps1，看 `agent-framework copy -> \\rumihome.synology.me\download\claude-skills` 是否仍回「使用者名稱或密碼不正確」
```

- 2026-12-15 收尾步驟 2 的備份：四個 repo 的 tar.gz 都成功覆蓋到 `\\10.17.173.1\File Storage - Rumi\temp`（agent-framework 9,180,234、agent-knowledge 1,342,725,505、agent-space-rumi 49,196,213、agent-workspace 545,676,859 bytes）。
- `agent-framework.tar.gz` 與 `agent-space-rumi.tar.gz` 另存到 `\\rumihome.synology.me\download\claude-skills` 兩次都失敗：`使用者名稱或密碼不正確。`

## 為什麼 agent 不能直接處理

這是該網路分享的憑證問題，憑證不在 agent 可取得的範圍，agent 不能自行輸入或猜測帳密。

## 建議下一步

在本機重新登入／儲存 `rumihome.synology.me` 的網路分享憑證後，重跑 backup-repos.ps1 確認兩份 copy 都 OK，再封存本 item。
