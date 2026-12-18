# TODO — 2026-11-01 RunPool(limit,50) 回顧版：每場戰鬥結束後 `Enter_battle FAIL -> BackTitle`（5 次；3 次恢復、2 次未恢復）

> 純事實記錄，無因果結論。與 [todo-enterbattle-fail-backtitle-loop.md](todo-enterbattle-fail-backtitle-loop.md)（對戰分頁子案例，已結案）、[todo-enterbattle-home-screen-target-not-found.md](todo-enterbattle-home-screen-target-not-found.md)（HOME 子案例）、[todo-account1-runpool-limit-enterbattle-fail-loop-20261015.md](todo-account1-runpool-limit-enterbattle-fail-loop-20261015.md)（10-15 常態版）分開記錄；回顧版版面見 [done-limit-review-layout-20261030.md](done-limit-review-layout-20261030.md)。

## 事實（`PokeCard_2026-11-01_Log.txt` 22:14:32 起的 run，RunPool 23:05:12 START，account1）
- 4 場戰鬥都走 `LimitPickReviewDeck: review layout -> click deck pill`（23:10:06、23:18:29、23:27:09、23:32:04）→ `GREEN LIGHT - FLOW complete`（23:10:58、23:19:30、23:28:10、23:33:02）。
- 戰鬥結果：23:11:01 開打 → 23:16:27 win（5:26，win count 6/50）；23:19:33 → 23:24:50 win（5:17，7/50）；23:28:13 → 23:30:01 win（1:48，8/50）；23:33:04 → 23:40:01 `Battle defeated`（6:57，`Finish -> win count: 8/50`）。
- 每場結束後 18–20 秒內都出現 `Enter_battle FAIL -> BackTitle`：23:17:10（Finish 23:16:51 後 19 秒）、23:25:34（Finish 23:25:14 後 20 秒）、23:30:42（23:30:24 後 18 秒）、23:40:35（23:40:17 後 18 秒）、23:41:14。
- 恢復情況：23:17:10 → `BackTitle diag: home verify=1` → 23:17:42 `Enter_battle OK`（32 秒）；23:25:34 → verify=1 → `step2 re-click 1、2` → 23:26:26 OK（52 秒）；23:30:42 → verify=1 → `step2 re-click 1` → 23:31:21 OK（39 秒）；23:40:35 與 23:41:14 兩次 `home verify=0`，第二輪 `account1 enter` 之後（23:41:38）被 `Stop-GameScripts` 終止（見 [killed-by-stop-gamescripts](todo-run-20261101-runpool-killed-by-stop-gamescripts.md)），沒有看到恢復或再次失敗。
- 截圖（已開 4 張）：`231709_account1EBStuck.png`、`233041_account1EBStuck.png`、`234114_account1EBStuck.png`、`234055_account1BTpost.png`，account1 視窗都停在「復刻PROMO掉落活動2026」的牌組清單頁（到 2026/11/13；首列「烈空坐ex牌組（特別活動2025）」已打勾；底部浮動鈕牌組／返回／兌換處／任務）。右半桌面沒有 account2 視窗（RunPool 依序跑）。`234114` 與 `234055`（未恢復那一輪 BackTitle 之後約 20 秒）首列都有載入圈；兩者畫面與 EBStuck 當下相同。其餘 EBStuck（232533）與 BTpre／BTpost 其他幾張沒開。
- 同輪 22:27:28 有一張 wait-Failed 截圖 `222727_1780562135525.p.png`（friend_click 區段），未開。

## 不能說
- 不能說這個清單頁就是戰鬥結束後遊戲自己回到的頁面（log 只有 Finish 後 18–20 秒的 `Enter_battle FAIL`，沒有中間畫面）。
- 不能說回顧版版面是成因；也不能說跟 10-30 的修改有關（沒有修改前後的對照樣本）。
- 兩次未恢復為何 `home verify=0`、BackTitle 後畫面為何仍是清單頁：無證據；只有 2 次、之後被終止，不能說會不會自己恢復。

## 待裁示
- 先記錄、不處理（3/5 在 32–52 秒內恢復），累積更多樣本再判斷？或現在就查 `Enter_battle` 步驟①在清單頁的行為？（動手前須過 `sikulix-maintain-checklist.md` 全部 11 組，尤其群組 3「精準度優先於延長 timeout」、群組 5「不編因果故事」；本次未動碼。）

## 2026-11-02 17:06–17:41 第二天樣本（game-log-review pokecard；account2，回顧版）
### 事實
- 4 場全勝戰鬥各結束一次，每次都 `Enter_battle FAIL -> BackTitle`：17:12:12（`Finish` 17:11:54 後 18 秒）、17:22:28（17:22:10 後 18 秒）、17:30:53（17:30:36 後 17 秒）、17:38:29（17:38:11 後 18 秒）；4／4。
- 4 次都 `BackTitle ad found` 後 7–11 秒 `BackTitle diag: home verify=1`，再 `account2 enter`、`step2 re-click` 1–2 次，`Enter_battle OK` 分別在 17:13:12（FAIL 後 60 秒）、17:23:12（44 秒）、17:31:34（41 秒）、17:39:09（40 秒）；全部恢復，沒有 `verify=0`。
- 已開截圖 3 張：`171211_account2EBStuck.png`、`173828_account2EBStuck.png`＝MuMu 停在「復刻PROMO掉落活動2026」清單頁（到 2026/11/13；首列「烈空坐ex牌組（特別活動2025）」有大勾勾、第二列「超級大比鳥ex牌組（超級崛起）」、底部浮動鈕牌組／返回／兌換處／任務；活動剩餘時間 02小時12分 → 01小時46分）；`171229_account2BTpost.png`＝BackTitle 之後的首頁（載入圈、倒數 07小時58分、得卡挑戰 05小時18分）。與 11-01 那 4 張清單頁相同。
- 全 log `Enter_battle FAIL` 只有這 4 次（selfPVP 階段 0 次）；`Enter_battle step2 re-click` 全 log 16 次（selfPVP 階段 8、RunPool 階段 8）；`BackTitle diag` 4 筆。
### 不能說
- 不能說這個清單頁就是戰鬥結束後遊戲自己回到的頁面：Finish 後 17–18 秒才有截圖，中間沒有畫面。
- 不能說 11-01 兩次 `home verify=0` 未恢復的情況本輪沒再發生就代表改善：樣本只有 4 次、且 11-01 是 account1、本輪是 account2，兩次之間 12:46 還改了 `LimitBattleEnter`。
- 不能說成因：每場戰鬥結束後固定 4／4 同一現象，但 `Enter_battle` 在清單頁失敗的原因沒有證據。
### 待裁示
- 同上節：先記錄、不處理（本輪 4／4 在 40–60 秒內自行恢復，每場約多花 1 分鐘），累積樣本再判斷；或現在就查 `Enter_battle` 步驟①在清單頁的行為（需過 `sikulix-maintain-checklist.md` 全部 11 組）。
## 裁示結果(2026-11-10,/game-fix --all pokecard)
- 使用者選「合併成一件來查 (Recommended)」→ 本項併入統一追蹤項 [todo-enterbattle-fail-family-merged-20261110.md](todo-enterbattle-fail-family-merged-20261110.md);本項保留作證據,`待裁示` 標為已裁示(統一在合併項處理),不再各自追加待裁示。

## 2026-12-05 `/game-fix --all pokecard`
- 本項是證據紀錄，狀態追蹤在 [todo-enterbattle-fail-family-merged-20261110.md](todo-enterbattle-fail-family-merged-20261110.md)（11-10 裁示合併）。
- 本輪合併項有動到的是 selfPVP 進場（`EnterBattleSelfNew`，12-05 接入）；本項記的症狀不在那次改動裡。
- 現況（主 log，11-01 起）：限定戰 `PersonalEnterLimit: Enter_battle FAIL` 最後一次 11-21，`RED LIGHT` 最後一次 11-21。
