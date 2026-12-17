# `PVProokie_WhileForceBreak`（10-20 ×1、10-21 ×1）

**狀態**：已結案（2026-11-30 /game-fix --all：11-09 起該出口 log 改為 Daily 5 battles done（使用者裁示的正常出口），11-10～11-30 全部 log 無 PVProokie_WhileForceBreak；再現就重開）
**發現日期**：2026-10-21（`/game-log-review NIKKE`）

## 2026-10-21 事實（run1）

- 原始碼 `PVProokie()`（`Nikke.py:694-712`）：`while` 每圈最多一場 `FinishBattle`，`tmp` 每圈 +1，`tmp>4`（第 5 圈後）就印 `PVProokie_WhileForceBreak` 並 `break`；另一條出口是 `exists(1749126323940 …, 14)` 為 false 時直接 `break`（不印 label）。所以這個 label 是**圈數上限（5 場）**，不是時間 timeout。
- 10-21：`PVP_Rookie` 05:00:37 → `PVProokie_WhileForceBreak` 05:05:11（約 4.5 分鐘）→ `PVP_Champion` 05:06:24。
- 10-20：`PVP_Rookie` ×3、`PVProokie_WhileForceBreak` ×1（三輪裡一輪）；10-08 item 也提過同輪出現一次（`items/done-2026-10-08-finishbattle-100-cap-0531-0542.md` 第 17 行，標明為各自既有的上限行為）。
- 10-21 的 Rookie 這一段 `FinishBattle` 沒有 `FinishBattle_WhileForceBreak`。

## 不能說

- 「5 場是遊戲每日可打場數」：沒有遊戲規則證據；只能說碰到程式內的 5 圈上限，不能說是異常也不能說是正常。
- 5 場是否都真的完成對戰：沒有每場截圖，log 只看到上限被撞到。

## 待裁示（本次未動手、未詢問）

1. 5 場上限與遊戲每日實際可打場數是否一致（需使用者確認）；一致的話這個 label 屬於「正常出口」，是否改成不誤導的 log 文字。
2. 是否統計 10-16～10-19 該 label 次數（NAS `Record\`）。

## 2026-10-22 追加（`/game-log-review nikke`）
事實：10-22 run 的 `PVP_Rookie 10:40:48` 之後主 log 無 `PVProokie_WhileForceBreak`，而是 `BackTitle()` 15 分鐘 timeout（11:00:14），截圖為 Rookie Arena DEFEAT 結算頁，另開 [[todo-2026-10-22-backtitle-timeout-after-pvprookie-defeat-screen]]。
不能說：兩者是否相關。待裁示：無。

## 2026-10-27 追加（`/game-log-review NIKKE`）
### 事實
- 原始碼：`PVProokie`（Nikke.py:797–815）迴圈在 `tmp>4`（打滿 5 場）時印 `PVProokie_WhileForceBreak`；唯一其他出口是 `else: break`（偵測不到對手鈕，不印該標籤）。
- 10-27 `PVP_Rookie` 04:53:50 → `PVProokie_WhileForceBreak` 04:58:03（約 4 分 13 秒），其後 `BackTitle` 路徑接 `PVP_Champion`，run 乾淨結束。
### 不能說
- 不能說這 5 場是否等於遊戲當日可打場數（本輪沒看遊戲畫面）；因此不能把此標籤定性為正常出口或異常，只能說是「5 場上限到達」。
### 待裁示
- 沿用本檔既有待裁示 1、2（5 場是否與遊戲一致、是否統計歷史次數）；無新增。
## 2026-10-29／10-30 追加（/game-log-review）
事實：`PVProokie_WhileForceBreak` 10-29 12:15:13、10-30 05:27:34 各 1 筆；晚班 22:37 run 無。標籤分類沿用 10-27（5 場上限）。
不能說：未開截圖，未判定是否異常。
待裁示：無（沿用既有）。


## 2026-11-01 /game-log-review
- 10-31 04:58:57 `PVProokie_WhileForceBreak` 1 次（早班）；11-01 無。未開截圖，成因未查。
## 2026-11-02 /game-log-review nikke 追加
- 事實：`PVProokie_WhileForceBreak` 04:50:34 一筆（04:46:47 PVP_Rookie 起），run 其後繼續到乾淨結束。
- 不能說：是否為真正 timeout 或正常出口，本次未回原始碼確認。
- 待裁示：無。

## 2026-11-06 /game-log-review：11-03～11-06 延續
### 事實
- 本 item 對應的 WhileForceBreak 在 11-03、11-04（05:31）、11-05（PVProokie 04:42）、11-06 仍出現（GetHeart PeopleAsk/Step 與 PVProokie 兩類）。未逐次開截圖。
### 不能說
- 不能說成因有變；沒有新程式碼改動，也沒有新證據。
### 待裁示
- 無（沿用原待裁示）。

## 2026-11-09 /game-log-review nikke 追加
**事實**：11-09 早上 `04:50:31` PVProokie WhileForceBreak 1 次（run 乾淨結束）。**不能說**：是否為正常出口／上限到達，本次未回原始碼確認。**待裁示**：無。

## 裁示結果（2026-11-09，重新載入新版 /game-fix 後統一詢問）
使用者回答：「對，每天 5 場」。結論：PVProokie_WhileForceBreak 是 5 場打滿的正常出口，非異常；做法：只把該 log 文字改成不誤導的說法（/game-fix，改使用者既有程式碼的 log 字串，已由此裁示許可）。待裁示已裁示。

## /game-fix 處理（2026-11-09 19:2x，依裁示「對，每天 5 場」）
- 改動：`Nikke.py:836` log 字串 `PVProokie_WhileForceBreak` → `PVProokie_Daily 5 battles done`（只改字串，行為不變；快照 `D:\GameKnownGood\Nikke\2026-11-09_1920`；與快照 diff 僅此一行＋OpenBox 一行）。
- 驗證：只有字串替換，未實跑（排程 Nikke 當下正在跑，單跑會撞鎖）；要等下一輪排程出現 PVProokie 才看得到新字樣。不說「已修復」。
- 影響：舊分析（grep `WhileForceBreak` 統計）之後 PVProokie 不再計入；log-query 工具已 grep 確認沒有引用此標籤。
- 6A：只改字串，不涉及重複片段。

## 2026-11-18 /game-fix --all 盤點（唯讀，未改程式）
**事實**：11-18 早班（Start 04:xx／End 1/1）本機 log：`InterceptionBOSS battle 1–5 result:True`（05:18:53–05:20:28）、`PVProokie_Daily 5 battles done`（04:58:05）、OpenBox 完整跑完（06:00–06:02）；無 Exception、無 BackTitle／RebootRemote（14:39 的 RebootRemote Fail 是我單跑 ExitAPP 測試所致，非排程）。11-17 的 `BackTitle_WhileForceBreak` 11:22:34 是單跑測試窗，不是排程。
**不能說**：今天沒有症狀不等於已修好；各 item 原本的待驗證條件（晚班 DailyDone Skip、`not enter` 分支、模擬室白畫面等）仍待自然排程事件。
**待裁示**：無。本輪未動程式碼，維持觀察。
