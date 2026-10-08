# item 99：NAS 上殘留多個 `_sync-*` 分支

**優先權**：低

來源：2026-10-08 `/close-check-rumi` 步驟 2。

## 現象

`/home/jenkins/agent-workspace` 有 `_sync-csic-closeout`、`_sync-fcs-close`、`_sync-pers2`、`_sync-pers3`、`_sync-rdme`、`_sync-stalest`、`_sync-ttmove`、`_sync-wiki`；`/home/jenkins/agent-framework` 有 `_sync-covfix`。看起來是過去為了繞過「NAS 非 bare repo、無法直接 push master」而建立的暫時分支。

## 為什麼 agent 不能直接處理

不是本 session 建立，無法確認是否已合併或仍被其他工作參考；刪除前要逐一確認。

## 建議下一步

逐一用 `git branch --merged master` 確認已合併者，再 `git branch -d`；未合併者交由其建立者判斷。
