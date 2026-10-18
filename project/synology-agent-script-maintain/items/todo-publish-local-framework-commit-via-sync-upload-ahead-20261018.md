---
source: close-check-rumi 收尾（Intent 2，2026-10-18 local-ai-delegate v0.7.0 發布）
original_date: 2026-10-18
status: todo
---

## 「把本機 agent-framework 的 commit 發布到 NAS」做成單一腳本動作

**現象**：2026-10-18 使用者要求「推送 agent-framework 到 NAS」。本機 clone 是唯讀鏡像，不能直接 push，只能走 backend `sync-upload-ahead`，而這條路每次都要手寫同一串固定步驟：

1. 用 `git show <commit>:<path>` 匯出每個檔案的 LF blob（clone 是 `core.autocrlf=true`，直接上傳工作區檔案會帶 CRLF）。
2. 組 `-FileMapFile`（`{local, remote}` JSON）與訊息檔。
3. 對每個已追蹤檔案先 `read` 一次建立 `.basehash`，否則 baseline guard 回「no baseline recorded」；讀完再把內容還原。
4. 不帶 `-Force` 上傳（`-Force` 會被 PreToolUse hook 擋下，需要使用者明確授權，不能拿來繞）。
5. 驗證 NAS HEAD 與檔案雜湊，再 `fetch` + `merge --ff-only` 對齊本機。

這次 7 個檔案前後重做了兩輪，共多花約十來次工具呼叫，並在 heredoc 內寫 `\n`／`\0` 被轉義弄壞腳本。

重驗方式：`ls ~/.claude/skills/synology-git-backend/` 與 `synology-agent-script` 的 action 清單中仍沒有「發布本機 commit」這類單一 action 即成立。

**為什麼 agent 不能直接處理**：要改 backend／synology-agent-script 屬治理資產（SKILL／script 版本變動），需走 `/asset-set`＋`/execute-division`，且要不要保留原 commit 序列（見 [[todo-upload-ahead-squash-messages-and-lone-cr-20261016]]）是使用者裁示。

**建議下一步**：
- 在 `synology-agent-script` 加一個 action，輸入「本機 repo、commit 範圍」，自動做上述 1-5，baseline 缺少時用 `read` 補（對應 [[todo-basehash-guard-no-baseline-helper-20260911]]），內容雜湊不符就停下回報；全程不使用 `-Force`。
- 與 [[todo-publish-changed-files-wrapper-and-allow-rule-sync-20261016]] 的 A 項合併設計，避免做出兩個相近的 action。
