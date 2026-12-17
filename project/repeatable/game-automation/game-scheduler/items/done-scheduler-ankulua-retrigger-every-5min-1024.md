# 排程器 10-24 07:16 起每 5 分鐘觸發 Ankulua（每次約 11 秒）

## 2026-10-24 建立（review 10-24 01:42 → 10:56）

**事實**
- `game-scheduler_2026-10-24_Log` 的 `Triggered Ankulua`：04:01:42、04:06:43，之後 07:16:42 起每個 tick（5 分鐘）一次，到 10:51:42 仍持續；每次下一個 tick 都有 `Ankulua finished`。10-23 全天只有 6 次 `Triggered Ankulua`。
- `Ankulua_2026-10-24_Log`：`Script start`／`Script done` 成對，間隔約 11–12 秒（00:35:05、04:04:03、07:13:01、…、10:52:01）；00:00–00:13 為 `Semaphore detected, waiting…` 每分鐘一行。
- 同時間 Nox 內的 GF 腳本（主 log）持續在跑：07:38 起 Mission 52 ×6、09:58 起 Mission 66，主 log 在 10:47:09 附近是 `GFMissionRemainCheck Loop Round`，與 10:46:58 的 `Script start` 沒有對應的 `Script Load`。
- 10-24 主 log 的 `Script Start`（GFInitial）出現在 03:59、05:05、05:34、06:03、06:32、07:01（05:05 起接 `TimeLimit Wait 30 min`），Detail 05、06 時各僅 12–14 行。

**不能說**
- 不能說每 5 分鐘觸發是異常或是正常行為；沒有 10-24 以前同樣模式的基準。
- 不能說 11 秒的 start/done 有沒有實際操作到 Nox 裡的腳本。
- 不能說與 10-23 排程暫停／Stop-GameScripts 有關。

**待裁示**
- 是否要查 `game-scheduler` 對 Ankulua「已跑完」的判定條件，以及 10-22 以前的觸發頻率基準（NAS 封存 log）。
## 2026-12-01 搬入（原在 ankulua-gf/items/）
- 搬移原因：待裁示內容是查 `game-scheduler` 對 Ankulua「已跑完」的判定與觸發頻率，歸屬 game-scheduler（使用者 2026-12-01：「把掃描到歸屬其他專案的item就搬移到負責專案去」）。

## 2026-12-03 結案（/game-fix --all game-scheduler）
- 排程規則本來就是「鎖空閒就觸發 Ankulua，每輪，不看完成檔」（skill game-scheduler-index 觸發規則表）；屬設計行為。
