# 晚上那一輪從 18:30 提前到 17:30（2026-12-15）

## 使用者要求
2026-12-15：「我想要把下午6:30的排程再往前提到5:30／幫我記錄一個item」。只記錄，尚未動程式或文件。

## 現況（2026-12-15 查）
- 晚上這一輪＝每天第一個 `TimeOfDay -ge 18:30` 的 tick，清掉 Nikke、GF2 完成檔（本機＋NAS），之後同一輪就會重新觸發。程式在 `game-scheduler\SKILL.md`（`Invoke-Tick` 內 `FromMinutes(18 * 60 + 30)`，註解「18:30 起」）。
- 沿革：2026-10-16 使用者由 21:00 改到 18:30（`runtime/PROCESS_LOG.md`「晚間第二輪重跑時間 21:00 → 18:30（B8）」；原因：21:00~24:00 佔住螢幕影響晚上用電腦）。
- 2026-08-29 使用者原話：「晚上的時間要保留彈性」。

## 要改的地方（做的時候）
- `SKILL.md` 的時間條件與註解 → 走 `deploy.ps1`，更新 `CHANGELOG.md`。
- 文件裡寫 18:30 的地方一併改：`SPEC.md` §2、§6 晚間重置；`agent/PROJECT.md`「時間 >= 18:30 的實際行為」；`agent/AGENT.md` 晚間重置的敘述；`runtime/OPERATION-DETAILS.md`；skill `game-scheduler-index` 觸發規則表。
- 第一個 18:30 之後的 tick 實際約 18:32～18:35（5 分鐘一輪），改後約 17:32～17:35。

## 做之前要確認
- 提前當天若已經 17:30 之後才 deploy：晚間重置標記檔 `Detail\game-scheduler_evening_<日期>.txt` 的行為（deploy 重啟不重清，見 AGENT.md 晚間 reset 標記）。
- 當天白天那一輪若還在跑到 17:30 之後，晚間重置只清完成檔，不會中斷執行中的腳本；實際會不會撞到白天那輪未跑完的情況，看 12-14／12-15 的 log 現況再決定。

## 狀態
2026-12-15 已完成（v1.5.3）：SKILL.md 時間條件改 17:30、CHANGELOG、deploy（PID 14856，deployed 檔含 17:30）、SPEC.md、agent/PROJECT.md、agent/AGENT.md、runtime/OPERATION-DETAILS.md、skill game-scheduler-index 已同步。今天的晚間標記 18:33 已寫過，改動不影響當天；**尚未 live 驗證**，要等 12-16 17:30 後第一個 tick，log 出現兩次清完成記號才算確認。

## 2026-12-17 live 驗證（log review，只記錄）
- 12-16 17:30:17 `GF2 evening reset: cleared done signal`、12-17 17:30:16 `Nikke evening reset` 與 `GF2 evening reset`，`Detail\game-scheduler_evening_2026-12-17.txt` 寫於 17:30:16；17:35 起 Nikke／GF2 依 finish sem 不存在被重新觸發。晚間輪改 17:30 已 live 看到。
