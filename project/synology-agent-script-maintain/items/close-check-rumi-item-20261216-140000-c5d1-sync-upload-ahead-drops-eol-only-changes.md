# git-sync-upload-ahead 不帶只改換行字元（CRLF/LF）的變更，需另走 backend write+publish

來源：/close-check-rumi 收尾（2026-12-16，Intent 2：不需要 LLM 介入的固定動作）

## 現象

agent-framework 本機 clone 為 `core.autocrlf=true`。2026-12-16 把 `skills/project-systematize/README.md` 還原成原本的 CRLF 後，本機 commit 與上游內容只差行尾字元。對該 repo 跑 `git-sync-upload-ahead`，輸出沒有把這個差異算進要上傳的檔案，上游維持舊的行尾，clone 對齊後仍是 `LOCAL_AHEAD` 的狀態。最後改用 backend `write`（帶 `-BaseCommit`）加 `publish -Paths` 才落地到上游。比對時必須用 `git -c core.autocrlf=false diff` 才看得到差異。

## 為什麼 agent 不能直接處理

要改 `git-sync-upload-ahead` 本體（它的差異判斷在 autocrlf 之下把只差行尾的檔案視為未變更），需照本專案流程跑測試與 gate，不在收尾範圍；這是每次都會發生的固定檢查，適合讓腳本做。

## 建議下一步

`git-sync-upload-ahead` 比對本機與上游時用 `core.autocrlf=false`（或直接比 blob hash），只差行尾的檔案也列入上傳；遇到不能判斷時印 `EOL-ONLY-DIFF: <path>` 警告，不要靜默略過。可與 `close-check-rumi-item-20261201-170500-4e1b`（反方向：CRLF 被上傳成整檔改動）一併處理。
