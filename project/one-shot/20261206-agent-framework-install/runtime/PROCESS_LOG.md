# PROCESS_LOG（append-only）

## 2026-12-06 session 93c693
- 讀兩包壓縮檔（`tar --force-local`，因 `R:` 會被 tar 當成遠端主機）。
- 解壓到 scratchpad 檢查；唯讀 check 取得衝突狀態；探測 git.synology.inc／relay 皆不通。
- 建立本專案記錄（INDEX／AGENT／PROJECT／RESUME）。
- 尚未部署；等 simply-check 審查與使用者 Q1～Q3 裁決。
- simply-check 兩輪皆判 no，已刪無出處上限、把 Q-C 與 command 覆蓋改成自行決定、permission-lifecycle 獨立成題。
- 使用者答：連不到／6 skill 換框架版／permission-lifecycle 換框架版。
- 備份後解壓、設定 git、部署 42 項（deploy-run.ps1 逐項，Force 僅 7 個 CONFLICT 項）、重跑 check 通過。

## 2026-12-06 晚
- 誤部署 42 項→依使用者指示退回並刪除，逐項比對一致。
- 建立 agent/REPORT.md（回傳報告）；PROJECT.md B～D 改為指標；F 區改為走官方 /framework-install、/space-install。
- 待跑 simply-check。~/.claude 無變動。
