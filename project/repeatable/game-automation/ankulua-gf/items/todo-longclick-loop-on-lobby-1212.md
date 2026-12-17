# 12-12 02:44–03:08 停在主畫面卻一直做長按／點隊伍，約 24 分鐘

**狀態**：待辦（open）
來源：2026-12-12 game-log-review（只讀 Lua／log／截圖）。

## 事實
- 02:44 起連續 `GFMissionLongClickFail`（02:44–02:59 約每 2 分鐘）、`TeamClickFail_0254`／`_0306`、03:08 `GFMissionTeamInStartfail`；03:11 換隊後恢復。
- 截圖 `Detail\GirlsFrontlineGFMissionLongClickFail_0244.png`：畫面是遊戲主畫面（據點／研發／戰鬥／編成），不在任務地圖。
- 程式：`GFMissionLongClick`（`GirlsFrontlineMissionFunction.lua:335-353`）只認 `MissionTeamEdit`／`MissionStep`，不在任務地圖時跑滿 6 次才 break；`GFMissionTeamClick`（`:355-366`）再套 6 次。

## 建議（待 /game-fix）
- 在前一步做對：進入長按前先確認人在任務地圖（已有的頁面圖），不在就回到進關流程重進，不在錯的畫面上重試（規則 10：重試不跳過）。依規則 18 另建 state flow 版 `XxxNew`。
- 待查：02:44 之前是哪一步離開了任務地圖（需看該段 log 前後與快照）。
