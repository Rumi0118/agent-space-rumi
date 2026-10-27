# 待辦：NAS 上 item 檔「scp 覆蓋 + pathspec commit」固定動作包成 wrapper action

## 現象

2026-10-08 `/project-run` 處理 `todo-cross-machine-audit-log-aggregation` 期間，同一個固定動作重複約 8 次：本機改 `item.md` → `scp` 覆蓋 NAS 上同路徑 → NAS 端 `git commit -m ... -- <item 資料夾>`（pathspec 限定，避免夾帶他人未提交檔案）→ `git log --oneline -1`。每次都是純機械步驟，不需要 LLM 判斷。

## 為什麼不能直接處理

這是新增 `synology-git-backend`／`synology-agent-script` 的 action（共享腳本資產），需使用者裁示是否值得做，並需遵守 wrapper 的 baseline 與 MSYS 路徑轉譯限制（見 MEMORY 既有觀察），不是本次收尾能順手做的事。

## 建議下一步

評估新增一個 `publish-item` 類 action：輸入本機檔、遠端路徑與 commit message，內部做 baseline 核對、覆蓋、pathspec commit，並回傳 commit hash；先查現有 `write` ＋ `publish` 是否已能涵蓋，不能再新增。
