# git-sync-upload-ahead 上傳時去掉 CR，含 CRLF 的檔案被整檔改寫

來源：2026-10-28 /project-run（token-saving `todo-local-queue-failure-pattern-feedback`）在 agent-framework 發布 `skills/token-saving-check/USER-PROMPT.md` 與 `commands/token-saving-check.md` 時發現。

現象：`synology-agent-script` 的 `git-sync-upload-ahead -TempWorktree` 發布的檔案，如果本機版本含 CRLF，上游收到的是全 LF。實例：`USER-PROMPT.md` 原本在上游是混合行尾（81 個 CRLF、124 個 LF），只附加 15 行，但發布後的 commit 顯示 `177 +++---`、84 行被刪再加（文字相同、只有行尾變）；`commands/token-saving-check.md` 原本 13 行都是 CRLF，改一行後整檔 13 行被改成 LF。影響：asset-set 規定 `USER-PROMPT.md` 只附加不重寫，這個發布路徑會讓每次附加都變成整檔改寫，/gate-qa qa-18、qa-19 因此被判 no。對照：同一批檔案改用 backend `push-files`（位元組原樣上傳）發布後，對 baseline 的 diff 是 15 行新增、1 行改動，行尾保留。

為什麼 agent 不能直接處理：這是 `synology-agent-script`（`git-sync-upload-ahead`，上傳前去 CR 這件事可能是刻意的，因為 worker-ctl 的 deploy 也「CRs stripped」）的行為，要不要保留位元組是該工具的設計取捨，改它屬於該專案的治理流程，不是本次 session 的範圍。

建議下一步：由本專案決定二選一：(1) `git-sync-upload-ahead` 只對「上游 blob 本來就是 LF」的檔案去 CR，其餘位元組原樣上傳；(2) 在 SKILL 的 `git-sync-upload-ahead` 說明明寫「會去 CR，含 CRLF 的檔案請改用 backend push-files」，讓呼叫端不會踩到。無論選哪個，補一支離線測試：本機 CRLF 檔上傳後上游 blob 位元組與預期相同（或文件寫明不相同）。

```reverify
manual: 發布路徑是否仍去 CR，需用含 CRLF 的檔案實際跑一次 git-sync-upload-ahead 才能判斷，無法機械重驗
```

## 2026-10-28 /auto-project-run：併入

本項內容已併入 [todo-sync-upload-ahead-eol-20261019](../items/todo-sync-upload-ahead-eol-20261019.md)：git-sync-upload-ahead 上傳前去掉 CR，CRLF 檔整檔改寫。
