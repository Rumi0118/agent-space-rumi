---
kind: functional
---

# git-fix

- 把本機 agent 相關 git clone 的 `DIRTY` / 落後 / 分歧狀態修回 `OK`，做法一律走 agent-framework 的 `/framework-install` 流程，不另創流程。
- 修復後以重跑 `/framework-verify` 的結果為成功依據，不以修復步驟本身自行宣告成功。
- 他人 WIP 一律不碰：判定為其他 session 正在寫的檔案，不還原、不 stash、不 rebase，只記錄。
- 逐項拒絕（`REFUSED: UNREACHABLE` / `NEEDS_AUTH` 等）原樣回報輸出並繼續下一項，不停下來問。
- 修不好或需人工處理的事項寫進待辦 item，不只留在對話。
- 本地 clone 是唯讀鏡像：要發布的內容走 NAS 端 commit 再 push，不從本地 push。
