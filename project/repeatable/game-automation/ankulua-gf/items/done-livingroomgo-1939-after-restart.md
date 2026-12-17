# 重啟後第一輪 `LivingRoomGo` 耗時 19 分 39 秒（平常 2~3 分鐘）

**狀態**：待辦（open，低優先）——純觀察
**發現日期**：2026-10-04（/game-log-review ankulua）

## 事實

- 10-04 `12:12:16 LivingRoomGo end, Use Time: 19min39sec`——Nox 11:33 重啟、腳本 11:36 重載後的**首輪**。
- 對照：10-02 18:13 `02min52sec`、10-03 18:42 `02min16sec`（僅這 2 筆樣本）。
- 同輪還有 `GetReward Daily, Use Time: 15min 17sec`（12:31）、`GetReward, Use Time: 41min 42sec`（12:58）——`GetReward` 本來就常 20~67 分（10-01 11:52＝67 分、10-02 00:54＝41 分），**不算異常**。
- 之後（15:33、15:59、16:24、16:47）Mission 52 各 20~26 分，皆正常。

## 未查

- 12:12 前後 Detail 在做什麼（是否為重啟後首輪的一次性動作，如好友電池／讚數的補領）。**不編原因。**


## 2026-12-06 `/game-fix --all GF` 盤點結案。證據（全 log 09-30~12-06，本機＋NAS 共 68 天）：此症狀的特徵（單場／單輪長時間無進展、log 停寫）在 11-23 之後未再出現——逐日最長無 log 間隔只剩 12-02（630 分，另有 todo-nox-process-gone-script-not-reloaded-1202 追蹤）與 12-05（272 分，PC 睡眠 09:37→10:54）；`RemainCheck, Use Time` 自 11-20 起最大 13 分（本 item 當時 251 分）；Mission 52 每日 6 場正常。事件已結束；若未來同型再發，另開新 item。通用防護缺口由 todo-gftitle-no-escape-for-unknown-dialog 追蹤。
