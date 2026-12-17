# 單人突襲：依天數自動處理前置關卡（功能擴充需求）

狀態：todo（**已實作並接進主流程**：`PersonalChallengeNew`，11-13 起；此行 2026-11-22 更正，舊寫「未動工」是過時標頭）｜日期：2026-11-12｜來源：使用者口述

## 現況（使用者說明）
- 單人突襲目前只做：在桌面發現有圖示時進入，打 LV7 快速戰鬥三場。

## 需求（使用者原話整理）
- 擴充功能，讓前置場次也能自動處理。活動開放後依天數：
  - 第一天：打 LV1、LV2、LV3
  - 第二天：打 LV4、LV5、LV6
  - 第三天：LV7 打一場，其餘兩場用快速戰鬥
  - 第四天起：每天快速戰鬥三場，即完成每日點擊

## 事實／待確認（以原始碼為準，尚未驗證）
- 事實：Nikke.py 目前沒有名稱含「單人突襲／SoloRaid」的函式；最接近的是 `PersonalChallenge()`（Nikke.py:1378，桌面圖示 `1777952328863.png` 偵測後進入、點 `1777952939562.png` 後 `GetRewardClick()`）。
- 不能說：`PersonalChallenge()` 就是使用者說的「單人突襲」——尚未確認，動工前要先問／對照畫面。
- 待確認：①如何得知今天是活動第幾天（畫面上看哪個標記？不能只靠日期推算）②LV1–6 是否須正式打（非快速戰鬥）與隊伍編成、失敗處理 ③「第三天 LV7 一場」與「快速戰鬥」是不是同畫面的兩種按鈕 ④是否需新樣板圖（各關卡選單、LV 標籤）。

## 動工前流程
走 `/game-fix`（新函式 `XxxNew` 並存，接進主流程需使用者許可；先 known-good 快照）。

## 待裁示
無（需求已確定；細節待動工時用畫面證據確認）。

## 2026-11-12 PersonalChallenge() 修復（/game-fix）

事實（log＋截圖，已封存 `\\192.168.14.14\OldData\game-fix\nikke\2026-11-12\PersonalChallenge\`）：
- 18:10 起 `not detact`：桌面被活動公告彈窗（方舟全貌）蓋住，截圖 181039 可見單人突襲圖示在彈窗後面。
- 彈窗關掉後仍 `not detact`：舊圖示樣板 `1777952328863.png` 比對不到當前圖示（圖示右上角現有紅點）。已用關窗後的截圖重切新樣板 `1793000000015.png`，並新增關閉鈕樣板 `1793000000014.png`。
- 18:33 那輪開機後彈窗疊了三層（方舟全貌／公告列表／公告內頁），單點一次 X 關不完 → 關窗改成最多 5 次迴圈，找不到 X 即停。
- 18:41 實跑：偵測成功（`detact`），進入單人突襲畫面（截圖 184124：只有 LV1 解鎖、挑戰次數 3/3、快速戰鬥灰色不可按）→ 原 LV7 快速戰鬥路徑走不下去，log `not enter`。
- 此為活動第一天狀態，與「依天數處理 LV1–6」需求（上節）相符：今天必須正式打 LV1，快速戰鬥還不能用。

已驗證（live）：關窗（第一層）、圖示偵測、進入單人突襲畫面。
不能說：①`end` 路徑（快速戰鬥 → 進行戰鬥 → GetRewardClick）今天客觀上無法驗證（快速戰鬥灰色），等活動後幾天才能實測；②多層彈窗迴圈（>1 次）本次沒有再出現，未實測，只有 18:33 那輪的截圖證據；③11-10／11-11 的 `not detact` 是否同因，沒有畫面證據。
規則 10：本函式 timeout 出口（`sec=14` wait Failed 後仍往下走）未改動，只記錄；`exists(進行戰鬥)` 失敗走 `not enter` 屬條件客觀上做不到。
6A：dup-check 無涉及本次新增程式碼的重複（唯一一筆是被拔除的 #DBG 截圖）。
已拔除 #DBG／#TMP；舊樣板 `1777952328863.png` 保留（IDE 的 Nikke.html 仍引用）。
待裁示：①是否動工「依天數打 LV1–6」新函式 `PersonalChallengeNew`（見上節待確認 4 點）；②關窗迴圈要不要改放進共用 `BackTitle()`（改使用者程式碼，需許可）。

## 2026-11-12 晚 PersonalChallengeNew 實作進度（/game-fix，新函式未接主流程）

事實（live，log＋截圖，Nikke.py `PersonalChallengeNew`／`SoloRaidEnter`）：
- 已驗證：關彈窗（1～2 層，需 ...014／...019 兩種 X 樣板）、進突襲、狀態偵測（team／challenge）、挑戰→確認→進入戰鬥→自動戰鬥→點結算（...020）→ENEMY DEFEATED 確認（...021／...022）；LV1→LV3 連續自動推進，LV4 解鎖，今日 3/3 用完。
- 灰色「挑戰」鈕與紅色比對分數都約 0.95（22:39～22:40 三次 score 0.948/0.953/0.954），模板分不開；點灰鈕不會出確認窗（...017 wait Failed ×3，各重試一輪，無副作用）。
- 改用「剩餘挑戰次數 0/3」樣板 ...023 判斷用完：22:48:16 log `attempts used up 0/3`，沒有點灰鈕，ExitAPP 22:49:18、鎖 22:49:26 釋放（live 驗證負向案例）。
- 迴圈（每輪打完回主畫面，以 ...023 判斷是否還有次數）已寫入，但「一次跑多輪」今日因次數用完無法實測，待計數刷新（畫面約 5h20m）後驗證。
- 檔尾 `#TMP` 三行測試切換已註解掉（22:50），正式流程恢復；要再測時取消註解那三行。

不能說：①多輪迴圈、LV4～6（第二天組隊）、LV7、快速戰鬥路徑、天數偵測尚未驗證。②`exists(...016)` 在灰色時仍命中，所以「挑戰」鈕偵測不能單獨當「可按」依據。
獨立症狀（各自分開，不編因果）：run10 結算等待時畫面是編隊畫面（原因不明、後兩輪未重現）；首次點挑戰未出確認窗一次；進入時 state 空白約 2 分鐘；BackTitle 沒有「TOUCH TO CONTINUE」標題頁處理；彈窗層數晚出現。
待裁示：①`PersonalChallengeNew` 接進主流程（需許可）；②彈窗關閉迴圈是否移進共用 `BackTitle()`（改使用者程式碼，需許可）；③第二天 LV4～6 隊伍編成（目前用預設自動隊伍）。
殘留待收尾：`#DBG`（PCNewA／PCNewR 截圖與 score log）、測試截圖封存 OldData、6A dup-check（`SoloRaidEnter` 關窗迴圈與 `PersonalChallenge` 重複，只記候選抽取）。

### 2026-11-12 22:55 補記（/game-fix 單人突襲）
- 6A dup-check：`PersonalChallengeNew`、`SoloRaidEnter` 皆「no duplicate blocks >= 4 lines」，無新增重複（先前記的「與 PersonalChallenge 關窗迴圈重複」以工具報表為準：無）。
- 隊伍：程式只點「進入戰鬥」，沒有任何改隊伍動作；221600_PCNewG0 截圖顯示遊戲帶出 TEAM SET 01（五人 708 級）。使用者 11-12 晚指出隊伍早已排好 → 第二天 LV4～6 的「隊伍編成」待裁示作廢，直接用遊戲預設帶出的隊伍。run10 編隊畫面原因仍不明（不能說它改了／沒改隊伍）。
- 阻擋：挑戰次數 0/3，畫面刷新計時約 5h20m（22:39 讀到）→ 約 04:00 後才能實測多輪迴圈；此前 #DBG 先保留，不收尾。


## 裁示結果（2026-11-13，/game-fix --all）
使用者回答：「放進每天流程」。做法：`PersonalChallengeNew` 接進主流程（已由此裁示許可），走 /game-fix：快照→接線→實跑確認；只接已驗證的部分，Day 3+ 邏輯仍未設計。`待裁示` ①已裁示。

## 修改記錄與實跑結果（2026-11-13 22:31～22:39，/game-fix --all 階段 C 第 1 條）
- 動作：主流程 PersonalChallenge() 改為 PersonalChallengeNew()（依使用者 11-13 裁示「放進每天流程」）；舊函式 PersonalChallenge() 保留未刪（規則 6）。檔尾 toggle 已改回註解，PersonalChallengeNew 內 4 處 #DBG（_PCNewA／_PCNewR／challenge score log）已拔除。known-good 快照：D:\GameKnownGood\Nikke\2026-11-13_2225。
- 單跑實跑（PersonalChallengeNew() → ExitAPP() → exit(0)）：log 22:31:13 PersonalChallengeNew_Start → 22:37:30 state （空，第一次進入未偵測到狀態）→ 22:37:31 etry enter 1 → 22:37:47 state challenge → 22:37:51 ttempts used up 0/3；22:38:57 ExitAPP_Start；22:39:06 鎖已刪除。
- 事實：今天挑戰次數已是 0/3（前面測試用掉），本輪沒有進入戰鬥。**本輪實跑只驗證到：開遊戲→進突襲畫面→狀態偵測→次數用完的判斷→ExitAPP**；多輪戰鬥（挑戰→確認→進入戰鬥→結算→ENEMY DEFEATED）沒有在這次實跑看到，只有 11-12 的實跑截圖／log 證據。
- 不能說：「每天自動跑單人突襲已確認成功」——戰鬥段在新刷新期（04:00 後）第一次排程跑才算再次實證。
- 新發現：第一次進入 state 為空（22:37:30），靠既有 retry 迴圈第 2 次成功；耗時約 6 分鐘（含登入遊戲），尚未判斷是否為 launcher 登入延遲。
- 規則 10：函式內 reak（確認／進入戰鬥／結算 wait 失敗）會回到外層 _try 迴圈重進，最多 3 次；3 次都失敗才結束，之後由 BackTitle() 既有 15 分鐘升級路徑處理，不另設跳過。
- 6A：dup-check.ps1 -Function PersonalChallengeNew 無重複；既有 SoloRaidEnter 關窗迴圈與舊 PersonalChallenge 重複，只記候選，不抽。
- 步驟 9：測試截圖 9 筆（PCNewA*、*_1793000000017.p.png）已依規則 9 封存到 \\192.168.14.14\OldData\game-fix\nikke\2026-11-13\Detail\，MANIFEST.txt 已寫。
- 待觀察：明早排程第一次跑 PersonalChallengeNew，確認 log 出現 click challenge→click defeated confirm 等戰鬥事件；Day 3+ 邏輯尚未設計。

## 更正與修復記錄（2026-11-14 16:42～17:05）

**更正**：上一段（2026-11-13 22:31～22:39）所寫「今日挑戰次數已用完 0/3」是**誤判**。證據：NAS `2026-11-13\Detail\223747_PCNewA1.png` 顯示「剩餘挑戰次數 3/3」。11-13 22:37 與 11-14 05:42 的 `attempts used up 0/3` 都是樣板 `1793000000023.png` 誤配 3/3，導致 `PersonalChallengeNew` 跳過戰鬥；11-13、11-14 兩天單人突襲都沒打。

**根因**：該樣板只裁「數 0/3」，預設相似度 0.7 時 3/3 也過。
**修法**：兩處（戰前判斷、每場戰後判斷）改 `exists(Pattern("1793000000023.png").similar(0.5),..)` 取分數，`>=0.97` 才算用完。
**實跑（11-14 16:58～17:05，單跑 PersonalChallengeNew）**：打了 3 場（click challenge / confirm / enter battle / result / defeated confirm 各 3 次）；比對分數 3/3=0.95、2/3=0.91、1/3=0.766、0/3=0.995，戰後 `state ""` 正常收尾；ExitAPP 完成、鎖已釋放、exit 0。known-good 快照 `D:\GameKnownGood\Nikke\2026-11-14_1642`。
**收尾**：本函式 #DBG／#TMP 已拔、檔尾開關已改回註解；dup-check 本函式無重複；本次無測試截圖需封存。
**不能說**：3/3 的 0.95 與門檻 0.97 差距不大，仍待正式排程日實跑再觀察分數；單人突襲「第 3 天以後」邏輯仍未做。
**待裁示**：無。

## 裁示結果與現況查證（2026-11-22 /game-fix --all 階段 B）
- 使用者問「之前做的你搞丟了？」：**沒有丟**。`PersonalChallengeNew`（Nikke.py:1510）在主流程，11-13 接入、11-14 修 0/3 樣板、11-18 加換隊伍；11-18 log 有連打 5 輪紀錄。是本 item 標頭沒更新，我盤點時只看標頭而誤判為「未動工」。
- 現況（log 事實）：11-19 起每次排程（11-19 05:30／01:06、11-20 05:27／20:36、11-21 12:09、11-22 05:47／20:42）都是 `SoloRaidEnter detact` → `state `（空）→ `retry enter 1~3` 後結束，沒有 `click challenge`／`click enter battle`。畫面證據：尚無（`exists` 探測失敗不留截圖）。
- 不能說：11-19 起為什麼 state 空（活動結束／畫面改版／其他）；快速戰鬥路徑（第 4 天起）有沒有實作——**程式內沒有快速戰鬥分支**。
- 階段 C 處理：單跑 `PersonalChallengeNew`，在 state 空時取證畫面再判斷。待裁示：無。

## 2026-11-22 /game-fix --all 階段 C 第 2 條：11-19 起 state 空白的原因（live 取證）
**事實**：22:03:23 單跑 `PersonalChallengeNew` 重現（`SoloRaidEnter detact` → `state ` 空 → `retry enter 1~3`），截圖 `220323_PCNewEmptyState.png`（封存 `\192.168.14.14\OldData\game-fix\nikke\2026-11-22\Detail\`）＝遊戲畫面「RAID RESULT／單人突襲最終排名 30.50%」賽季結算頁，下有「獎勵資訊」「突襲排名」兩鈕、獎勵物品 ×700。單跑 ExitAPP 22:05:37、鎖 22:05:55 已釋放、無 Exception。
**判斷**：該期單人突襲已結束（11-19 起每輪都落在結算頁），桌面圖示指向結算頁而非挑戰頁，函式客觀上無可打；每輪空耗約 3 分鐘（state 偵測 ~90 秒＋retry 3 輪）。不是樣板壞掉。
**不能說**：①「獎勵資訊」裡是否有要領的獎勵（沒點過）；②下一期開放時間與畫面；③第 4 天起快速戰鬥路徑仍無程式碼也無畫面證據。
**動作**：不改碼（沒有可驗證的新行為，加偵測分支＝憑空猜）。測試碼 #TMP／#DBG 已拔、檔尾切換已還原（grep 0）、截圖已封存、known-good 快照 `D:\GameKnownGood\Nikke\2026-11-22_2156`。
**待觀察**：新一期開放後第一次排程輪，看 log 是否出現 `click challenge`；並於結尾詢問是否要為結算頁加「看到就直接離開、省 3 分鐘」（屬優化，需你同意）。

## 2026-12-04 /game-fix --all nikke 現況
12-02～12-04 `SoloRaidEnter_not detact`＋`no entry icon, event not open`，約 20 秒就跳過（不再有 11-22 的 3 分鐘空耗）。等下一期開放。

## 2026-12-12 /game-fix --all 查證
12-10 晚起 SoloRaidEnter 進得去（見 todo-2026-12-10-solo-raid）；結算頁省時屬優化，未做。

觀察檢查：起算=2026-12-13 天數=2 事件=click.challenge
