# `game-log-query.ps1` 抓不到 GirlsFrontline 的 log

**狀態**：待辦（open）——工具缺口，非遊戲腳本問題
**發現日期**：2026-10-02（/game-log-review ankulua 實跑）

## 事實（實跑驗證）

- `-Action summary -Project GirlsFrontline -Days 2` 與 `list-runs` 皆丟錯：`No log files found for project 'GirlsFrontline' across dates: 2026-10-02, 2026-10-01`。
- 實際檔案存在：`0AutoLog\GirlsFrontline_Oct_01.txt`（58,871 B）、`GirlsFrontline_Oct_02.txt`（86,556 B，19:30 仍在寫）。
- 格式差異（跟 SikuliX 系列）：檔名 `<Project>_<Mon>_<DD>.txt`（工具找 `<Project>_<yyyy-MM-dd>_Log.txt`）；行格式 `yyyy MMM dd HH:mm:ss <text>`（工具預期 `HH:MM:SS_<msg>`）；無 `<Project>_Start/End` 標記，改以 `Script Start====`／`Round finish` 分段；新事件仍在檔頭。`work-script/game-log-query/CHANGELOG.md` 已提過此檔名差異，工具本身**未支援**。
- 本次例行 review 因此改用手動 grep 分析（`/game-log-review` 規則：不可把「找不到 log」當成沒有異常）。

## 待使用者決定

- 要不要讓工具支援 GirlsFrontline 格式（檔名、行格式、以 `Round finish`／`ExitGame` 為單位的 summary）？走 `work-script/game-log-query/` 的維護流程，不在本專案直接改。

## 建議做法（2026-12-08）

本輪在 `work-script/game-log-query/` 依其維護流程讓工具讀得懂 GirlsFrontline 格式（上面「事實」列的檔名、行格式、`Round finish`／`ExitGame` 分段），用現有 log 實跑 `summary` 看到結果才算完成。

- 2026-12-08 simply-1 no：「其他專案的查詢結果前後一致」無出處 → 同日已刪除。

- 2026-12-08 使用者裁示（AskUserQuestion）：「本輪讓它支援 (建議)」。

## 完成（2026-12-08 /game-fix）
- `work-script/game-log-query/game-log-query.ps1` v1.3 支援 GirlsFrontline 格式（README、CHANGELOG 已更新）。
- 實跑 12-07 log：summary＝9 次開始／7 次正常結束；list-runs、show-run、hotspots 有結果；Nikke summary 照常。
