# TODO — `Enter_battle FAIL`：站在正常HOME畫面卻仍找不到目標圖，根因未查（2026-09-29發現）

## 現況

2026-09-29當天`Enter_battle FAIL -> BackTitle`出現6次，逐張核對`stuck_capture_label`自動存下的`EBStuck`截圖後發現，其中**4次（`165518`/`165812`/`171917`/`171932`）帳號其實站在正常的HOME畫面**（Lv.60個人頁，「得卡挑戰」/「商店兌換處」卡片可見），不是[todo-enterbattle-fail-backtitle-loop.md](todo-enterbattle-fail-backtitle-loop.md)記錄的「卡在對戰分頁」那種情況（那個子案例只佔今天6次裡的2次，已修復）。這4次`Enter_battle()`等待的目標樣板圖`Pattern("1778119210457.png").similar(0.80)`（15秒等待窗口）在畫面明明正常的情況下仍然找不到。

## 已排除的候選位置（用grid overlay核對過，不是這兩處）

用PowerShell grid overlay放大檢查HOME畫面上兩個視覺上最可能的候選圖示位置：
1. 頭像旁的圖示列（相簿/信箱/禮物盒三個圖示，約x:790-1010,y:120-220）——內容是Pikachu卡冊、信封、禮物盒，跟目標圖不符。
2. 左側「最近獲得」圖示列（兩張卡片縮圖+星星+箭頭，約x:500-700,y:130-210）——內容是卡片縮圖+星星圖示，跟目標圖不符。

`1778119210457.png`本身（已用Read工具核對）是一個雙卡背疊加+小人影的圖示，目前不確定它實際對應畫面上的哪個元素、或是否已經改版消失。

## 待查證（尚未確認，不是結論）

1. 這4次是不是同一種HOME畫面（Lv.60個人頁）——已核對4張截圖確實都是同一種版面（有小差異，例如任務圖示的紅點通知有無），但都是「個人頁」而非其他可能的「大廳」變體。
2. `Enter_battle()`預期的畫面，是不是根本不是這個「個人頁」，而是另一個需要先導航過去的畫面（例如需要先點某個入口才會到）——如果是，代表`PersonalEnterLimit()`呼叫`Enter_battle()`之前少了一步導航，而不是樣板圖本身的問題。
3. 依方法論3，也不能排除純粹是`1778119210457.png`樣板圖已過期（畫面改版、圖示換了樣式），兩個假設都還沒有直接證據。
4. 這4次最終似乎都有自行恢復（同一天log顯示帳號後續有成功推進），不算永久卡死，但仍然造成重試耗時。

## 2026-10-01 再4次（累計10次，且是今天唯一出現的子案例）

10-01當天4次`Enter_battle FAIL`（17:22:03/17:24:54/17:29:44/17:29:59），逐張核對`EBStuck`截圖
（`172202`/`172453`account1、`172943`/`172958`account2）**全部都是HOME畫面子案例，一次「對戰
分頁」子案例都沒有**——這代表量級上，HOME畫面子案例比已修復的「對戰分頁」子案例更常見，優先度
應該重新考慮。每次都在1分鐘內自行恢復（19秒/17秒/33秒），不算卡死，但頻率不低（一天4次）。

**附帶發現**：同一天log另外出現3次`1790500001002.png`（對戰分頁修復的TARGET樣板圖）被找到並
點擊的訊號（15:12:00/15:56:12/17:24:31），但這3次都**不是緊接在這4次`Enter_battle FAIL`之後**
——代表`BackTitle()`新增的第10條復原規則是從其他呼叫路徑（例如`PersonalEnterLimit()`內層FLOW
失敗時的`recover`callback）觸發的，不是只有`Enter_battle FAIL`這一條路徑會用到，修復的實際涵蓋
範圍比原本設計時預期的更廣。

## 待裁示

跟[todo-enterbattle-fail-backtitle-loop.md](todo-enterbattle-fail-backtitle-loop.md)的「對戰分頁」子案例是同一個`Enter_battle FAIL`訊號底下的兩種不同症狀，不合併處理（方法論5）——那個已經修復，這個尚未查證根因，需要另外的即時偵察（例如即時截圖對照畫面實際導航路徑、或重新確認`1778119210457.png`是否仍對應畫面上的真實元素）才能推進。累計10次（09-29四次+10-01四次，另有09-28早期未分類的部分重疊），已經是這個訊號家族裡的多數情況，建議優先度應該提升，純記錄，未修復。

## 2026-10-02 再1次（累計11次）

18:59:30 account1 → 截圖`185929_account1EBStuck.png`核對是**「對戰」分頁**（已修復子案例，見下方補充）；19:01:13 account2 → `190112_account2EBStuck.png`是**正常HOME畫面**（本項子案例，Lv.60個人頁），19:01:32在19秒內自行恢復`Enter_battle OK`。今天只有1次屬本子案例，不是10-01那種全部都是（樣本間比例波動大，單日資料不足以判斷長期占比）。

## 2026-10-07 `RunPool(limit)` 21:44～21:49 的 `Enter_battle FAIL`（`/game-log-review`）

- 本日 RunPool(limit) 階段 `Enter_battle FAIL` 共 3 次；開檔核對 `214429_account1EBStuck.png`（21:44:29）、`214905_account2EBStuck.png`（21:49:06）：**兩張都是 HOME 畫面**，與本 item 的「站在 HOME 找不到目標圖」子案例一致（這次沒有再核對是哪個目標圖，第 3 次的截圖未開）。
- 兩次之後緊接著出現 `PersonalEnterLimit: CRD gone -> STATUS_EXIT`（21:45:05 account1、21:49:29 account2），見 [todo-personalenterlimit-crd-gone-runpool.md](todo-personalenterlimit-crd-gone-runpool.md)。兩者時間相鄰，不假設因果，只並列。

## 裁示結果(2026-11-10,/game-fix --all pokecard)
- 使用者選「合併成一件來查 (Recommended)」→ 本項併入統一追蹤項 [todo-enterbattle-fail-family-merged-20261110.md](todo-enterbattle-fail-family-merged-20261110.md);本項保留作證據,`待裁示` 標為已裁示(統一在合併項處理),不再各自追加待裁示。

## 2026-12-05 `/game-fix --all pokecard`
- 本項是證據紀錄，狀態追蹤在 [todo-enterbattle-fail-family-merged-20261110.md](todo-enterbattle-fail-family-merged-20261110.md)（11-10 裁示合併）。
- 本輪合併項有動到的是 selfPVP 進場（`EnterBattleSelfNew`，12-05 接入）；本項記的症狀不在那次改動裡。
- 現況（主 log，11-01 起）：限定戰 `PersonalEnterLimit: Enter_battle FAIL` 最後一次 11-21，`RED LIGHT` 最後一次 11-21。
