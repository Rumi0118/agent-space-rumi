# RESUME — Todo Page 進度

## 現況（2026-10-28）

專案剛建立；已完成現況盤點並寫入 `agent/PROJECT.md`。**未修改任何線上檔案。**

## 關聯專案

天氣分頁的功能面（路線、時段、API）歸 [`../commute-weather/`](../commute-weather/INDEX.md)；wiki 筆記 `llm-wiki/inbox/session-20261020-0000-nas-todo-weather-tab.md` 記載「server 尚未重啟」，與本頁實測 404 一致（現在是否仍未重啟只有今天的探測能證明）。

## 需使用者確認／決定

- [ ] 線上天氣功能 404（磁碟上有路由、線上沒有）：要不要修？修法大概是重啟 process，但我不知道它怎麼被啟動，也沒有 NAS 的執行權限證據。
- [ ] `config.json` 的 API key 明文放在可被 SMB 讀取的 web 共用，要不要處理？

## 下一步（使用者決定後）

- [ ] 查清楚 `todo-app` 的啟動方式（需要 DSM 或 SSH 資訊）。
- [ ] 盤點 `web\index.html` 與 `_archived_20260820`。
