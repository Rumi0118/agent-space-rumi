# 每日任務分頁沒領（2026-12-13 使用者回報）

- 狀態：todo｜未修
- 使用者原話：「今天每日任務沒有領取」（手機截圖：每日任務分頁有紅點、各項「領取獎勵」可按、點數 0/100）。

## 事實（log）
- `GetDailyMissionAchievementNew`（12-11 晚接進主流程）有跑，但 Daily 分頁沒有按領取：
  - 12-13 早班：run Daily 06:20:43 → run Weekly 06:20:46，中間無 `claim all`；06:20:53 的 `claim all` 在 Achievement 之後。
  - 12-12 早班 05:40:19→05:40:22、晚班 19:59:56→19:59:59，Daily 同樣約 3 秒即離開、沒有領取。
- 舊版 `GetDailyMissionAchievement` 只領開啟時的預設分頁（當時判斷是每日任務），所以這是 12-11 改版造成的退步。

## 推測（待 live 量測）
- Daily 分頁紅點取樣位置（錨點 x−255、y−649）沒對到紅點，`ClaimAllNew` 直接回 none。
- 修法方向：分頁切過去後以「全部領取」鈕是否可按（`ClaimButtonStateNew`）為準，不靠分頁紅點座標。

## 相關
- `todo-2026-12-10-weekly-mission-tab-never-claimed.md` 的觀察事件 `MissionTab_claim all` 不分分頁，不能當每日任務有領的證據。

## 2026-12-13 /game-fix：量測與修法
- 使用者原話：「任務有三頁要領／每日 每周 成就／如果有東西沒有領，點進來他會自己跳到有東西可以領的那一頁」（已寫入 `../agent/AGENT.md` 3m）。
- 量測（13:19～13:25 單跑）：每日分頁 `dot=False btn=active`，週任務／主線任務／成就 `btn=gray`。每日分頁紅點約在 (860,238)，舊程式取樣 (880,237)，偏 20px → 原因確認：紅點取樣偏掉，每日分頁整頁沒領。
- 修法：新增 `ClaimActiveNew`（看「全部領取」亮灰，不看紅點）與 `GetDailyMissionTabsNew`（state flow：每日／週任務／成就），已接進 `GetDailyMission`。
- 實跑（13:28～13:35，含主線任務分頁的前一版）：13:34:46、13:34:52 `MissionTabDaily_claim all`；`Detail/133515_probeAfter.png` 每日任務 CLEARED、140/100 積分、全部領取變灰。
- 之後改了兩處（拿掉主線任務分頁、刪掉無出處的「仍蓋住就回 False」，simply-check `simply-1 | no` 指出），最後版本單跑結果見下一節。
- 舊 `GetDailyMissionAchievementNew`、`GetDailyMissionAchievement` 保留到晉升。

觀察檢查：起算=2026-12-14 天數=5 事件=MissionTabDaily_claim

## 最後版本驗證狀態（2026-12-13 16:30）
- 最後版本單跑 14:17:55 開始，14:22:37 被排程器 Stop 停掉（`Stop-GameScripts: killed 3 process(es)`），沒跑到 `GetDailyMission`。
- 不再另排單跑，改看排程輪次：`GetReward_GetAchievement` 之後沒有 `GetDailyMissionFlowFail`／`flow failed`；有可領時出現 `MissionTab<分頁>_claim all`。
- 週任務、成就兩頁的領取點擊尚未實證。未標已修復。
- 探查截圖封存在 `\\192.168.14.14\OldData\00 Old Game Log\Record\Detail\20261213_<原檔名>`。

## 2026-12-14 早班排程觀察
- 07:59:35、07:59:40 `MissionTabDaily_claim all`（排程正式跑，非單跑）；log 無 `GetDailyMissionFlowFail`。尚未開畫面確認領完，不稱已修復。
