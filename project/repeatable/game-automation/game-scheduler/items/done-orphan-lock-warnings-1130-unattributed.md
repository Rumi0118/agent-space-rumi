# 11-30 多段「orphan lock + untracked java.exe」警告，來源未歸因

建立：2026-12-01（`/game-log-review game-scheduler`）。狀態：未處理；只有事實記錄。
- 事實：`game-scheduler_2026-11-30_Log.txt` 共 17 次警告，分四段：00:49–01:04、11:09–11:44、21:44–22:49（另有 23:09 `Ankulua screen unchanged for 3 ticks`）。同日 04:04 清理正常、Nikke 23:58 正常 ExitAPP＋放鎖。
- 對照 AGENT.md「orphan lock 警告怎麼判讀」：scheduler 只警告不處理，多半是單跑測試沒收尾。本次各段是哪個單跑／腳本留下的，還沒查各遊戲 log 對照。
- 不能說：這些段落是正常手動單跑還是遺留鎖；有沒有擋到排程（當天 Nikke 04:10 起跑、23:58 完成，看不出被擋）。

## 2026-12-02 另一段（來自 /game-log-review GF2）
- 11:44:58 排程器重啟（deploy 實跑）後，每 5 分鐘 `WARNING: orphan lock + untracked java.exe`，至 12:10:21 `Stop-GameScripts`。推論：新排程器不追蹤前一個排程器（11:37:57～）啟動的 java；與時間吻合，未另行驗證。
- 補（2026-12-03 寫入，來自 /game-log-review pokecard）：同一段時間，PokeCard（PID 19508，11:41:46 啟動）一直等鎖到 12:09:49，之後 log 沒有任何一行、沒有做任何 PokeCard 動作；GF2 log 在 12:02:04 `LimitEvent_Complete` 之後，下一行是 12:11:34。只記事實，沒有查證兩者由誰造成。

## 2026-12-03 結案（/game-fix --all game-scheduler）
- 比對各遊戲 log：11-30 00:49–01:04、11:09–11:44、21:44–22:49（及 12-01 09:14–16:24）對應 Nikke 單跑測試（排程器不追蹤非自己啟動的 java，只警告）。時間吻合的歸因。
