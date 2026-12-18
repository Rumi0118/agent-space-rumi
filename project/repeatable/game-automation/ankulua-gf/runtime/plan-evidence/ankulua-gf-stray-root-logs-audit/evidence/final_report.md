# ankulua-gf-stray-root-logs-audit 最終回報（草稿，供 ban check）

- 核對範圍：ankulua-gf item `todo-stray-root-log-files.md` 的 10 個主張（checked＝10）；disposition：fix＝C2、C4、C5、C6、C7、C8，accept＝C1、C3、C9、C10，defer＝無，與 Contract J1'' 預先登記完全一致。
- 主要現值（2026-10-15 實測）：1432 B 檔為 33 行、CRLF，標籤合計＝行數；兩檔名與現行 `RebootV4.py:49` 的 `str(common.LogPath)+…` 直接串接寫法在字串運算上吻合；Lua 的 `LogPath` 定義行在 `Auto1.lua`／`Auto2.lua`／`Maintain.lua` 第 7 行，不在 `GeneralFunction.lua`；根目錄目前仍只有這兩個符合 `0AutoLog*` 的非目錄項。
- 1432 B 檔有一部分標籤在現行原始碼找不到（`wait_click_Fail`、`CapturePic Error` 作為標籤／訊息、`Started Dropbox.`、`Dropbox.exe terminated.`），已逐一列在 item 追加段。
- 沒有宣稱 2025-10-31 的寫入者，也沒有宣稱可刪除。2025-10-31 當時的版本與執行者未知；game repo 歷史從 2026-07-20 起。
- 未稽核範圍：只核了 `push-log.ps1`、`game-log-query.ps1`、`game-scheduler.ps1` 三支已知工具不讀根目錄，其他讀取者未稽核；J5 之外的 item（`todo-untracked-diagnostic-images.md`、`todo-wiki-ankulua-section-stale.md`）與同專案進行中的 GirlsFrontline 修改未碰。
- 需要使用者裁示：(1) 兩個殘留檔要刪除、移入 `0AutoLog\` 或維持原狀；(2) 是否補 ankulua-gf 的 `runtime/PROCESS_LOG.md` 與 `STATE.md` 一行（本次因另有 session 正在編輯而未寫）。
- 本次沒有刪除、搬移或修改任何 log 檔與原始碼；S1＝S2（10 個檔 sha256、大小、mtime 全部相同）。
- 契約修訂：實測日是 2026-10-15，Contract 原寫 2026-10-14，已以 `contract-amend:`（`6576566`）只改追加段標題與 J3 標示的日期。
