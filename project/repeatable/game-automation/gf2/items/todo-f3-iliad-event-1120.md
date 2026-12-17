# 伊利昂之圍（ILIAD）活動物資換圖＋下篇交接（2026-11-20）

使用者需求（11-20，附手機截圖）：現在打上篇的物資；27 天後下篇開放改打下篇的物資。活動 2026.11.19 09:00 – 2027.01.06 18:59；上篇 11.19–12.30，下篇約 12/17 開。

## 事實
- 偵察（GF2Scout，已封存）：F3 → 限時開啟 → 伊利昂之圍卡片 → 上篇 → 劇情模式頁 → 「物資」分頁 → 物資模式頁（KF-1-3/4/5，KF-1-5 為最後一關）。
- 新樣板（GF2.sikuli）：`SpecialCard_Iliad.png`、`SpecialSupply_Iliad.png`、`SpecialStage_KF15.png`、`SpecialLayer_IliadShang.png`、`SpecialLayer_IliadXia.png`；離線對截圖 0.999–1.0。
- KF15 樣板在 0.90 會把 KF-1-3(0.944)/KF-1-4(0.935) 也算進來，取最高分仍對；已收緊 0.97。
- GF2.py 設定：slot1 = 上篇，`SpecialEndDate1 = 2026-12-17`（<=）；slot2 = 下篇，`SpecialStartDate2 = 2026-12-18`、`SpecialEndDate2 = 2027-01-07`，`SpecialEnter2_run = False`（下篇樣板未抓）。LimitEvent slot2 條件加了 `SpecialEnter2_run and`。
- live 單跑真實 `LimitEvent()` 兩次（03:11–03:19、03:41–03:49）：皆印 Complete、無 Failed、ExitAPP、鎖釋放。物資段耗時 99 秒／96 秒（若卡片沒比對到，exist 10 秒後就會直接印 Complete，不會這麼久）。
- 備份：known-good `D:\GameKnownGood\GF2\2026-11-20_0309`；測試資料夾與截圖已封存 `\192.168.14.14\OldData\game-fix\gf2\2026-11-20\`（215 檔，大小一致）。

## 不能說
- 不能說「已修復／物資確定有打」：沒有關卡進行中的截圖，僅有耗時間接證據；待排程輪（Detail 或遊戲內物資次數）確認。
- 下篇物資分頁標籤／關卡名（不一定是 KF-1-5）未知；`SpecialRepeatPage_2`、`SpecialRepeatEnter_2` 目前是佔位，slot2 關閉中。

## 下篇交接（約 12/17 09:00 後）
1. 下篇開放後實機抓：下篇物資分頁、最後一關樣板（偵察手法同上篇）。
2. 填 `SpecialRepeatPage_2`、`SpecialRepeatEnter_2`，`SpecialEnter2_run = True`；slot1 在 12/17 後自動停（game_day <= 12/17）。
3. 單跑 LimitEvent 驗證至看到進關，再收尾。

## 6A 重複檢查
LimitEvent slot1／slot2 兩段幾乎逐行重複（使用者既有程式碼）。候選抽取：`_SpecialSupply(enter1, enter2enable, enter2, repeatPage, repeatEnter, tag)`，兩處呼叫。只記錄，不改。

## 其他
- 活動商店硬幣：`EventCoinSpendNew`（見 todo-event-coin-daily-spend-1115.md）是否適用伊利昂之圍商店未查；列為待確認。
- 情報購買＝不處理（既有裁示）。

## 待裁示
- 下篇樣板抓取在 12/17 需要有人（我）在當天開 session 執行；是否要排一個提醒／排程任務，見收尾詢問。

## 2026-11-20 /game-log-review 追加（排程輪證據）
### 事實
- 11-20 排程輪 05:57:10–07:04:14：1 輪、乾淨結束、0 Failed、0 RebootRemote、0 Exception（05:04–05:57 在等 `RemoteRun_lock`，等 53 分鐘，非 GF2 持鎖）。
- LimitEvent 06:17:17 Start → 06:20:00 `No reward`（邊界推進段）→ 06:21:29 Complete（物資段耗時 89 秒）→ 06:22:28 Guild end；與單跑 96～99 秒同量級。EventCoinSpend 緊接買到新活動商店 `purchases=2`。
- 物資段耗時與單跑一致，仍是間接證據（無進關截圖）。
- 11-19 遊戲日第二輪（02:13:55）`1753840012312.png`（邊界推進分頁項）wait-Failed 一次，截圖＝限時開啟清單，右上「邊界推進 3天2小時」卡仍在；該輪發生在改設定前（config 尚為舊活動），次日排程輪同位置未再 Failed。單次，成因不明。
### 不能說
- 不能說物資「已打」：沒有畫面證據。不能說 02:13 失敗的成因（可能是倒數文字變動，未驗證）。
### 待裁示
- 下篇提醒：使用者在詢問當下中止了 AskUserQuestion（未回答），維持「待裁示」，不擅自排程。

## 裁示結果（2026-11-20）
- 使用者選「下篇提醒：不用排」：不建排程，使用者到時再叫我（下篇 12/18 起在樣板抓取前不會自動打，已告知）。
- 使用者選「兩個都收尾」（EventCoinSpendNew、GuildNew 晉升收尾，見 STATE 晉升追蹤）。待裁示已裁示。


## 2026-11-21 /game-fix --all 本輪記錄（只讀 log，未改程式；來源：NAS GF2_2026-11-20、本機 GF2_2026-11-21）
- 事實：11-20 早輪 `EventCoinSpend` purchases=2、晚輪 purchases=0（皆走到 End）。晉升收尾已於 11-20 裁示。下篇（12/17）交接仍待排進 TODO.md 提醒，本輪處理。

## 2026-12-09 明天改打中篇（取代上面的「下篇交接」）
### 事實
- 使用者原話：「明天開missionspe的新活動／記得不要再打舊的」→（確認是 GF2）「明天打中篇」。
- 11-20 偵察圖 `\\192.168.14.14\OldData\game-fix\gf2\2026-11-20\scratch\scout2_after_card.png`：活動分**上／中／下**三篇；上篇、中篇有「劇情＋物資」，下篇只有「劇情」。上面記的「下篇物資 12/18 起」是錯的。
- `GF2.py` `MissionSpeEndDate1`：12-17 → 12-09（遊戲日 12-10 起不打上篇）。快照 `D:\GameKnownGood\GF2\2026-12-09_0921`。排程實跑尚未看到。
### 下一步（12-10 中篇開放後，走 game-fix）
1. 偵察中篇入口與物資分頁，抓中篇卡層、最後一關樣板（`SpecialLayer_IliadXia.png` 是下篇的，中篇要另抓）。
2. 填 slot 2：`MissionSpeEnter2_2`、`MissionSpeRepeatPage_2`、`MissionSpeRepeatEnter_2`、`MissionSpeStartDate2 = 12-10`、`MissionSpeEndDate2`、`MissionSpeEnter2_run = True`。
3. 單跑 `MissionSpe()` 到看見進關（當天排程輪在開放前已跑完，這次單跑同時補上當天的份）→ ExitAPP → 放鎖。
- 12-10 09:23 的一次性自動喚醒被權限機制擋下，**沒有排程**；要由使用者叫我（或使用者允許排程）。
- 同日活動函式改名另記：`todo-rename-limitevent-to-missionspe-1209.md`。

## 2026-12-10 12:40 使用者裁示：中篇等第 5 關能打再更新（game-fix --all）

- 使用者原話：「中篇活動的物資還沒打／現在應該只能打第一關／我不知道和第五關有沒有收益上的差異／如果有的話我希望等第五關可以打再更新」。
- 因此：`MissionSpeEnter2_run` 維持 False、slot 2 不填（先不動程式）。
- 條件「第 1 關與第 5 關收益有沒有差」目前**沒有證據**：網路搜尋查無伊利昂之圍物資模式獎勵資料；上篇舊截圖（`\\192.168.14.14\OldData\game-fix\gf2\2026-11-20\scratch\scout4_supply.png`）只有關卡地圖 KF-1-3/1-4/1-5，看不到各關獎勵。
- 待辦（Nikke 12:37 起持鎖，約數小時；鎖放掉後做）：單跑偵察進中篇物資模式，開第 1 關與（若可見）第 5 關的關卡資訊／獎勵預覽，比對收益；有差→等第 5 關開放再填 slot 2，無差→直接填第 1 關版。
- 12-10 12:38 起的偵察單跑因 Nikke 先拿到鎖而停掉（只停我自己的 pid 11700）；`GF2SingleRun.sikuli` 測試副本已刪除，舊 12-09 殘留版已封存 `\\192.168.14.14\OldData\game-fix\gf2\2026-12-10\GF2SingleRun_leftover_1209.sikuli`。


## 2026-12-10 14:12 實機偵察結果（中篇物資）
- 中篇已開（12.10–12.30，入口顯示「劇情5%、物資0%」）；物資模式只有 AF-1-1 可打（已三星），AF-1-2 起全上鎖。
- AF-1-1 預覽：特殊獎勵 50 個物品（首通類）；作戰獎勵清單當下未載入，看不到。
- 第 5 關尚未解鎖，無法比較第 1 / 第 5 關收益。依使用者 12-10 裁示「若有差異希望等第五關可以打再更新」，`GF2.py` 不動，`MissionSpeEnter2_run` 維持 False。
- 待辦：第 5 關可打時（或 AF-1-2 起解鎖後）再偵察一次，比較作戰獎勵。
- 流程教訓：偵察用單跑副本結尾必須有 `common.Semaphore(..., "release")`，否則留孤兒鎖（這次已手動放掉，Nikke 已正常接手）。

## 2026-12-11 中篇（slot1 改指中篇）live 驗證
- 12-10 使用者條件「等第五關可以打再更新」已滿足：物資模式 AF-1-2～AF-1-5 全解鎖三星（`Detail\125724_ZhongE2.png`）。AF-1-5 面板有「自律／挑戰」（`125730_ZhongF.png`）；AF-1-1 與 AF-1-5 收益差異未比（作戰獎勵欄被截斷），依使用者原則用最後一關 AF-1-5。
- GF2.py 改動（快照 `D:\GameKnownGood\GF2\2026-12-11_1300`）：`MissionSpeEndDate1` 12-09→12-30（`<=`）；`MissionSpeEnter2` 換成 `SpecialLayer_IliadZhong.png`（中篇按鈕，新增）；`MissionSpeRepeatEnter` 換成 `SpecialStage_AF15.png`（新增，similar 0.97）。slot2（下篇）沒動。
- 單跑逐步（13:12，log `T_*`）：card／layer／supply／stage 四個樣板全部 S:1.00 命中，SpeC 截圖為 AF-1-5 面板。
- 完整 `MissionSpe()` 單跑（13:03–13:06）：活動計數 3→0（12:20 截圖 3、13:12 截圖 0），特洛伊遺產金幣 4400→6800（＝3 場×800），證明自律 3 場跑完、流程到 `Complete MissionSpe daily mission`。
- 待辦：12-30 中篇結束後 slot1 要改下篇（下篇約 12/31 後開、只有劇情無物資→可能不用）；樣板與日期不放入 .py 備註（規則 13），此處即記錄。

## 2026-12-13 /game-fix --all gf2
- 早輪 08:15:23 `Complete MissionSpe daily mission`，slot1 仍打中篇（到 12-30）。無新症狀，不改程式。
