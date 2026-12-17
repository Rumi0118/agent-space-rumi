# 關鍵功能完成標記（`/game-log-review nikke` 逐日核對用）

出處：`items/todo-log-review-key-function-completion-check.md` 2026-12-03 裁示（「做，用建議清單（建議）」）：清單內功能缺漏或次數超過就列異常。
字串與印出條件於 2026-12-04 對照 `Nikke.py` 核對。函式改名或 log 字串變更時，同步改本表。

核對單位是「一個排程日」（早班＋晚班合計）。主 log：`0AutoLog\Nikke_YYYY-MM-DD_Log.txt`。

| 功能 | 當日要看到 | 次數超過 | 同時出現就列異常 | 只代表什麼 |
|---|---|---|---|---|
| 攔截戰 | `InterceptionBOSS_battle 5 result:True`，或週二的 `InterceptionBOSS_Tuesday Skip` | `battle N result:True` 一天超過 5 場 | `result:None`、`NEED_MANUAL_WIN`、`not 0/5, no lock`、`InterceptionBOSSNew_flow failed 3 tries` | 打完後的後續輪次印 `InterceptionBOSS_DailyDone Skip` 屬正常 |
| 任務領取 | `FrontlineBaseMissionComplete_Result True`（2026-12-04 正名前為 `FrontlineBaseMissionCompleteNew_Result True` 與 `FrontlineBaseMissionSetOffNew_Result True`），派遣另看 `FrontlineBaseMissionSetOff_Result True`（2026-12-08 正名前為 `FrontlineBaseMissionSetOffNew_Result True`）；當天已完成後印 `NikkeBaseMission_NikkeBaseMission finish` | — | `Result False`、`FrontlineBaseMission_Complete not found`、`SetOff not found` | flow 走完 |
| 方舟排名 | `ArkRank_GetReward`（領到時 Detail log 另有 `Found: P(1793000000010.png)`） | — | — | 主 log 只代表**有進函式**；灰鈕沒獎勵不算異常 |
| InfinitePass | `InfinitePassNew_Finish`（2026-12-12 前為 `InfinitePass_check sign`） | — | `InfinitePassNew_flow failed, retry`、`InfinitePassNew_restart game` | `Finish` ＝看到簽到打勾並走到「我的金幣」頁 |
| 郵件與成就 | `GetReward_GetMail` 與 `GetReward_GetAchievement` | — | `GetReward_flow failed 3 tries`、`Detail\*_GetDailyMissionFlowFail` | 兩行是各步驟**開始**時印的；沒有失敗行才算走完 |
| 冠軍競技場 | `PVPchampion_Complete`、`PVPchampion_skip locked`、`PVPchampion_skip champion locked`、`PVPchampion_skip cheer locked`（戰鬥期間應援鎖定）或 `PVPchampion_skip ended`（兩張卡各一個結果） | — | `Detail\*_PVPchampion Fai*.png` | skip＝當下沒有可做的內容 |
| 特殊競技場 | `PVPSpecial_battle 2`（當天第一輪）；賽季間為 `PVPSpecial_skip offseason`；後續輪次只有 `PVP_Special` 屬正常 | `PVPSpecial_battle N` 一天超過 2 場（`next round` 為同一場的下一個 ROUND，不算場數） | `PVPSpecial_flow failed 3 tries`；賽季中卻出現 `skip offseason`（大廳 SPECIAL 卡顯示「距離賽季結束」） | 每日免費 2 場 |
| Mission Pass | `MissionPass_Done` | — | `MissionPass_banner cycle done, red dot remains`、`MissionPass_red dot but claim button gray`、**`MissionPass_pass popup not recognized, recapture needed`（提醒使用者：pass 換版型，要重抓圖）**、`MissionPassVisitNew_retry`、`Detail\*_MissionPass*.png` | 大廳橫幅與回轉圖示的紅點都處理過；沒有 `open pass` 代表當下沒有可領的；**有 `banner cycle done, red dot remains` ＝ 還有 pass 沒領到（2026-12-11 兩個 pass 同時有紅點時漏領聖誕），不能當正常結束** |
| 活動任務獎勵 | `MissionSpeTask_Done`，活動期外為 `MissionSpeTask_skip` | — | `MissionSpeTaskClaim_retry`、`MissionSpeTask_red dot but claim button gray` | 有領到時另有 `MissionSpeTask_claim all` |
| 普通商店 | `Buy_BuyNormal bought` 或 `Buy_BuyNormal soldout` | — | `BuyNormal funds short`、`BuyNormal Buy check fail`、連兩天晚班以外都只有 `BuyNormal no free refresh`、`Detail\*_BuyFlowFailBuyNormal` 之後沒有成功行 | bought＝看到 SOLD OUT |
| 競技場商店 | `Buy_BuyPVP bought` 或 `Buy_BuyPVP soldout` | — | `BuyPVP funds short`（依 AGENT 硬性規則 12 整批不買）、`BuyPVP Buy check fail`、`Detail\*_BuyFlowFailBuyPVP` 之後沒有成功行 | 同上 |
