# PROJECT — NIKKE 專案規格 + 關聯資產

> 所有數字以 2026-08-29 對 `Nikke.py` 源碼實際校對為準。

---

## 1. 事實表

| 項目 | 值 |
|---|---|
| 遊戲 | 勝利女神：妮姬（NIKKE: Goddess of Victory），**PC 版** |
| 執行環境 | 遠端筆電 **ASUS-BX303U** 上的 PC 版程式（不是模擬器） |
| 控制方式 | 家用機 Rumi_v4 跑 SikuliX 1.1.0 → 透過 **Chrome Remote Desktop 視窗**操作遠端畫面 |
| 主檔 | `D:\Dropbox\ImageShare\Dropbox\Game\Sikulix.dota.v1.4\Sikulix-new\Nikke.sikuli\Nikke.py` |
| 行數 | **1308**（2026-08-29） |
| 函式 | **57 個**（見 §3） |
| 圖片資源 | **304** 張 `.png`（其中 25 張**未進 git**，見 RESUME F4） |
| 共用庫 | `libs/common.py`（`pic_click` / `Semaphore` / `savelog` / `write_log` / `get_game_day` / `init_paths` / `CheckDailyFinish` / `run_flow` / `detect_stage`）、`libs/utility.sikuli`（`OpenRemote` / `CloseRemote` / `RunCMD` / `RebootRemote` / `CapturePic`） |
| `reset_hour` | **4**（`common.init_paths(BasePath, "Nikke", reset_hour=4)`）—— GF2 是 5 |
| 本機重複定義 | **無**（2026-07-20 遷移後已清空，2026-08-29 複查確認） |
| semaphore | `Nikke.py` **自己持有** `wait` → `lock` → `release`（`finally:`）完整生命週期；scheduler 只補償清殘留 |
| 觸發 | `game-scheduler.ps1`（每 5 分鐘 tick）→ `SKL\Nikke.bat`；每日一次，semaphore 忙時**排隊不 skip**（2026-08-26 修） |
| 啟動方式 | `runsikulix.cmd -r ..\Nikke.sikuli` —— **資料夾模式，不走 `.skl`**（見 §5） |
| log | `D:\...\Game\Ankulua\0AutoLog\Nikke_yyyy-MM-dd_Log.txt`（**新紀錄插在最前面**）；Detail 在 `0AutoLog\Detail\` |
| 完成標記 | `savelog(1,'Nikke','End')` → log 內 `Nikke_End`；另有 `common.CheckDailyFinish('Nikke', "lock")` |
| 驗證工具 | `NikkeCheck.sikuli\NikkeCheck.py`（常駐式視覺驗證，2026-08-23 commit `6fae35a` 入庫） |

---

## 2. 每日主流程（`Nikke.py` 檔尾）

```
Semaphore(wait) → Semaphore(lock)
→ savelog 'Nikke Start.'
→ FrontlineBase → PVP → PVProokie → PVPchampion
→ MoneyBuy → Buy → SimulationRoomQuick
→ InterceptionBOSS("module") → TribeTower → GetDailyMission
→ PersonalChallenge → MissionSpe → OpenBox2
→ FrontlineBaseLevelUp → InfinitePass → ExitAPP → Balalink
→ CheckDailyFinish('Nikke', "lock")
→ savelog 'Nikke End'
finally: Semaphore(release)
```

- `SimulationRoom()` 被註解掉，現役用 `SimulationRoomQuick()`。
- 上方另有一段被註解掉的單一任務清單（`#GetDailyMission()` / `#Balalink()` / `#MissionSpe()` / `#OpenBox2()` / `#exit(0)`），供手動只跑某一項時解註解使用——**diff 有變動是正常的**。

---

## 3. CODE INDEX（2026-12-04 由源碼重生）

| 函式 | 行 | 備註 |
|---|---|---|
| `IsTuesday` | 51 | 週二判斷 |
| `savelog` | 54 | 本地包裝，非 `common.savelog` |
| `LoginCheck` | 82 |  |
| `LauncherUpdateNew` | 95 |  |
| `MaintenanceCheckNew` | 119 | 已寫好、未接主流程 |
| `LauncherLoginNew` | 127 |  |
| `EnterGame` | 146 |  |
| `GetRewardClick` | 207 |  |
| `BackTitle` | 210 | **全域回復入口**；最常被呼叫，改動牽動面最大 |
| `CloseLevelUpBuy` | 260 |  |
| `MoneyBuyTab` | 371 |  |
| `MoneyBuy` | 401 |  |
| `CloseRemoteChrome` | 344 |  |
| `InfiniteEnter` | 354 |  |
| `InfinitePass` | 373 | state flow 版（12-04 晉升，舊版已移除） |
| `BuyCheck` | 394 | 2026-09-07 補：else 分支加 `CapturePic`+`savelog('BuyCheck fail')`（原本找不到確認彈窗就靜默 return，見 RESUME F12） |
| `BuyNormalStep` | 400 |  |
| `BuyNormal` | 409 |  |
| `BuyNormalRefreshNew` | 428 |  |
| `BuyNormalNew` | 450 |  |
| `BuyPVP` | 461 | 2026-09-07 補：`Buy check fail` 分支加 `CapturePic`（見 RESUME F12） |
| `BuyDiamond` | 483 |  |
| `BuyJunk` | 497 | 2026-09-07 補：`Buy check fail` 分支加 `CapturePic`（見 RESUME F12） |
| `Buy` | 527 |  |
| `GetRewardOpen` | 534 | 失敗走全域重跑 `BackTitle`，加速候選；`tmp>10` 逾時會 `CapturePic` |
| `GetRewardQuick` | 545 |  |
| `GetRewardDefense` | 556 |  |
| `FrontlineBaseEnterBase` | 563 | 失敗走全域重跑 `BackTitle`，加速候選 |
| `FrontlineBaseMissionSetOff` | 574 |  |
| `FrontlineBaseGetHeartPeopleAsk` | 587 | 2026-09-05 修：內層 while 原本無逾時機制曾卡死 5.7hr，已改 5 分鐘 `time.time()` timeout（見 RESUME F13） |
| `FrontlineBaseGetHeartStep` | 607 |  |
| `FrontlineBaseGetHeart` | 634 |  |
| `FrontlineBaseGetHeartChoiceNew` | 654 | 已寫好、未接主流程 |
| `FrontlineBaseGetHeartPeopleAskNew` | 657 |  |
| `FrontlineBaseGetHeartEnterList` | 684 |  |
| `FrontlineBaseGetHeartClickCounsel` | 693 |  |
| `FrontlineBaseGetHeartClickConfirm` | 698 |  |
| `FrontlineBaseGetHeartStepNew` | 706 |  |
| `FrontlineBaseGetHeartNew` | 725 |  |
| `FrontlineBaseGetHeartNew2` | 764 |  |
| `FrontlineBaseGetHeartNew3` | 802 |  |
| `FrontlineBaseRecycleRoomUpdateEnter` | 839 |  |
| `FrontlineBaseRecycleRoomUpdate` | 856 |  |
| `FrontlineBaseRecycleRoom` | 868 | 12-04 晉升為 state flow 版；12-14 起逐類呼叫 `FrontlineBaseRecycleRoomUpdateNew`；防禦獎勵改用 `GetRewardOpenNew`／`GetRewardDefenseNew`；商店 `Buy*New` 已正名（表中行號與舊名未重整） |
| `FrontlineBaseLevelUp` | 874 |  |
| `FrontlineBaseLevelUp` | 894 |  |
| `FrontlineBaseLevelUp` | 907 |  |
| `FrontlineBase` | 947 |  |
| `EnterArk` | 984 | 2026-08 加方舟頁狀態確認（commit `32bf37f`） |
| `PVP` | 991 |  |
| `PVProokie` | 1001 |  |
| `PVPSpecial` | 1021 |  |
| `PVPSpecialOffSeason` | 1065 |  |
| `PVPchampionSkip` | 1079 |  |
| `PVPchampionCheck` | 1087 |  |
| `PVPchampionCheckNew` | 1119 |  |
| `PVPchampion` | 1173 |  |
| `ArkRankReward` | 1183 |  |
| `FinishBattle` | 1191 |  |
| `TribeTower` | 1217 |  |
| `SimulationRoomBattle` | 1242 |  |
| `SimulationRoom` | 1279 | **主流程已註解停用** |
| `SimulationRoomQuick` | 1297 | 現役 |
| `SimulationRoomQuickNewRecover` | 1324 |  |
| `SimulationRoomQuickNewSeen` | 1329 |  |
| `SimulationRoomQuickNewStart` | 1336 |  |
| `SimulationRoomQuickNewPick5` | 1346 |  |
| `SimulationRoomQuickNewPickC` | 1350 |  |
| `SimulationRoomQuickNewQuick` | 1354 |  |
| `SimulationRoomQuickNewConfirm` | 1358 |  |
| `SimulationRoomQuickNewSkipBuff` | 1362 |  |
| `SimulationRoomQuickNewBattle` | 1376 |  |
| `SimulationRoomQuickNewEnd` | 1381 |  |
| `SimulationRoomQuickNewFinish` | 1385 |  |
| `SimulationRoomQuickNew` | 1389 |  |
| `SimulationRoomQuickRetryNew` | 1429 |  |
| `GetDailyMission` | 1435 |  |
| `GetDailyMissionNewRecover` | 1459 |  |
| `GetDailyMissionNewMail` | 1463 |  |
| `GetDailyMissionNewAchievement` | 1475 |  |
| `GetDailyMissionNew` | 1483 |  |
| `InterceptionBOSSin` | 1498 |  |
| `InterceptionBOSSNew` | 1538 |  |
| `InterceptionBOSS` | 1583 | 參數 `"module"/"hand"/"body"/"head"/"feet"`；下一行有 `IsTuesday()` 分支 |
| `MissionSpeEnter` | 1612 | timeout 寫 `5*60` 但註解寫「15 分鐘」——註解錯（2026-10-22 註解已改為 5 分鐘，見 plans/nikke-missionspe-comment-typo-f9；此列為改動前描述） |
| `MissionSpeChallengeNew` | 1620 |  |
| `MissionSpeQuickBattleNew` | 1653 | 已寫好、未接主流程 |
| `MissionSpeMissionNew` | 1675 |  |
| `MissionSpe` | 1695 | **限時活動**，見 §4 與 `runtime/OPERATION-DETAILS.md` |
| `OpenBoxEnter` | 1713 | 共用導航，先 `exists()` 確認是否已在物品頁 |
| `OpenBoxItem2` | 1723 | 含 SSR confirm 處理（commit `33b5c19`） |
| `OpenBox2` | 1765 | 現役；舊版 `OpenBox`/`OpenBoxItem` 已於 2026-08-23 刪除（commit `6fae35a`） |
| `PersonalChallenge` | 1791 |  |
| `SoloRaidEnter` | 1813 |  |
| `PersonalChallengeNew` | 1834 |  |
| `PCNFlowEnter` | 1920 |  |
| `PCNFlowChallenge` | 1931 |  |
| `PCNFlowTeam` | 1949 |  |
| `PCNFlowResult` | 1968 |  |
| `PCNFlowAfter` | 1979 |  |
| `PersonalChallengeFlowNew` | 1989 |  |
| `ChromeOpen` | 2013 | Balalink 用 |
| `ChromeClose` | 2043 | Balalink 用 |
| `is_valid_post_url` | 2050 |  |
| `BalalinkPostClick` | 2055 |  |
| `BalalinkPostClickNew` | 2166 |  |
| `BalalinkLogin` | 2261 |  |
| `Balalink` | 2296 | 開 blablalink.com 網站；**網站改版要重抓圖** |
| `ExitAPP` | 2333 | 右鍵找不到選單時 `tmp>10` → `RebootRemote()`（2026-08-14 修） |
| `FrontlineBaseMissionNewSeen` | 2356 |  |
| `FrontlineBaseMissionNewEnter` | 2363 |  |
| `FrontlineBaseMissionNewOpen` | 2367 |  |
| `FrontlineBaseMissionNewRecover` | 2375 |  |
| `FrontlineBaseMissionNewLock` | 2378 |  |
| `FrontlineBaseMissionCompleteClaim` | 2382 |  |
| `FrontlineBaseMissionComplete` | 2389 | 12-04 晉升 |
| `FrontlineBaseMissionSetOffNewAll` | 2410 |  |
| `FrontlineBaseMissionSetOffNewConfirm` | 2416 |  |
| `FrontlineBaseMissionSetOffNew` | 2420 |  |
| `LauncherStartProbeNew` | 2446 |  |
| `StallWatchdogNew` | 2462 |  |
| `LayoutProbeNew` | 2526 |  |

> 函式增刪／搬移後整表重生，不手改個別行號。

---

## 4. 限時活動機制（最常需要維護的地方）

`Nikke.py:36-45` 一組限時活動變數（GF2 是兩組，Nikke 只有一組）：

| 變數 | 值／用途 |
|---|---|
| `MissionSpeEndDate` | `datetime.date(2026, 9, 11)` — **到期日** |
| `MissionSpe`（37 行） | `True` — **但這個開關是死的**，見下 |
| `MissionSpeIcon` | `1786782558602.png` — 主畫面活動入口 |
| `MissionSpeEnterPage` | `1786782585938.png` |
| `MissionSpeMission` | `Pattern("1787846804203.png").targetOffset(-25,19)` — 大活動才有 |
| `MissionSpeMissionEnter` / `MissionSpeMissionRepeat` | 具名 png |
| `MissionSpeChallenge` / `MissionSpeDailyGet` / `MissionSpeDailyGetCheck` | 挑戰 / 簽到 |

守門條件（`Nikke.py:929`）：`if MissionSpe and game_day < MissionSpeEndDate:`
→ **到期後整段靜默跳過，不報錯**。所以「活動沒在跑」不會有任何 log 異常，只能靠看日期發現。

**⚠️ `MissionSpe` 撞名**：37 行的 `MissionSpe = True` 被 927 行的 `def MissionSpe():` 覆蓋，守門條件實際取到函式物件（永遠 truthy）→ **改成 `False` 不會關掉活動**，只有 `MissionSpeEndDate` 真的在擋。詳見 RESUME F1。

改版重抓圖的 SOP：限時活動專屬見 `runtime/limited-event-recapture-SOP.md`，通用限制見 game-fix 的 `references/sop-template-recapture.md`。

---

## 5. 部署流程（改完 `Nikke.py` 之後）

**⚠️ 與 GF2 專案不同**：`SKL\Nikke.bat` 實際內容是

```bat
cd /d D:\...\Sikulix-new\SKL\
"D:\...\Sikulix-new\SKL\runsikulix.cmd" -r ..\Nikke.sikuli
echo [%date% %time%] Done. >> D:\GF2.txt
exit /b
```

跑的是 **`..\Nikke.sikuli` 資料夾**，`SKL\Nikke.skl`（停在 2026-08-20）從頭到尾沒被載入。
→ **改完 `.py` 即生效，不需要 `Compress-Archive` 重打包 `.skl`。**（此點待使用者最終確認，見 RESUME F3）

步驟：

1. **前置**：確認 Nikke 沒在跑、沒有空白 IDE（見 `AGENT.md` §2）
2. 改 `Nikke.sikuli/Nikke.py`（讀寫都用 UTF8）
3. `git status` → 只 `git add` 本次改到的檔
4. commit → push origin + nas（**先問使用者**）
5. 驗證：被動等下一輪真實排程（每日 04:00 起），事後查 log 有 `Nikke_End`

git 指令要帶自訂路徑：
```bash
git --git-dir="D:/GitData/game-automation.git" --work-tree="D:/Dropbox/ImageShare/Dropbox/Game" status
```

---

## 6. 已知陷阱

| 陷阱 | 說明 |
|---|---|
| 遊戲視窗失焦 | 第一下點擊只取回焦點，探針／單跑要先點一次（2026-12-04） |
| 單跑不收尾 | 手動單跑必以 `ExitAPP()` 結束再放鎖，否則 Nikke 殘留遠端機（2026-11-22） |
| 檔尾任務切換區塊 | 使用者手動註解切換，diff 有變動是正常，不要修正 |
| `pic_click` 是阻塞輪詢 | `sec` 給大值但圖不存在時會空等滿秒；失敗後整段重跑 `BackTitle()` 比只重試該步慢很多——這是 Nikke 加速計畫的根因 |
| CRD 視窗沒開 → 截圖靜默失敗 | 截到的是家用機桌面，不報錯但內容是錯的 |
| 熱編輯 `common.py` | 24hr 常駐行程記憶體裡是舊版，會一次性 crash（watchdog 自動復原，但要主動查一輪 log） |
| `utility.RunCMD()` 依賴遠端常駐 CMD 視窗 | 視窗消失 → `RunCMD Fail`，連 `RebootRemote` 一起失效（2026-08-14 決定暫不修）。**非 Nikke 專屬**——GF2/PokeCard 也呼叫同一支共用函式，完整規格見 wiki 頁 **Game Automation System** § RunCMD 依賴 CMD 視窗（原獨立專案 `sikulix-runcmd-dependency/` 因無獨立治理目標，2026-09-09 拆解併入本頁與 `game-sikulix-index` SKILL） |
| 讀檔不帶 `-Encoding UTF8` | 中文註解變亂碼，容易誤判成檔案損毀 |
| 即時探測腳本 | semaphore 不保護 Detail 資料夾寫入，2026-07-27 曾造成檔案鎖衝突延誤排程 |
| `run_flow`/`detect_stage` 前提 | **每個 stage 要有獨立特徵圖**；共用圖的段落不可拆（`FrontlineBaseRecycleRoomUpdate` 就是反例） |
| `BuyCheck()`（:269-273）沒有失敗分支 log | 對照 `BuyPVP()`/`BuyJunk()` 都有 `else: savelog('Buy check fail')`，`BuyCheck()` 找不到確認彈窗就直接 return，什麼都不記。9/4 因此發生「沒買到東西但 `Real errors: 0`」，見 RESUME F12 |
| 有些 `while` 迴圈宣告了 `tmp=0` 卻沒真的用到 | `FrontlineBaseGetHeartPeopleAsk()`（:441，已於 2026-09-05 修）是實例：`tmp=0` 宣告了但沒有 `tmp=tmp+1`/`if tmp>N` 檢查，等於沒有安全機制，卡死時會真的永久卡住（這次卡了 5.7 小時）。**改動任何 while 迴圈前，先確認裡面的計數器/timeout 變數是不是真的有被檢查，不要看到宣告就假設有保護** |
| 計數器門檻換算成實際等待時間可能長到跟沒保護一樣 | `EnterGame()`（:119-139）的逾時是 `tmp>360`，迴圈每輪實測約 13-16 秒，換算下來要 **78-90+ 分鐘**才會觸發 `ExitAPP()`/`RebootRemote()` escalation。2026-09-06 事故：客戶端卡在「截入失敗」dialog 時，這個「還活著」的計數器逃逸機制形同沉默超過 1 小時，使用者體感上完全等同於沒有安全機制。**跟上面那條是同一大類陷阱的兩種變形**：一種是計數器沒被用到（真的沒保護），一種是計數器有被用到但門檻不合理（保護在真實世界慢到沒意義）——review while 迴圈時兩種都要查，光確認「有沒有 if tmp>N」不夠，還要估算 N 換算成的實際秒數是否合理 |
| 分析一個「反覆發生的失敗」前，先搜尋 `TODO.md`／既有 project 記錄，不要假設是新發現 | 2026-09-27：查 `CapturePic()` PermissionError 時直接當新 bug 展開根因追蹤，事後才發現 `workflow-backup/TODO.md`「查 Nikke CapturePic 偶發路徑拼接錯誤」2026-07-28 就記過同款錯誤（畸形檔名例子幾乎一模一樣），擱置兩個月沒人接手；同一輪也發現「改善遊戲腳本執行效率」這條 2026-07-24 就有的長期項目，第一輪試行**明確排除了 `BackTitle()`/`EnterGame()` 鏈**（影響面太大這輪先不碰），而這次新追的 `RunCMD`/`RebootRemoteByChrome()` 問題正好就在那條被排除的鏈上。**`TODO.md` 沒有被廢除**——2026-09-09 曾有過「TODO.md 準備廢除，改記在各專案自己文件」的說法（見 [[requirements-raw]] 舊檔／`RESUME.md` 歷史，已隨儲存樣式遷移搬進 `items/`），但截至 2026-09-27，`TODO.md` 仍在使用、仍是 790 行的活躍文件，不能假設它已經停用。**動手前的檢查清單應該多一步**：`grep` 關鍵字（函式名/錯誤訊息片段）於 `TODO.md` 全文，不只查本專案自己的 `STATE.md`/`items/` |
| 追一個「反覆發生的失敗」的效率影響時，先分清楚「處理維度」跟「頻率維度」 | 2026-09-27：把心力全放在 `RebootRemoteByChrome()` 觸發之後要 `sleep(300)` 多久（處理維度），完全沒去問「為什麼會觸發 52 次」（頻率維度）——使用者糾正：把 300 秒改成 150 秒，觸發次數會從 52 次變 104 次，燒掉的總時間不變，事情沒有解決。**總耗時 = 觸發次數 × 單次成本，兩個因子都要查，動次數往往比動單次成本更有效**；且套用「精準度優先於延長timeout」（方法論3）這類既有方法論前，要先確認它管的維度跟眼前問題是不是同一個——方法論3處理的是 `pic_click` 失不失準，不是「同一個復原流程要觸發幾次」，套錯方法論一樣會選錯方向 |

---

## 7. `game-sikulix-index` SKILL 的過期項（2026-12-04 核對）

先前列的 `RebootV4`、tick 間隔、semaphore、push-log 四項，SKILL 現行內容已更正（2026-10-14 實測註記）。行號仍以本頁 §3 為準。

---

## 8. 關聯資產

| 資產 | 位置 | 關係 |
|---|---|---|
| 排程層專案 | `../game-scheduler/` | Nikke 何時被觸發、semaphore queue |
| 同層腳本專案 | `../gf2/` | GF2.py；共用 `common.py` 與部署慣例 |
| 共用資源協作流程 | `commands/game-shared-change-guard.md` | 改 common.py 前後的協作檢查、跨腳本因果推論與「已修好」驗證標準 |
| 全系統敘事 | `llm-wiki/wiki/game-automation-system.md` | 背景與事故史（**Nikke 行號勿用**） |
| 遷移史 | `llm-wiki/wiki/pic-click-migration.md` | 2026-07-20 Nikke.py 226 處遷移細節 |
| 索引 SKILL | `Skill("game-sikulix-index")` | 動手前的系統定位（見 §7） |
| 限時活動重抓圖 | `runtime/limited-event-recapture-SOP.md` | `MissionSpe*` 那組圖失效時 |
| 通用重抓圖 | game-fix `references/sop-template-recapture.md` | 一般圖片／Balalink 網站改版 |
| 執行驗證 SKILL | `Skill("game-sikulix-run-validate")` | 改完怎麼跑、怎麼判讀 |
| log 查詢工具 | `C:\ClaudeCode\work-script\game-log-query\game-log-query.ps1` | summary / exception / hotspots |

---

## 9. 程式碼修復索引（`sikulix-maintain-method` 方法論1：程式碼註解只留一行指標，完整推導查這裡）

`Nikke.py`/`libs/common.py` 裡跟下表對應的位置，程式碼註解只有一行指標（格式 `# <item路徑>（日期）：<摘要>`），不重複完整推導——要查「這行為什麼長這樣」直接查這個表格定位到對應 item 檔案，不用先讀程式碼裡的長註解。

| 程式碼位置 | item 檔案 | 一行摘要 | commit |
|---|---|---|---|
| `Nikke.py:1183` `BalalinkPostClick()` | `../archive/2026-10-26-done-items/done-balalinkpostclick-sec0-risk-f15.md` | F15：固定死等5秒單次檢查 → 真的等待/重試最多10秒 | `88845a0` |
| `Nikke.py:118-143` `EnterGame()` 第二個 while | `../archive/2026-10-26-done-items/done-counter-threshold-time-conversion-f14.md` | F14殘留：`tmp>360` 計數器改 `time.time()` 時間制（126分鐘，沿用實測值不縮短） | `88845a0` |
| `Nikke.py:377-384` `GetRewardOpen()` | `../archive/2026-10-26-done-items/done-counter-threshold-time-conversion-f14.md` | F14殘留：`tmp>10` 計數器改 `time.time()` 時間制（5分鐘） | `88845a0` |
| `libs/common.py:199-217` `CapturePic()` | `../archive/2026-10-26-done-items/done-capturepic-permission-denied-fullpath.md` | 共用檔案：`item` 若含路徑先取 basename 再截斷，避免不合法檔名+時間戳前綴消失 | `69a2443` |
| `Nikke.py:153-154` `BackTitle()` timeout 分支 | `../items/todo-2026-10-06-backtitle-15min-timeout-after-infinitepass.md` | 診斷-only：`ExitAPP()` 之前補 `CapturePic(..._BackTitleBreak)`，不改流程；2026-10-07 23:08 首次真實 timeout 觸發並留下 `230805_BackTitleBreak.png`（機制有效）；根因仍未知 | `b8f9548` |
| `Nikke.py:717-718` `FinishBattle()` 上限分支（`tmp>100`） | `../items/done-2026-10-08-finishbattle-100-cap-0531-0542.md` | 診斷-only：`savelog(...WhileForceBreak)` 之前補 `CapturePic(..._FinishBattleCap)`，不改上限值／控制流程／回傳值；診斷已部署、尚未被真實上限觸發、截圖效果未驗證；根因未知（game 倉，未 push） | `d274376` |
| `Nikke.py:947-950`／`:962` `InterceptionBOSS()` | `../items/todo-interceptionboss-daily-lock-0of3.md` | 當日完成標記：`CheckDailyFinish('InterceptionBOSS_' + target, "exists")` 已打完即 skip、進場分支打完 `"lock"`（+5 行；非 STATE FLOW；已部署於工作區、尚未被真實排程執行、效果未驗證） | 未 commit（game 倉） |
| `Nikke.py:218`／`:220-225` `CloseRemoteChrome()` | `../items/todo-2026-10-22-closeremotechrome-20min-loop-0153-1413.md`；`plans/nikke-closeremotechrome-loop-cap` | 迴圈上限：`while not exists(1780493586634)` 加 `tmp>10` 脫離＋`savelog WhileForceBreak`＋`CapturePic`（+7 行；非 STATE FLOW；未驗證） | 未 commit（game 倉） |