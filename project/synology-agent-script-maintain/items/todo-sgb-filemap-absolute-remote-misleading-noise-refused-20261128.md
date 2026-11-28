---
狀態: 待辦
日期: 2026-11-28
---

# sync-upload-ahead -TempWorktree 的 FileMap `remote` 給絕對路徑時，回出誤導的 NOISE_REFUSED

## 現象

2026-11-28 /auto-project-run 重新套用 agent-workspace-maintain review（上游 `d4eec0282`）時，`synology-git-backend.ps1 sync-upload-ahead -TempWorktree -BaseCommit <sha> -FileMapFile <json>` 的 FileMap `remote` 欄位寫成 NAS 絕對路徑（`/home/jenkins/agent-workspace/asset-maintain/...`）。腳本沒有拒絕，而是把檔案放到 `<temp worktree>/home/jenkins/agent-workspace/...`，再以 NOISE_REFUSED 結束；訊息看起來像有雜訊檔案，沒有指出是路徑格式錯誤。改成 repo-relative 路徑（`asset-maintain/...`）後一次 COMPLETED。

## 要的結果

- FileMap `remote` 是絕對路徑時：以明確的錯誤拒絕（例如 `FILEMAP_REMOTE_NOT_RELATIVE: <path>`），不寫入 temp worktree；或在路徑以 repo 根目錄開頭時正規化成 repo-relative。二擇一依 `Synology-git-backend-SPEC.md` 決定。
- 補 self test：絕對路徑輸入不得產生 NOISE_REFUSED，也不得在 worktree 下建出 `home/` 目錄。

## 驗收

- 以絕對路徑 `remote` 的 FileMap 跑 `sync-upload-ahead -TempWorktree`，輸出上述明確錯誤（或正規化後成功），不是 NOISE_REFUSED。
