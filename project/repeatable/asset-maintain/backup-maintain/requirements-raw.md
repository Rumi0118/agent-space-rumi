# 原始需求（verbatim）

> 逐字保留使用者原話，不改寫、不摘要。新需求 append 在最下面。

---

## 2026-09-09 · 建立本專案

> 在
> C:\ClaudeCode\workflow-backup\project\repeatable\asset-maintain
> 裡面建一個專案
> 叫做 backup-maintain
> 把 NAS 的狀況記錄進去

（背景：同一 session 稍早處理「刪除 `sikulix-game-automation` 資料夾後又跑回來」的問題時，發現 workflow-backup 的雙遠端備份〔GitHub origin + NAS〕出現落差——一個 commit 因違反 `CONTRACT.md` I-1 規則被 NAS 的 pre-receive hook 擋下，導致 NAS 落後。使用者原本同意 force-push 修復，但發現另一個 session 已在上面疊了新 commit、風險升高後改口「你只處理你動到的檔案」，接著又因為修復步驟太複雜而選擇「今天先不管 NAS」。本專案就是把這個懸而未決的狀況記錄下來，避免之後忘記或需要重新調查一次。）
