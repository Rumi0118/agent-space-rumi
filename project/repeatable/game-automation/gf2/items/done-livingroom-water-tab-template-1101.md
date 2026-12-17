# todo — `LivingRoom()` 澆水：11-01 排程首輪 栽培分頁(`1793420300001`)、澆灌(`1793420300003`) 兩個 wait 都 Failed，今日未澆水

狀態：open（純事實；成因只有畫面推論，未驗證）
發現日期：2026-11-01（`/game-log-review gf2`，第十四次）
關聯：[[todo-livingroom-break-room-not-enter-120s-wait]]（10-31 追加：澆水流程是當天加的）

## 事實

- 11-01 早班（Start 08:00 前後，Start/End 1/1）`LivingRoom()` 澆水區塊：
  - 08:00:59 `[pic_click][wait] Failed: 1793420300001.png`（栽培分頁）
  - 08:01:15 `[pic_click][wait] Failed: 1793420300003.png`（澆灌）
  - 08:01:41 `LivingRoom_Water end`（流程照走完，沒有例外）
- 截圖 `Detail\080059_1793420300001.p.png`（已開圖）：F2 面板已經停在「栽培」分頁（該分頁為選中外觀）。10-31 製作的樣板 `…001` 是**未選中**外觀，所以比不到。
- 截圖 `Detail\080115_1793420300003.p.png`（已開圖）：畫面仍是載入中的房間視角，沒有澆灌按鈕。
- 因為 08:00:59 的失敗之後仍有 `前往`(`…002`) 的步驟，log 沒有對應 Failed，不知道 `…002` 是否點到、澆灌頁何時才進入場景。
- 澆水效果：11-01 這輪沒有任何畫面證據顯示今日已澆水。

## 不能說

- 面板「記住上次分頁」只是 10-31 偵察時的觀察，未證實；11-01 面板直接開在栽培是事實，原因未證實。
- 澆灌 Failed 的原因是「載入太慢」還是「前往沒點到」未判定（只有一張載入畫面）。
- 兩個 Failed 是否互相獨立未判定（第一個失敗不一定造成第二個）。

## 待裁示

- 樣板處理候選：(a) 另取「已選中」外觀的栽培分頁樣板，與現有並用；(b) 先判斷是否已在栽培分頁再決定點不點（分支，不是把 wait 改 exist）。
- 澆灌前等待候選：`前往` 後先等場景載入完成的標記再找 `…003`，而不是延長 `sec`。
- 動手前依 AGENT 規則 9 需使用者允許，並過 `sikulix-maintain-checklist` 11 組。

## 2026-11-01 追加（同日第二輪 11:08:37 起，`/game-log-review gf2` 再跑）

事實：
- 11:17:08 `Failed: 1793420300001.png`（栽培分頁）再現；11:17:44 `Water end`；11:18:34 `Break room end`。這輪**沒有** `…003` 澆灌的 Failed。
- 截圖 `111708_1793420300001.p.png`（已開圖）：F2 面板在栽培分頁（選中外觀），畫面顯示「今日未澆水」＋「前往」鈕，與早班同樣停在栽培分頁。
- 同一天兩輪栽培樣板都 Failed（2/2），第一輪另有澆灌 Failed、第二輪沒有。

不能說：
- 第二輪沒有澆灌 Failed，不等於澆到水：`Water end` 無條件印，沒有澆水後的畫面證據。
- 兩輪差異（澆灌失敗與否）原因未判定。

待裁示：沿用上節；多一項：栽培分頁每次都已預設選中，是否直接略過該點擊。

## 2026-11-02 追加（`/game-log-review`，使用者回報「剛剛檢查沒有澆水」）

事實：
- 使用者 11-02 回報：到遊戲內檢查，沒有澆到水（使用者觀察，記為事實）。
- 11-02 早班（Start 06:44:21、End 07:47:37，1/1）：06:53:50 `Failed: 1793420300001.png`（栽培）、06:54:05 `Failed: 1793420300003.png`（澆灌）、06:54:29 `Water end`、06:55:06 `Break room end`。與 11-01 早班（08:00 兩個都 Failed）同型。
- 截圖 `065350_1793420300001.p.png`（已開圖）：面板在栽培分頁（選中外觀），顯示紫陽花 40/90、栽培天數 10 天、「今日未澆水」紅字＋「前往」鈕；表示 06:53 當下確實尚未澆水。
- 截圖 `065405_1793420300003.p.png`（已開圖）：全螢幕載入畫面「武器室通道 移動中…99%」，沒有澆灌鈕；即 `前往` 之後場景還在載入，15 秒後 `…003` 比對失敗。
- 11-01 晚班（19:19:21～20:14:53）：19:28:30 `Water end`，該輪澆水區塊**沒有** Failed（無截圖）；但沒有任何畫面證據顯示當時澆到水。
- 累計 Failed 紀錄：栽培樣板 11-01 早／11-01 午(11:17)／11-02 早 皆失敗；澆灌樣板 11-01 早、11-02 早失敗（載入中）。

不能說：
- 澆灌失敗的原因是否只有「載入太慢」：兩輪都只有載入畫面，`前往` 是否點到仍未判定。
- 11-01 午／晚兩輪沒有澆灌 Failed，不代表當時澆到水（`Water end` 無條件印）；使用者 11-02 的檢查只能說明至少 11-02 早班沒澆。

待裁示：沿用上方兩節（栽培分頁樣板／略過點擊；`前往` 後等場景載入完成標記再找澆灌）。無新增。


## 2026-11-02 追加（`/game-fix` 今日未澆水：state flow 並存新函式）

事實：
- 動手前已做 known-good 快照 `D:\GameKnownGood\GF2\2026-11-02_1021`（230 檔）。
- 新增 `GF2.py` `LivingRoomWaterNew()`（OpenPanel → TabPlant → Go → Pour 的 run_flow；舊 `LivingRoom()` 與主流程未動、尚未接線）；新樣板 `gf2-water-not-yet.png`（今日未澆水）、`gf2-water-tab-selected.png`（栽培選中外觀）、`gf2-water-panel-close.png`（面板 X），皆從 `065350_1793420300001.p.png` 裁出。測試腳本 `GF2WaterNewTest.sikuli`（觀察期結束後刪除）。
- 第一次實跑 10:23～10:28：`unknown stage` → run_flow 從步驟 0 全跑，TabPlant 的 action 無條件點未選中樣板 → `10:27:42 Failed: 1793420300001.png`（我的程式缺 action 前的存在檢查，已補：已在選中就不點）；之後 Go 等到澆灌鈕、點澆灌，`WaterNew_Result ok=True already=False`。點澆灌後截圖 `102801_WaterNewPoured.png`：全螢幕澆水動畫（植物圖示），**尚無「已澆水」文字證據**。
- 該輪測試腳本結尾 `BackTitle()` 從休息室場景起卡到 10:43:54 `RebootRemote`、10:48:56 `WhileForceBreak_Reboot`，10:52:35 才結束（測試腳本自己的收尾，不是 `LivingRoomWaterNew()` 內；正式流程澆水後走 F3 流程，不走這條）。
- 第二次實跑（驗「今日已澆水」分支與取得已澆水畫面）在等遠端機鎖：10:52:39 別的腳本取得 `RemoteRun_lock`，我的測試排隊中。

不能說：
- 澆水是否真的成功：只有動畫畫面，沒有已澆水文字；待第二輪的 `WaterNewNoNotYet` 截圖或使用者在遊戲內確認。
- 修正後的 TabPlant 守衛尚未實跑。

待裁示：`LivingRoomWaterNew()` 驗證通過後，是否把 `LivingRoom()` 澆水區塊換成呼叫它（AGENT 規則 9，需使用者同意）。

2026-11-02 11:0x 補記：第二次排隊測試已由我結束（PID 9760/1288，未持鎖）；第一次實跑後遊戲停在 GF2 畫面，待持鎖腳本放鎖後再 ExitAPP 收尾。第二輪驗證（已澆水畫面）取消，之後驗證需避開其他腳本排程時段。

2026-11-02 11:09 補記：我第一次實跑留下的 GF2 畫面擋住持鎖的 Nikke（RunCMD Fail 約 80 秒一筆，10:5x~11:08）；11:09:25 用暫時腳本單跑 ExitAPP() 關遊戲（未動 semaphore），11:09:59 Nikke 的 RunCMD 不再 Fail。教訓：測試跑完必須在同一次動作內 ExitAPP 並放鎖，且啟動前先看鎖／其他腳本排程。暫時腳本 GF2ExitTest.sikuli 已刪。


## 2026-11-02 午間追加：單跑測試與 BackTitle 補離開休息室

事實：
- 11:48 單跑 `GF2WaterNewTest`：`LivingRoom_WaterNew_Result ok=False already=True`（栽培分頁無「今日未澆水」，截圖 `115237_WaterNewNoNotYe.png`；當天 10:28 測試已澆過）。12:07 同結果。
- 11:52 `ExitAPP()` 卡住：畫面停在休息室 3D 場景（左上 Esc／P／M 圖示），`BackTitle()` 沒有處理從休息室離開，持鎖約 10 分鐘、Ankulua 排隊被擋；12:02 我自行結束自己的 java（6972、12676）、接手鎖並手動離開後跑 `ExitAPP`、釋放鎖。
- 使用者裁示後在 `GF2.py` 的 `BackTitle()` 補：Esc＋P＋M 三圖示（`1762055000003.png`，similar 0.75）同時在才按 ESC；按後必須出現「是否離開活動層?」標題（`1762055000004.png`）才點確認（`1762055000002.png`）；每次 BackTitle 最多 3 次；log 標籤 `BackTitle_LeaveLivingRoom`／`LeaveLivingRoom NoDialog`。
- 驗證：12:08（一次成功）與 12:17（第一次 ESC 時畫面是逸趣面板、無標題→`NoDialog`，第二圈成功）兩輪 `ExitAPP` 皆走完、鎖釋放、Ankulua 之後正常接手。
- 12:15 單跑 `LivingRoomWaterNew` 回 `ok=False already=False`：畫面停在「逸趣事件」分頁（未切到栽培分頁）；此次沒有存失敗截圖，成因未查。

不能說：
- 不能說澆水已修復：「未澆水→澆水→已澆水」整段尚未 live 驗證（今日已澆；要等 11-03 05:00 後）。`LivingRoomWaterNew` 尚未接進 `LivingRoom()`（需使用者許可）。
- 12:15 `TabPlant` 失敗的原因未知，與 BackTitle 補丁是兩件事，分開處理。

待裁示：`LivingRoomWaterNew` 接進 `LivingRoom()`；12:15 逸趣分頁失敗是否追查。

暫留（澆水未證明前）：`GF2.py` 兩行 `#DBG` CapturePic、`GF2WaterNewTest.sikuli`、`Detail` 內 `*_WaterNew*` 截圖；查清後依 game-fix 步驟 8、9 拿掉。

## 2026-11-02 晚間 `/game-log-review gf2` 追加（正式排程兩輪）

事實：
- 早班 06:44:21～07:47:37：`LivingRoom()` 舊內嵌澆水段 06:53:50 `1793420300001.png`（栽培分頁）wait-Failed、06:54:05 `1793420300003.png`（澆灌鈕）wait-Failed，06:54:29 仍印 `LivingRoom_Water end`（該標籤在澆水段跑完就印，與是否澆成功無關）。
- 晚班 20:26:44～21:34:21：`Water end` 20:36:51，水段 0 筆 wait-Failed；沒有畫面證據能確認是否澆水成功（`exist` 探測與成功路徑沒有截圖）。
- 白天單跑（我的測試，非排程）：10:27:42 同圖 Failed 後 `WaterNew ok=True`；11:52、12:07 `already=True`；12:15 `ok=False already=False`（停在逸趣事件分頁）。以上已記於午間追加。
- 正式 `LivingRoom()` 仍是舊內嵌版，`LivingRoomWaterNew` 未接線。

不能說：早班 Failed 與午間 12:15 失敗是否同因未知；晚班水段沒 Failed 不等於已澆水；未接線前不能說已修復。

待裁示：`LivingRoomWaterNew` 接進 `LivingRoom()`；12:15 失敗是否先追查。

## 2026-11-03 `/game-fix 澆水，用 state flow`：接線＋單跑 3 次

事實：
- 已把 `LivingRoom()` 內嵌澆水段換成呼叫 `LivingRoomWaterNew()`（使用者 11-03「澆水，用state flow」指示）；內嵌舊段（含 `1793420300001/2/3` 的 wait 點擊）已不在主流程。known-good 快照：`D:\GameKnownGood\GF2\2026-11-03_0932`。
- 單跑 1（09:33～09:37）：`WaterNew_Result ok=False already=False`，`OpenPanel` 步驟失敗（當時沒存截圖，面板沒出現的畫面不明）。
- 單跑 2（09:42～09:45）：`TabPlant` 失敗。log 09:45:42 `pic_click wait Found 1793420300001.png`，但 5 秒後仍未偵測到栽培分頁選中外觀；截圖 `evidence-water-1103/094548_WaterNewTabPlan.png` 顯示面板開在「逸趣事件」分頁（栽培分頁帶笑臉泡泡與驚嘆號標記）。
- 改動：`_TabPlant` 改成沒到選中外觀就再點，最多 3 次（點之前先看是否已經選中）。
- 單跑 3（09:50～09:57）：`TabPlant` 只點 1 次（09:53:48）就切過去 → 09:53:54 `Go` 點到 → 09:54:11 點到澆灌鈕，截圖 `evidence-water-1103/095411_WaterNewPoured.png` 為遊戲「澆灌中……」畫面 → 09:54:27～32 領種植獎勵（`1793420300004/5`）→ `LivingRoom_WaterNew_Result ok=True already=False`、`GF2WaterNewTest_Result True`。`ExitAPP` 走完，09:57:13 鎖釋放；之後只剩排程 Ankulua 的 java。
- 收尾：`GF2.py` 全部 `#DBG` 已拿掉（含先前為 `Break room not enter` 加的 `_BreakRoomNotEnter` 截圖）；`GF2WaterNewTest.sikuli` 已刪；`Detail` 內 `*_WaterNew*` 測試截圖已清（兩張關鍵證據存於 `items/evidence-water-1103/`）。

不能說：
- 單跑 3 證明「未澆水→澆水」在單跑情境成功一次；**正式排程（`LivingRoom()` 接線版）尚未實跑**，不能說已修復，要等 11-04 05:00 後的正式 run 看 `Water end` 前有 `WaterNew_Result ok=True`（或 `already=True`）。
- 單跑 2 失敗的原因未確認：「面板剛開時第一下點擊被吃掉」只是推測，單跑 3 重試機制沒被用到（第一下就成功），重試本身沒有 live 驗證過。
- 單跑 1 `OpenPanel` 失敗原因不明（沒截圖）。
- 11-03 早上的澆水沒做，起因是 `Break room not enter`（見 `todo-livingroom-break-room-not-enter-120s-wait.md`），與本次接線無關；接線沒有處理 not enter。

待裁示：
- `_TabPlant` 的 3 次重試要不要保留（目前保留，理由：點完沒到目標狀態就重試是 state flow 的做法；但成因未證實）。
- `Break room not enter` 是否加 120 秒逾時當下截圖（我加過又照規定拿掉了，需要時再加）。


## 2026-11-03 晚 game-fix：領種植獎勵沒成功（偵察中，未修）
**事實**
- 使用者回報「澆水的領取獎勵沒有成功」，附一張種植畫面（左下角仍有「當前存在可領取的獎勵」＋紅色驚嘆號，盛放值 44、花芽階段）。截圖來自哪一輪、何時拍的不明。
- 09:54 單跑 3 的 log 有點到 `1793420300004/5`（Found），沒有領取後的畫面，不能證明獎勵真的領到。
- 程式碼（`GF2.py` LivingRoomWaterNew 尾段）：澆灌後 `GetRewardClick()` 緊接 `exists(gift,3)`，找不到就靜默跳過，沒有 log、沒有截圖。「澆灌中」動畫（見 evidence-water-1103/095411）會蓋住場景。
- 今天水已澆過（09:54），`前往` 不會再出現，現在無法重現；19:51 遠端畫面由排程 PokeCard 使用中，GF2 正式輪從 18:37 起在排隊。
**不能說**
- 不能說成因是「澆灌動畫還沒結束、3 秒內沒看到領獎鈕」；也不能說是「一鍵領取點了沒生效」。兩者都只是假設，沒有畫面證據。
**做了什麼**
- 在領獎段加 3 個 `#DBG` 截圖：`_RewardGift`（看到領獎鈕時）、`_RewardAfter`（領取流程跑完、ESC 前）、`_RewardNoGift`（有進場景卻沒看到領獎鈕）。
**待裁示**
- 明天（11-04）05:00 後的正式輪若澆水，會產生上述截圖；看完截圖再決定修法，之後拔掉 `#DBG` 並清截圖。

## 2026-11-05 game-log-review 追加（11-04／11-05）

### 事實
- 澆水（正式排程接線版）：11-04 08:33、11-05 06:34 皆 `WaterNew_Result ok=True`，畫面證據＝盛放值 44→48→52、栽培天數 11→12→13（`evidence-reward-1105/`）。11-04 21:40 `ok=False already=True` ＝同一遊戲日已澆過（05:00 換日）。
- 領種植獎勵沒成功，兩天都重現：
  - 11-05：06:34:48 找到「當前存在可領取的獎勵」並點擊，06:34:53 `一鍵領取` Found 並點擊；`GetRewardClick()` 四張樣板 06:35:08～15 全 Not Found；06:35:16 `_RewardAfter` 畫面仍有該提示。
  - 11-04：08:33 `_RewardGift`／08:34 `_RewardAfter`（NAS 存證）同樣仍有該提示。
  - 證據：`evidence-reward-1105/063444_RewardGift.png`、`063515_RewardAfter.png`、`1104_083314_RewardGift.png`、`1104_083341_RewardAfter.png`。
- 禮物點擊與 `一鍵領取` 的 log 都是 Found，但遊戲內獎勵沒領到（Found ≠ 生效）。

### 不能說
- 不知道為什麼沒領到：點禮物之後到點 `一鍵領取` 之間、與點完之後，沒有獎勵面板本身的截圖，不能說是按鈕反灰、需要別的動作、或面板沒開。
- 「動畫 3 秒內沒播完」的舊假設不成立（3 秒時已找到文字、場景完整可見）。
- 11-04／11-05 的 `#DBG` 截圖只證明提示還在，不能說獎勵「永遠領不到」（僅兩天樣本）。

### 待裁示
- 在點禮物後、點 `一鍵領取` 前後各補一張 `#DBG` 面板截圖，先看清面板內容再決定怎麼修。
- 修法候選：點完後檢查提示是否消失，沒消失就狀態導向重試（有次數上限）；或先檢查 `一鍵領取` 是否可按。
- 修完驗證要看到提示消失，才能說修好；`#DBG` 與測試截圖修完後移除。

## 2026-11-05 裁示結果（/game-fix 開工前詢問）
- 使用者原話需求：「澆水頁面 1. 左下角的領取獎勵沒有成功領到 2. 右下角會有邀請人型幫忙照顧花朵，這個也要加入自動點擊處理的內容」。
- 領獎勵：選「先偵察再修」→ 在領取前後補 `#DBG` 面板截圖，單跑看清面板再決定修法；上方 11-05 review 的「待裁示」已裁示。
- 邀請人型：選「點邀請並選第一位」→ 新增處理：點右下角邀請、選清單第一位可選人型並確認。邀請按鈕與選人畫面的樣板圖尚未有，需先偵察截圖。
- 做法：依 AGENT 規則 9，另建 `LivingRoomWaterNew2` 試，不動原函式；接進主流程前再問。
### 2026-11-05 進度（/game-fix）
- known-good 快照：`D:\GameKnownGood\GF2\2026-11-05_1001`（依 11-05 06:xx 完整跑完）。
- `LivingRoomWaterNew()` 加 3 筆 `#DBG` 截圖：`_PlantPage`（進領獎勵前整頁，供找右下角邀請鈕）、`_RewardPanel`、`_RewardClicked`。尚未實跑，**未驗證**。
- 單跑受阻：`RemoteRun_lock.txt` 被佔、NikkeCheck／Ankulua 的 java 在跑（非本 session 啟動，不動它）。等鎖釋放再單跑或看下一輪正式排程的 `Detail` 截圖。
- 邀請人型的樣板圖與選人畫面尚無截圖，需先看 `_PlantPage` 才能裁圖與寫動作。
### 2026-11-05 下午（/game-fix「澆水左下／右下」）
快照：`D:\GameKnownGood\GF2\2026-11-05_1344`。使用者裁示：邀請＝點邀請並選第一位；獎勵＝先偵察再修；接進主流程＝同意（跳過對話未實驗證即接）。

**事實**
- 左下獎勵：舊版點的 `1793420300004.png` 只是文字「當前存在可領取的獎勵」，點它不會開面板。要點左下**禮物圖示**（約 (127,970)，有紅點）；「種植獎勵」面板點後約 1~4 秒才出現。新樣板 `1793600000002.png`（禮物圖示，similar 0.80）。
- 右下邀請：樣板 `1793600000003.png`（邀請鈕）、`1793600000004.png`（選人畫面標題「請選擇一個人形進行邀請」）、`1793600000005.png`（黃色「確認」）。選人畫面第一位預設已選，不用點卡片；邀請鈕第一下可能只高亮、選人畫面沒開，故重試最多 3 次。
- 邀請確認後會播人形對話，不處理就卡在對話畫面（使用者回報 14:2x；單跑時 `ExitAPP`／`BackTitle` 被擋約 12 分，14:30 觸發 `RebootRemote`，14:38 結束）。右上「跳過」樣板 `1793600000006.png`；手動點跳過後直接回澆水場景，沒有再跳確認視窗（證據 `items/evidence/water-invite-dialogue-1105.png`、`water-after-skip-reward-claimed-1105.png`）。
- 邀請完成後鈕變鎖定（「盛放值達75可邀請」，盛放值 52）。
- 今天 06:34 已澆水，故測試時走 `already`；`LivingRoomWaterNew2` 改成已澆水也進場景（獎勵／邀請不依賴澆水）。
- 單跑 log（14:08~14:14）：`Reward claimed`、`Invite confirmed`、`WaterNew2_Result ok=True already=True`；畫面：獎勵領後左下變「再澆灌25天可領取」。
- 單跑還首次遇到 `OpenPanel` 的 F2 沒開（第一次單跑 13:49 flow 失敗）→ 改成重按 F2 最多 4 次。

**不能說**
- 「跳過對話」的程式碼（`_Invite` 內 `1793600000006.png` 迴圈）**未實跑驗證**（邀請鈕鎖定，今天無法再觸發）；不能說已修復。邀請是否每天可用、鎖定何時解除，未知。
- 跳過後是否還有第二段對話／確認視窗，未知（只在手動點時看到一段）。

**狀態**：`LivingRoomWaterNew2` 已接進 `LivingRoom()`（使用者同意）；下一次正式排程遇到邀請可用時，查 log `Invite confirmed` 與之後 `ExitAPP` 是否順利、有無 `Invite pick screen not open`／卡對話。`#TMP`／`#DBG` 已清、測試截圖已清；`LivingRoomWaterNew`（舊）暫留，驗證後可刪。

## 2026-11-06 06:46~06:48（/game-log-review「今天澆水又失敗了」）

**事實**
- 11-06 GF2 Start/End 1/1（06:35:46~07:49:12），Reboot 0，Failed 25 筆；澆水段 log：`06:46:26 unknown stage`→重跑 OpenPanel/TabPlant/Go（06:46:30~06:46:49）→`run Pour`（06:47:05）→禮物圖示 Found（06:47:11）→領取鈕 `1793420300005.png` Found（06:47:18）→`GetRewardClick` 四張探測全 Not Found（06:47:33~06:47:37，第一張 sec=14 等滿）→`Reward claimed`（06:47:40）→`Invite button not found`（06:47:45）→`Failed: 1793420300003.png`（澆灌鈕 wait 10 秒，06:47:55）→`WaterNew2_Result ok=True already=False`（06:48:15）。
- 失敗截圖 `Detail\064755_1793420300003.p.png`：畫面是大廳走廊（左上 Esc/P/M、右上 F1~F7），**不在澆水場景**。即 06:47:45 起澆水場景已離開，澆灌與邀請都沒機會做。
- 對照昨天：11-05 14:13:49 領取後 `GetRewardClick` 的第一張 `1753837175128.png` **Found**（有獎勵彈窗要關），之後邀請鈕 Found。今天領取後沒有任何彈窗被偵測到。
- `_Pour` 無條件 `return True`，所以澆灌鈕失敗仍印 `ok=True`，log 看起來成功。
- 使用者截圖（11-06）：澆水場景、盛放值 56(+3/天)、澆灌 0/1、澆灌鈕右上有橘色禮物徽章、左下「再澆灌7天可領取」、邀請鈕鎖定（盛放值達75可邀請）。

**不能說**
- 不知道是哪一個動作把場景關掉（領取點擊後面板自行關閉＋後面的 `type(Key.ESC)` 退出場景，或別的原因）：領取點擊到 `Reward claimed` 之間沒有截圖。
- 不知道今天有沒有澆到水：使用者截圖的 0/1 無法判斷是「已澆」還是「沒水可澆」；腳本這輪沒有點到澆灌鈕。
- 不知道今天領取鈕點下去後有沒有真的領到獎勵（沒有彈窗）。
- 與 11-05「邀請對話卡住」是不同症狀，分開看。

**待裁示**
- 要不要修：候選處理＝(a) `_Reward` 領取後只在面板還開著（`gf2-water-panel-close.png` 存在）才按 ESC；(b) `_Pour` 在澆灌鈕沒點到時回 False，不再回報成功；(c) 先在領取後加一張 `#DBG` 截圖確認真實畫面再決定。未動手。

**裁示結果（2026-11-06）**：使用者選「先查原因」（原話）。`待裁示` 已裁示；決定先 defer 修法、查成因，修法待成因確認後再議。

## 2026-11-06 game-fix 結果：成因確定、單跑實測成功

### 事實（log／截圖／原始碼）
- 單跑 4 輪（`LivingRoom` 前段以 `#TMP` 走 `EnterRewardPage→BackTitle→LivingRoomEnter→LivingRoomWaterNew2`）。第一輪（09:45）因 TMP 少走 BackTitle 沒進休息室，不計；補上 BackTitle 後 10:19、10:32、10:42 三輪都重現 `Failed: 1793420300003.png` 且 `WaterNew2_Result ok=True`。
- 10:19 輪四張 `#DBG` 截圖（證據在 `items/evidence/`）：`102541_DbgAfterClaim`（領取點擊後，種植獎勵面板已關、澆水頁在、澆灌 0/1）→`104841_DbgAfterGRC`（GetRewardClick 後仍是澆水頁）→`102606_DbgAfterEsc`（按 ESC 後退到走廊）。結論：**`_Reward` 領取後無條件的 `type(Key.ESC)` 把澆水頁一起退掉**，之後 `_Pour` 找不到 `1793420300003.png`。
- 只把 ESC 改成「`exists("1793420300005.png",3)` 才按」（10:42 輪）仍失敗：log `panel_still_open=True`，但同時刻截圖面板已關。第二個成因：`1793420300005.png`（「一鍵領取」110×36）誤匹配到左下「再澆灌7天可領取」，11:00 輪 log 印 `claimbtn_match=True score=0.84065258503`（面板已關時）。
- 修法（`GF2.py` `LivingRoomWaterNew2._Reward`）：領取＋`GetRewardClick()` 後，改成 `if not exists("1793420300003.png", 3): type(Key.ESC); sleep(3)`（澆灌鈕在＝面板已關，不按 ESC）。無新增函式／圖。
- 修後 11:00 輪（10:53 啟動）：log 無 `Failed: 1793420300003.png`，`Reward claimed`→`Invite pick screen not open`→`WaterNew2_Result ok=True already=False`；`110024_DbgAfterPour`（`items/evidence/`）顯示澆灌 **1/1**、「再澆灌6天可領取」、生長速度 +4/天。ExitAPP_Start 與 `lock.txt deleted` 皆有，遊戲已關。
- dup-check（`-Function LivingRoomWaterNew2`）：no duplicate blocks。`#DBG`／`#TMP` 已全數移除（grep 0 筆），測試截圖已清，保留 6 張證據在 `items/evidence/`（064755、094800 為 09:48 單跑日訂單頁 0/1）。

### 不能說
- 只在單跑（跳過 `LivingRoom()` 前段）驗證；**正式排程整段 `LivingRoom()` 尚未實測**，下輪正式排程要看 log 有無 `Failed: 1793420300003.png` 與澆灌 1/1。
- 今天（11-06）盛放值仍 56，領取前三項皆「未達成」，**「領取確實領到獎勵」的路徑（面板被領取後彈出獲得獎勵視窗）本次沒走到**；GetRewardClick 在那條路徑的行為未驗證。
- `_Pour` 仍無條件 return True（本次未動，使用者要最小幅度）；若澆灌鈕再次點不到，log 仍會印 `ok=True`。
- 11:00 輪 `Invite pick screen not open`（邀請鈕盛放值未達 75 鎖定）；與先前的 `Invite button not found` 不同，原因未查。

### 待裁示（已於本節處理的項目除外）
- `_Pour` 改為點不到澆灌鈕時回傳 False（讓 log 反映真失敗）：需使用者裁示是否做。

**裁示結果（2026-11-06，第二次）**：使用者選「改（Recommended）」——澆灌鈕點不到時，`_Pour` 如實回報失敗（log 不再印成功）。`待裁示` 的 `_Pour` 項已裁示；據此走 game-fix 流程（快照→改→單跑→6A→ExitAPP→清測試碼／截圖→記錄），最小幅度，不新增函式／圖。

## 2026-11-06 game-fix（第二次）：`_Pour` 點不到澆灌鈕回 False

### 事實
- 改動（`GF2.py` `LivingRoomWaterNew2._Pour`）：`if not common.pic_click("1793420300003.png", sec=10, method="wait", delay=3): return False`，其後才 `GetRewardClick()`。無新增函式／圖。快照 `D:\GameKnownGood\GF2\2026-11-06_1118`。
- 單跑（11:20 啟動，`#TMP` 走 EnterRewardPage→BackTitle→LivingRoomEnter→LivingRoomWaterNew2→BackTitle→ExitAPP）：log `WaterNew2_Result ok=True already=True`，無 Exception，11:30:27 `lock deleted`，無殘留 java -r。
- dup-check（`-Function LivingRoomWaterNew2`）：no duplicate blocks。`#TMP`／`#DBG` grep 0 筆；單跑產生的 `112847_1753847686627.p.png`（ExitAPP 階段 wait-Failed，屬 11-05 已知「BackTitle/ExitAPP wait-Failed」項）已刪。

### 不能說
- **新改的 return False 這行本輪沒被執行**：今天已澆過水（`already=True`），`_Pour` 的澆灌分支被略過；今日次數已用完，客觀上無法再驗。只確認「沒壞既有流程」，**不能說這個修改已實測有效**。
- 要看到效果需：下一個還沒澆水的日子的正式排程，澆灌鈕正常點到仍應 `ok=True`；若真點不到，應印 `Pour fail`（detail）與 `ok=False`。

### 待裁示
- 無。

## 2026-11-07 game-log-review：正式排程首次實測——停在 `_Go`，澆灌／領獎勵／邀請都沒機會做

### 事實（log）
- 11-07 GF2 Start/End 1/1（06:07:50～07:15:07），Exception 0，主 log 無 `Failed:`。
- 澆水段（Detail log）：06:17:42 `unknown stage`→06:17:46 `unknown after recover, start from step 0`→`run OpenPanel`(06:17:46)→`run TabPlant`(06:17:54)→`run Go`(06:17:57)→`[pic_click][wait] Found: 1793420300002.png`（06:18:06，前往鈕點到）→**06:20:26 `Go fail`**（約 140 秒內 `1793420300003.png`（澆灌鈕）與 `1793600000003.png`（邀請鈕）都沒出現）。
- 主 log：06:20:26 `WaterNew2_Result ok=False already=True`、06:20:29 `Water end`。沒有 `Reward claimed`／`Invite ...` 行＝`_Pour`（含 `_Reward`、`_Invite`）完全沒執行。
- `already=True` 的意思是 `_Go` 開頭 `exists("gf2-water-not-yet.png",3)` 找不到。換日時間是 `reset_hour=5`（`agent/PROJECT.md`），06:17 已換日，今天理論上還沒澆。
- `Detail` 在 06:17～06:22 沒有任何截圖（`exists` 探測失敗不拍照；`_Go` 迴圈沒有 `CapturePic`）。
- 11-06 的兩個修改（`_Reward` 的 ESC 判斷、`_Pour` 回 False）都在 `_Pour` 裡，**本輪根本沒走到**，不能拿本輪判斷它們對不對。

### 不能說
- 不知道 06:18～06:20 畫面是什麼：沒有截圖。已知先例：11-02 同一步 `前往` 之後畫面是「武器室通道 移動中…99%」載入畫面（`065405_1793420300003.p.png`），但這次等了約 140 秒，是不是同一種載入卡住沒有證據。
- 不知道為何 `gf2-water-not-yet.png` 這次找不到（今天理論上未澆）：是樣板失效、面板顯示不同、還是當時狀態就是已澆，沒有畫面證據。
- 不知道今天有沒有澆到：使用者說「還是沒成功」，與 log 的 `Go fail` 一致，但沒有遊戲畫面佐證。
- 與 11-06「領取後 ESC 退出場景」是不同症狀，分開看，不歸為同一個原因。

### 待裁示
- 要不要補證據：候選＝(a) 在 `_Go` 迴圈失敗時、以及 `not-yet` 檢查找不到時，各加一張 `#DBG` 截圖（只拍照、不加動作），等下一次排程或單跑看到實際畫面再決定修法；(b) 先不動，等下次排程 log。

**裁示結果（2026-11-07）**：使用者選「補截圖（Recommended）」——在 `_Go` 迴圈失敗時、以及 `gf2-water-not-yet.png` 找不到時各補一張 `#DBG` 截圖（只拍照，不改動作）。`待裁示` 已裁示；據此走 game-fix：快照→加 `#DBG`→單跑看畫面→查出原因後**另外**問修法→拿掉 `#DBG`、清截圖。

## 2026-11-07 夜間單跑（game-fix 補截圖結果）
### 事實
- 單跑用的是排程器 18:38 啟動、22:41 才拿到鎖的那一輪 GF2（帶暫時 `#DBG`/`#TMP`，只跑到 `LivingRoom()` 就 `ExitAPP`）。
- 22:46:27 每日任務列 `1764308585107.png` Found；22:55:47 `WaterNew2_Result ok=True already=False`，`Reward claimed`（22:54:47）；沒有 `Go fail`，沒有 `DbgGoFail`／`DbgNotYetMissing`／`DbgDailyEnterNoRow`。
- `DbgPanelAtGo` 截圖（證據已存 `items/evidence/2026-11-07_DbgPanelAtGo_water-panel-not-yet.png`）：栽培分頁已選中、面板右下有「今日未澆水」與「前往」鈕，畫面正常。
- 這輪 `_Pour`／`_Go` 全部走通，**06:18 的 `Go fail` 沒有重現**。
### 不能說
- 06:20 失敗的成因：沒有畫面證據，也沒重現；不能說是修好了，也不能說是偶發。
- 晚上成功不代表早上的狀況（換日後、遊戲剛開）已排除。
### 處置
- 暫時 `#DBG`／`#TMP` 與 `else:` 分支已全部移除（`grep` 0 筆）；`Detail` 內測試截圖已清。
- 其餘仍待：`_Pour` 回 False 分支、`Go fail` 再現時的畫面證據。下次正式排程若再失敗，Detail 仍不會有截圖（已拿掉），需要時再加。
### 待裁示
- 是否在 `_Go` 失敗處保留一張永久 `CapturePic`（失敗才拍一張）以便下次直接有畫面：未問，待使用者決定。

### 裁示結果（2026-11-09）
- `_Go` 失敗時永久留一張 `CapturePic`（只在失敗才拍）。使用者選「留一張（Recommended）」。上一節 `待裁示` 已裁示。待走 `/game-fix`。

### game-fix 進度（2026-11-09）
- 已改：`LivingRoomWaterNew2._Go` 18 輪沒等到澆灌鈕時 `CapturePic(_WaterGoFail)`（失敗才拍；保留）。
- 未跑：Ankulua 持鎖中無法單跑；此分支只在失敗時走到，單跑也多半不觸發。未驗證。


## 裁示結果（2026-11-09）
- 使用者裁示：舊版 LivingRoomWaterNew「先留著（Recommended）」→ 不移除，等新版 live 驗證通過後再問。

## 2026-11-11 追加（`/game-log-review GF2`，11-11 06:01 輪）：邀請第一次真的觸發，確認鈕樣板比對失敗
### 事實
- 盛放值 76（≥75，邀請鈕不再鎖定；使用者 11-11 畫面證據 `evidence/2026-11-11_061321_LivingRoomF3NotOpen_plant-page.png` 右下「邀請人形　幫忙照顧花朵」為可用狀態）。log：06:12:33 `Reward claimed` → 06:12:48 `[pic_click][wait] Failed: 1793600000005.png` → 06:12:49 `Invite pick screen still open` → 06:13:12 `WaterNew2_Result ok=True already=False` → 06:13:15 `Water end`。這是樣板 `1793600000003/4/5`（11-05 單跑）之後第一次在正式輪遇到邀請可用。
- 失敗截圖（證據 `evidence/2026-11-11_061248_1793600000005_invite-pick-confirm-visible.png`，已開圖）：選人畫面標題「請選擇一個人形進行邀請」、已選「春田」卡片、右下**黃色「確認」鈕清楚可見**（約 x1429~1803、y950~995）。
- 離線比對（SikuliX `Finder` 對這張失敗截圖，未碰遠端畫面、未動 GF2.py）：`1793600000004.png`（標題，255x40）score **1.000** @(1490,48)；`1793600000005.png`（確認鈕，382x51）最高只有 **0.356**，位置 (1425,75)＝右上角的卡片，**不是**確認鈕。截圖 1920x1080，標題樣板同尺寸比對 1.000，故不是畫面縮放不同。
- 樣板 382x51 與畫面上的鈕（約 374x45）大小不一致（含多餘邊緣）。
### 不能說
- 不能說 11-05 為何當時 `Invite confirmed`：11-05 單跑樣板是否真的比對到、還是 pick 畫面被別的流程關掉，沒有證據；現在的事實是「這張樣板對 11-11 的畫面比不到」。
- 不能說邀請成功／失敗對遊戲的影響：確認沒點到，邀請沒完成；之後澆水（`already=False`）仍走完、`ok=True`。pick 畫面最後如何關掉沒有畫面證據。
- 不能說重裁一張樣板就會好：新樣板要用這張截圖重裁（只含鈕本體）並實機驗證。
### 待裁示
- 重裁 `1793600000005.png`（確認鈕）：用 11-11 失敗截圖裁鈕本體（約 374x45），新檔名並存、舊圖留著；實機要等邀請鈕可用時才驗證（盛放值已 ≥75 每天都可用？未知，下一輪會知道）。需使用者裁示後走 `/game-fix`。

### 裁示結果（2026-11-11）
使用者選「重截新圖 (Recommended)」：用 11-11 失敗截圖裁確認鈕本體、新檔名並存、舊圖留著。下一步走 `/game-fix`；上方 11-11「待裁示」已裁示。實機驗證要等邀請鈕可用時。

### game-fix 結果（2026-11-11 12:41–）
- 快照：`D:\GameKnownGood\GF2\2026-11-11_1241`（244 檔）。
- 新樣板 `GF2.sikuli\1793600000007.png`（374x45，從 11-11 失敗截圖 x1429,y950 裁，已開圖＝只含黃色「確認」鈕）。離線 Finder 對同一張截圖：新圖 **0.99999 @(1429,950)**，次高 0.347；舊 `…005` 0.356（錯位）。舊圖保留未動。
- 改動：`GF2.py` `_Invite()` 一行，`pic_click("1793600000005.png"…)` → `"1793600000007.png"`（行內註解註明原因）。無其他改動、無 #TMP/#DBG。
- **未實跑**：鎖由 PokeCard 持有、Ankulua 排隊（12:41 查），且邀請鈕要盛放值 ≥75 才可用，單跑也不一定走到。不宣稱已修；待下一個邀請可用的正式輪看 log 有無 `…007` Failed、有 `Invite confirmed`。

## 2026-11-11 下午正式輪
### 事實
- 14:43:14 `Reward claimed`、14:43:17 `Invite button not found`、`WaterNew2_Result ok=True already=True`、14:43:20 `Water end`。已澆水狀態，邀請鈕不存在，新確認鈕樣板 `1793600000007.png` 未被走到。
### 不能說
- 新樣板仍未實機驗證。
### 待裁示
- 無。

## 2026-11-12 使用者回報：澆水左下角「當前存在可領取的獎勵」沒有完成
### 事實
- 使用者原話：「澆水左下角／當前存在可領取的獎勵／沒有完成」（無截圖、無時間）。
- 11-12 早輪 log：06:37:52 `Reward claimed`、06:37:55 `Invite button not found`、06:38:11 `WaterNew2_Result ok=True already=False`；Detail 無相關截圖，無法看到領取後左下角狀態。11-11 午 14:43 `Reward claimed`＋`already=True`。11-08 單跑畫面：領後左下變「再澆灌25天可領取」。
- 程式 `_Reward()`（GF2.py 約 450–469）：禮物圖示 0.80 命中 → 點 → `1793420300005.png`（一鍵領取）→ `GetRewardClick()` → 澆灌鈕不在才 ESC → 印 `Reward claimed`。`Reward claimed` 只代表「一鍵領取」那顆被點到，不代表左下提示消失。
### 不能說
- 不能說是哪一步漏掉：可能是圖示沒命中就沒領（會印 `Reward no gift icon`，11-12 沒有）、可能領了但仍有第二筆、可能領取後面板被關掉。沒有畫面證據。
### 處置（game-fix，2026-11-12）
- 快照 `D:\GameKnownGood\GF2\2026-11-12_1206`。`_Reward()` 暫加 `#DBG` 截圖 `_WRBefore`／`_WRPanel`／`_WRAfterClick`／`_WRClaimed`，檔尾 `#TMP` 單跑（BackTitle→LivingRoomEnter→WaterNew2→`_WREnd`→ExitAPP）；PokeCard 持鎖，單跑排隊中。

### 單跑結果與收尾（game-fix，2026-11-12 14:10）
- 兩次 live 單跑（鎖由 PokeCard 持有約 3 小時，排隊後 13:45、14:00 各拿到鎖）。
- **單跑 #1（13:53）**：`_WRBefore` 左下角＝「當前存在可領取的獎勵」＋禮物圖示紅點。`_WRPanel`＝「種植獎勵」面板，「累積澆灌7天（7/7）」有「領取」鈕。`_WRAfterClick`／`_WRClaimed`＝7/7 變打勾。log `Reward claimed`、`WaterNew2_Result ok=True already=True`。
- **單跑 #2（14:08）**：`_WRBefore` 左下角＝「再澆灌18天可領取」（提示已消失）。面板仍可開，7/7 已打勾。`_WREnd`（多等 8 秒）＝主畫面正常，ExitAPP 與鎖釋放正常。
- 結論：**這個流程在 live 實測可領取、領取後提示會消失**。使用者看到的那次「沒完成」**未重現**，成因未確定。
- 順帶觀察：`Reward claimed` 在沒有可領項目時也會印（#2 左下已是「再澆灌18天」仍印），它不能當成「剛領到」的證據。
- 未改程式（只加過、已拔 `#DBG`／`#TMP`，GF2.py 與快照逐行一致、殘留 0）。
- 10 張測試截圖封存到 `\192.168.14.14\OldData\game-fix\gf2\2026-11-12\Detail\`（含 MANIFEST.txt），本機已刪。
### 不能說
- 不能說「已修復」：沒有改動。不能說使用者那次為何沒領到（可能是當時禮物圖示沒命中、或獎勵在領取當下才達成，無畫面證據）。
### 待裁示
- 無。之後若再出現「左下角提示還在」，那一輪的 log 與當下截圖是新證據；若想保留一張領取前後的證據截圖，需另行裁示。

## 2026-11-13 澆水又失敗（使用者回報「為什麼這麼不穩定」＋栽培分頁截圖）
### 事實
- 使用者截圖（栽培分頁）：紫陽花 84/90、栽培天數 21天、紅條「今日未澆水」、有「前往」鈕＝當天澆水沒完成。
- 主 log 11-13 06:45：`Reward claimed` 06:45:08 → 25 秒空檔 → `WaterNew2_Result` 06:45:33；**缺 `Invite …` 行**（`_Invite` 每個分支都會寫 log）。該輪**沒有任何截圖**（無 `#DBG`），所以不知道澆灌鈕有沒有點到、點到後有沒有生效。
- 15:44～15:50 單跑（EnterGame → LivingRoomEnter → LivingRoomWaterNew2，現行程式、加 `#DBG` 疊拍，鎖由 PokeCard 長跑釋放後取得）：澆灌鈕 0/1 → 黑畫面轉場 → 「獲得道具」（120＋箱子 1）→ 回主畫面 1/1、「再澆灌7天」→「6天」、成長速度臉變綠；log `Invite button not found`（正常）、`Result ok=True already=False`。證據 `items/evidence-water-1113/`（6 張）。
- 結論：**現行程式從乾淨起點（剛 EnterGame）澆水能成功，使用者的失敗未重現**。
- 單跑 #1（15:37）沒到澆水：我的 `#TMP` 缺 `EnterGame()`，畫面停在本機桌面，`LivingRoomEnter` 失敗（`Failed: 1767585021413.png`）。這是測試腳本的缺漏，不是正式流程問題，已補 `EnterGame(); BackTitle()` 後重跑。
- 結構上為什麼脆弱（有歷史佐證）：澆水鏈有十餘個圖片比對階段（F2 面板、栽培分頁、前往、禮物圖示、領取面板、邀請鈕、邀請確認、澆灌鈕、領獎點擊…）；過去幾次失敗各是不同階段（F2 進場沒反應、領取面板樣板、栽培分頁樣板、邀請確認 0.356）。`LivingRoomWaterNew2` 的 `_Pour` 之後 log 印的 `ok=True` 只代表每個 action 回傳真值，**沒有驗證「0/1 → 1/1」這個結果本身**。
### 不能說
- 不能說「已修復」：沒有改程式；也不能說 06:45 為何失敗——缺的 `Invite` 行可能是 `savelog` 讀改寫同檔且無鎖而遺失（`libs/common.py:113`，**未證明**），也可能是流程走了別條路。25 秒空檔也沒有畫面可解釋。
- 不能說「澆水不穩定的主因是 X」：單次失敗無畫面證據，不能編成單一因果。
### 待裁示
- 要不要讓正式流程在澆灌後驗證結果（例如點完後再比對一次「今日未澆水」是否消失，或留一張澆灌後的截圖），讓下次失敗有畫面證據？這會新增一個檢查動作，需要使用者決定（未新增任何程式）。
### 收尾（game-fix，2026-11-13 15:51）
- 單跑乾淨：`RemoteRun_lock.txt` 15:50:39 刪除、`ExitAPP_Start` 無 Fail、我的 java 9136 已退出。
- `GF2.py` 已還原成 `D:\GameKnownGood\GF2\2026-11-13_1053` 版（雜湊相同；`#TMP`/`#DBG` 殘留 0）。
- 7 張測試截圖（6 張 `_Dbg*`＋`153701_1767585021413.p.png`）封存到 `\\192.168.14.14\OldData\game-fix\gf2\2026-11-13\Detail\`（含 MANIFEST.txt，數量與大小逐一驗證後才刪本機）；6 張 `_Dbg*` 另留副本在 `items/evidence-water-1113/`。

### 裁示結果（2026-11-13，/game-fix --all 階段 B）
- 問：澆灌後要不要驗證「今日未澆水」紅條是否消失、沒消失就重澆並留截圖？使用者選「加驗證＋重試（建議）」。
- 據此做法：新建並存的 `LivingRoomWaterNew3`（不動 `LivingRoomWaterNew2`），澆灌後驗證，沒成功就重做澆灌（有終點、符合規則 10：重試不跳過）；留一張澆灌後截圖。接進主流程前另問使用者。上方「待裁示」（驗證澆灌結果）已裁示。

### 2026-11-13 實作結果（LivingRoomWaterNew3）
- 已實作並 live 驗證「驗證機制」（已澆路徑）；重澆路徑待明日實跑。詳見 runtime/PROCESS_LOG.md 同日段。未接進主流程，**待使用者裁示**是否把 LivingRoom() 的 `LivingRoomWaterNew2()` 換成 `LivingRoomWaterNew3()`。

### 裁示結果（2026-11-13，接入主流程）
- 使用者選「換進去（建議）」：LivingRoom() 的 LivingRoomWaterNew2() 改呼叫 LivingRoomWaterNew3()；New2 保留可換回。待明日排程觀察重澆路徑。

### 2026-11-14 排程實測（LivingRoomWaterNew3 首次正式跑）
- 06:20 輪：log 06:31:25 `Water verified try 1`、`WaterNew3_Result ok=True already=False`（真的澆了水，一次驗證通過）；18:40 輪 already=True 也驗證通過。尚無「驗證失敗→重澆」的實例（路徑仍未實跑驗證）。

### 2026-11-15 事實：澆水失敗＝植物進入「可收穫」狀態（新狀態，非樣板問題）
**事實**
- 06:43:45 `WaterNew3_Result ok=False already=True`；`_Go` 等 18×5 秒（90 秒）沒等到澆灌鈕／邀請鈕，留下 `064344_WaterGoFail.png`。
- 該截圖：紫陽花 盛放值 90、栽培 23 天、生長階段「可收穫」，畫面有「收穫 獲得【紫陽花】」按鈕；因為此狀態沒有澆灌鈕，`gf2-water-not-yet.png` 也找不到，所以 `already=True` 是誤判（不是真的澆過）。
- 09:35 單跑：`ok=True already=True`、`Water verified try 1`；`093516_WaterVerifyOk.png` 顯示植物已是新種的「番茄」盛放值 0、栽培 0 天、胚種、澆灌 1/1，左下「再澆灌 4 天可領取」。即 06:43 與 09:35 之間植物已被收穫並重新種植（log 無任何腳本動作，不是 GF2.py 做的）。
- log 的 `unknown stage` 是 `common.run_flow` 固定印出的資訊行（見 archive 內舊 item），與澆水無關。
**不能說**
- 不能說是誰在 06:43–09:35 之間收穫並重種（沒有 log／截圖）；不能說「收穫」按鈕畫面在別的植物上也長這樣；不能說 09:35 的 already=True 代表當天真的澆過（有可能是新植物 count 區的樣板剛好命中，未獨立驗證）。
**待裁示**
- 腳本遇到「可收穫」時要不要自動收穫（新函式 `LivingRoomWaterNew4`：偵測收穫鈕→點收穫→處理獎勵畫面→再走原澆水流程），還是遇到就略過並記 log 等使用者手動收？（收穫後是否自動重種、種哪一種是遊戲行為，尚未確認。）

### 裁示結果（2026-11-15，可收穫處理）
- 問：植物「可收穫」只剩收穫鈕時腳本怎麼辦？使用者選「只略過並記 log」。
- 據此做法：新建 `LivingRoomWaterNew4`（New3 不動）：偵測到「可收穫」畫面就不等 90 秒、記 log `Water harvest-ready, skip (user ruling 2026-11-15)` 並離開，不自動收穫。這是使用者明確裁示該處可放棄（規則 10 例外：條件客觀上要人手收穫）；不影響其他逾時重試。接進主流程前另問使用者。

### 2026-11-15 實作與驗證（LivingRoomWaterNew4）
- 新增 `LivingRoomWaterNew4`（New3 不動）；`_Go` 等待迴圈內多偵測新樣板 `gf2-water-harvest-ready.png`（06:43 截圖裁出收穫鈕，similar 0.85）：命中就拍 `_WaterHarvestReady`、log `Water harvest-ready, skip (user ruling 2026-11-15)`、`_Pour` 直接離開，結果 log 多 `harvest=`。
- 離線 Finder 比對：06:43 可收穫截圖 score 1.000；09:35 新種番茄截圖 0.683（< 0.85）；11-14 18:50 截圖 none → 不會誤命中。
- Live 單跑（正常路徑，植物為新種番茄）：13:09 `WaterNew4_Result ok=True already=True harvest=False`、`Water verified try 1`，ExitAPP、鎖釋放、exit 0。第一次單跑 13:01 因我漏了 `LivingRoomEnter()` 前置而 OpenPanel 失敗（測試步驟錯，非 New4 問題），已修正重跑。
- **不能說**：可收穫路徑尚未 live 驗證（目前植物是新種，沒有可收穫畫面）；樣板只離線比對。待真的出現可收穫時，看 log 有無 `Water harvest-ready`。
- 規則 10：「略過」是使用者 11-15 明確裁示；OpenPanel/Go 等其他逾時出口與 New3 相同，未新增跳過出口。
- 6A：dup-check 無新增重複報告（New3/New4 並存屬正常）。
- 清理：#TMP 已拔；測試資料夾與 130945 截圖已封存到 `\192.168.14.14\OldData\game-fix\gf2\2026-11-15\`（MANIFEST.txt，數量/大小驗證一致後才刪本機）。snapshot：`D:\GameKnownGood\GF2\2026-11-15_1255`。

### 裁示結果（2026-11-15，接入主流程）
- 使用者選「換進去（建議）」：`LivingRoom()` 的 `LivingRoomWaterNew3()` 改呼叫 `LivingRoomWaterNew4()`；New3 保留可換回。已接入；待排程觀察：①可收穫時出現 `Water harvest-ready` ②一般日 `WaterNew4_Result ok=True`。（未 live 驗證可收穫路徑，不稱已修復。）

## 2026-11-19 澆水失敗（LivingRoomWaterNew4 ok=False）
**事實**
- 06:21:03 log `Invite confirmed`（近 5 日唯一一次；11-14～11-18 皆 `Invite pick screen not open`）→ 06:21:13 起澆灌鈕 5 次 wait-Failed、驗證 5 次失敗 → 06:22:39 `WaterNew4_Result ok=False`。
- 失敗截圖 062113／062121／062248：畫面全程是杜莎妮劇情對話（右上 自動／跳過），澆灌鈕被劇情蓋住；06:22:48 仍在劇情中，之後 06:38 `Break room timeout`。
- `_Invite` 確認後的跳過迴圈用 `1793600000006.png`（124x44，背景是舊場景植物）；離線 Finder 對今天三張劇情截圖分數 0.66／0.66／0.66（位置正確 1718,48），低於預設 0.7，所以 `exists` 失敗、迴圈 break、沒點跳過，卻照印 `Invite confirmed`。
**修法（已改，New4 內）**：新樣板 `gf2-story-skip.png`（100x36 緊裁，離線對今天截圖 0.9999）＋`similar(0.75)`，取代 …006。快照 `D:\GameKnownGood\GF2\2026-11-19_0948`。
**不能說**：新樣板在其他劇情背景下的分數未知（只有今天一個背景）；Break room timeout／06:54 RebootRemote 是否由卡劇情連帶造成，未證實，另列。
**驗證狀態**：離線通過；live 未驗（邀請今天已用掉，無法重現劇情）。要等排程輪下次走到 `Invite confirmed` 且 `Water verified` 才算。
**待裁示**：無。


## 2026-11-20 /game-fix --all 階段 C：11-19 06:21 劇情卡住 → Break room timeout → RebootRemote（事實）
### 事實
- 主 log：06:21:03 `Invite confirmed` → 06:21:13～06:22:30 `1793420300003.png` wait-Failed ×5（`Water pour button not clicked try 1~5`、`Water verify failed`）→ 06:22:39 `WaterNew4_Result ok=False`。06:23:00／06:23:29 F3 面板圖（1767585456836、1767585524934）wait-Failed → 15 分鐘 ESC 迴圈 → 06:38:37 `Break room timeout`（程式 GF2.py LivingRoomNew 內 `while not exists("1768746358394.png")`、15 分鐘後 `break`）→ 06:38:41 `Break room end` → `BackTitle()` 空窗 15 分鐘無 log → 06:53～06:54 `EnterGame RebootRemote step not confirmed` → 06:59:16 `BackTitle_WhileForceBreak_Reboot`。
- 截圖（NAS Record\Detail）：`062248_LivingRoomF3Not.png`、`062329_1767585524934.p.png`、`065351_RebootRemoteByC.png` 三張畫面皆為杜莎妮邀請劇情（左上目錄鈕、右上「自動／跳過」），連續 06:22～06:53 同一幕未前進。
### 判讀（有截圖支持）
- 這輪的卡死點是「邀請劇情沒被跳過」，與 11-19 已記錄並已換圖處理的 `gf2-story-skip.png`（0.66 沒點到）同因；後面的 Water Failed、F3 Failed、Break room timeout、BackTitle 15 分鐘與 RebootRemote 是劇情蓋住畫面的後果，不是各自獨立的 bug。
- 這一輪 GF2 佔鎖約 06:06～07:26，約 80 分鐘，期間擋住其他腳本。
### 不能說
- `gf2-story-skip.png` 0.75 的新樣板在 live 對劇情是否點得到：11-20 排程輪沒出現劇情（`Invite button not found` 後 ok=True），仍未驗證。
### 規則 10 記錄（只記錄、不改，非本次改動函式）
- LivingRoomNew／LivingRoom 的 15 分鐘 ESC 迴圈逾時出口是 `break` 往下走（log 仍印 `Break room end`），屬「逾時後跳過」型出口；但後接 `BackTitle()` 自有 15 分鐘升級→重開機，實際效果是再等 15 分鐘後復原。
### 待裁示
- 這個 15 分鐘等待迴圈的逾時要不要改成「逾時後直接走復原（重開）」，而不是再多等 15 分鐘 BackTitle：見收尾詢問。

### 裁示結果（2026-11-20）
- 待裁示（15 分鐘逾時改直接復原）已裁示：使用者選「先不改，等劇情跳過驗證」。做法：維持現狀；等下一次邀請劇情出現時驗證 gf2-story-skip.png（0.75）是否點得到；仍卡住再重提。



## 2026-11-21 /game-fix --all 本輪記錄（只讀 log，未改程式；來源：NAS GF2_2026-11-20、本機 GF2_2026-11-21）
- 事實：11-20 早輪 `Water verify failed try 1, retry`→`verified try 2`（成功）；其餘 11-20 晚、11-21 早晚皆 `verified try 1`。無未澆水。

## 結案（2026-12-05 /game-fix --all gf2）
- 澆水分頁／澆灌鈕已不再 Failed（11-23、11-27、11-30、12-04 邀請後皆 `Water verified try 1`）。邀請劇情跳過樣板沿用在 LivingRoomWaterNew4／New5，這四次邀請後皆無卡住；是否真的出現過劇情沒有 log 可證，不稱已驗證跳過鈕。後續澆水問題另有 todo-water-* 各 item。
