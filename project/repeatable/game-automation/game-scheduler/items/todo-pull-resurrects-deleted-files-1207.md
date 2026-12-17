# 本機刪掉的 Game 檔案會被 NAS Pull 拉回（2026-12-07 ankulua-gf review 發現）

## 事實
- `game-scheduler.ps1:130` Pull：`robocopy $nasGame $localGame /E /XO`；`:145` Push：`robocopy $localGame $nasGame /E /XO`（沒有 PURGE）。
- 本機刪除不會傳到 R:，下一次 tick 的 Pull 又把檔案複製回本機。
- 實例：ankulua-gf 的 `TestRun.lua`／`TestRun_taken.lua` 12-07 刪除後復活，污染 GF 正式流程（ankulua-gf `items/todo-testrun-residue-resynced-stubs-production-1207.md`）。
- 影響範圍：任何「封存後刪除本機原檔」（game-fix 規則 8b）都可能復活。

## 目標
- 避免同樣問題再次發生（2026-12-07 使用者：「先把這個問題記錄成 item／目標是避免同樣問題再次發生」）。

## 待決（走 /game-fix 時）
- 讓刪除生效的做法（例如清理時兩邊一起刪、或同步排除測試檔）。
