# game-fix：force break 出口跳過完成檔 → 整輪重跑（成因與規則補洞）

## 使用者要求（2026-12-02 原話）
- 「先把成因也加一個 item 給 game-fix／game-fix 處理規則也要避免以後出現一樣問題」
- 起因：「這個狀況對於整體時間花費影響非常大／他沒有完成等於整個流程要重跑／至少就要多花一個小時／對於有一個 item 負責要處理加速流程／是嚴重的拖累」

## 成因（程式碼＋log 事實）
- `GF2.py:344–362`（調度室「收資源任務」`while True`）：每輪找 `1753837787588.png`（一鍵領取）與確認圖 `1753837863116.png`，兩者都成功才 `CheckDailyFinish('GF2Send',"lock")`；否則 `tmp += 1`，`tmp > 3` 就記 `Get operations room force break` 並 `break`——放棄、跳過，沒有復原重試，也沒建 `GF2Send`。
- 後果鏈：`GF2Send` 缺→GF2 結束時不放完成檔→排程器判定今天未完成→整輪 GF2 再跑（10-02 約 48.6 分、11-28 約 50 分、12-02 09:44:12 又被觸發）。
- 12-02 Detail：08:45:42–08:46:57 `1753837787588.png` 連 4 次 `Not Found`，調度室畫面本身有進（`1764308797771.png` Found）。按鈕為何找不到仍未查清（見 gf2 item `todo-livingroom-operations-claim-notfound-no-send-rerun-1128.md`）。
- 同檔另有 `GF2.py:525` 同字串 `force break`（休息室前的 daily enter 迴圈區段，出口是「記 log 後繼續」），與 `GetRewardFar` 的 `force break`（已知 item）屬同一類出口。

## 為什麼 game-fix 規則沒擋住
- 規則 10（逾時只能重試、不得跳過，2026-11-12）已存在，且說「違規的逾時用 game-fix 改掉」，但流程裡沒有「掃出既有 force break／break 出口」這個動作；規則只在「動到的函式」上被套用，這個迴圈 10-02 起就是已知 item（`done-livingroom-operations-room-claim-force-break-rerun.md`，只記錄「純觀察」），一直沒人把它當規則 10 的違規處理。
- 結果：影響整輪時間的出口被記成「純觀察」而擱置。

## 要做
1. 新增 game-fix 規則 19（已寫入 `skills/game-fix/SKILL.md`）。
2. 修一鍵領取的 force break 出口：走 `/game-fix gf2`，先查按鈕為何找不到，再改成復原後重試（規則 10）；實跑看到 `GF2Send created` 才算。
3. 其他專案（Nikke／PokeCard／ankulua-gf）的同類出口，不在本 item；各專案修到相關函式時依規則 19／10 處理。

## 不能說
- 不能說已修；不能說按鈕找不到的成因（只有 4 次 Not Found 與 08:47 起才有的截圖）。

## 2026-12-02 處理
- 規則 19 已寫入 SKILL.md、SPEC-game-fix 第 19 列、CHANGELOG、requirements-raw.md 590-593。simply-check 第 1 輪 yes（備註：grep 盤點動作原話只到「處理規則也要避免以後出現一樣問題」；範圍寫 /game-fix 與 --all 比出處寬）。
- 範圍已縮成只掛 `--all` 階段 A（與上方「要做」第 3 點一致）。使用者的 ASK 回覆沒有選項，這是依其既有裁示（先自己擬出能通過 simply-check 的做法）採最小範圍；若要改回每次 /game-fix 都掃，使用者再說。
- 修一鍵領取 force break 出口仍待 `/game-fix gf2`（先查按鈕為何找不到）。
- simply-check 第 2 輪 no：規則 19 的「--all 階段 A grep force break 盤點」無使用者原話可指，規則 10 已涵蓋。已刪該句，規則 19 只留「視同逾時跳過、依規則 10 處理」；SPEC 第 19 列同步。其他專案的同類出口改由各專案修到相關函式時依規則 10 判斷。待複驗。
- simply-check 第 3 輪 yes（`simply-1 | yes | deviation: 無`）：規則 19 只剩「視同逾時跳過、依規則 10 處理」，SKILL.md:35 與 SPEC 第 19 列一致。

## 2026-12-03 再現（/game-log-review gf2）
- GF2 調度室 `force break` 06:18:50、07:27:18，兩輪都無 `GF2Send`，整輪重跑兩次（約 94 分）。`GF2.py` 該迴圈尚未依規則 19 修改。細節見 gf2 `items/todo-livingroom-operations-claim-notfound-no-send-rerun-1128.md`。

## 2026-12-11 `/game-fix --all game-fix` 歸屬
- 本 item 的 game-fix 部分（規則 19 寫進 SKILL）已完成。`GF2.py` 該迴圈的改碼歸 GF2（規則 2），由 gf2 `items/todo-livingroom-operations-claim-notfound-no-send-rerun-1128.md` 承接；改好後確認事件走排程 log（有 `GF2Send`、無整輪重跑），不單跑。

## 2026-12-13 結案
- game-fix 機制部分已寫入 SKILL；遊戲端改碼由各遊戲專案的 item 承接，本 item 結案。
