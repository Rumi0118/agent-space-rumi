# F13 殘留 — 好友詢問彈窗為何卡住，根因未查

**狀態**：待辦（open，優先度不高，主修復已完成見 [[done-frontlinebase-getheart-hang-fix-f13]]）
**發現日期**：2026-09-07

## 內容

修復 [[done-frontlinebase-getheart-hang-fix-f13]] 時發現、但沒有查完：`bare exists()` 沒有截圖機制，9/5 那次卡死當下的畫面已經無法回溯，只能確認「有安全機制了（5 分鐘 `WhileForceBreak`）」，不知道「為什麼會卡在那個心意值好友詢問彈窗」。

## 2026-10-04 追加：5 分鐘 timeout 在 4 天內被真實觸發 5 次（`/game-log-review nikke` 例行檢查）

逐筆核對 `FrontlineBaseGetHeartPeopleAsk_WhileForceBreak`（`Nikke.py:459-461`）與它之前最近一筆 `FrontlineBase_PeopleCheck`（`PeopleAsk()` 的起點 log）的間隔：

| 日期 | timeout 時間 | 距起點 |
|---|---|---|
| 10-01 | 12:31:50 | 5.2 分 |
| 10-03 | 04:26:52 | 5.2 分 |
| 10-03 | 04:42:21 | 5.2 分 |
| 10-03 | 05:52:40 | 5.2 分 |
| 10-04 | 04:33:41 | 5.3 分 |

事實：每次都是「彈窗判斷式（`1741590913591.png`）整整 5 分鐘沒有消失」才被時間制 timeout 踢出，之後流程繼續、run 繼續往下走。**這代表這個「彈窗卡住」不是 9/5 那一次的偶發事件，而是高頻重現（4 天內 5 次、每次約 5 分鐘，合計約 26 分鐘）**。原本寫「優先度不高、下次遇到再查」的前提（偶發）已經不成立，**是否調整優先度由使用者決定**。仍然沒有失敗當下的畫面（這個判斷式是裸 `exists()`，沒有截圖機制），所以「為什麼卡住」依舊沒有證據；若要查，需要在 `:459` 的 timeout 分支補 `CapturePic`（比照 F12／PokeCard 的做法，只加診斷、不改流程），下次重現就能看到畫面。

**2026-10-06 補充（維持客觀）**：10-04 傍晚～10-06 的 5 輪 run（10-04 傍晚、10-05 run#1／#2／#3、10-06）**沒有任何新的 `PeopleAsk` timeout**（10-04 早上那次已列在上表），所以累計是 6 天 5 次、不是持續增加；10-05 run#1 的 `PeopleCheck` 成功 9 次、全程沒有觸發 timeout。頻率評估請以「6 天 5 次、集中在 10-01／10-03／10-04」為準。

## 待辦

原本寫「不急，下次剛好遇到類似情境再查證」；依上方 2026-10-04 的頻率資料，**等使用者裁示是否升級優先度並補診斷截圖**，目前未動手。

**2026-10-09 補充（只記事實）**：10-09 04:33:07 `FrontlineBaseGetHeartPeopleAsk_WhileForceBreak` 重現（`PeopleAsk()` 起點 `FrontlineBase_PeopleCheck` 04:27:54 → 04:33:07，5 分 13 秒），是 10-04 之後第一次（10-05～10-08 四天零次，累計 9 天（10-01～10-09）6 次）。之後主 log 緊接 `04:33:12 Failed: 1734405466597.png`，該筆自動留的截圖 `043312_1734405466597.p.png`（本機 `0AutoLog\Detail\`，會被封存）顯示：遠端桌面裡遊戲視窗停在**劇情對話畫面**（右上 HIDE／AUTO／LOG／SKIP 列，角色＋對話框「好好吃！！！」），工作列有兩個 Nikke 圖示。這是 timeout 後 5 秒的畫面，**不是**卡住當下的畫面，只能說明 timeout 後畫面在劇情對話上；是否即為彈窗 `1741590913591.png` 不消失的原因，這張截圖無法判斷。「補診斷截圖」仍待使用者裁示，未動手。

**2026-10-14 補充（只記事實，game-log-review）**：10-14 04:34:28 `FrontlineBaseGetHeartPeopleAsk_WhileForceBreak` 重現（`PeopleCheck` 04:29:15 → 04:34:28，5 分 13 秒，與 10-09 同秒數）。回原始碼確認（`Nikke.py:445-466`）：`while exists(1741590913591.png…)` 迴圈除了彈窗消失外，唯一出口就是 `time.time()-start_time > 5*60` 的 `savelog(...WhileForceBreak)`，所以這個標籤只在 timeout 時才印，是真實觸發、不是正常出口。之後 04:34:34 `Failed: 1734405466597.png`、04:34:41 `GetHeartEnter`。自動截圖 `043434_1734405466597.p.png`（本機 `0AutoLog\Detail\`，會被封存）：遊戲視窗停在**劇情對話畫面**（右上 HIDE／AUTO／LOG／SKIP 列、角色＋對話框「好好吃！！！」），工作列兩個 Nikke 圖示，與 10-09 那張畫面同型。仍是 timeout 後 6 秒的畫面、不是卡住當下，無法判斷是否即為彈窗不消失的原因。
- 頻率：10-10～10-13 四天 0 次（NAS 10-10～10-12、本機 10-13 的 `PeopleAsk_WhileForceBreak` grep 皆 0），所以累計 14 天（10-01～10-14）7 次；兩次重現（10-09、10-14）都在早上那輪、同為 04:3x、同為 5 分 13 秒，**同秒數的原因未知，不推定**。
- 沒有程式碼改動；「補診斷截圖」與優先度仍待使用者裁示。

**2026-10-15 補充（只記事實，game-log-review）**：10-15 早上那輪 `FrontlineBaseGetHeartPeopleAsk_WhileForceBreak` 出現 **2 次**（同一輪、同一天）：04:39:05（`PeopleCheck` 04:33:46 → 04:39:05＝5 分 19 秒）、04:50:16（`PeopleCheck` 04:44:59 → 04:50:16＝5 分 17 秒）。回 `Nikke.py:445-466` 對照：出口仍是 `time.time() - start_time > timeout`（5 分鐘）那一行。各自接 04:39:10／04:50:22 `Failed: 1734405466597.png` 與 `GetHeartEnter`。
- 打開 2 張：`043910_1734405466597.p.png`、`045022_1734405466597.p.png`：遊戲視窗停在劇情對話（對話框文字分別是「怎麼會？你穿起來很漂亮啊。」「暴力不該被合理化。」）、頂端有 HIDE／AUTO／LOG／SKIP 列、工作列兩個 Nikke 圖示；仍是 timeout 後約 5～6 秒的畫面、非卡住當下，不能回推 5 分鐘內畫面一直停在對話。與 10-09、10-14 那張同型。
- 頻率：10-14 之後的 10-15 一天 2 次；累計 15 天（10-01～10-15）9 次（7＋2，假設 10-14 run2 為 0，STATE 10-14 列 run2 只記 `GetHeartStep_WhileForceBreak`）；前兩次重現都是單次 5 分 13 秒，這次是 5 分 19／17 秒（`start_time` 在第一次 `pic_click` 之後才起算，所以以 `PeopleCheck` 為起點量的秒數會比 5 分整略多，差幾秒不能互相比較）。同一輪內連續兩次，原因未知，不推定。
- 沒有程式碼改動；「補診斷截圖」與優先度仍待使用者裁示。

**2026-10-15 使用者裁示與程式碼異動（「可以新增截圖，不要新增動作」）**：
- 裁示範圍：可以新增截圖，不可新增任何動作（點擊／捲動等）。
- 已做（工作區，未 commit、未跑過）：`Nikke.py` `FrontlineBaseGetHeartPeopleAsk()` 的 timeout 分支（`:461` 起）在 `savelog(...,'WhileForceBreak')` 之前加一行 `common.CapturePic(...+"_PeopleAskCap")`，檔名 `HHMMSS_PeopleAskCap.png`（19 字元，沒超過 `CapturePic` 的 22 字元截斷上限），寫到 `0AutoLog\Detail\`；沿用 `FinishBattle` 的 `_FinishBattleCap` 做法。沒有新增點擊／等待／迴圈，timeout 判斷與 `break` 不變。過了 `sikulix-maintain-checklist` 群組 1（註解一行指標）、群組 5（本項與 F17 分開記錄）；其餘群組不適用。
- 驗證條件：下一次 `PeopleAsk_WhileForceBreak` 觸發時，`Detail\` 應出現 `HHMMSS_PeopleAskCap.png`，時間戳＝該筆 log 同一秒；出現前不能說這個診斷有效。這張是 timeout 當下（5 分鐘後）的畫面，仍不是「卡住的起點」，只能看 5 分鐘後是否仍在同一個彈窗／對話畫面。
- 另：Nikke.py 在這次編輯前已有未 commit 差異，本次沒有 commit；game repo 的 commit 仍照規則等使用者。

## 2026-10-18 追加（`/game-log-review nikke`；使用者回報「get heart 10 次只完成了 8 次」）
- 10-18 04:05 那輪 `FrontlineBaseGetHeart` 全程：`FrontlineBase_PeopleCheck`（成功）共 **8 筆**（第一段 6 筆〔04:23:31～04:27:18〕、第二段 04:39:25 1 筆、第三段 04:44:58 1 筆、第四段 0 筆）、`PeopleCheck fail` 18 筆。8 筆與使用者數到的 8 次一致；「10 次」是遊戲每日上限（使用者的說法，log 裡沒有 10 這個數字）。
- `FrontlineBaseGetHeartPeopleAsk_WhileForceBreak` 2 筆（**04:32:36**、**04:50:13**）＝`Nikke.py:461-463` 5 分鐘 timeout：第一筆距該段最後一次 `PeopleCheck`（04:27:18）5 分 18 秒、第二筆距 04:44:58 5 分 15 秒；各接 `GetHeartEnter`（04:32:48、04:50:25）。另 `GetHeartStep_WhileForceBreak` 2 筆（04:40:11、04:56:27，迴圈 `runtime>12` 到上限）。
- 失敗截圖 `043242_1734405466597.p.png`、`045019_1734405466597.p.png`：都是遊戲視窗停在**劇情對話畫面**（「我需要一些關於外緣區的情報。」／「那以後就多拍一點。讓自己絕對不會忘記。」，右上有 HIDE／AUTO／LOG／SKIP），工作列兩個 Nikke 圖示——與 10-09、10-14、10-15 同型；仍是 timeout 後約 6 秒的畫面，非卡住當下。
- **10-15 補的診斷截圖不在現行 `Nikke.py`**：`grep PeopleAskCap Nikke.py` 0 筆、`:461-463` timeout 分支只有 `savelog(...,'WhileForceBreak')`；今天兩次 timeout 也沒有 `*_PeopleAskCap.png`。檔案最後修改 2026-10-16 12:34:40。（`BackTitleBreak`、`FinishBattleCap` 兩行診斷都還在。）原因未驗證——與 sop 記載的「SikuliX IDE 存檔覆蓋 `.py`」（10-16 發生過）相符，但沒有直接證據。
- 沒有程式碼改動；是否重新補上那一行截圖待使用者決定。

## 2026-12-04 /game-fix 收尾
- 線索：單一選項的諮詢對話框（只有「1 …」）時，樣板 1776300765257 對 SKIP 的按鍵框分數更高、點到視窗外（12-04 查證，見 todo-frontlinebasegetheart-finish-never-increments-loop-exhausts-cap）。09-05 那次畫面無法回溯，是否同因未證實。

## 2026-12-12 /game-fix --all 查證
主 log 沒有可直接辨識好友詢問彈窗卡住的字串，本輪只能說沒有新的回報；根因仍未查到。
