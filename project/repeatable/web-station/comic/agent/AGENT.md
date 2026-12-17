# AGENT — 新 session 進入點

1. 讀本頁 → `../runtime/RESUME.md` → `PROJECT.md`。
2. 非瑣碎工作依 root `CONTRACT.md` 開 `plans/<name>/`。

## 紅線

- **動 NAS 前一律先 dry-run**：任何改名／搬移／解壓／刪除，先產出「變更清單」讓使用者看過，再執行。
- **重複／落選內容不刪除，一律搬到 `\\192.168.14.14\OldData\00 Old Books\`（Comic 放 `comic\` 子夾）並寫 manifest**（使用者 2026-11-06 更正）。
- **不刪原檔**：ZIP 化或解壓後，原檔先移到 `_trash/`（同一磁碟），使用者確認後才清；永遠不要直接刪。
- **每批動作寫 manifest**（舊路徑→新路徑），可回滾。
- **先小量試跑**：先挑 1~2 部作品跑通，再擴大到 103 個資料夾。
- 命名一律**繁體中文台灣譯名**；譯名不確定時列入 `names-pending.md` 問使用者，不自行猜。
- 程式放 `work-script\comic\`，不放本目錄。本機 Python 是商店空殼不可用，工具用 **Node**；PS1 需 UTF-8 BOM。
- **需要使用者決定時用 AskUserQuestion（ASK）問**，不要把問題寫成文字條列（使用者 2026-10-27 指示）。
- **待辦一律記在本專案 `items/`，一件待辦一個檔 `todo-<名稱>.md`（完成改名 `done-`）；不用 root `TODO.md`**（使用者 2026-11-06 指示，TODO.md 已停用）。
- git 不准 `add -A`；只 add 當次改到的檔案。
- 漫畫網站抓取：只抓使用者收藏缺漏的部分、限速、尊重 robots／站方條款；站點由使用者指定。
- **補齊內容優先順序：① 繁體中文 ② 單行本；重複內容的留存優先順序也相同**；可用來源與抓法見 `PREFERENCES_AND_SOURCES.md`（補齊前先讀）。
