# TODO — self_pvp 第 3 場投降確認沒出現，選單留在畫面上，之後每輪找不到選單鈕空轉（2026-10-07 發現，純記錄，未修）

使用者 19:41 反映「又卡住了」。同一輪 RunSelfPVP(5)，第 3 場 19:29:32 開戰，至 19:42 仍在對戰中，win count 停在 2/5。

## 時間線（detail log 已核對）

```
19:30:41  account2 battle self BattleSurrender
19:30:42  Found 1778133451268.png（選單漢堡鈕）→ 已點
19:30:45  [wait] Found 1778133489782.png（選單裡灰字「投降」項）→ 已點
19:30:50  Not Found P(1778138448632.png) S:0.8（紅字「投降」確認鈕，等 5 秒）→ "BattleResult surrender not found" → surrender fail
19:30:58 起 每輪（account1 wait / account2 BattleSurrender，約 12 秒一輪）：
          Not Found 1778133451268.png → CapturePic "battle_not_found" → "BattleResult fail, battle not found"
          同輪 BattleResult 另外探測 勝利／戰敗／平手／X 全部 Not Found
19:42:09  仍在同一循環（已 11 分鐘以上，截圖 193059…194119_battle_not_foun.png 每輪一張）
```

## 現場畫面（19:41 唯讀截圖，scratchpad `screen_stuck3.png`，已開檔）

- 右窗（account2，進行中對戰，有「結束回合」鈕）：**選單已展開**，顯示紅框「投降」、「設定」、「對戰紀錄」三項；漢堡鈕被選單蓋住。
- 左窗（account1）：「對手正在操作……」，漢堡鈕在畫面上（深灰圓底），這個視窗不是投降端。
- 即 account2 的選單開了、「投降」項被點了，但紅字確認鈕沒被找到，選單一直留著。

## 現象與程式對照（只讀）

`BattleSurrender()`（PokeCard.py:397）：點漢堡鈕 → wait 點 `1778133489782` → `pic_click(1778138448632, sec=5)`，失敗只寫 log 回 False，**沒有任何把選單關掉的步驟**。選單留著 → 之後每輪第一步 `pic_click(1778133451268)` 在被蓋住的情況下 Not Found → 同樣只寫 `battle not found` 回 False。流程沒有回頭處理「選單已開」這個狀態，只靠 `BATTLE_FORCE_TIMEOUT`（30 分鐘，`handle_battle`→`STATUS_HOME`）收尾；以 19:29:32 起算推算約 19:59:32 觸發（**程式推算，未驗證**）。

## 尚不知道（不下結論）

- 點了灰字「投降」之後為什麼紅字確認沒出現：點擊沒生效、確認對話框出現太慢（等 5 秒）、還是確認鈕在這輪外觀不同——只有結果畫面，沒有點擊瞬間的畫面。
- 目前畫面上紅框「投降」是選單項本身還是確認對話框的一部分，沒有逐像素對樣板核對。
- 與 [todo-selfpvp-surrender-battle-end-stall-13min.md](todo-selfpvp-surrender-battle-end-stall-13min.md)（投降後被當成 lose、battle_end 空轉）是不同卡點：那個是 `Battle close` 誤判，這個是選單開著、一直沒進到 `Battle close`／戰敗畫面。同一個函式 `BattleSurrender`，但依方法論 5 不合併。
- 之前 11 次「前 11 次 battle not found」是配對／載入轉場期間（漢堡鈕本來就沒出現），與本項畫面不同。

## 待裁示

純記錄，未改程式，目前這輪仍由 SikuliX 持有 semaphore，未動遊戲視窗。選項（未擇定）：(a) 等約 19:59 的 30 分鐘出口；(b) 使用者手動點掉選單讓下一輪投降重試；(c) 之後另案評估「確認未出現時關閉選單」——屬新增行為，需使用者裁示，且先過 sikulix-maintain-checklist。

## 2026-10-07 修改：BattleSurrender 改 FLOW（工作區已改，未 commit）

使用者裁示：「幫我把投降這一段也改成 Flow state 的模式」。`PokeCard.py` `BattleSurrender()` 改成 `common.run_flow(FLOW, lambda: None)`，一步一個頁面（方法論 8，頁面數 3，沒合併）：

| step | check（零等待探測，`region.exists(..,0)`） | action |
|---|---|---|
| `Battle_menu` | `1778133489782.png`（選單灰字「投降」項）在 | 點漢堡鈕 `1778133451268.png`；找不到仍留 `battle_not_found` 截圖 + detail log |
| `Battle_surrender_item` | `1778138448632.png`（紅字確認鈕）在 | `pic_click(1778133489782, method="wait", sec=5)` |
| `Battle_surrender_confirm` | `1778060669371.png`（戰敗橫幅）在 | 點確認鈕（`sec=5`）→ log `BattleResult surrender` → `exists(戰敗橫幅, 20)` |

效果：`run_flow` 先偵測目前停在哪一頁，從下一步續跑。選單已開（本 item 的卡住畫面）→ 直接從 `Battle_surrender_item` 續跑，不再要求先找到漢堡鈕；確認鈕延遲出現 → 下個 tick 偵測到確認頁只點確認。沒有新增模組層函式（`^def ` 43→43；兩個 `_open_menu`／`_confirm` 是 `BattleSurrender` 內的巢狀函式，比照 `friend_click` 的 `_dropdown_page`），沒動常數與呼叫端（`handle_battle`、`BattleResult` 都忽略回傳值）。圖片、`sec`、`similar(0.80)` 都沿用原值。程式碼註解一行指向本 item。

**離線驗證**（Jython，真實 `BattleSurrender`／`handle_battle`／**真實 `common.run_flow`＋`detect_stage`**，只把畫面做成狀態機、stub 影像比對；腳本在本 session scratchpad `harness_flow.py`）：修改後 10 組＋handle_battle 雙帳號全 PASS：正常對戰頁 3 次點擊順序正確；選單已開／確認頁已開／戰敗橫幅已出現各自續跑或不點擊；畫面無任何標記回 False 並留截圖；點「投降」項後確認沒出現 → 回 False，下個 tick 重試「投降」項而不是漢堡鈕；確認延遲出現 → 下個 tick 單獨完成。同一組對修改前備份 FAIL 8 項（選單已開／確認頁已開／戰敗頁／確認延遲／handle_battle 選單開著）。

**未驗證／限制**：
- **沒有實跑**。目前這輪是舊程式（Jython 啟動時已載入），不會用到；要重跑 RunSelfPVP 才生效，且要等真的出現「點了『投降』項但確認沒出現」才算驗證到本 item 的卡點。
- 點「投降」項後確認為何沒出現，仍沒有畫面證據；FLOW 只是讓流程能從選單／確認頁續跑，不處理這個原因。若「投降」項點了確實無效，重試會反覆點它，上限仍是 `BATTLE_FORCE_TIMEOUT`（30 分鐘）。
- `Battle_surrender_item` 的 check 用的是確認鈕外觀；若確認對話框的外觀與樣板 `1778138448632.png`（0.80）不同，該頁偵測不到，行為退回「從頭點漢堡鈕」。
- 每次 `BattleSurrender` 在「畫面無標記」時多一輪零等待探測（`run_flow` 先偵測、`recover` 為 no-op 後再偵測一次），約 3 次 `exists` ×2；載入轉場期間每 tick 會慢數秒（程式推算，未量測）。
- `BattleResult surrender fail` 這行 detail log 不再印，改由 `run_flow` 的 `<step> fail`（`Battle_menu fail`／`Battle_surrender_item fail`／`Battle_surrender_confirm fail`）取代；之後 log review 要看新字串。
- 未 commit、未 push；工作區 PokeCard.py 仍含使用者既有 WIP，commit 需 HEAD 快照隔離（方法論 6）。

## 2026-10-07 結果與 FLOW 版本的實跑觀察（`/game-log-review`，21:50 前的主／detail log）

**第 3 場舊程式卡住的結局**（19:29:32 開戰，舊程式）：沒有等到 30 分鐘出口，19:50:14 由遊戲自己的 `Battle draw`（平手畫面，程式把平手映成 `lose`）結束；期間 `BattleSurrender` 嘗試 142 次、`Not Found 1778133451268.png`（漢堡鈕）146 次。與「選單留在畫面上蓋住漢堡鈕」的畫面證據（見上文 19:41 截圖）不矛盾，但 draw 是怎麼出現的（誰點掉了選單）沒有證據，不下結論。

**FLOW 版本實跑**（20:03:11 重啟起，log 確認已載入新程式，出現 `Battle_*` 步驟字串）：
- 3 勝（3/5～5/5）全走正常 `Battle defeated` 路徑；本時段 0 次 `Battle close`（因此上一個 item `todo-selfpvp-surrender-battle-end-stall-13min.md` 的 `Battle close` 分支仍沒被實跑碰到）。
- **「確認鈕沒出現 → 選單留著 → 下個 tick 續跑」這條路徑出現 1 次**（run C）：20:20:03 `BattleResult surrender not found`（`Battle_surrender_item` 失敗）→ 20:20:10 偵測到選單頁、直接續跑 → 20:20:14 `BattleResult surrender`。本 item 原本的卡點（選單開著、一路空轉）在這一次沒有再演變成空轉。這是**單一樣本**，不寫「已修復」；還要等更多次、尤其「選單開著且確認持續不出現」的情形。
- 每個 tick 的時間：舊版約 7.5 秒，FLOW 版約 11 秒（log 時間戳推算，未精確量測；與上文預期的「零等待探測多花數秒」方向一致）。

**未動、未決**：未 commit（PokeCard.py 仍含使用者 WIP，需 HEAD 快照隔離）；「確認未出現時主動關閉選單」仍是新增行為，需使用者裁示且先過 `sikulix-maintain-checklist.md`，本次未做。

## 2026-10-08 已 commit（使用者授權）

`BattleSurrender` FLOW 以 HEAD 快照隔離 commit 到遊戲 repo：`7e97299`（只含 `BattleSurrender()` 3 個 hunk，+32 −10；基底 `b8f9548`）。隔離驗證：隔離 blob 與工作區差 46 個 hunk＝使用者 WIP（全部 49 扣掉本次 3）；`BattleSurrender` 函式與工作區逐行相同；`harness_flow.py` 對隔離 blob ALL PASS。**未 push**。`BattleResult()` 末段 `Battle close` 的 `self_pvp` 守衛（見 [todo-selfpvp-surrender-battle-end-stall-13min.md](todo-selfpvp-surrender-battle-end-stall-13min.md)）不在這次範圍，仍在工作區未 commit。驗證狀態不變：離線通過＋單一實跑樣本，未稱已修復。


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。


## 2026-11-28 /game-log-review pokecard（11-28 遊戲日 log 15:11；只記錄，不改程式碼）
### 事實
- 15:11:17 account2 `battle self BattleSurrender` → 15:11:18 `unknown stage` → 15:11:25 `[pic_click][wait] Failed: 1778133489782.png`（「投降」選單項）一次；之後 15:11:29 account1、15:11:33 account2 都照常回到 `battle` 階段，沒有停滯、沒有重啟。
- 截圖 `151125_1778133489782.p.png`：對戰剛開始（「你是後攻」橫幅），選單尚未展開。
- 同一個遊戲日其他時段沒有再出現這個 Failed。
### 不能說
- 不能說這是選單殘留卡住（本 item 的症狀）：畫面是剛開局，不是選單開著；單一 Failed，無後續停滯。
- 不能說 `BattleSurrender` 在開局橫幅時點漢堡鈕的時序有問題：只有 1 筆樣本。
- 不能說已修復：沒有任何修改。
### 待裁示
- 無（單筆良性 Failed，沒有影響流程；再出現且伴隨停滯時才另行處理）。

## 2026-11-29 /game-log-review pokecard（11-29 遊戲日 log 15:46；只記錄，不改程式碼）
### 事實
- 15:46:42 `[pic_click][wait] Failed: P(1778060103485.png) S: 0.85`（`BattleSurrender` 的投降選單項，`PokeCard.py` :555–556，等 25 秒）；Failed 當下兩個帳號視窗都在載入畫面。其後 log 有三輪 `unknown stage`，之後各自回到 `battle` 階段並繼續，沒有看到選單殘留的停滯。
- 這一輪 SelfPVP 5/5 於約 50.2 分達成（15:22:57 起），沒有因這筆 Failed 超出基線。
- 同一個遊戲日沒有再出現這個 Failed。
### 不能說
- 不能說這是選單殘留卡住（本 item 的症狀）：畫面是雙視窗載入中，不是選單開著。
- 不能說 `BattleSurrender` 的時序有問題：11-28 15:44:57（開局橫幅）加上本次共 2 筆樣本，兩次畫面型態不同。
- 不能說已修復：沒有任何修改。
### 待裁示
- 無（單筆 Failed，沒有影響流程；再出現且伴隨停滯時才另行處理）。

## 2026-12-03 更正與資料點（`/game-log-review pokecard`；只記錄，不改程式碼）
- 更正上面 11-29 段：`1778060103485.png` 是「對戰！」鈕（看過樣板圖），`PokeCard.py:555–556` 在 `BattleResult`，不是 `BattleSurrender` 的投降選單項。所以 11-29 那筆不是 `BattleSurrender` 的樣本。
- 12-02 同一個 `1778060103485` wait-Failed 2 次（`BattleResult`）：18:20:09 `battle self wait another BattleSurrender` → 18:20:34 Failed → 18:20:35 `BattleResult battle start` → 流程繼續；18:31:46 → 18:32:11 → 18:32:12 同樣。
- 讀碼：`:557` 的 `BattleResult battle start` 不看 `:556` 點擊結果都會寫。
- 同一輪 SelfPVP START 17:44:07，第 5 勝 18:45:35（約 61.5 分；先前記錄為 47～56.5 分）。這 2 次 Failed 占多少沒有拆算。
