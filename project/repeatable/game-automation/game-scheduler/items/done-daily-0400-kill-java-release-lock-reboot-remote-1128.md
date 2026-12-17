# game-scheduler 每日凌晨 04:00 清理：停掉所有 java、放鎖、重開遠端筆電

建立：2026-11-28（使用者裁示）。狀態：**已實作並部署 v1.4.3，等下次 04:00 live 驗證**（驗證通過才可關閉，不說「已修復」）。

## 使用者裁示（原話）
「我覺得在 game-scheduler 加一項，在凌晨四點把所有JAVA 停掉把鎖放掉，甚至把遠端筆電重開機，最簡單可以解決問題」；範圍答覆：「都做，可以做一個 sikulix 來處理，utility 裡面有 reboot，這樣施工量少很多」。

## 結果
- 運作細節已進常駐文件：`agent/AGENT.md`「運作細節：每日 04:00 清理」（機制、磁碟標記、RemoteReboot 腳本、實測）。
- RemoteReboot 單跑 2026-11-28 13:28–13:35 通過。

## 待驗證（明日 04:00 後）
1. `game-scheduler_<日期>_Log.txt` 有 `Daily 04:00 cleanup: stop java, release lock, trigger RemoteReboot`。
2. `Detail\game-scheduler_cleanup_<日期>.txt` 存在。
3. `RemoteReboot_<日期>_Log.txt` 完整（Script start → RebootRemoteByChrome returned → lock deleted）。
4. 之後 Nikke／Bahamut／GF2／Ankulua 正常起跑、finish semaphore 照常產生。

## 2026-11-29 /game-log-review 結果（只讀 log）
- 04:00 清理 live 觸發：scheduler log 有 `Daily 04:00 cleanup`、標記檔存在、RemoteReboot 持鎖並放鎖，之後 Nikke／Bahamut／GF2／Ankulua 正常起跑（04:11 Bahamut、05:04 GF2）。
- 重開機未證實：`step not confirmed`，另開 item `todo-remotereboot-0400-step-not-confirmed-1129.md`。本 item 不關閉。

## 2026-12-02 10:2x /game-log-review gf2（再現：長時間持鎖）
- 12-02 Nikke 04:11:50 取得鎖，GF2 05:04:35 觸發後排鎖至 08:35:23（約 3 小時 31 分）才取得；Nikke 另在 09:46:18 又取得鎖一次（GF2 重跑前後，GF2Send 未建立導致排程器重跑 GF2，見 gf2 item `todo-livingroom-operations-claim-notfound-no-send-rerun-1128.md`）。
- 事實：本日 GF2 完成時間被推遲約 3.5 小時；Nikke 持鎖的原因本次未查。
- 更正／補充（12-02 11:1x）：GF2 的排鎖在 08:34:54 結束於 `Stop-GameScripts: killed 8 process(es), semaphore cleared`，不是 Nikke 自行釋放。09:54:12 為排程器最後一次 Tick，之後 log 全停；11:12 無 java 行程、`RemoteRun_lock.txt`（09:46:18）為殘鎖，game-scheduler.ps1 行程不在（僅 gs-watcher.ps1，PID 24124）。停止原因未查。

## 2026-12-03 結案（/game-fix --all game-scheduler）
- RemoteReboot 11-29、11-30、12-01、12-02、12-03 都有完整持鎖→放鎖（12-02 起的檔在 NAS Record\）；scheduler log 12-02 04:04:10、12-03 04:04:30 有 Daily 04:00 cleanup。「遠端是否真的重開」不在本項結案範圍，續追 todo-remotereboot-0400-step-not-confirmed-1129.md。
