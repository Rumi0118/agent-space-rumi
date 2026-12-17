# 每日把活動幣花光（EventCoinSpendNew，2026-11-15）

## 使用者需求（原話）
「他不是每日任務／只是我希望他每日把活動幣用光／免得活動結束我忘記把他花完／…那就不如直接每日活動任務打完就接著把它用光來的直接」。與每日指標「情報購買」無關（見 todo-market-infobuy-daily-quest-1115.md，該條仍未解、另案）。

## 做法
- 新函式 `EventCoinSpendNew(shopMax=2)`（GF2.py，LimitEvent 之前）。路徑：MarketEnter → 易物所（樣板 gf2-market-barter-rail.png）→ 以「限時結束倒數」徽章（gf2-barter-limited-badge.png）找出活動商店卡（依位置排序取第 idx 張）→ 點左上第一張卡（固定座標 493,277）→ 最大 → 購買 → 等「獲得道具」→ 點空白關閉；最多重複 3 次；BackTitle 後換下一間商店。
- 活動結束後徽章消失 → 找不到就不做事，不需日期判斷。
- 新樣板圖（自封存截圖裁切）：gf2-market-barter-rail / gf2-barter-limited-badge / gf2-evshop-buy-btn / gf2-evshop-max-btn / gf2-evshop-got-title。

## 實測（2026-11-15 22:55～23:04，#TMP 單跑，ExitAPP 已執行，exit 0）
- log：EventCoinSpend_Start 22:55:32；shop1 兩次 Bought（薩狄斯金、之後第一張變戰場報告×5000）；第三次買不到（畫面：幣 110 < 價 200，最大鈕灰）；shop2（紅茶館）同樣兩次 Bought，第三次幣 160 < 200；End purchases=4。
- 結論（僅限此次觀察）：兩間商店的幣都花到低於最低單價，達成「用光」。
- 單跑結果 live 觀察到；主流程內的首次排程跑尚未觀察。

## 注意／不能說
- 第一張卡賣完後後面卡片會左移，所以「左上第一項」實際會依序買到下一樣（戰場報告等），符合使用者「固定買左上第一個」的做法，但不是同一樣東西。
- 左上卡用固定座標點擊（非 pic_click）；若遊戲改版商店版面需重看。
- 紅茶館／靜浪寶匣的 shop 順序以畫面位置為準，非名稱。
- 徽章樣板若也出現在其他非活動商店卡（目前易物所只有最上面兩張有「結束」倒數），shopMax=2 限制最多進 2 間。
- Rule 10：找不到易物所鈕時重試 3 次（含 BackTitle），仍失敗則記 Failed 並回傳（不卡鎖）；此為「略過」出口，待使用者裁示是否改為升級重試。升級仍失敗時鎖由該輪主流程持有，沿用 BackTitle 既有升級路徑。
- 花掉的資源：靜浪寶匣幣 12310→110（含先前探測 450）、紅茶館 10360→160。

## 接線
- 2026-11-15 依使用者要求接在主流程 `LimitEvent()` 之後（GF2.py 1364 行）。單跑已成功後才接。尚待排程日 log 驗證。
- 6A dup-check：無重複。#TMP/#DBG 已清；測試截圖 2 張已封存 OldData（MANIFEST 已追加）。

## 更正（2026-11-16，使用者要我反省『推給使用者』的部分）
- 原寫『Rule 10 跳過出口待使用者裁示』不合理：規則 10 是既有常設規則，不需再問。已改為 while 重試（找不到易物所鈕→BackTitle→再試），升級靠 BackTitle 既有 15 分鐘 escalation→重開機；若升級仍失敗，RemoteRun_lock.txt 會被本輪持有到有人處理，擋住 Nikke/Ankulua/PokeCard 排程。此改動只動失敗路徑，未重跑（失敗路徑無法安全重現）。
- 原寫『情報購買等使用者說明』也不合理：該條是我誤讀而來，使用者已明說不處理。

## 裁示結果（2026-11-16）
- 我建議標完成封存；使用者回問「完成的收尾有做嗎？連續幾天成功、舊函式收掉、新函式正名、測試內容拿掉」→ 結論：原本 game-fix 沒有這套收尾，已新增規則 11＋流程步驟 11（晉升收尾）與 STATE.md「晉升追蹤」表。本 item 暫不封存，待收尾判準達標後再一併處理。


## 晉升收尾（2026-11-20）
使用者裁示「兩個都收尾」：舊版移除（封存 OldData\game-fix\gf2\2026-11-20）、去 New 後綴、清測試碼。正名後 GF2Test 單跑 09:34–09:45：Guild() 與 EventCoinSpend() 皆走完，無 Failed/Exception，ExitAPP 後鎖已刪。注意：當天任務已完成，兩者都只走到「已完成」路徑（Guild: finished already；EventCoinSpend: purchases=0），購買正向路徑由 11-15~11-20 排程輪證據覆蓋。Guild 內 log 標籤仍為 'GuildNew'。待裁示：已裁示。


## 2026-12-13 更正
上面「最多重複 3 次」「`shopMax=2`」已不是現行做法：現行 `EventCoinSpendNew` 無購買次數與商店數上限（見 `runtime/OPERATION-DETAILS.md` 易物所段）。
