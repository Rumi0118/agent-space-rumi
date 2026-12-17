# 被跳過、標「觀察中／等實跑」的 item 一直沒人處理，沒有進度（2026-12-11）

## 使用者原話
- 2026-12-11：「我幾乎每天都跑game-fix, 可是你的觀察中跟實跑item都沒進度 /initiative」
- 2026-12-11：「把跳過一直沒處理這個問題 記錄成一個item」
- 相關舊裁示：2026-12-06「我的疑問是我一個小時前叫你處理 item 為什麼跳過了沒處理」；規則「任何『跳過／先不改』裁決只算一輪，下一輪要做或重問」（12-08）。

## 症狀（查證到的事實）
- 各專案 `todo-game-fix-rules-observation-check-20261128.md`（nikke／gf2／pokecard／ankulua-gf），最後一次核對是 12-04；12-05～12-11 使用者每天跑 `/game-fix`，沒有任何一次把結果寫回。
- 4 個專案的 items 中，標「觀察中／待觀察／等實跑／觀察期」的 todo 約 90 項；多數最後修改日停在 12-04～12-09。
- 觀察期滿的 item 沒人發現：12-11 掃 Nikke log 才確認 `FrontlineBaseLevelUp` 狀態機（12-08 滿 5 日）、`RemotePrepNew`（12-08 滿 5 日）早已達規則 11 的晉升條件，三天沒人處理。
- 本次 `/game-fix --all game-fix` 開頭也把這類 item 歸成「觀察中，本輪不動」，沒有去查 log；使用者的 12-11 指正就是指這件事。

## 成因（目前判斷，依據見上）
1. 流程表沒有一步是「掃觀察中 item 的確認事件」；階段 A 盤點只標「可收尾／要裁示／其餘直接修」，觀察中被當成不用動。
2. 確認事件在遊戲 log，遊戲專案不跑 `/game-fix` 就沒人去看，`/game-fix` 又只處理使用者指的那條症狀。
3. 「跳過」沒有計次或到期：觀察期有天數（規則 11），但沒有人在天數到時去驗，所以「待觀察」會一直待下去。

## 待處理（沒做，只記錄）
- 每個觀察中 item 的確認事件改成可用 log 直接判定，並在 `/game-fix --all` 階段 A 逐項掃（log 在本機＋`\\192.168.14.14\OldData\00 Old Game Log\Record\`）。
- 觀察期已滿的 item 做規則 11 晉升三件事。
- 設計如何固定掃：交給下一次 `/game-fix --all game-fix`，改法依規則 12 在結尾問使用者。

## 已做（2026-12-11）
- 掃 Nikke 12-04～12-11 log，補 3 個 item 進度（見 `todo-game-fix-rules-observation-check-note-20261211.md`）。gf2／pokecard／ankulua-gf 與 Nikke 其餘項目尚未掃。

## 2026-12-11 使用者：「想辦法用script檢查來解決」
- 新增 `work-script/sikulix-observation-check/observation-check.ps1 -Project <p> -Log <前綴>`（只讀）：item 內宣告單行 `觀察檢查：起算=YYYY-MM-DD 天數=N 事件=<regex>`，腳本逐日讀 log（本機＋NAS），事件>=1 才累計（只支援每日功能；週月功能列未宣告由人工看）；列「已滿，可晉升」與「標觀察但未宣告」兩類。
- 已測：Nikke 兩個宣告（LevelUp、RemotePrepNew）算出 5/5 已滿；假事件的假 item 停在 12-04，不會誤判已滿。
- SKILL `--all` 階段 A 加了先跑這支腳本。
- 待做：Nikke 另 19 項、其他專案的觀察 item 補「觀察檢查」宣告（需逐項判斷確認事件）；兩個已滿 item 的晉升；simply-check 見上方「複驗 yes」行。
- simply-check 12-11：第 1 輪 no（「失敗須為 0」無出處，已刪；週月功能腳本不支援，已在檔頭註明並列未宣告），複驗 `simply-1 | yes`。SPEC 規則 11 列已補指向腳本。

## 2026-12-11 /game-fix 處理（使用者：「你做錯方向了／我叫你用 script 檢查處理這個 item」「用 /game-fix 處理」）
- 方向修正：不再停下來問「要不要逐項補宣告」，直接用 observation-check.ps1 掃並補宣告，結果寫回 item。
- 已補宣告（事件已確認 log 內有出現、腳本實跑驗過）：
  - Nikke：`pvp-special-arena-daily-2x`（PVPSpecialNew_battle，起算 12-03）5/5 已滿；`balalink-chrome-not-logged-in`（BalalinkLoginNew，起算 11-25）5/5 已滿；`normal-shop`／`arena-shop`（BuyNormal.bought，起算 12-10）1/5。連同先前 LevelUp、RemotePrepNew，Nikke 已滿 4 項。
  - GF2：4 個喝水／客廳 item（WaterNew5_Result.ok=True，起算 12-07）4/5。
- 沒宣告的原因（不是跳過）：
  - Ankulua／GF Lua 側事件（GoInfoRoom Finish 等）不在 `Ankulua_*_Log.txt` 前綴 log 內，腳本讀不到。
  - 確認事件是「自然出現才算」（空白清單、感謝框、卡牌提示、灰畫面卡住等）或週／月功能：由人工看，腳本列在「未宣告」。
  - `MoneyBuyFlowNew`：log 沒有該函式事件名，12-05 還出現 `Daily flow failed, restart game`，不是乾淨的日數可算。
- 晉升（規則 11）尚未做：Nikke 已滿 4 項需改 Nikke.py（移除舊函式、正名、拿掉測試內容）。12-11 09:44 有排程 java 持鎖在跑，依最基礎運作想法不動現役腳本；等鎖放掉、先做 known-good 快照、走 /initiative＋simply-check、改完單跑最後一版再晉升。

## 2026-12-11 使用者糾正（同輪）
- 我把剩餘 item 當成要自己 live 單跑才算驗證，並問使用者「等排程還是先停」。使用者：「你要親自動手跑嗎?／沒有要用 log 的方式讓日常排程跑的時候就順便驗證嗎?」
- 做法：改碼接進主流程後，加「觀察檢查：…」宣告，由排程 log 驗證；不為驗證單跑、不佔鎖。

## 2026-12-11 結案（第 4 次 `/game-fix --all game-fix`）
完成條件已達成：observation-check.ps1 存在並寫進 SKILL 階段 A 開頭，本輪實跑列出宣告項進度與未宣告項；all-gate.ps1 start/finish 強制每項登記。使用者指定的「script 檢查」已落地。
