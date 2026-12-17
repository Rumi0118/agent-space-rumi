# OpenBox `item check fail`（10-20 ×3、10-21 ×2）

**狀態**：已結案（2026-11-30 /game-fix --all：封存 log 11-10～11-30 無 item check fail，最後一次 11-09；再現就重開）
**發現日期**：2026-10-21（`/game-log-review NIKKE`）

## 2026-10-21 事實（run1）

- `OpenBoxItem2`（`Nikke.py:1031-1052`）：`exists(Item, 1)` 找到並點擊 `Item` 後，若 10 秒內 `exists(ItemCheck, 10)` 為 false，就跑 `pic_click("1776998612284.png", method="while", max_click=11)`，印 `OpenBox_item check fail` 並 `return False`（該項目整個略過，不開箱）。
- 呼叫端 `BOX_ITEMS`（`Nikke.py:1074-1092`）先印 label 才呼叫，所以 `item check fail` 屬於其**前一行**的 label：
  - 06:15:41：`skill box 1 select` 那一項（06:15:12 `Found P(1779256060099) S:0.9`，06:15:26 `[while] Loop: 1 1776998612284`）。
  - 06:16:17：`skill box 2 select` 那一項（06:15:48 `Found P(1779256074946) S:0.91`，06:16:03 `[while] Loop: 1 1776998612284`）。
- 同一段 `OpenBox`（17 項，結果行在各 label 之後）：`item check` 通過 6 項（`item box red ball`、`module`、`company weapon`、`skill box 1`、`collectibles box`、`sticker draw`）；`item not found` 9 項（`item box red box`、`Recycle item II`、`battery`、`skill box 2`、`skill box 3`、`maintainance box 1`／`2`、`sticker box 1`／`2`，來自 `exists(Item, 1)` 為 false，另一條路徑，不是本 item 的症狀）；`item check fail` 2 項（見上）。
- 10-20 主 log 同款 `item check fail` 3 次；10-21 為 2 次。10-19 以前未查。
- 兩次失敗都是 `skill box 1 select`／`skill box 2 select` 這兩項（`similar` 0.90／0.91）；其他項目也用 0.90 精度，只能說「失敗的兩次是這兩項」，不能說只有它們會失敗，也沒有 10-19 以前的對照。
- **沒有畫面證據**：`exists` 探測不留截圖，`Detail\` 在 06:15～06:16 沒有對應 `.p.png`，所以不知道當時畫面。

## 不能說

- 失敗原因：不能說是樣板圖失效、點錯項目、頁面沒載入或項目數量為 0——沒有畫面。
- 失敗是否造成實際損失（該類箱子沒開）：沒對照遊戲內背包。
- 「選取後的確認畫面本來就長得不一樣」之類的因果：未查證。

## 待裁示（本次未動手、未詢問）

1. 是否在 `item check fail` 前補一張診斷截圖（`CapturePic`，只加截圖、不加動作），累積幾天畫面再判斷。
2. `skill box 1 select`／`skill box 2 select` 兩項是否本來就可能在背包中為 0（需使用者確認遊戲內狀態）；若是，`item check fail` 可能是正常出口，需另設 log。
3. 是否統計 10-16～10-19 的 `item check fail`（NAS `Record\`）。

## 2026-10-21 run2 追加

### 事實
- run2 `OpenBox_item check fail` ×2；無畫面證據（探測類失敗不留圖）。
- run1 同日也 ×2（06:15:41／06:16:17）。

### 不能說
- 不能說兩次的原因或是否同一個箱子；未查該函式分支。

### 待裁示
- 無（持續累積事實；需要時再裁示是否加診斷截圖）。

## 裁示結果（2026-11-09，重新載入新版 /game-fix 後統一詢問）
使用者回答：「有可能本來就是 0」（技能盒 1／2）。結論：item check fail 可能是正常結果；做法：改成不誤導的 log 文字（/game-fix）。10-16～10-19 統計不做。待裁示已裁示。

## /game-fix 處理（2026-11-09 19:2x，依裁示「有可能本來就是 0」）
- 改動：`Nikke.py:1318` log 字串 `OpenBox_item check fail` → `OpenBox_item not available`（只改字串；`return False` 與前面的 `pic_click ... while` 行為不變）。快照同上。
- 驗證：未實跑，等下一輪排程出現該分支；不說「已修復」。不能說：這個分支的「0」是否一定是數量為 0（沒有畫面證據，只是裁示判斷）。

## 2026-11-18 /game-fix --all 盤點（唯讀，未改程式）
**事實**：11-18 早班（Start 04:xx／End 1/1）本機 log：`InterceptionBOSS battle 1–5 result:True`（05:18:53–05:20:28）、`PVProokie_Daily 5 battles done`（04:58:05）、OpenBox 完整跑完（06:00–06:02）；無 Exception、無 BackTitle／RebootRemote（14:39 的 RebootRemote Fail 是我單跑 ExitAPP 測試所致，非排程）。11-17 的 `BackTitle_WhileForceBreak` 11:22:34 是單跑測試窗，不是排程。
**不能說**：今天沒有症狀不等於已修好；各 item 原本的待驗證條件（晚班 DailyDone Skip、`not enter` 分支、模擬室白畫面等）仍待自然排程事件。
**待裁示**：無。本輪未動程式碼，維持觀察。


- 2026-12-04：領域規則已搬至 `agent/AGENT.md` 規則 3h。
