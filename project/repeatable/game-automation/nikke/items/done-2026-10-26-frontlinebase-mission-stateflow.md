# 2026-10-26 FrontlineBase 派遣收／派遣改 state flow（各跑一次）

**優先度**：高（新函式已建、尚未收尾）
Contract：`plans/nikke-20261026-frontlinebase-mission-stateflow/`（QA 第 5 輪 APPROVED）。

## 事實
- 使用者指令（10-26）：`FrontlineBase()` 內 MissionComplete／MissionSetOff 原本各連呼叫兩次（以前不穩定），改成 STATE FLOW、各跑一次。
- Nikke.py 新增（舊函式 `FrontlineBaseMissionComplete`／`SetOff`／`EnterBase` 逐字未動）：`FrontlineBaseMissionNewSeen/Enter/Open/Recover/Lock`、`FrontlineBaseMissionCompleteNew`（FLOW：Enter→Open→Claim，3 步）、`FrontlineBaseMissionCompleteNewClaim`、`FrontlineBaseMissionSetOffNew`（FLOW：Enter→Open→SetOffAll→Confirm，4 步）、`...SetOffNewAll/Confirm`。共 90 行，位於 `# game run` 之前。
- 改寫時對照原函式發現並處理：(1) `CheckDailyFinish('NikkeBaseMission',"Complete not found"/"SetOff not found")` 的 action 不在 common.py 支援清單，只寫一行 `Invalid CheckDailyFinish action`、沒設標記 → 新函式改用 `savelog`；(2) `FrontlineBaseEnterBase()` 失敗 10 次仍 `return True` → 新 Enter 步驟自己再 `exists` base 錨點，沒出現就截圖並回 False。
- 單跑（暫時資料夾 `NikkeMissionFlowTest.sikuli`，已刪；不動 Nikke.py 檔尾）：
  - Complete：17:36:25 起。`unknown stage`→recover→`detect Enter`→`run Open`→`run Claim`，17:37:45 `[pic_click][exist] Found: 1778775109767.png`（全部領取）、後續 GetRewardClick 兩次點擊，17:38:00 建立當日標記（`1775808291132` 無派遣任務圖出現），`Result True`，無 Exception。→ 終態 S（log 互證；成功路徑未截圖，符合不塞 Detail 的規定）。
  - SetOff：標記被 Complete 建立後會走 `finish` 略過，故還原標記（刪除測試新建的標記檔）再單跑。17:40:40 起，`Open: no claim/setoff button`、`SetOff not found`（`1722241011030` Not Found 14 秒），`Result True`。另一次只開派遣頁截圖（`Detail\174544_MissionFlowTest.png`）：派遣目標 0/15、「目前沒有可進行的派遣任務」、全部派遣／全部領取皆灰。→ 終態 U（今日客觀無可派遣）。
  - 測後當日標記檔不存在（與測前一致）；lock 已釋放；測試中無 RebootRemote／RunCMD Fail。
- 接線：只接 Complete——`FrontlineBase()` 兩行 `FrontlineBaseMissionComplete()` 改為一行 `FrontlineBaseMissionCompleteNew()`；SetOff 維持舊的兩次呼叫（未取得成功事件）。與快照 `D:\GameKnownGood\Nikke\2026-10-26_1728\` 比對：除兩個診斷函式被使用者先前指示移除的 58 行外，差異恰為新增函式 90 行＋該處 −2／＋1；行數 1671−58+90−1=1702 與現行相符；`#TMP|#DBG` 命中仍為既有兩行（現在 :1179、:1185，僅因上方行數少 1 而位移）。
- CapturePic：本次新函式內 1 筆（`_BaseMission<步驟>Fail`），保留理由：Enter／SetOffAll 兩步失敗時才有畫面證據；只在異常路徑觸發。

## 不能說
- 兩個新函式已完成確認——排程實跑尚未驗證；Complete 只有今日一次 S，SetOff 只有 U（未見過實際點「全部派遣」＋「派遣」確認彈窗）。
- Open 步驟的「無事可做」與「派遣頁沒開成功」在 log 上不可分（兩者都印 `Open: no claim/setoff button`）；今日只靠截圖確認前者。
- 第一次 SetOff 單跑結尾沒有建立標記，但稍後另一次單跑時同畫面 `1775808291132` 相似度 0.96 命中；原因（時序或畫面尚未更新）未查，不當成異常。
- 兩個舊 `Invalid CheckDailyFinish action` 呼叫被去掉，行為上等同原先（原本也沒設標記）。

## 待裁示
- SetOff 要等有可派遣任務的日子再驗一次 S 才接線？（目前未接線，仍是舊函式連呼叫兩次。）
- Complete 接線後是否要觀察幾天排程再結案（看 `FrontlineBaseMissionCompleteNew_Result` 與 `BaseMission*Fail` 截圖）。
- SOP 7 的 `ExitAPP()` 沒有執行：遊戲在測試後仍開著，且今日 Nikke 排程已完成、不需要關遊戲；未動使用者環境。
## 2026-10-27 追加（`/game-log-review NIKKE`）
### 事實
- Nikke.py:748–749 仍連呼叫舊 `FrontlineBaseMissionSetOff()`；10-27 04:13:41 因此印 `Invalid CheckDailyFinish action: SetOff not found`（原始碼 Nikke.py:441 把訊息字串當 action 傳入）。該行不是新異常，與上文「舊函式 action 不在支援清單」同一處。
### 不能說
- 不能說 SetOff 新函式的驗證狀態有變（今天沒跑）。
### 待裁示
- 無新增（沿用上方待裁示）。
## 2026-11-08 追加（使用者：派遣取消註解 → 指出我沒查歷史）
### 事實
- 11-08 使用者說「派遣被我註解掉了，幫我取消註解」。快照 `D:\GameKnownGood\Nikke\2026-11-08_1034` 的 `FrontlineBase()` 內 `FrontlineBaseMissionSetOff()` ×2 為註解狀態；我取消註解後（快照 `2026-11-08_2312`）仍是**舊函式連呼叫兩次**，並回報「原本就連呼叫兩次、照原樣還原」。
- 使用者回應「在搞笑嗎」「為什麼沒有去查舊版到底是什麼被註解掉」「qa-execution-mode 也有說要主動查」。我只對照當日快照，沒往回查歷史與既有 item，是我的疏漏。
- git（`D:\GitData\game-automation.git`）歷史：07-20 初始備份為啟用的兩行；07-25 `1173c94`（MissionSpe 換圖 commit，內文未提派遣）被註解；07-29 `34a08d8` 內文寫「FrontlineBaseMissionSetOff()取消註解(確認完畢)」；11-08 快照又是註解（該次註解不在 git，最後一筆 Nikke.py commit 為 10-08）。
- 本 item 10-26 已有使用者指令：MissionComplete／MissionSetOff 原本各連呼叫兩次（以前不穩定），改成 STATE FLOW、各跑一次。Complete 已接線為 `FrontlineBaseMissionCompleteNew()`；SetOff 新版 `FrontlineBaseMissionSetOffNew()`（Nikke.py ~1657）建好但**未接線**（當日只拿到 U：無可派遣任務）。10-27 log 另有舊函式 `Invalid CheckDailyFinish action: SetOff not found`（舊函式把訊息字串當 action 傳入）。
- 因此 11-08 的連呼叫兩次舊版，與 10-26 裁示（SetOff 也改成新版、各一次）不一致。
### 不能說
- 不能說 11-08 之前註解掉的原因：git 與 item 都沒記載是誰、為何註解。
- 不能說 `FrontlineBaseMissionSetOffNew` 已驗證（仍只有 U，沒見過實際點「全部派遣」＋確認彈窗的 S）。
- 不能說兩次舊版呼叫現在可用：未實跑。
### 待裁示
- 已由使用者 11-08 的質疑隱含裁示為「依 10-26 指令，派遣改用新版、一次」；實際接線與取捨在 /game-fix 流程中執行，S 驗證若今日客觀不可（無可派遣任務）則依 game-fix「條件做不到」規則回報、不當成完成。

### 2026-11-08 處理結果（/game-fix）
- 改動：`FrontlineBase()` 派遣兩行舊 `FrontlineBaseMissionSetOff()` → 一行 `FrontlineBaseMissionSetOffNew()`（Nikke.py ~751，含一行註解指向本 item）。改動前快照 `D:\GameKnownGood\Nikke\2026-11-08_2321`。
- 驗證（排程實跑，非單跑；鎖被排程佔用，單跑沒機會）：23:27:36 `Mission-Set-off` → `FrontlineBaseMissionSetOffNew_Start` → 23:27:53 `FrontlineBaseMission_SetOff not found` → 23:28:04 `FrontlineBaseMissionSetOffNew_Result True`；無 Exception；舊的 `Invalid CheckDailyFinish action` 沒有再出現。
- 終態＝U（今日無可派遣任務／`1722241011030` 14 秒內沒找到），**不是 S**：仍沒看過實際點「全部派遣」＋確認彈窗。這輪走 U 路徑沒留截圖證據（正常路徑不截圖）。
- 不能說：SetOffNew 已驗證成功路徑；不能說已修復。
- 待裁示：等有可派遣任務的日子，看 log 有無 `SetOffAll`／`Confirm` 步驟與 `Result True` 才能升為 S；之前 11-08 白天註解掉的原因仍不明（使用者未說）。
- 收尾：本次沒有自己單跑，無 ExitAPP／殘留鎖；沒有加 `#DBG`／`#TMP`／CapturePic；未新增測試截圖；dup-check：本次只改一行呼叫，無新增片段，未跑。

## 2026-12-04 單跑副作用處理
- 11:14 單跑 `FrontlineBaseMissionComplete` 時畫面顯示「目前沒有可進行的派遣任務」（`1775808291132.png`），建立了當日完成檔 `Detail\Nikke_NikkeBaseMission_2026-12-04_Log.txt`；留著會讓當晚排程的領取與派遣兩步都跳過（11:14 時仍在進行中的派遣會晚到隔天 04 點後才領）。
- 已移除該完成檔（備份在 session scratchpad），讓晚班照常執行。

## 2026-12-08 結案
- 12-01～12-08 早班每天 `SetOffNew_Result True`；12-08 Detail log 看到成功路徑（04:22:57 全部派遣 `1722241011030`、04:23:01 確認 `1722241043796`）。
- 晉升（規則 11）2026-12-08：舊函式刪除、`New` 正名、log 字串跟著去掉 `New`；編譯通過，正名後尚未排程實跑。備份 `D:\GameKnownGood\Nikke\2026-12-08_1210`。
