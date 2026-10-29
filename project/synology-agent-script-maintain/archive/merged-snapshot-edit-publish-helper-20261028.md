# 沒有本機 clone 的 repo：快照 → 改 → 依差異建 filemap → sync-upload-ahead 每次手做

## 現象

2026-10-28 一個 session 內對 agent-workspace（本機沒有 clone）重複了 7 次同一串固定動作：
1. ssh 到 NAS 跑 `git archive origin/master <路徑>`（或 tar）取快照，解到本機暫存目錄，另解一份 `orig/` 當比對基準；記下 `origin/master` 的 sha。
2. 在快照上修改。
3. 逐檔比對 `orig/` 與修改後目錄，產生 `{local, remote}` 的 filemap 與刪除清單。
4. 發布前再查一次 `git log <快照 sha>..origin/master -- <路徑>` 確認上游沒有新提交。
5. `synology-git-backend.ps1 -Action sync-upload-ahead -TempWorktree -FileMapFile ... -DeletePaths ... -BaseCommit <快照 sha>`；因快照沒有 `.basehash` 會先 `BASELINE_REFUSED`，確認第 4 步後加 `-Force`。
6. 讀最後一行 JSON 確認 `published`、`verified`，再 `-Action verify-published`。

全程不需要 LLM 判斷（判斷只在第 2 步的內容）。

```reverify
manual: needs a check that synology-agent-script or synology-git-backend gained a snapshot/publish action; no stable file to grep yet
```

## 為什麼 agent 不能直接處理

要新增 `synology-agent-script` 的 action（或 backend 的參數），屬治理資產，要走 /asset-set + /execute-division；「快照沒有 `.basehash` 時，用『快照 sha 之後上游沒動』代替 baseline」是否可接受，是 baseline-guard 的設計取捨，需使用者裁示。

## 建議下一步

- 新增一個 action，例如 `git-snapshot-get <repo> <路徑> <dest>`（記下 sha、建 `orig/`）與 `git-snapshot-publish <dest> -Message`（自動比對建 filemap／刪除清單、檢查上游自快照後沒動、帶 `-BaseCommit` 發布並驗證）。
- 決定第 5 步的 `-Force` 是否改由 action 內部以「上游自快照後未動」自動成立，並寫進 Synology-git-backend-SPEC。
- 關聯：wiki inbox `session-20261028-234527-auto-project-run-r8-r9-pitfalls.md`（agent-workspace `b3e1103f`）。

## 2026-10-29 /auto-project-run：併入

本項內容已併入 [todo-fresh-project-copy-fetch-and-baseline-reread-20261022](../items/todo-fresh-project-copy-fetch-and-baseline-reread-20261022.md)：沒有本機 clone 時「取快照→改→發布」的 helper（打包、orig diff、filemap、刪除清單）；其中 BASELINE_REFUSED→-Force 一步已由 v2.26.0 解決，不再需要。
