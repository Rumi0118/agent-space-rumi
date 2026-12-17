# 11-27 凌晨：MissionSpe 單獨補跑連續 5 次，每次都 `mission not run`、dailyget 圖找不到

**狀態**：待處理（review 發現，未改程式）
**發現**：2026-11-27 `/game-log-review nikke`，log `Nikke_2026-11-26_Log.txt` 頂端（00:32–01:50）
**與既有 item 的關係**：`todo-2026-11-24-missionspe-mission-bonus-popup-blocks-normal-tab.md` 是同一個 mission 段失敗的原因分析；本 item 只收「連續補跑 5 次」這個時間／行為維度。

## 症狀（log 事實）

- 00:32:55、00:54:10、01:04:45、01:18:33、01:35:34 各有一次 `MissionSpe_Start mission`（共 5 次，約 80 分）。
- 每次完成的那幾次都是 `MissionSpe_mission not run` → `challenge` → `dailyget` → `Failed: MissionSpeSignIn.png`、`Failed: 1789883437649.png`、`Failed: 1778204322415.png`（00:39–00:45、01:25–01:31、01:42–01:48）。
- 00:38:47／00:38:54 `Failed: MissionSpeSkyNormal.png／MissionSpeSkyRepeat.png S: 0.9`。
- 00:54:10 與 01:04:45 這兩次中間有 `OpenRemote wait fail`、`RunCMD Fail`、`EnterGame RebootRemote Fail`（遠端沒開起來）。

## 還不知道的

- 誰一直觸發補跑（game-scheduler 的觸發規則 vs. Nikke 自己）；是否因為 `mission not run` 被判失敗而重排。
- 這些補跑是否佔住鎖影響當晚其他排程（Ankulua／GF2）。

## 下一步

先看 game-scheduler 該時段的觸發紀錄，確認補跑的來源；失敗圖片的修法回到 11-24 那條。

## 2026-12-04 結案（/game-fix --all）
- 那幾次 log 沒有 `Nikke_Start`（鎖建立後直接 `MissionSpe_Start mission`）；`game-scheduler_2026-11-27_Log.txt` 00:07 `Nikke finished` 之後到 01:50 沒有觸發 Nikke。推斷為手動單跑，不是排程重跑。圖片失敗的修法仍在 11-24 item。
