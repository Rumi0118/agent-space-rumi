# PROJECT — GF2 專案規格 + 關聯資產

> 所有數字以 2026-08-28 對 `GF2.py` 源碼實際校對為準。

---

## 1. 事實表

| 項目 | 值 |
|---|---|
| 遊戲 | 少女前線2：追放（Girls' Frontline 2: Exilium），**PC 版** |
| 執行環境 | 遠端筆電 **ASUS-BX303U** 上的 PC 版程式（不是模擬器） |
| 控制方式 | 家用機 Rumi_v4 跑 SikuliX 1.1.0 → 透過 **Chrome Remote Desktop 視窗**操作遠端畫面 |
| 主檔 | `D:\Dropbox\ImageShare\Dropbox\Game\Sikulix.dota.v1.4\Sikulix-new\GF2.sikuli\GF2.py` |
| 行數 | **735**（2026-08-28） |
| 圖片資源 | 151 張 `.png` |
| 共用庫 | `libs/common.py`（`pic_click` / `Semaphore` / `savelog` / `get_game_day` / `CheckDailyFinish`）、`libs/utility.sikuli`（`OpenRemote` / `CloseRemote` / `RunCMD`） |
| `reset_hour` | **5**（`common.init_paths(BasePath, "GF2", reset_hour=5)`） |
| 本機重複定義 | **無**——所有點擊都走 `common.` 前綴（不同於 Nikke.py） |
| 觸發 | `game-scheduler.ps1` → `SKL\GF2.bat`（`runsikulix.cmd -r ..\GF2.sikuli`，資料夾模式；2026-10-15 實測）；每日一次，semaphore 忙時**排隊不 skip** |
| log | `D:\...\Game\Ankulua\0AutoLog\GF2_yyyy-MM-dd_Log.txt`（**新紀錄插在最前面**）；Detail 在 `0AutoLog\Detail\` |
| 完成標記 | `GF2_End`；另有 finish semaphore `Detail\GF2_GF2_<date>_Log.txt`（Project 名重複兩次） |

---

## 2. 每日主流程（`GF2.py` 檔尾）

```
LivingRoom → Guild → MissionSpe → BossWeekly → Mission
           → PeakWeekly → Market → GetReward → GetSpeEnergy → ExitAPP
           → CheckDailyFinish('GF2Send') 成立則 lock 'GF2'
           → savelog GF2_End
```

上方另有一段被註解掉的單一任務清單，供手動只跑某一項時解註解使用。

---

## 3. CODE INDEX（2026-08-28 重生，取代 `skills/_inbox/game-sikulix-gf2` 的過期版本）

| 函式 | 行 | 備註 |
|---|---|---|
| `LoginCheck` | 55 | |
| `EnterGame` | 64 | 失敗會走 `RebootRemote` |
| `GetRewardClick` | 104 | |
| `FinishMission` | 110 | |
| `FinishBattle` | 118 | |
| `BackTitle` | 140 | **全域回復入口**；卡住會 `WhileForceBreak_Reboot` |
| `EnterPage` | 170 | |
| `EnterRewardPage` | 183 | |
| `EnterOperationsRoomPage` | 186 | |
| `LivingRoom` | 190 | |
| `Guild` | 261 | 2026-08 省掉第二段 `BackTitle`（commit `df35731`） |
| `MarketEnter` | 286 | |
| `MarketEnterFree` | 293 | 簽名 `(Item, Selected=None, TabRegion=None)`（2026-10-07，`plans/gf2-market-weekfree-tier-selected-check`）：Week free 傳已選中樣板＋`Region`，Daily 不傳；兩者需成對傳（`Selected` 有值而 `TabRegion=None` 會 `AttributeError`）；本表行號未重生 |
| `BuyResult` | 304 | |
| `MarketLivingRoom` | 319 | |
| `MarketSingleBuy` | 333 | |
| `MarketListBuy` | 342 | |
| `Market` | 355 | `MarketOld` 已刪（commit `6da1bda`） |
| `MissionSpe` | 370 | **限時活動，每次改版要重抓圖**，見 §4 |
| `read_number_by_image_matching` | 422 | 數字 OCR（digit_0~9 比對 + X 座標排序） |
| `PVP_NumberOCR` | 476 | |
| `MissionPVPEnter` | 498 | |
| `MissionPVPreflashList` | 509 | |
| `MissionPVP` | 519 | |
| `Mission` | 589 | |
| `GetReward` | 596 | |
| `GetSpeEnergy` | 634 | |
| `BossWeekly` | 649 | |
| `PeakWeeklyEnter` | 665 | |
| `PeakWeekly` | 673 | |
| `ExitAPP` | 685 | 右鍵找不到選單時 `tmp>10` 強制 break |

> 函式增刪／搬移後，**整表重生**，不要手改個別行號。

---

## 4. 限時活動機制（最常需要維護的地方）

`GF2.py` 頂端有兩組限時活動變數，兩組結構相同：

| 組 | 開關 | 到期日 | 圖片變數 |
|---|---|---|---|
| 1 | `MissionSpeEnter1_run` | `MissionSpeEndDate1` | `MissionSpeEnter1` / `MissionSpeEnter2` / `MissionSpeRepeatPage` / `MissionSpeRepeatEnter` + `MissionSpeEnter2Enable` |
| 2 | `MissionSpeEnter2_run` | `MissionSpeEndDate2` | `MissionSpeEnter1_2` / `MissionSpeEnter2_2` / `MissionSpeRepeatPage_2` / `MissionSpeRepeatEnter_2` + `MissionSpeEnter2Enable_2` |

守門條件（遊戲日）：第 1 組 `MissionSpeEnter1_run and game_day <= MissionSpeEndDate1`；第 2 組 `MissionSpeEnter2_run and MissionSpeStartDate2 <= game_day < MissionSpeEndDate2`
→ **到期後整段靜默跳過，不報錯**。所以「活動沒在跑」不會有任何 log 異常，只能靠看日期發現。

`MissionSpeEnter2Enable*` 控制中間是否多一層頁面（沒有那層就設 False）。

2026-12-09 起函式、變數與 log 標籤由 `LimitEvent`／`Special…` 改名為 `MissionSpe`／`MissionSpe…`；更早的 log 與紀錄用舊名。圖片檔名 `Special*.png` 未改。

改版重抓圖的 SOP：game-fix `references/sop-template-recapture.md`。

---

## 5. 部署流程（改完 `GF2.py` 之後）

1. **前置**：確認 GF2 沒在跑、沒有空白 IDE（見 `AGENT.md` §2）
2. 改 `GF2.sikuli/` 內原始碼
3. 不需重打包：`SKL\GF2.bat` 直接跑 `GF2.sikuli` 資料夾，工作區 `GF2.py` 即部署版，存檔後下次啟動生效；`SKL\GF2.skl`（2026-07-21 之後未更新）不在執行路徑上，不要重打包（2026-10-15 實測）
4. 確認改動：`git diff` 只含預期行（舊的「解壓驗證 `.skl`」已隨 `.skl` 不再使用而取消）
5. `git status` → 只 `git add` 本次改到的檔
6. commit → push origin + nas（**先問使用者**）
7. 驗證：被動等下一輪真實排程，事後查 log 有 `GF2_End`

git 指令要帶自訂路徑：
```bash
git --git-dir="D:/GitData/game-automation.git" --work-tree="D:/Dropbox/ImageShare/Dropbox/Game" status
```

---

## 6. 已知陷阱

| 陷阱 | 說明 |
|---|---|
| 檔尾任務切換區塊 | 使用者手動註解切換，diff 有變動是正常，不要修正 |
| `pic_click` 是阻塞輪詢 | `sec` 給大值但圖不存在時會空等滿秒；失敗後整段重跑比只重試該步慢很多 |
| CRD 視窗沒開 → 截圖靜默失敗 | 截到的是家用機桌面，不報錯但內容是錯的 |
| 熱編輯 `common.py` | 24hr 常駐行程記憶體裡是舊版，會一次性 crash（watchdog 會自動復原） |
| `utility.RunCMD()` 依賴遠端常駐 CMD 視窗 | 視窗消失 → `RunCMD Fail`，連 `RebootRemote` 一起失效 |
| `pic_click(sec=0)` 是零等待即時檢查，不是「timeout 設太短」 | `method="exist"` 找不到直接 return，不會等。緊接著畫面轉場後查下一個元素風險最高（PokeCard 踩過：連續 22 次 0 成功）。GF2 現有 18 處 `sec=0`，稽核結果見 `runtime/sec0-exist-audit.md`——多數包在重試迴圈裡風險低，`GetRewardClick()` 107-109 行、`BackTitle()` 161-167 行這幾處連續零等待檢查風險較高，尚未修 |

---

## 7. 關聯資產

| 資產 | 位置 | 關係 |
|---|---|---|
| 排程層專案 | `../game-scheduler.md` | GF2 何時被觸發、semaphore queue |
| 共用資源協作流程 | `commands/game-shared-change-guard.md` | 改 common.py 前後的協作檢查、跨腳本因果推論與「已修好」驗證標準 |
| 全系統敘事 | `llm-wiki/wiki/game-automation-system.md` | 背景與事故史 |
| 遷移史 | `llm-wiki/wiki/pic-click-migration.md` | 2026-07-20 GF2 120 處遷移細節 |
| 索引 SKILL | `Skill("game-sikulix-index")` | 動手前的系統定位 |
| 重抓圖 SKILL | game-fix `references/sop-template-recapture.md` | 圖片比對失效時 |
| 執行驗證 SKILL | `Skill("game-sikulix-run-validate")` | 改完怎麼跑、怎麼判讀 |
| log 查詢工具 | `C:\ClaudeCode\work-script\game-log-query\game-log-query.ps1` | summary / exception / hotspots |
| 過期索引 | `skills/_inbox/game-sikulix-gf2/SKILL.md` | **勿用**，CODE INDEX 全面偏移 |

## 武器配件保留規則（使用者 2026-12-08 裁示）

由上往下判斷，符合就停：

1. 精調過（清單右上金色四角星）→ 留。
2. 槍口有 攻擊、暴擊、攻擊加成、暴擊傷害 四條 → 留（不看數值）。
3. 槍身有 攻擊、暴擊、攻擊加成 三條 → 留（不看數值）。
4. 槍口缺攻擊加成或暴擊傷害、槍身缺攻擊加成 → 淘汰。
5. 攻擊加成低於 3.4%（未精調上限 3.8%）→ 淘汰。
6. 其餘、以及讀不清楚的 → 留。

- 槍身固定三條詞條（不會有暴擊傷害）另加「種類」；先只清「異位打擊」，空位仍不足才清其他種類。武器類型（突擊／霰彈／手槍／刀…）不影響判斷。
- 淘汰＝只解鎖；批次清除由使用者用遊戲內建功能（會略過裝備中的）。
- 過程、原話與執行步驟：`items/todo-weapon-attachment-value-filter-1208.md`。

## 限時活動分篇（2026-12-09 查證，伊利昂之圍）
- 2026-12-11：中篇（12.10–12.30）物資已接入 slot1（`MissionSpeEndDate1`=12-30、`SpecialLayer_IliadZhong.png`、`SpecialStage_AF15.png`），live 驗證自律 3 場跑完；詳見 `items/todo-f3-iliad-event-1120.md` 2026-12-11 節。
- 活動分篇時先看活動主頁右下的每一篇有沒有「物資」：伊利昂之圍上篇、中篇有物資，下篇只有劇情（證據見 `items/todo-f3-iliad-event-1120.md` 2026-12-09 節）。
