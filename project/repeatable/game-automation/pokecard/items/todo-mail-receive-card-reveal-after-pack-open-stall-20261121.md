# TODO — mail_receive 在卡包滑動成功之後停在「卡片展示／獲得道具」畫面，兩個帳號都逾時重啟（2026-11-21 發現）

> 一個症狀一個 item。與 [todo-mail-receive-unswipeable-promo-pack.md](todo-mail-receive-unswipeable-promo-pack.md)（滑不開包裹）是**不同階段**：那份是「滑動沒打開包」，這份是「包已打開（或 OK 視窗已出現）之後流程不往下走」。同一輪同一時段發生，**不代表有因果**。

## 目標對應
維護 PokeCard 點擊腳本、追蹤 log 的 fail／異常，直到兩個帳號的每日任務都收完 → 這是 `mail_receive`（每日任務收尾）沒收完、並佔用兩個帳號約 15 分鐘＋兩次重啟的症狀。

## 2026-11-21 /game-log-review pokecard
### 事實（主 log `PokeCard_2026-11-21_Log.txt`，兩帳號交錯輪流處理，約每 25 秒輪一次）
- 16:50:20 account1、16:50:47 account2 進入 `mail_receive`；兩邊都先走 `unknown stage`。
- account1 `MailPackSwipeNew`：16:52:15 try 1（`match=(614,284) drag y=604 x 513->895`）→ 16:52:30 `still=1`（包裹字樣還在）；16:52:56 try 2 → 16:53:11 `still=0`（**包裹字樣消失＝滑動打開了包**）。
- 16:53:11 之後 account1 沒有再出現 `MailPackSwipeNew`、`collected`、或離開 `mail_receive` 的紀錄；兩帳號持續交替 `mail_receive`／`unknown stage`（16:53:14→17:01:29，每個帳號約 20 次）。
- `BackTitle generic`：account1 16:57:17 `back key (miss x6)`、16:57:29 `home verify=0`；17:00:46 `back key (miss x10)`、17:00:57 `home verify=0`——返回鍵無效、沒回到 home。
- 17:01:27 account1 `mail_receive timeout -> recover and retry` → 17:01:52 `account1 home timeout -> recover` → `ExitAPP`／`BackTitle recover: close window` 17:01:58 → 17:02:49 重新啟動 account1 → `EnterGame OPEN 133s`（17:05:02）。
- 17:05:03 account2 `mail_receive`、17:05:04 `mail_receive timeout -> recover and retry` → 17:05:25 `home timeout -> recover` → 17:05:29 `ExitAPP`／17:05:32 `close window` → 17:06:23 重新啟動 account2 → `EnterGame OPEN 136s`（17:08:38）。之後 17:09 兩帳號回到 `home`，run 後續正常，17:25:54 乾淨結束。
- 截圖（`0AutoLog\Detail\`）：
  - `165215_account1PKPre1.png`：左窗（account1）在 PROMO-C 包裹畫面。
  - `165310_account1PKPost2.png`、`165400_account1MRDbgPo.png`、`170127_account1MRStuck.png`：左窗停在**已翻開的卡片展示畫面**（卡片「好啦魷」，右下有 ▶▶「長按」略過鈕），16:53→17:01 畫面不變。
  - `170504_account2MRStuck.png`、`170222_P(1794220000003.png`：右窗（account2）顯示「**獲得道具**」對話框（PROMO-C 包裹 ×3＋另一項道具 ×1），底部 **OK** 鈕，17:02:22 與 17:05:04 兩張都**還沒被按掉**。
- 程式碼對照：`mail_receive` FLOW 只有 `OpenMailPanel`（check `1778061107345.png`）與 `ClaimAllMail`（check `1782816052356.png`）兩個已知階段；卡片展示畫面與「獲得道具」OK 對話框不在 FLOW 內，所以 `detect_stage` 回 `unknown stage`。`handle_mail_receive`（:1539）對 unknown 沒有專屬處理，最後靠 `SECONDARY_TIMEOUT`（14 分，:124）→ `RecoverAndRetry(...,"MR")`（:1467）重啟。
- 同一輪沒有別的 mail_receive 卡點記錄：`daily_get`／DRv2 在 16:42:54～16:50:09 正常完成（account1 `total_claims=6`）。

### 對照前兩天的滑動成功樣本
- 11-19 account2：`PKPost1` 顯示「獲得道具」，之後 log 為「collected normally」（已核對，來自 11-20 的檢視結果）。→ 同一個「獲得道具」畫面當時有被處理。
- 11-20 account2 成功、account1 失敗（見 promo-pack item）。
- 因此「滑動成功後會出現的畫面」目前有三種觀察：獲得道具 OK 對話框（11-19 被處理、11-21 account2 沒被處理）、卡片展示畫面（11-21 account1 卡住）。

### 不能說
- 不能說「卡片展示畫面一定在滑動成功後出現」：只有 11-21 account1 一次樣本；11-19 account2 的成功樣本沒有經過卡片展示畫面的紀錄。
- 不能說 account2 的 OK 對話框為何沒被處理：account2 沒有執行 `MailPackSwipeNew`（log 無 try 記錄），也不知道這個對話框是從哪個動作冒出來的；11-19 同樣的對話框曾被處理，差異未查。
- 不能說兩個帳號的逾時彼此有關：account1 逾時在 17:01:27（距 16:50:20 約 11 分），account2 在 17:05:04（距 16:50:47 約 14 分）；`SECONDARY_TIMEOUT` 的起算點（`status_time`）可能不同，沒有核對，不能由此推出等待時間的因果。
- 不能說是 `MailPackSwipeNew` 造成的：沒有 `MailPackSwipeNew` 的 account2 也停在同類畫面。
- 不能說「已修復」：沒有任何修改。

### 待裁示
- 目標對應：`mail_receive` 沒收完＋佔用約 15 分鐘＋兩次整窗重啟。這是新發現的症狀；**候選處理都動程式碼，一律另走 `/game-fix`，本次不動**：
  - (a) 在 `mail_receive` FLOW 增加兩個已知畫面的處理：卡片展示畫面（點 ▶▶「長按」略過鈕或空白處）與「獲得道具」OK 對話框（點 OK）。需要樣板圖（可由 `170127_account1MRStuck.png`、`170504_account2MRStuck.png` 裁出）。
  - (b) 只先加記錄（`#DBG`）：在 `unknown stage` 連續出現 N 次時多拍一張畫面，等第二個樣本再決定。
  - (c) 先不動，等下一個有促銷包裹的日子再看。
- 檢查清單核對：(a) 是「補正向 check＋動作」，沒有加長 timeout（群組 3）；新階段要有獨立 `"check"` 鍵（check-fallback 陷阱）；timeout 出口維持「復原重試」，不改成跳過（規則 10）。

## 觀察項（我的事，不是使用者待辦）
- 下一個有促銷包裹的日子：看 `MailPackSwipeNew` 成功之後 log 是否還有 `collected`／`unknown stage` 連續出現，並找 `PKPost*`／`MRDbgPo`／`MRStuck` 截圖。

### 裁示結果（2026-11-21，/game-log-review 結尾詢問）
- 使用者選「補上這兩個畫面的處理（建議）」＝待裁示 (a)：在 `mail_receive` FLOW 補「卡片展示畫面」與「獲得道具 OK 對話框」的處理。`待裁示` 已裁示。
- 決定的下一步：**fix**，另走 `/game-fix`（本次 review 不動程式碼）。做法要點：新階段要有獨立 `"check"` 鍵（check-fallback 陷阱）；樣板圖由 `170127_account1MRStuck.png`、`170504_account2MRStuck.png` 裁出並開圖確認；timeout 出口維持「復原重試」（規則 10）；不加長等待。
- 尚未動手、尚未 live 驗證，不是「已修復」。

## 2026-11-21 /game-fix --all pokecard（C-1：補「卡片展示畫面」的處理）

### 事實
- **樣板圖確認**：打開 `170127_account1MRStuck.png` 與 5 張卡片展示截圖（`PKPost1`／`PKPost2` 系列），▶▶「長按」鈕裁成 `mail_card_reveal_skip_btn.png`（46x46、4539 B，放在 `PokeCard.sikuli\`）。離線 Finder（只讀截圖檔，不碰畫面與鎖）：該圖在 5 張卡片展示截圖都以 0.90 命中；另對 `Detail` 均勻抽樣 65 張（每 15 張取 1）無誤命中。舊 OK 樣板 `1780563024597.png` 在「獲得道具」對話框截圖以 0.92 命中。
- **前提更正（我先前讀錯，已自我更正）**：先前把「獲得道具 OK 對話框」當成已證實的卡住點。回原始碼確認：`_open_mail_panel` 已經在點這張舊 OK 樣板；且 account1 在 16:51:29 由 `recover()` 把同一個對話框關掉了。所以 OK 對話框**不是已證實卡住的畫面**；account2 17:05:04 停在該對話框逾時的成因仍未查（不能說是「OK 沒被點」）。據此**本次只補了卡片展示畫面，沒有補 OK 對話框處理**——與使用者裁示「補上這兩個畫面」不完全一致，差異與理由列在「待裁示」，結尾集中問。
- **實作**：新增並存函式 `MailRevealDismissNew(account_name, acc)`（`PokeCard.py`，在 `handle_mail_receive` 之前）。呼叫點在 `handle_mail_receive` 末端，位於「`pack_stuck` 或 `SECONDARY_TIMEOUT` → `RecoverAndRetry`」判斷**之後**、`mail_receive()` **之前**（逾時出口仍是復原重試，沒有改成跳過，規則 10）。行為：零等待偵測 ▶▶ 鈕（`similar(0.85)`）；沒有就把 `acc["reveal_tries"]` 歸零並回傳 False（不寫 log、不影響原流程）；有就奇數次單擊、偶數次按住約 3 秒（鈕上寫「長按」，不知哪種有效，所以交替），回傳 True 讓本輪不再跑 `mail_receive()`。log：`MailRevealDismissNew try N match=(x,y) click|hold`、`… -> skip button still=True|False`。`#DBG` 取樣 `RVPre`／`RVPost`（每次出現最多 3 張）。
- **6A 重複複查**：`dup-check.ps1 -Function MailRevealDismissNew`：無 ≥4 行重複區塊。
- **單跑（無回歸檢查）**：用 `#TMP` 入口讓兩帳號直接設為 `mail_receive` 跑 `Game_run()`，22:55:08→23:05:07，exit 0：兩帳號 `mail_receive`→`exit`→`ExitAPP finish`、`All account idle, stop loop`、鎖 23:05:07 刪除；無 Exception、無 RebootRemote。**沒有任何 `MailRevealDismissNew` log、沒有 `RV*` 截圖**（單跑時沒有 ▶▶ 畫面；函式未命中時不寫 log，所以這次只能證明「加了這個呼叫後原流程仍走完」，不能證明 ▶▶ 路徑）。
- 23:00–23:04 約 4 分鐘的 `ClaimAllMail fail`／`unknown after recover`：截圖是遊戲還在載入（account2 視窗空白、account1 標題畫面）；這是 `#TMP` 入口跳過 HOME→ENTER 造成的，不是正式流程樣本。
- **收尾**：`#TMP` 區塊已移除（`grep "#TMP"` 0 筆），Jython `compile()` 檢查 `COMPILE OK`；單跑產生的 16 張截圖（`EnterLa`／`MRDbg*`／`MRDone`，共 32,639,089 B）依規則 8 封存到 `<NAS-SMB>\OldData\game-fix\pokecard\2026-11-21\0AutoLog\Detail\`（含 `MANIFEST.txt`；先複製、核對檔數與大小一致後才刪本機）。Scratchpad 內的 `CompileChk.sikuli`、`FinderScan.sikuli` 與候選樣板圖不在專案內，原地保留，沒有刪除。
- **`#DBG` 保留理由**：`RVPre`／`RVPost` 保留到拿到第一個 live ▶▶ 樣本（看單擊或長按何者讓鈕消失）後拔除，做法比照 `MailPackSwipeNew` 的 `PKPre`／`PKPost`。其餘 `#DBG`（`WheelToTarget`、`ELPre`／`ELPost`、`MRDbg`、`BEDbg`、`PwMismatch`、`PK*`）屬別的 item，依先前裁示不動。

### 不能說
- 不能說 ▶▶ 單擊或長按哪個有效：沒有 live ▶▶ 樣本。
- 不能說「已修復」：新路徑沒有 live 驗證。
- 不能說偵測閾值 0.85 不會誤點：離線 0.90 命中、65 張抽樣無誤命中，但抽樣只覆蓋一小部分畫面。
- 不能說 account2 的 OK 對話框逾時是 OK 沒被點（見「前提更正」）。
- 這次單跑無回歸，與卡片展示畫面的成因、account2 約 12 分鐘空禮物盒（另一個症狀，成因未查）彼此沒有已證因果。

### 待裁示（收尾集中問）
- 「獲得道具 OK 對話框」要不要還補處理：既有 `_open_mail_panel` 已會點它、`recover()` 也關得掉，前提已更正；補了之後要驗證它真的有被需要。（使用者原裁示是兩個畫面都補，這裡偏離了，必須問。）

### 規則 10 timeout 清單（本函式與呼叫鏈）
- `handle_mail_receive` 的 `SECONDARY_TIMEOUT` 出口：`RecoverAndRetry`（復原後重試），符合規則 10。
- `Enter_personal` 的 90 秒等待後 `pass`：屬別的函式，是規則 10 候選，只記錄（見 personalenterlimit item），不在本 item 處理。

### 結果（2026-11-21）
- **待觀察**。條件：下一個有促銷包裹且 `MailPackSwipeNew` 滑動成功的排程日，看 log 出現 `MailRevealDismissNew try …`、`still=False` 之後 `mail_receive` 收完；晉升追蹤已登記（STATE.md，計數 0）。

## 2026-11-23 結尾裁示（使用者，AskUserQuestion）
- OK 對話框（①「獲得道具」②「結束了遊戲…卡牌已正常獲得」）：使用者選「**補處理，兩型都做**」。做法（我的建議，使用者採用）：新寫 `XxxNew`，只在畫面上真的認出 OK 框時才點掉，認不出就不動作；接進 `handle_mail_receive` 末端、帶 `#DBG` 取樣；走 `/game-fix` 單跑驗證，規則 7 要看到確認事件才算。尚未動手。

## 2026-11-23 /game-log-review pokecard（16:03 起正式排程這一輪；log `PokeCard_2026-11-23_Log.txt`；只記錄，不改程式碼）
### 事實：▶▶ 卡片展示流程的 live 樣本（account2，視窗 X≈1114，`match=(1555,916)`）
- 18:01:18 `MailPackSwipeNew` 滑開 PROMO-C 後：18:01:38 try 1 `click` → 18:01:42 `still=1`；18:02:08 try 2 `hold` → 18:02:14 `still=1`；18:02:37 try 3 `click` → 18:02:41 `still=0`（▶▶ 鈕消失）。共 3 次、約 63 秒。
- 截圖：`180138_account2RVPre1`（卡片「Cosmog」＋▶▶「長按」）→ `180142_account2RVPost1`（按後出現載入轉圈）→ `180214_account2RVPost2`（已是另一張卡「Deoxys」）。所以 `RVPre1`（Cosmog）到 `RVPost2`（Deoxys）之間卡片換過；`RVPre2`／`RVPre3`／`RVPost3` 的 ▶▶ 鈕畫面沒有逐張核對卡片內容（只看了 `RVPost3`＝account2 視窗空白，見下節）。
- 18:02:41 之後 account2 在 18:03:14 `mail_receive` → `unknown stage`，18:03:53 就進下一個包裹（A3b，滑不開，見 [promo-pack](todo-mail-receive-unswipeable-promo-pack.md) 2026-11-23 節）。
- **晉升計數**：account2 這一段 `still=0`，但同一天同帳號後續 `mail_receive` 沒有乾淨收完（下一包滑不開 → 復原），依 STATE.md 判準（`still=False` 且 `mail_receive` 隨後收完）**這一天不計**，計數維持 11-22 的 1。
### 事實：另一種 OK 提示框（account1，**與 ▶▶ 流程是不同畫面**）
- `180241_account2RVPost3`（18:02:41 全螢幕截圖）左窗（account1）顯示對話框：「雖在開封卡牌包時結束了遊戲，但卡牌已正常獲得。在「自己的卡牌」畫面以「按卡牌獲得順序」排序後即可確認獲得的卡牌。」＋ **OK** 鈕。同一時間 account1 的狀態是 `home`（log 18:01:18、18:01:44、18:02:15、18:02:42、18:03:51 各一筆），18:04:09 才進 `enter`。這個框在畫面上至少存在 18:02:41；log 沒有記錄它何時、被誰按掉。
- account1 17:56:07 `mail_receive timeout -> recover and retry`（`175607_account1MRStuck.png` 當時停在「獲得道具」OK 對話框，沒被按掉）→ 17:56:10 `home timeout -> recover` → 17:57:16 重新啟動 MuMu。上面那個「結束了遊戲」提示框出現在這次重啟之後。
### 不能說
- 不能說 click 或 hold 哪個有效：3 次交替裡 click 一次 `still=1`、一次 `still=0`，hold 一次 `still=1`。`still=1` 是「按完 ▶▶ 鈕還在」，可能是還有下一張卡（Cosmog→Deoxys 顯示卡有換），也可能是沒按到；沒逐張核對，不能判定。
- 不能說這個流程已修復或可晉升：只有一個 live 事件，當天 `mail_receive` 也沒收完。
- 不能說「結束了遊戲」提示框是 account1 17:56 重啟造成的：時間上先後，沒有 log 證明；也不能說它是這個腳本會點掉的畫面（舊 OK 樣板 `1780563024597.png` 是否命中這個框，沒有離線比對）。
- 不能說 17:56:07 account1 停的「獲得道具」OK 對話框與 18:02 的「結束了遊戲」框是同一個問題。
### 待裁示
- 沿用原待裁示：「獲得道具」OK 對話框要不要補處理。新增事實：除了「獲得道具」，現在還看到第二種 OK 提示框（「結束了遊戲…卡牌已正常獲得」）。兩種都是單一 OK 鈕，是否一併補，結尾詢問。

## 2026-11-24 /game-fix --all pokecard（C-2：補 OK 對話框的處理，使用者 11-23 裁示「補處理，兩型都做」）
### 事實
- 離線驗證（用現有截圖，`Finder` 對 `1780563024597.png`，≥0.90）：**三種 OK 框都命中同一張舊 OK 樣板**——①「獲得道具」（`175607_account1MRStuck`）、②「結束了遊戲…卡牌已正常獲得」（`180241_account2RVPost3` 左窗）、③「日期已變更。將回到標題畫面。」（`141907_WheelLap15_x439.png`，11-23 14:19 的第三型，原本沒列在本 item）。所以**不新增樣板、不加門檻**（game-fix 規則 15）。
- 新增 `MailOkDismissNew`（`PokeCard.py`，`handle_mail_receive` 內緊接 `MailRevealDismissNew` 之後）：畫面上認出 OK 鈕才點掉，點完 2 秒後再查是否還在；認不出回傳 False，不影響原流程。持續點不掉的出口仍是 `SECONDARY_TIMEOUT` → `RecoverAndRetry`（規則 10）。邏輯寫進 `agent/PROJECT.md` §1（規則 13）。
- 帶 `#DBG`：`OKPre`／`OKPost`（每次出現最多 3 張），live 驗證完再拔。已登記晉升追蹤（STATE.md，計數 0）。
### 結果
- **待觀察，不能說已修復**：離線只證明「樣板在這三張截圖上會命中」；OK 框出現當下被這個函式點掉並且 `mail_receive` 收完，要等自然出現才算確認事件（規則 7）。正常路徑回歸單跑見下一行。
- **正常路徑回歸單跑（2026-11-24 12:16–12:28，兩帳號）**：`mail_receive` → 從標題畫面 `unknown stage` → `BackTitle` 復原 → `mail_receive`（全部領取點到）→ 收完 → exit → `ExitAPP` → 放鎖（規則 14）。整段**沒有** `MailOkDismissNew` 行、**沒有** `blank list` 行＝正常路徑沒被誤觸發。OK／空白兩條分支本身沒有被 live 走到。單跑用的暫時測試區塊已從 PokeCard.py 拔除，之後編譯檢查通過；測試截圖（EnterLa／MRDbgPr／MRDbgPo／MRDone 共 16 張）已封存到 NAS `00 Old Game Log\PokeCardTestShots\20261124-mail-ok-blank` 並核對後刪本機。dup-check 只剩 `write_log('mail_receive')` 5 行結構相似（`_claim_all_mail` 舊版／新版、`MailRevealDismissNew`、`MailOkDismissNew`），舊版 `_claim_all_mail` 在晉升時移除。

## 2026-11-25 /game-log-review pokecard（11-24 遊戲日；只記錄，不改程式碼）
### 事實：`MailOkDismissNew` 首次 live 事件
- account2 16:16:28 `MailOkDismissNew try 1 match=(1343,646) score=0.97` → 16:16:33 `ok button still=0`（OK 鈕點掉了）。這是 11-24 接入後**第一個 live 命中**；之後 account2 接著進包裹畫面（16:17:19 起，見 [promo-pack](todo-mail-receive-unswipeable-promo-pack.md)），`mail_receive` 當天沒有乾淨收完（16:23:40 `pack screen -> recover and retry`）。
- 被點掉的是哪一型 OK 框，這次沒有逐張核對 `OKPre`／`OKPost` 截圖類型（11-24 三型 OK 框都命中同一張舊樣板）。
### 不能說
- 不能說 `MailOkDismissNew` 已驗證：只有 1 次命中，且同一帳號當天 `mail_receive` 沒有收完，依 STATE.md 判準這一天不計，計數維持 0。
- 不能說這次 OK 框是被 `MailOkDismissNew` 點掉才消失：只有 `still=0` 的前後查詢，沒有其他對照。

## 2026-12-03 /game-log-review pokecard（12-03 遊戲日；只記錄，不改程式碼）
### 事實：`MailOkDismissNew`
- account2 16:34:08 `try 1 match=(1343,708) score=0.94` → 16:34:13 `ok button still=0`；account1 16:34:15 `try 1 match=(670,709) score=0.88` → 16:34:20 `still=0`。之後 `detect ClaimAllMail`（16:34:24／27）離開，`mail_receive` 16:34:29 收完，當日沒有復原或逾時行。
- 截圖 `Detail\163408_account2OKPre1.png`、`163413_account2OKPost1.png`、`163415_account1OKPre1.png`、`163420_account1OKPost1.png`：點之前是「獲得道具」框，點之後該帳號視窗是禮物盒「沒有可領取的道具。」。`163413` 同一張裡 account2 已關框、account1 的框還在；`163420` 兩窗都是空清單。
- 11-24～12-03 各 log 的 `MailOkDismissNew … still=` 合計 18 行，全部 `still=0`（11-24 1、11-25～11-30 每天 2、12-02 3、12-03 2；12-01 沒有作業）。
- 計數更正：照 game-fix 規則 11（連續 5 個排程日），11-26～12-03 有作業的 7 天都達成 → 7，已達標。先前的「暫定連續 2 次」與「復原日不計」是我自己加的，不是規則。
- 11-27 12:05 卡住的「17,000 張達成！」畫面（`120509_account1MRStuck.png`）沒有 OK 鈕（畫面寫「點擊來繼續」），不算本函式漏點。
### 不能說
- 不能說三種 OK 框型都 live 驗證過：看過截圖確認的 live 樣本只有今天的「獲得道具」型。
- 不能說已晉升：收尾（改名、拔 `#DBG`）還沒做，等使用者決定。
- 本 item 不能因此結案：`MailRevealDismissNew`（▶▶ 畫面）今天沒出現，仍是計數 1。

## 2026-12-05 /game-fix --all pokecard（`MailRevealDismissNew` 晉升收尾）
### 事實
- 有效日 5 個：11-22、11-25、11-28、11-30、12-04（▶▶ 畫面出現、`still=0`、該帳號之後走到 exit 且沒有復原）。逐日以各帳號的狀態轉換核對；`mail_receive done` 只是 `_open_mail_panel` 點到 OK 的 log，不代表該帳號收完。
- 11-27（實際日期 11-28 上午）：▶▶ 流程正常走完（`RVPre1` 卡片＋▶▶、`RVPost1` 轉場、之後「獲得道具」），account1 後來停在「終身獲得 17,000張 達成！點擊來繼續」（`120509_account1MRStuck.png`），屬達成畫面逾時 item；11-23 是後續另一包滑不開。兩天不計、不歸零。
- 改名 `MailRevealDismissNew`→`MailRevealDismiss`（定義、呼叫行、兩行 log 字串），拿掉 `RVPre`／`RVPost` 兩段 `#DBG`；Jython 編譯檢查 `COMPILE OK`；`dup-check` 只有與 `MailOkDismiss` 相同的 5 行開頭（偵測鈕＋次數歸零），是既有寫法。
### 不能說
- 改名版還沒在 live 看到 ▶▶ 畫面，不能說改名版已驗證；只有自然出現時才看得到（和 `MailOkDismiss` 12-04 的做法相同）。
- 單擊或按住哪一種有效沒有定論。
### 待觀察（我的事）
- 下一次 log 出現 `MailRevealDismiss try …` → `still=False` 且該帳號收完，即可結案本 item。

## 2026-12-08 盤點

- 12-01～12-08 沒有 `MailRevealDismiss try ...`→`still=False` 紀錄，確認事件還沒出現，維持開啟。
