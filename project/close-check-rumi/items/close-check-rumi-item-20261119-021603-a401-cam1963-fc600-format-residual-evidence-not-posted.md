# CAM-1963（FC600 16G 卡格式化後用量殘留）的跨輪 log 證據尚未補到 Jira

## 現象

2026-11-18 的 session 判讀 FC600 插 16G 卡時 `test_0023_sdcard_format` FAIL 的原因：格式化有執行，內容也有清掉，但清完後 used_size 停在 171904 或 172032，降不到 4096。

- 證據來源：DS725+ `/home/jenkins/SynoCam/CIENVS/logs/synocam-web-ui-autotest/basic_*/artifacts/FC600_*/basic.log`，涵蓋 2026-09-30 到 11-09，約 40 輪。
- 前一輪結束時用量升高（basic_20261021-1007 為 222336；basic_20261028-1039 為 242176），下一輪格式化後都會拉回 172032。
- 詳見 wiki inbox `00-SNQ-wiki/inbox/session-20261118-fc600-16g-format-and-checklist-priority.md`（agent-workspace e67b6c0）。

CAM-1963 截至 2026-11-18 仍是 To do，RD 沒有回覆，這份證據也還沒貼到 ticket。171904 這部分殘留的實際內容還沒確認，log 裡沒有檔案清單。

```reverify
manual: 開 Jira CAM-1963，確認是否已有「跨輪 used_size 回到 171904/172032 基準值」的留言或附件；已有、或 ticket 已 Done 即現象不成立
```

## 為什麼 agent 不能直接處理

在 Jira 留言屬於對外發布，要由使用者決定措辭與時機。確認殘留內容要直接檢查 FC600 卡上的檔案，必須連到受測機操作。如果背景測試 session 正在跑，另開連線會打斷測試。

## 建議下一步

1. 把 wiki inbox 筆記的「結論」段（兩組跨輪數字與 log 路徑）整理成留言，貼到 CAM-1963。
2. 等 FC600 沒有測試在跑時，格式化後列出 SD 卡根目錄內容，確認 171904 是 FS metadata 或系統目錄，再補進 ticket。
