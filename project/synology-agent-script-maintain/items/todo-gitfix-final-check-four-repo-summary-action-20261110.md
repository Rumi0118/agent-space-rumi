# git-fix 完成前的四 repo 機械核對要一個 action 一次輸出

## 現象

/close-check-rumi 步驟 3～5 結束前，git-fix Completion 第 3 點要求對四個 repo 各自引用 `git status --porcelain`、`git rev-parse HEAD`、`nas-rev-sync`、`git-sync-branches`（branch_count／missing_count／mismatch_count）。2026-11-10 這一輪是手動逐 repo 呼叫 3～4 支指令（共約 16 次），輸出再人工比對 HEAD 是否相等。每輪收尾都重複同一組呼叫，不需要 LLM 判斷。

reverify:
manual: 無法機械重驗（需有人確認 synology-agent-script 是否已有彙總四 repo 的 action）

## 為什麼 agent 不能直接處理

新增 action 屬 synology-agent-script 腳本本體的改動（治理資產，走 /asset-set + /execute-division），收尾中不能直接改。

## 建議下一步

在 synology-agent-script 加 `git-fix-final-check` action：輸入四個 repo 名稱，逐 repo 輸出 local porcelain 行數、local／NAS／upstream 的 HEAD、dirty 數、`git-sync-branches` 的三個計數，任一不一致時 exit 1 並列出該 repo。

## 再次出現

- 2026-11-23（/git-fix 分支收斂 session）：最終核對又手動逐 repo 跑 porcelain／rev-parse／nas-rev-sync／git-sync-branches 共約 16 次；其中一次因同一 shell 設了 `MSYS_NO_PATHCONV=1`，`git -C /c/...` 全部失敗、需重跑，action 化可一併避開。
