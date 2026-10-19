---
source: close-check-rumi Intent 2
original_date: 2026-10-19
status: todo
---

## 2026-10-19 新增待辦：`sync-upload-ahead` 發布每次都要手組 filemap／message／baseline

**現象**：
- 發布到 NAS 倉庫（尤其有他人 WIP 要用 `-TempWorktree`）時，每次都要：寫 `-FileMapFile`、寫 `-MessageFile`、對已存在檔案先做 baseline 讀取、路徑避開反斜線陷阱、發布後在 NAS 端補 `git merge --ff-only origin/master`。2026-10-19 單一 session 內做了多次，每次都是同一套步驟。
- 重驗方式：`ls ~/.claude/skills/synology-git-backend/script/` 看是否已有把「檔案清單＋訊息＋baseline＋發布後 ff」包成單一指令的腳本；沒有即現象成立。

**為什麼是固定動作（不需 LLM）**：輸入只有「檔案清單、訊息、目標 repo」，其餘步驟固定，成功與否可用 exit code 判斷。

**建議下一步**：
- 新增包裝腳本（例如 `publish-files.ps1 -Repo <name> -Files <list> -Message <text> [-TempWorktree]`），內建 baseline 讀取、正斜線正規化、發布後的 NAS 端 ff。
- 與 [[todo-upload-ahead-squash-messages-and-lone-cr-20261016]]、[[todo-upload-ahead-nas-toctou-and-uncommitted-wip-20261007]] 同一個腳本一起處理較合理。
