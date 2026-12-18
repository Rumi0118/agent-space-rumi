# TODO — mail_receive：`_claim_all_mail_new` 在清單載入中就判成「空白清單」，account1 於 11-24 連續 14 次關窗重開（來源：11-24 自己新增的程式碼）

> 一個症狀一個 item。這是 2026-11-24 `/game-fix --all pokecard` 接入的 `_claim_all_mail_new`（來源 item：[blank-gift-box-list](todo-mail-receive-blank-gift-box-list-grey-claim-20261123.md)）在 live 第一天的行為。與 [promo-pack](todo-mail-receive-unswipeable-promo-pack.md)（包裹滑不開）、[card-reveal](todo-mail-receive-card-reveal-after-pack-open-stall-20261121.md)（卡片展示／OK 框）**不同畫面、不同機制**；同一天同一時段發生不代表有因果。

## 目標對應
維護 PokeCard 點擊腳本、追蹤 log 的 fail／異常，直到兩個帳號的每日任務都收完 → 這是 `mail_receive` 收尾階段被我 11-24 的改動多拖了約 3 小時的症狀。

## 2026-11-25 /game-log-review pokecard（只記錄，未改程式碼）
### 事實
- **程式碼**（`PokeCard.py` `_claim_all_mail_new`，約 1385–1399）：先對「全部領取」鈕做**一次** `pic_click`（`clicked`）→ 面板 X 鈕在才往下 → 等「沒有可領取的道具」文字 10 秒 → 沒等到且 `clicked` 為 False ＝ 判空白清單 → `RecoverAndRetry(…, "MB")`（關窗重開 → 重啟遠端）。`clicked` 只在 10 秒等待**之前**取一次，等待期間清單才載入也不會再被看到。
- **log（`PokeCard_2026-11-24_Log.txt`，`mail_receive blank list -> recover and retry`）共 15 次**：account2 1 次（15:51:26）；account1 14 次（15:51:52、16:04:42、16:18:35、16:36:18、16:46:37、16:57:06、17:08:54、17:20:24、17:31:09、17:42:47、17:52:23、18:05:00、18:15:48、18:27:47），間隔約 10–12 分鐘（每次含關窗重開、重啟遠端 MuMu）。account1 這段之後 18:41–18:46 是另一個畫面（包裹滑不開，見 promo-pack），不屬於本 item。
- **截圖**（`Detail\*_MRBlank.png`，15 張，檔名時間與上列 log 時間一一對應）：判定當下的畫面，**14 張清單已載入（有禮物項目、「全部領取」鈕可見）**，1 張尚未載入。account1 的接續序列（`blank_seq.png`）：判定前約 +10 秒仍空白、+22 秒已載入；判定發生在載入之後。
- **後果**：account1 每輪判定後走重啟，下一輪重開信箱又在載入中被判空白，循環到 18:27:47；SelfPVP `COMPLETE` 18:58:03，START（14:11:35）→COMPLETE 約 286 分，11-11～11-23 範圍為 111–150 分（見 [longterm](todo-longterm-total-runtime-reduction.md) 基線）。account1 這 14 次循環橫跨約 15:51→18:27（約 156 分），與 11-24 超出既有範圍的量級相近；沒有逐項扣除其他停滯，不下「全部由它造成」的結論。
- **舊程式碼對照**（`_claim_all_mail` 保留未動）：同樣情況只是「面板關掉、下個循環再開」，不會走重啟。重啟是 11-24 新增的 `RecoverAndRetry` 呼叫。
- 離線驗證當時只用了「空白」與「正常收完」兩類截圖（見 blank-gift-box-list item 2026-11-24 節），沒有「清單載入中」的樣本，所以這個路徑沒被離線驗證涵蓋。
### 不能說
- 不能說空白清單本身這個現象不存在：11-22／11-23 的 3 個事件有截圖（空白、「領取」鈕灰）；11-24 的 15 張裡有 1 張未載入，那 1 張是否為真的空白清單，沒有逐一追蹤其後續。
- 不能說 account1 的清單「載入慢」是遊戲端、網路或腳本造成：沒有證據分辨；只能說判定當下清單已載入。
- 不能說 account1 連續 14 次的原因是同一份帳號資料／同一封信：沒有核對每輪信箱內容。
- 不能說這 14 次與 11-23 account1 的 OK 對話框、promo-pack 有關：不同畫面，沒有 log 證據。
- 不能說「已修復」：沒有任何修改。
### 候選方向（未動手；走 `/game-fix`，依規則 6 做 `XxxNew` 新函式、舊的保留；給方案前已載入 game-fix／initiative）
- 做法：判定「空白清單」的條件改成「整個既有 10 秒等待結束，仍沒點到全部領取、也沒看到沒有可領取的道具」；等待期間若看到全部領取鈕就走原 `clicked` 路徑。其餘（復原走 `RecoverAndRetry`）不動。
- 出處（逐字）：使用者 2026-11-23「我記得有要求要正面在運作前期解決問題讓步驟更精準而不是努力在事後補救」（requirements-raw.md:540）——判定前就把畫面條件看準，而不是判錯後靠重啟補救；game-fix 規則 6（`XxxNew`、舊的保留）；規則 10（使用者 2026-11-12「我接受逾時重試，不接受逾時跳過」，復原仍是重試）；規則 15（使用者 2026-11-24「多了很多多餘的限制，不加樣版圖之類的」，故不加次數、時間門檻、樣板圖）。
- 驗證：依規則 7，最後交付版 live 看到確認事件（log＋畫面）才可說已修復。
### 待裁示
- 無新的使用者裁示題目：這是我自己 11-24 改動的回歸，修正走 `/game-fix`（階段 C 直接處理），不是請使用者決定。

## 2026-11-25 /game-fix --all pokecard（已改，待自然事件確認）
### 做了什麼
- `PokeCard.py` `_claim_all_mail_new`（舊 `_claim_all_mail` 保留）：先點「全部領取」（`clicked`）→ 面板 X 鈕不在就回 False → 等「沒有可領取的道具」文字 10 秒，等到就 True → **等待後若 `clicked` 仍為 False，再點一次「全部領取」**（清單等待期間才載入的情況）→ 仍沒點到才判空白、走 `RecoverAndRetry(…, "MB")`（log `mail_receive blank list -> recover and retry`，`#DBG MRBlankDbg` 保留）→ 否則關面板回 False。沒有新樣板、次數、時間門檻。
- known-good 快照：`D:\GameKnownGood\PokeCard\2026-11-25_1104`。編譯（Jython）、dup-check 通過。
### live 單跑（account1，最終交付版，11:27→11:32）
- 正常路徑：log 無 `blank list`，`mail_receive` → `exit` → `ExitAPP finish` → 鎖已刪，無回歸。
- **這次清單在第一次點擊前就已載入，沒有走到新加的「等待後再點一次」分支**，所以不構成該分支的確認事件；規則 7 → **待自然事件確認**，不能說已修復。
- 測試過程的失誤（不是被測碼的問題）：第一次單跑沒先回 HOME 就設 `STATUS_MAIL_RECEIVE`，卡在標題畫面；已停 java＋清孤兒鎖，TMP 前導改為先 `EnterGame → PinWindowNew → BackTitle` 到 HOME。測試用 `#TMP` 區塊與 18 張測試截圖已清除。
### 觀察條件
- 自然出現「清單載入慢」的排程日：log 無 `blank list -> recover and retry`、之後 `mail_receive` 收完。晉升門檻與計數見 STATE.md 該列（規則 11，目前 0）。確認後拔 `#DBG MRBlankDbg`。

## simply-check 紀錄
- 2026-11-25 第一次（fresh 唯讀 subagent）：`simply-1 | no | evidence: 本 item 候選方向「出處」「驗證條件」對照 game-fix/SKILL.md 規則 7、10、15，requirements-raw.md:546 | deviation: (a) 「清單載入中」「真空白」各自然出現一次才可說已修復，規則 7 沒要求；(b) 引用「可以，照這樣做（建議）」不是逐字原話，且回應的是已刪掉的「連續 3 次」方案；(c) 規則 10 日期與原話引用不準；(d) 「等待期間看到全部領取鈕就點」無出處，最接近 11-23「在運作前期用畫面條件解決」；(e) 未引用規則 6`
- 2026-11-25 處理：刪掉 (a) 的「各一次」限制，驗證只依規則 7；(b)(c) 改引逐字原話與正確日期；(d) 改引 requirements-raw.md:540 原話；(e) 補引規則 6。
- 2026-11-25 第二次（fresh 唯讀 subagent）：`simply-1 | no | … | deviation: 標「逐字」的「在運作前期用畫面條件解決」在 requirements-raw.md 搜不到（:540 原話是「我記得有要求要正面在運作前期解決問題讓步驟更精準而不是努力在事後補救」）；「離線用 15 張 MRBlank 截圖確認 14 張不再走復原」無來源（規則 7 只要求 live 確認）`；其餘引用（規則 6／7／10／15 與原話日期）經查逐字正確，「不加次數、時間門檻、樣板圖」有出處。
- 2026-11-25 處理：「逐字」引文改為 :540 真實原話；刪掉離線 15 張截圖驗證那句。
- 2026-11-25 第三次（fresh 唯讀 subagent，已修後，原樣）：`simply-1 | yes | evidence: 本 item :22-25（候選方向）vs requirements-raw.md:540、game-fix/SKILL.md:24（規則6）、:25（規則7）、:27（規則10）、:33（規則15） | deviation:`（引文逐字與日期均核對相符；無多餘限制）。→ SIMPLY PASS。
- 2026-11-25 第四次（修後文件：本 item「已改」節、`agent/PROJECT.md:18`、longterm「結案成效」）：`simply-1 | no | … | deviation: PROJECT.md:18 引「可以，照這樣做（建議）」不是逐字原話、不是「沒有次數／時間門檻」的出處；「整個等待後才判空白」在該行沒有出處`；目標 1、3 無問題。
- 2026-11-25 處理：PROJECT.md:18 改引 requirements-raw.md:546（規則 15 原話）與 :540（11-23 原話）。
- 2026-11-25 第五次（fresh 唯讀 subagent，PROJECT.md:18，已修後）：`simply-1 | yes | evidence: PROJECT.md:18 引的 :546、:540 兩句原話逐字存在、日期相符 | deviation:` → SIMPLY PASS。

## 2026-12-02 /game-log-review pokecard
- 2026-12-02：同一分支在另一種畫面觸發（「要送出「謝謝！」嗎？」確認框被當成郵件面板），不是本 item 的現象，另記 [thanks-dialog](todo-mail-receive-thanks-dialog-judged-as-mail-panel-20261202.md)；本 item 要的確認事件仍未出現。
