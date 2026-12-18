# O5 執行記錄（2026-10-08 20:27，依凍結順序在 O2/O3 之前）

## 前置條件（預期 → 實際）
- 來源 png 存在、sha256 `daf70b81…6542`、2236991 bytes → 實際相同（mtime 2026-10-07 23:08:06.866）。
- 目的資料夾 `project/repeatable/game-automation/nikke/runtime/evidence/2026-10-07-backtitle-timeout/` 不存在 → 實際不存在（`mkdir -p` 後建立）。
- BackTitle item 編輯前複本 → scratchpad `fbcap/backtitle-item.before.md`，sha256 `4c643fd26f7a7a138262f93869ecbadb5ec4fc423893ad265fca96cb72f0b367`，56 行（`wc -l`），CR=0（LF）。

## 複製（cp，非搬移）
| 項目 | 來源（複製前） | 目的（複製後） | 來源（複製後） |
|---|---|---|---|
| bytes | 2236991 | 2236991 | 2236991 |
| sha256 | `daf70b819f1a14e1da3582e2ec367ab1d09822d55e3f927a164235c5a9766542` | 同左 | 同左 |
結論：目的檔與來源逐字相同；來源仍存在且未變。

## 看圖（Read 開啟 `230805_BackTitleBreak.png`，實際所見）
遠端桌面視窗標題「Chrome 遠端桌面 - ASUS-BX303U」；內為遊戲視窗「勝利女神：妮姬」；畫面標題「諮詢」（列表頁），分頁 ALL，右側篩選「追蹤妮姬」；灰色「諮詢次數 0/10」；3 欄多列妮姬卡片（前 3 列有 RANK＋COMPLETE／CASE CLOSED、20/20，其後有 8/20、0/20）；左下「返回」與首頁按鈕、右下「花絮鑑賞會」；工作列時鐘「下午 11:08／2026/10/7」；沒有彈窗、轉圈或錯誤對話框。與既有 item 的描述相符。

## 主 log 原文（`Nikke_2026-10-07_Log.txt` 第 227/228 行，`cat -A` 確認無 CR）
```
23:08:14_BackTitle_WhileForceBreak
23:08:06_ExitAPP_Start
```
已逐字貼入 MANIFEST。

## MANIFEST.md
`runtime/evidence/2026-10-07-backtitle-timeout/MANIFEST.md`，2990 bytes，sha256 `1b27f29884058934f3a363176919f6a37e58aedecff89446b2c5a780ab4f1bdd`。含：來源完整路徑、複製前後兩個 sha256 與大小、10-07 23:08 字樣、主 log 兩行原文、對應 item 檔名、畫面所見（不寫成因）。`grep -c '已修復\|已解決'` = 0。

## BackTitle item 追加 1 行指標
`items/todo-2026-10-06-backtitle-15min-timeout-after-infinitepass.md`（untracked，無 git diff 可用，改用複本 diff）：
```
56a57
> - 事證封存（2026-10-08）：10-07 23:08 的診斷截圖 `230805_BackTitleBreak.png` 已複製到 `../runtime/evidence/2026-10-07-backtitle-timeout/`（含 `MANIFEST.md`：來源、sha256、主 log 兩行原文、畫面所見）；原檔未動，資料夾僅在工作區、未 commit。
```
新增 1 行、刪除 0 行；編輯後 57 行、CR=0（LF，與原檔一致）；編輯後 sha256 `01fa8bae3fe63d7ac544a083c98d39bf0795b4fb11fc7f8eb0a71a1a60c308d2`。相對路徑核對：`items/` → `../runtime/evidence/2026-10-07-backtitle-timeout/` 正確；MANIFEST 內 `../../../items/…` 以 `ls` 實測可解析。

## 狀態
資料夾與 item 修改只在工作區、未 commit，待使用者決定。O5 = GREEN（verification 各項實測通過）。
