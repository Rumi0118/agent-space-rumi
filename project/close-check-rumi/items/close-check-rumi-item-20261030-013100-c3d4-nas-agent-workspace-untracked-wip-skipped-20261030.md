# NAS agent-workspace 有他人未追蹤檔案，步驟 3 依規則跳過

## 現象

2026-10-30 /close-check-rumi 步驟 3：NAS 端 `/home/jenkins/agent-workspace` 有未追蹤內容：inbox 檔案、`home/` 目錄、`ci.pid` 類檔案。無法確認歸屬，視為其他 session 可能仍在寫，未 commit、未 push、未動。該 repo 本輪以「有他人 WIP，未完全同步」計。

```reverify
manual: 讀 NAS 端 git -C /home/jenkins/agent-workspace status --porcelain，看 inbox／home／ci.pid 是否仍未追蹤
```

## 為什麼 agent 不能直接處理

這些檔案歸屬不明（可能是併發 session 或 CI 程序產物），commit 會夾帶他人內容，`ci.pid` 更不該入版控。

## 建議下一步

確認各檔作者／用途：inbox 檔若是完整 wiki 素材就 commit；`ci.pid` 與 `home/` 加進 `.gitignore` 或清除；用 git log／mtime 佐證後處理。
