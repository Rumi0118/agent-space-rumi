# todo — `LivingRoom()` 收休息室好感度：「Break room not enter」連 3 輪出現，每次白等 120 秒

狀態：觀察中（純事實；為什麼進不去／為什麼最近連續出現，沒有證據）
發現日期：2026-10-06（`/game-log-review gf2`）

## 程式碼

`GF2.py:239-262`：點 `1767585021413.png`（`method="wait"`）→ `if (exists("1767586701821.png",120))`（休息室畫面標記）→ 進去收獎勵，`savelog 'Break room end'`；否則 `savelog 'Break room not enter'`，兩個分支後面都接 `BackTitle()`。`exists(...,120)` 找不到時會等滿 120 秒。

## 09-30～10-06 每一輪的結果（主 log，「Operations room end」到該標記的秒數）

| 日期 | 結果 | 秒數 |
|---|---|---|
| 09-30 | end | 90 |
| 10-01 ×2 | end、end | 86、78 |
| 10-02 ×3 | end、end、end | 84、72、75 |
| 10-03 | end | 97 |
| 10-04 早 | end | 81 |
| **10-04 晚（21:35:38）** | **not enter** | 124 |
| **10-05 早（07:37:29）** | **not enter** | 125 |
| **10-05 晚（21:27:16）** | **not enter** | 125 |
| 10-06 早 | end | 85 |

共 12 輪：9 輪 `end`（72~97 秒，含進房、收獎、離開）、3 輪 `not enter`（最近連續的三個晚上／早上，中間夾 10-05 早）；每輪 `not enter` 比 `end` 多花約 27~53 秒，其中包含那 120 秒的 `exists` 等待（`end` 的路徑沒有這 120 秒空等，標記一出現就繼續）。

## `not enter` 之後的 `BackTitle()` 表現（到下一個 `Guild_Start`）

- 10-04 21:35:38 → 21:35:45：7 秒。
- 10-05 07:37:29 → 07:37:36：7 秒。
- 10-05 21:27:16 → 21:52:10：1494 秒（BackTitle 卡了 15 分鐘後觸發重開機流程，見 [[todo-f6-0827-reboot-loop-rootcause]] 的 2026-10-05 追加；當時畫面截圖是遊戲內的自由視角場景）。

## 三次 `not enter` 前後的已知背景（只記事實）

- 10-04 晚：21:10～21:18 `OpenRemote wait fail` ×3、21:19 使用者從排程按 Stop 殺掉執行中的程序、21:26 重新手動啟動 GF2（見 [[todo-openremote-wait-fail-1004-evening]]）；`not enter` 在重啟後約 9 分鐘（21:35:38）。
- 10-05 早：07:33:47、07:49:27 的截圖都有 Windows「遠端桌面連線」錯誤對話框（見 [[todo-remote-desktop-error-dialog-covers-screen-1005]]）；`not enter` 在兩者之間（07:37:29）。
- 10-05 晚：沒有對話框證據；BackTitle 卡住時的截圖是遊戲內自由視角場景。

## 還不知道

- 休息室標記 `1767586701821.png` 這 3 次沒出現，是房間沒進去、還是進去了但沒比對到——沒有 3 次當下的截圖（只有 10-05 晚上 `BackTitle()` 卡了 15 分鐘之後的一張）。
- 標記圖在 `end` 的 9 輪裡實際多久出現：`exists()` 不寫 log，沒有量到。

## 下一步（規劃，尚未動手）

先被動量測：在 `exists("1767586701821.png",120)` 前後加 `write_log(..., "detail")` 記經過秒數與有沒有找到，累積幾輪 `end` 的實際出現時間，才知道 120 秒可以安全縮到多少；同時在 `not enter` 分支考慮加 `CapturePic` 留當下畫面（兩項都是新增 log／截圖，不改流程）。動手前要完整過 `sikulix-maintain-checklist` 11 組。

## 2026-10-31 追加：10-30 晚 `Break room timeout`（15 分鐘迴圈）

事實：
- 10-30 21:34:12 `Operations room end` → 21:50:01 `Break room timeout`（`while not exists("1768746358394.png")` 迴圈跑滿 15 分鐘）→ 21:50:11 `pic_click 1767585566999.png` Failed → 21:50:12 `Break room end` → 21:50:21 `StartGF2Launcher`。
- 21:50:11 的失敗截圖 `215011_1767585566999.p.png` 是遊戲 PC 桌面＋GF2 launcher「開始遊戲」，即迴圈結束時遊戲已不在畫面上。
- 21:34～21:50 之間 Detail 資料夾沒有任何截圖（迴圈內沒有 wait 型 pic_click），所以不知道遊戲是何時離開、迴圈每圈看到什麼。
- 10-30 早、10-31 早的休息室皆正常結束。

不能說：遊戲為何不在畫面上（當掉／被關／被登出）、`1768746358394.png` 是否曾在畫面出現，均無證據。

待裁示：使用者 10-31 說要「修復進入休息室」，具體症狀待確認（可能是此次逾時，也可能是別的步驟）。

## 2026-10-31 追加：進休息室修正＋澆水＋領種植獎勵（GF2.py `LivingRoom()`）

事實（實機 toggle 單跑 `LivingRoom()`，兩輪，皆 exit 0）：
- 每日任務頁「進去休息室一次」列在清單最底，需先 `wheel` 捲到底才找得到；加 `wheel(Location(1150,600), Button.WHEEL_DOWN, 60)` 後該列被找到、前往被點、`Room end` 有印。
- 澆水路徑：進活動層（載入 >25s，沿用 `exists("1767586701821.png",120)`）→ F2 → 栽培分頁(`1793420300001`) → 前往(`…002`) → 澆灌(`…003`) → `GetRewardClick()` → ESC；`Water end`、F3 星星流程、`Break room end` 皆有印，第二輪無 Failed。
- 左下「當前存在可領取的獎勵」（約 3~7 天一次）：偵察點擊後出「種植獎勵」面板，按「一鍵領取」(`…005`) 出「獲得道具」，點空白關閉後面板仍開，ESC 關面板留在場景，左下變「再澆灌3天可領取」。新增分支：有提示(`…004`，`.similar(0.90)`，`exists` 3s)才領，無則不動作不記 Failed。
- 第一輪因我從 活動層內F2面板 的非常態起點開跑，`EnterRewardPage` 觸發一次 `WhileForceBreak_Reboot`（遊戲自動重開後續跑），非新程式造成。
- 收尾已 `ExitAPP()` 關遊戲、toggle 還原、無 `#TMP/#DBG`。

不能說：
- 澆水的實際效果未驗證（偵察當天澆灌已用過，需 11-01 05:00 重置後觀察累積澆灌天數）。
- 領獎分支只在偵察時手動走過，程式碼中的該分支尚未在無人介入下實跑（今天提示已消失，下次出現約 3 天後）。
- 10-30 那次 15 分鐘迴圈的成因仍未知。

待裁示：無。

## 2026-11-01 追加（`/game-log-review gf2` 第十四次）：`Break room not enter` 再現 ×2

事實：
- 10-28 晚班：18:46:53 `Operations room end` → 18:48:57 `Break room not enter`（約 124 秒，與 10-04/05 同型）；該輪 19:34:17 正常 `GF2_End`。此次沒有截圖（無 Failed）。
- 10-31 晚班：21:37:42 `Break room not enter`（新澆水／捲到底流程上線後第一個晚班）→ 21:53:45 `EnterGame RebootRemote` → 21:58:47 `BackTitle_WhileForceBreak_Reboot`；截圖 `215319_RebootRemoteByC.png`（已開圖）＝遊戲內自由視角咖啡廳場景。
- 同期早班（10-27 早、10-28 早、10-30 早、10-31 早、11-01 早）皆 `Break room end`。
- 11-01 早班澆水區塊另有 Failed，見 [[todo-livingroom-water-tab-template-1101]]（獨立症狀，不合併）。

不能說：兩次 `not enter` 的成因未知（無當下截圖）；10-31 晚的 RebootRemote 是否由 `not enter` 引起未判定，只知道時間先後與 10-05 晚相似（BackTitle 卡住後重開）。

待裁示：10-04 追加提的「`not enter` 分支留 CapturePic」仍未做，是否做待決定。


## 2026-11-03 追加（`/game-log-review gf2 早上沒有澆水`）：早班 `Break room not enter`，澆水段整段沒跑

事實：
- 11-03 早班 06:19:18 `GF2_Start` → 06:28:36 `Operations room end` → 06:28:40 `pic_click 1767585021413.png` Found（點進休息室）→ 06:30:41 `Break room not enter`（距上一點約 121 秒＝`exists("1767586701821.png",120)` 逾時）→ 接 `BackTitle()`，06:30:46 `Guild_Start`，之後 07:14:41 正常 `GF2_End`；沒有 Reboot、沒有 Exception。
- `GF2.py:324-361`：澆水（F2→栽培→前往→澆灌）、領種植獎勵、F3 星星流程全部在 `if exists("1767586701821.png",120)` 分支內；`not enter` 時整段不執行，log 不會有任何 `Water` 標籤、也不會有澆水相關 Failed。所以今天早上「沒澆水」在 log 上的對應事件是這次 `not enter`，不是澆水樣板失敗（今天 Detail log 06:28～06:31 無 `1793420300001/2/3`）。
- 06:28:40～06:30:41 之間沒有任何截圖（`exists` 探測不寫 log、不截圖），不知道這 2 分鐘畫面停在哪。
- 補查 NAS 封存：此型 `not enter` 並非只有 item 已記的 10-04／10-05×2／10-28／10-31，另有 10-21 早班（07:01:26→07:03:30）、10-24 晚班（18:45:21→18:47:25），之前未記；兩次都正常 `GF2_End`。11-03 是第 9 次（10-04、10-05×2、10-21、10-24、10-28、10-31、11-03；10-05 為 2 次）。
- 11-02 兩輪皆 `Break room end`／`Water end`（早班水段兩圖 Failed 見 [[todo-livingroom-water-tab-template-1101]]）。

不能說：
- 2 分鐘內畫面是什麼（卡載入、沒點進去、點到別處、還是進去了但 `1767586701821.png` 沒比對到）沒有證據。
- 與 11-02 早班澆水樣板 Failed、12:15 單跑停在逸趣事件分頁是否同因，不能說；不合併。
- 今天晚班是否會再 not enter 未知；今天是否澆到水要看晚班與遊戲內實際狀態，不能由 log 推定。

待裁示：
- 沿用 10-04 規劃：在 `not enter` 分支加 `CapturePic`（只加截圖），並在 `exists` 前後寫經過秒數，才能知道畫面停在哪；這次已是第 9 次，是否現在加。
- `not enter` 時是否改為不放棄澆水（例如重進一次休息室），屬行為改動，要過 `sikulix-maintain-checklist` 且需許可。

## 2026-11-03 game-fix：Break room not enter 偵察與 LivingRoomEnter()

事實：
- 偵察（暫時腳本，反覆 BackTitle→點 `1767585021413.png`「活動層」→輪詢標記 `1767586701821.png`）：10:24～10:44 共 8 輪，前 7 輪標記 20～29 秒出現，**第 8 輪 123 秒沒出現**。Detail log 10:42:00 `pic_click wait Found 1767585021413.png`（有點），30 秒截圖與逾時截圖（`evidence-breakroom-1103/104230_BreakTest30s.png`、`104404_BreakTestNotEnt.png`）都是遊戲首頁，右側「活動層」鈕仍在，沒進活動層。→ 此次 not enter 的畫面證據：點擊找到也點了但沒生效，之後沒有再點，白等 120 秒。
- 改動：`GF2.py` 新增 `LivingRoomEnter()`（第 1 次照舊無條件點；之後每次先看標記，沒有且活動層鈕還在才再點並印 `Break room enter retry N`；每次等 45 秒，最多 3 次，仍沒進才回 False），`LivingRoom()` 改呼叫它，`not enter` 分支維持不變。
- 單跑 2（10:46～11:23）呼叫 `LivingRoomEnter()` 共 16 輪，全部 `enter=True`、25～31 秒，**沒有任何一輪觸發重試**。第 13 輪結果行主 log 缺漏，原因不明。`ExitAPP` 11:20:43、鎖 11:23:08 釋放。
- 收尾：暫時測試資料夾已刪、Detail 內 `*_BreakTest*` 截圖已清（兩張證據存於 `items/evidence-breakroom-1103/`）；`GF2.py` 無 `#DBG`／`#TMP`。

不能說：
- 重試機制沒有 live 驗證：點擊被吃掉的情況只在偵察出現 1 次（1/8），單跑 2 的 16 輪沒再出現，所以「重試能救回來」未見過。
- 「點擊沒生效」的原因未知（首頁剛載入、按鈕尚不可操作只是推測）；其餘 8 次歷史 not enter 沒有畫面，不能說都是同一原因。
- 修復與否要看正式排程：之後的 run 若出現 `Break room enter retry` 且接著進入（沒有 not enter），才是確認事件。

待裁示：重試最多 3 次／每次 45 秒是否合適；`Break room timeout`（10-30 的 15 分鐘迴圈，另一個症狀）不在此改動範圍。


## 2026-11-05 game-log-review 追加
### 事實
- 11-04（2 輪）、11-05（1 輪）主 log 皆沒有 `Break room not enter`，也沒有 `Break room enter retry` 行；每次首次點擊就進入（11-05 06:35:22 `Water end`、06:36:16 `Break room end`）。
### 不能說
- `LivingRoomEnter()` 的重試路徑仍沒被觸發過，**未驗證**；3 次×45 秒是否合適也無資料。
### 待裁示
- 無（等正式排程出現 `enter retry` 再判）。
## 2026-11-11 下午正式輪：重試路徑首次出現
### 事實
- 14:40:50 `1767585021413.png` Found（進休息室鈕）後，14:41:39 主 log `Break room enter retry 1`；14:41:43 同圖再次 Found；14:42:10 `unknown stage`，14:43:14 `Reward claimed`（已進入休息室場景）。
- 11-03 新增的 `LivingRoomEnter()` 重試分支今天第一次被走到，且重試後有進入（後續水段正常執行）。
### 不能說
- 第一次點擊為何沒生效：沒有該時刻截圖。單次成功，不足以說「已穩定」；累積出現次數與結果再判斷。
### 待裁示
- 無。

## 裁示結果（2026-11-16）
- 我建議標完成封存；使用者回問「完成的收尾有做嗎？連續幾天成功、舊函式收掉、新函式正名、測試內容拿掉」→ 結論：原本 game-fix 沒有這套收尾，已新增規則 11＋流程步驟 11（晉升收尾）與 STATE.md「晉升追蹤」表。本 item 暫不封存，待收尾判準達標後再一併處理。


## 2026-11-20：11-19 Break room timeout 成因（見 todo-livingroom-water-tab-template-1101 同日節）
- 事實：該次 timeout 發生時畫面仍在邀請劇情（截圖 062248／062329），不是休息室進不去；與本 item 的 LivingRoomEnter 重試無關。
- 待裁示：同 water-tab item 同日節。



## 2026-11-21 /game-fix --all 本輪記錄（只讀 log，未改程式；來源：NAS GF2_2026-11-20、本機 GF2_2026-11-21）
- 事實：11-20、11-21 四輪 `LivingRoom_Break room end` 都正常出現，log 無 `not enter`；無再現。

## 結案（2026-12-05 /game-fix --all gf2）
- 11-17～12-05 共 19 份 log，`Break room not enter` 0 筆。
