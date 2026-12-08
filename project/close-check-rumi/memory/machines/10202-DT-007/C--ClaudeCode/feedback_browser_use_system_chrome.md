---
name: feedback-browser-use-system-chrome
description: 需要登入的網頁工作（QA wiki 等）用 web-browser-control 開系統安裝的 Chrome，不用 app Browser pane 或其他瀏覽器
metadata:
  node_type: memory
  type: feedback
  originSessionId: ed5310b0-d41b-47f2-b82e-6591fea5e514
  modified: 2026-12-02T03:17:04.747Z
---

需要開瀏覽器讓使用者登入再接手時，照 `[[web-browser-control]]`，用系統安裝的 Chrome（`C:\Program Files\Google\Chrome\Application\chrome.exe`）加 `--remote-debugging-port` 與獨立 user-data-dir（QA wiki 用過 `C:\tmp\wikichrome`，重用可保留登入）。

**Why:** 使用者 2026-12-02 原話：「用 /home/jenkins/agent-knowledge/tools/web-browser-control 開瀏覽器處理 / 然後我偏好用系統瀏覽器 Chrome 開啟」。

**How to apply:** 先 `curl 127.0.0.1:9222/json/version` 看是否已有開著的 Chrome 可沿用、再用 cdp.mjs 檢查登入狀態；沒有才新開。不要改用 app 的 Browser pane 或 claude-in-chrome。
