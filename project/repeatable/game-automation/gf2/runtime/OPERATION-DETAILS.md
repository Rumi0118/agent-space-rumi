# GF2 運作細節（常駐文件，不隨 item 封存）

> 用途：下次動手修／查 GF2 前先讀本檔；每條標出處（`items/` 下檔名）。規則與使用者裁示在 `../agent/AGENT.md`。
> 規則來源：`skills/game-fix` 規則 13。函式名以當時 item 為準，正名（去 New 後綴）後以 `GF2.py` 現況為準。

## 澆水（`LivingRoomWaterNew4`，`_Reward()`→`_Invite()`→澆灌＋驗證）
- 邀請人形鈕有「盛放值達 N 可邀請」門檻鎖：11-26 盛放值 44 帶鎖，log 仍印 `Invite pick screen not open`（鎖頭與失敗同一行 log，無法區分）；11-27 盛放值約 48，`Invite confirmed`→`Water verified try 1` 成功，邀請路徑首次 live 證據。（`done-water-invite-locked-below-45-log-ambiguous-1126.md`）
- 盛放值每天約 +4；左下「再澆灌N天可領取」＝目前無獎勵可領；11-27 截圖顯示 48、「再澆灌3天」，下一檔 60（11-30 早輪推算，非證據）。（`todo-water-reward-unclaimed-after-morning-pour-1126.md`）
- 判斷澆後畫面先看 `Detail\<時間>_WaterVerifyOk.png`，別先說「沒有截圖」。同檔記載 11-26 早輪澆後左下仍有可領獎勵、晚輪才領（成因未判定，未結案）。
- F2 面板「栽培」分頁：選中外觀與未選中外觀不同，未選中樣板比不到選中狀態（11-01 兩輪皆 Failed）。（`todo-livingroom-water-tab-template-1101.md`）

## LivingRoom 每日「進休息室一次」
- 流程：`EnterRewardPage()`→捲到底→`exists(1764308585107.png 0.80)`→offset(1031,-16) 點→`BackTitle()`；舊版 `exists` 失敗無 log、無截圖，會靜默印 `Room end`。11-07 整天沒點到、11-09 有點到但使用者回報沒成功，兩次都無畫面證據。（`todo-livingroom-daily-enter-click-silent-skip-1107.md`）
- 調度室「一鍵領取」`1753837787588.png`：每天第 1 輪 5 個樣本 4 次一次找到、10-02 一次 4 圈 force break，整輪因無 `GF2Send` 被排程 2 分鐘後重跑（約 48.6 分）。（`done-livingroom-operations-room-claim-force-break-rerun.md`）
- 過剩點數彈窗 `1764433355552.png` 正常 2~4 秒出現；Fail 三筆成因不同（含被遠端桌面錯誤對話框蓋住）。（`done-livingroom-excess-points-popup-icon-not-found.md`）

## Market 每周免費（`MarketEnterFree`）
- 「臻品」樣板 `1783304109419.png` 在臻品禮包分頁已選中時比不到自己，會誤命中左側「精品推薦」（0.74~0.75，高於預設 0.7）。對照「週期」樣板無此問題。修法：已選中樣板 `1791303854742.png` 探測＋`TabRegion=Region(612,130,250,60)`；探測命中時 Detail log 沒有 `pic_click` 行，以 `run Enter_ItemTab` 與 `run ClaimFree` 之間無 pic_click 判斷。（`done-market-weekfree-tier-template-matches-left-menu.md`）
- 驗證判準：每周免費成功＝主 log 出現 `Market_Complete market daily buy` 且 `ClaimFree` 的 find 找到免費鈕；成功路徑無截圖，要遊戲端畫面確認（規則 7）。「探測失敗後點真分頁」fallback 路徑至 10-09 無真實輪次覆蓋。同檔。
- PAGE FLOW 的 `check` 規則見 AGENT 規則 13；來源 `done-market-weekfree-flow-check-regression-fix.md`。

## Guild 公會每日要務（現名 `Guild`，原 `GuildNew`）
- 領獎後畫面可停在「班組領取記錄（分配中／已分配）」頁，找不到戰鬥入口（`FinishBattle` 回 `NoEnter`）；回大廳重進即恢復，11-17／11-18 三次皆 retry 1 復原。證據圖 `items/evidence/20261117_121144_GuildNoEnter.png`。（`done-guild-daily-mission-noenter-silent-skip-1117.md`）
- 無次數上限重試，累計超過 15 分鐘 `RebootRemoteByChrome()`；重試期間持有 `RemoteRun_lock.txt`，會擋同機 Nikke／PokeCard／Ankulua。同檔。
- 已完成判斷看 log `Guild daily mission finished already.`；遊戲日 05:00 換日。同檔。

## EventCoinSpend（每日把活動幣花光）
- 路徑：MarketEnter→易物所→以「限時結束倒數」徽章（`gf2-barter-limited-badge.png`）找活動商店（相似度 0.85，2026-12-13 實跑命中 1 個、座標 500,154；有幾個徽章就做幾間，沒有間數上限）→每個頁籤（左欄上篇 212,193／下篇 212,290，各有自己的活動幣）重複：點左上第一張卡（固定座標 493,277）→最大→購買→等「獲得道具」，**沒有次數上限**，買到買不了為止。活動結束徽章消失就不做事，不需日期判斷。第一張賣完後卡片左移，會依序買到下一樣。使用者原話（2026-11-15）：「固定都買左上角第一個項目就可以了」「希望他每日把活動幣用光／免得活動結束我忘記把他花完」。使用者明說與「情報購買」無關。（`done-event-coin-daily-spend-1115.md`）

## MissionPVP
- 每輪迴圈 30~70 秒中大半是「正常不存在」圖的空等：`exists(1753949149123,14)`、`exists(1753845387440,10)`＋`PVP_NumberOCR` 十張樣板 findAll 未找到者各約 3 秒；算術與時間戳吻合，縮短安全值無證據。（`done-missionpvp-numberocr-slow-gap.md`）
- 週期重置後首次進 PVP 會有「新週期 實兵演習 已開啟 點擊任意位置繼續」全螢幕遮罩，擋住 `1753840933456.png`；已加 `gf2-pvp-newcycle-continue.png` 點掉，待下個週期 live 驗證（log 看 `NewCycleOverlay clicked`）。（`done-peakweekly-new-cycle-overlay.md`、`todo-peakweekly-new-cycle-overlay-reconnect-loop-1013.md`）

## PeakWeekly
- skip 路徑基準 2:24~2:49；領取路徑 3:34；含 2~4 輪 `OpenRemote already open` 探測屬正常。10-13 23:24 一次離群（約 25 分鐘、重連迴圈，畫面為「新週期開啟」覆蓋層），無法確認是否需手動點。（同上 1013 檔）

## PeakWeekly 新週期覆蓋層補充
- PeakWeekly「新週期開啟」覆蓋層（約每 14 天一次，下次約 12-08）：畫面無『點擊任意位置繼續』字樣，與 PVP 遮罩不同機制；擋住時 BackTitle() 15 樣板全找不到，靠 15 分鐘逾時＋RebootRemote 復原（共 3 次樣本 10-13、11-10、11-24）。未接入的 PeakWeeklyNew2 帶偵測＋點擊＋前後存證；是否能點掉未驗證。

## MissionSpe 日期（2026-12-09 前名為 LimitEvent，變數 Special… 同步改為 MissionSpe…）
- `game_day < SpecialEndDate1` 是嚴格小於，結束日當天整段靜默跳過（不報錯、無 pic_click 行）；使用者確認結束日含當天，10-07 改為 `<=`。`SpecialEndDate2` 仍是過期的 08-26。（`todo-f3-special-event-dates.md`）
- 遊戲日以 05:00 換日（`common.get_game_day(5)`）。同檔。

## 單跑／測試環境
- 單跑持鎖卡在啟動器（11-27 `LivingRoomWaterNew5` 單跑，StartGame 連點迴圈 1856 次、持鎖 7 小時以上，擋住當日所有排程）；單跑無人看管無自動復原出口，結束行程需使用者用托盤 Stop。（`../game-scheduler/items/todo-gamefix-test-run-stuck-launcher-holds-lock-blocks-daily-1127.md`）
- 11-28 使用者裁示：由 game-scheduler 新增每日凌晨 04:00 動作（停掉所有 java、放鎖，必要時重開遠端筆電）來兜住這類卡鎖；屬 game-scheduler 專案，GF2／run-test.ps1 不加單跑逾時。上線前單跑仍要自己盯著（背景跑＋輪詢 log）。
- 檔尾 `#TMP` 單跑段忘了還原會讓每輪只跑測試就 `exit(0)`（11-22 整天正式流程未跑）。（`done-gamefix-foundation-formal-flow-must-run-1122.md`）
- 單跑（test runner）時 `OpenRemote()` 剛結束，入口條件（工作列放大鏡圖 `1734311968999.png`）可能還沒命中，函式會直接略過（11-27 兩次單跑沒進 `EnterGame`）；正式流程由 `BackTitle()` 迴圈重試，單跑要看到 `StartGF2Launcher` 才算有跑到。
- 殘留的 `GF2RunTest.sikuli` 測試資料夾會擋住下一次單跑（runner 拒絕）；本機刪掉後，`pull-scripts.ps1`（robocopy /E /XO，R: → D:）會從 R: 鏡像還原，必須「先封存到 OldData、核對後，本機與 R: 的 `...\Game\Sikulix.dota.v1.4\Sikulix-new\` 兩邊都刪」。
- 啟動器階段保險（`EnterGameNew2`，正式流程 `BackTitle()` 呼叫）：啟動器等待迴圈每一圈都計數（不限命中哪張圖），滿 30 圈→拍 `*_EnterGameStartLoop.png`、關啟動器、重新呼叫自己（只重試不跳過）。30 無來源（11-22 估的，正常登入約 2 圈）；卡住分支未 live 驗證，看到 `StartGame stuck, restart launcher` 才算。（`todo-entergame-startgame-click-loop-launcher-stuck-1122.md`）
- 單跑最後交付版驗證法：`run-test.ps1 -Script GF2 -Body 'BackTitle()'`，看 `EnterGame_LoginOk laps=N`→`ExitAPP_Start`→鎖刪除；單跑前確認鎖空、無 `java -r`。
- 排程輪次每次 `Failed`／`Exception`／`RebootRemote` 計數與晉升追蹤見 `../STATE.md`「晉升追蹤」表，不在此重複。
- 封存後刪除測試資料夾，必須連 R: 副本一起刪（11-28 實證：11-24 封存刪除的 7 個 GF2 資料夾被排程器 Pull 從 R: 還原；run-test.ps1 單跑後 GF2RunTest.sikuli 也在 R: 留副本）。核對 OldData 件數／位元組相符後，本機＋R: 兩邊都刪。

## 2026-11-30 澆水邀請／累積獎勵自然事件（log 證據，早輪）
- 06:36:33 `Reward claimed` → 06:37:00 `Invite confirmed` → 06:37:18 `Water verified try 1`（`ok=True already=False`）。盛放值逐段門檻 60 的邀請路徑解鎖後首次 live 成功；累積 30 天獎勵於 11-29 晚輪（18:49:07）／11-30 早輪都有 `Reward claimed`，推算與實際差約 1 天。（來源：`GF2_2026-11-30_Log.txt`；`todo-water-reward-panel-left-open-verify-fail-break-room-miss-1128.md`）
- 11-30（週一）`BossWeekly_Finish`（06:49:42→06:50:40）：首次看到實際執行路徑（前幾天都是 `NoClaimButton`）；這次沒有截圖，畫面端沒確認。

## 2026-12-02 觀察（/game-log-review，事實）
- 調度室一鍵領取：`GF2Send` 只在 `GF2.py:356`（一鍵領取後確認圖出現）建立；12-02 早輪找不到確認圖，`Get operations room force break` 後無 `GF2Send`，排程器於 GF2 結束後（09:44:12）再觸發一輪。
- 12-02 08:47、08:51 截圖上方有 Chrome「「Claude」已開始為這個瀏覽器偵錯」橫幅（內容下移約 56 px），08:52 截圖沒有；與一鍵領取失敗同時間重疊，成因未驗證。

## 2026-12-02 晚間 review 觀察
- 全日四輪：R1 約 67.8 分（無 GF2Send）、R2 約 28.6 分（中止，GF2Send 11:48:09）、R3 約 68.8 分、R4 約 41.5 分。
- 每日進休息室：R3 3 輪 `still on list`→RebootRemote；R2 一次成功。
- 澆水：R4 try 2 通過，try 1 時「種植獎勵」面板仍開著。
- R3／R4 市場六項皆 `buy not found`；`BossWeekly_NoClaimButton` 12:53:39、20:20:19；`GetSpeEnergy not found` 13:18:46、20:40:07。

## 2026-12-03 早上 review 觀察
- 三輪約 66.6／49.3／44.4 分；R1、R2 調度室 `force break`、無 `GF2Send`，R3 一次找到並建立 `GF2Send`（08:17:59）。
- 06:10~09:00 無 claude-in-chrome 呼叫（Claude Code transcript 範圍），調度室失敗成因未知，失敗當下無截圖。
- 澆水 try 1 失敗（面板開著）、try 2 通過；市場六項 `buy not found`；`BossWeekly_NoClaimButton` 06:39:27、07:46:27、08:37:51；`GetSpeEnergy not found` 07:15:57、08:08:42、08:58:05。
- 12-03 晚輪約 50.8 分單輪完成，調度室 `already finish`；澆水 `already=True` 通過。
- 邀請人形：鎖頭門檻畫面寫在按鈕上（11-26 為 45、12-03 為 75）；鎖住時 log 一樣寫 `Invite pick screen not open`，要看截圖區分。
- 12-04 早輪約 67.5 分單輪完成（排鎖等 Nikke 約 69 分）；盛放值 76 時邀請人形成功（`Invite confirmed`）。
- 邀請人形門檻是 15／30／45／60／75（盛放值條上五格），90 收穫。番茄這株 11-23、11-27、11-30、12-04 邀請成功；11-19（15）有 `Invite confirmed` 但劇情跳過失敗卡在對話（當天換樣板）。75 邀請完後按鈕消失，之後印 `Invite button not found` 屬正常（紫陽花 11-11 14:43～11-14 18:50 同樣如此）。盛放值 +4/天，截圖在未澆水時顯示 +3/天。細節與兩個待改點：`items\todo-water-invite-locked-detect-log-and-skip-1204.md`。

## 2026-12-05 /game-fix 取得的運作知識（均未 live 驗證者另標）
- `GetRewardFar`（原 `GetRewardFarNew`，12-05 正名）：領取迴圈 `1755574967376.png` 的相似度必須維持 0.88；預設 0.7 會誤命中「沿途行動」分頁文字（離線比對 0.74）而一路點到 force break。（`done-getreward-voyage-enterpage-force-break-1007.md`）
- 休息室每日任務列：任務完成未領時狀態為「1/1 領取」，點該列是領獎；領完該列移到清單底部並帶 ✓（`LRDailyDone.png`）但仍留在清單，所以「點完還在清單」不能當失敗，要看該列 ✓。`LivingRoomDailyEnterNew` 依此判斷（離線驗證，未 live、未接入）。
- 澆水驗證失敗後只按一次 ESC 會停在盆栽頁，後面的 F3 面板就打不開（11-28、12-02 的 `F3Not`）。`LivingRoomWaterNew5` 改為最多按 3 次 ESC 直到離開盆栽頁（未 live）。（`todo-livingroom-f3-leave-activity-dialog-1105.md`）
- 邀請鎖頭樣板 `gf2-invite-locked.png`（similar 0.90）用來把「鎖住」和「失敗」分開記 log（`Invite locked`；未 live）。
- 單跑 runner 發生例外時會放鎖但不會 `ExitAPP()`，要自己補跑 `ExitAPP`。

## 2026-12-11 /game-fix --all gf2 取得的運作知識
- **CRD「重新載入」小視窗**：遠端桌面網頁轉圈太久時，頁面會跳深灰底小視窗「作業時間過長…」＋「重新載入」鈕，蓋住畫面，OpenRemote 後面的圖都找不到而卡住（12-11 約 12 分鐘）。`utility.py` 的 `OpenRemote()` 開頭先呼叫 `CrdReloadToastNew()`，用樣板 `libs\utility.sikuli\CrdReloadToast.png` 找到就點掉。使用者原話：「CRD 的「重新載入」我記得在原本的 utlity openremote 裡面是會去點擊的」。**點擊分支尚未 live 驗證**（需等下次自然出現）；`utility.py` 為共用庫，改動只加在 OpenRemote 開頭一個呼叫。
- **LivingRoom 每日「進休息室一次」完成判斷**：除了 `LRDailyDone.png`（已完成勾），also 認 `LRDailyClaim.png`（紅字「領取」，代表已進過、獎勵待領）為「已完成，跳過」。沒認這張時會重進、重試約 12 分鐘（12-11 實測）。最後版單跑 14:07 `LivingRoom_Daily enter already done, skip`。
- 調度室一鍵領取（`OpsClaimNew`，state flow OpsRoom→Claim→Confirm）：不建 `GF2Send` 就會整輪重跑約 50 分鐘，所以失敗不放棄（2026-12-13 起無次數上限，見下方同日改動）。
- **OpenRemote→啟動器間隔**：NAS 11-15～12-09 n=116，範圍 8–74 秒、p90 60 秒；12-11 的 81 秒屬自然波動，不是新症狀。

## 完成檔語意（2026-12-11 review 修正）
- `Detail\GF2_GF2Send_<日期>_Log.txt`：只代表「調度室一鍵領取已完成」，建於 `GF2.py` 領取確認後（例：11:49:55）。**不是**整輪完成。
- `Detail\GF2_GF2_<日期>_Log.txt`：整輪完成檔，建於 `GF2_End`（今天 17:09:05）。排程器判斷「今天是否已跑完」用的是這個（`game-scheduler.ps1:395` `Get-FinishSemPath "GF2" 5`）。
- 判斷「今天排程跑完沒」要看 `GF2_GF2_*`，不能看 `GF2Send`。

## 2026-12-13 /game-fix --all gf2 改動（待排程輪驗證者另標）
- 調度室一鍵領取（`OpsClaimNew`）：派遣一次約 20 小時、領取每天要完成一次（使用者 2026-12-12：「因為昨天12點才收獎勵，他要20小時才會完成，我需要每天完成一次，所以才會沒有收到當天就不會完成」）。沒有「一鍵領取」且看到派遣倒數進度條（`gf2-dispatch-countdown-bar.png`，相似度 0.97）→ 回 `countdown`，不重試、不重開機、不建 `GF2Send`，先做其他內容，`ExitAPP()` 前再領一次；仍在倒數就不建完成檔（排程器再跑）。
- MissionPVP（`MissionPVPNew`，state flow List→Pick→Prep→Battle；舊 `MissionPVP` 保留中）：12-11 空轉成因＝勝利後「挑戰成功」標記晚出現，選到已打過的卡，進場迴圈不再回頭檢查 → 現在迴圈內每圈檢查，已打過就重選；門票 0/3（`gf2-pvp-ticket-0of3.png` 0.95）直接結束；進場 10 圈失敗不再當成「次數用完」，回列表重試。
- 澆水（`LivingRoomWater`）：走不到澆水步驟（逾時）→ `BackTitle` 重進休息室重試，累計 15 分鐘重開遠端機（使用者 2026-11-12：「我接受逾時重試，不接受逾時跳過」）。
- `GetSpeEnergy`、`EventCoinSpendNew` 已是主流程唯一版本（舊版移除）。
- 復原重試（2026-12-13，取代上面同日「進場 10 圈」以外的舊次數敘述）：`OpsClaimNew`、休息室每日進入、澆水、MissionPVP 失敗都 `BackTitle` 重試，累計 15 分鐘沒成功就重開遠端機（共用 `RebootIfStuck`）。MissionPVP 只以三勾完成／門票 0/3／刷新用完結束，不設勝場或嘗試次數上限。

## 武器配件清理規則（使用者裁示）
- 判斷順序（2026-12-08）：精調 → 留；最想要組合齊全 → 留；槍口缺攻擊加成或爆擊傷害／槍身缺攻擊加成 → 丟；攻擊加成 < 3.4 → 丟；其餘留；讀不清楚 → 留。最想要：槍口 攻擊+暴擊+攻擊加成+暴擊傷害；槍身 攻擊+暴擊+攻擊加成。
- 本輪範圍：槍口全部＋種類「異位打擊」的槍身，其他種類槍身不清（位置仍不夠再進一步清）。
- 前端鋒刃套用槍口規則（2026-12-14 答 AskUserQuestion「套用槍口規則（建議）」）。
- 解鎖清單經使用者確認前不解鎖；沒上鎖的配件會被「批量拆解」一起拆掉。
- 審核清單與判讀工具：`runtime/weapon-attachment-1208/full-1213/`。