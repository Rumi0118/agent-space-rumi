# 活動 MissionSpe 右上角任務：領取每日任務與成就獎勵（新增步驟）

- 狀態：todo，下一次 `/game-fix nikke` 時新增步驟
- 建立：2026-12-08（使用者告知）

## 使用者原話（2026-12-08）
> 活動 missionSPE 右上角有個任務
> 任務裡面會有每日任務跟成就
> 都會有單項獎勵跟累積獎勵需要領取

> 上面兩個記錄成兩個 item 等下一次 game-fix 的時候新增步驟項目

## 要做的事
在 MissionSpe 流程新增步驟：點活動右上角「任務」→ 每日任務與成就兩處，各自領取單項獎勵與累積獎勵。

## 動手前要補的資訊
- 該任務畫面與按鈕的實際截圖（樣板圖）。
- 現有 MissionSpe 流程是否已涵蓋其中一部分。

## 2026-12-08 /game-fix --all
- 新增 `MissionSpeTaskClaimNew()`（state flow：Open→Daily→Achievement→Close；每頁「全部領取」按到紅點消失，含累積箱），已接主流程（`FrontlineBaseLevelUpFlowNew()` 之後）。活動期外印 `MissionSpeTask_skip`。樣板 `MissionSpeAcpuTask{Icon,Daily,Ach}.png`（換活動要重抓）。
- 單跑兩次（13:32:42→13:36:31、13:36:53→13:39:32）導覽走完、`MissionSpeTask_Done`；當下沒有可領的（偵察時已領掉）。
- **未驗到**：有紅點時的領取點擊。等每日重置後排程 log 出現 `MissionSpeTask_claim all` 才算。
- 耗時（第 2 次，158.8 秒）：進活動 68.0 秒（既有 `MissionSpeEnter` 跑兩圈，`1793000000002.png` 各等 14.7 秒）、任務視窗約 11 秒、最後 `BackTitleNew` 70.1 秒。
- 狀態：觀察期自 2026-12-08（晚班起），未標已修復。


## 2026-12-13 /game-fix --all：晉升
- 觀察 5/5 已滿。`MissionSpeTaskClaimNew` 正名為 `MissionSpeTaskClaim`（沒有同名舊版要移除）。
