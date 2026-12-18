# TODO — mail_receive 開信箱後禮物盒清單空白、「領取」灰掉，兩個帳號各逾時約 14 分鐘（11-22 account2、11-23 兩帳號）

> 一個症狀一個 item。與 [promo-pack](todo-mail-receive-unswipeable-promo-pack.md)（滑不開包裹）、[card-reveal](todo-mail-receive-card-reveal-after-pack-open-stall-20261121.md)（卡片展示／OK 框）、[home-screen](todo-selfpvp-mailreceive-timeout-home-screen-20261108.md)（開信箱點了沒反應、停在 HOME）都是**不同畫面**；同一輪同一時段發生**不代表有因果**。原先只記在 [longterm](todo-longterm-total-runtime-reduction.md) 第 2 輪「停滯畫面 3」，11-23 再次出現後拆出獨立 item。

## 目標對應
維護 PokeCard 點擊腳本、追蹤 log 的 fail／異常，直到兩個帳號的每日任務都收完 → 這是 `mail_receive`（每日任務收尾）整整佔用約 14 分鐘才由 `SECONDARY_TIMEOUT` 復原的症狀。

## 2026-11-23 /game-log-review pokecard
### 事實
- **11-22（既有紀錄，來源 longterm 第 2 輪）**：account2 17:02:18／17:03:11／17:04:04 三次 `MRDbgPo` 都是同一張空白清單畫面，17:13:06 才由 14 分鐘逾時復原解開。account1 無此現象。
- **11-23（本次）**：
  - account2：17:37:55 起 `mail_receive`；`173806_account2MRDbgPo.png`、`174226_account2MRDbgPo.png` 兩張（相隔約 4 分鐘）都是**禮物盒清單空白、「領取」鈕灰**；17:51:46 `mail_receive timeout -> recover and retry` → 17:52:13 `home timeout -> recover`。逾時當下的 `175146_account2MRStuck.png`：兩個視窗都在遊戲 HOME。
  - account1：`174345_account1MRDbgPo.png` 同樣是空白清單、「領取」灰；17:56:07 `mail_receive timeout -> recover and retry` → 17:56:10 `home timeout -> recover` → 17:57:16 重新啟動 MuMu。逾時當下的 `175607_account1MRStuck.png` 停在「獲得道具」OK 對話框（另一個畫面，見 card-reveal item）。
  - 兩個帳號各約 14 分鐘，交錯進行；這一段（17:37–17:56）是 16:03 起這一輪最長的連續停滯。`RunPoolNew COMPLETE` 在 18:22:10，晚了這一段的量。
- **頻率**：longterm 第 2 輪逐日開過 `MRStuck`（11-11～11-22 共 10 天有圖）時，空白清單只在 11-22 出現；加上 11-23，已知出現日是 **11-22、11-23 連續兩天**，前 10 天逐日看過的圖沒有。11-23 兩個帳號都出現（11-22 只有 account2）。
- 機制（來自 `common.py:733-775` 的既有 `run_flow`／`recover()`，11-22 已核對）：開信箱後所有 FLOW check 都不符 → `unknown stage` → `BackTitle(acc)` 復原 → 回 HOME → 再開信箱；log 約每 24–27 秒一次。逾時出口是復原重試（符合規則 10）。
### 不能說
- 不能說成因：遊戲端沒渲染、網路慢、或腳本點擊時機，都沒有證據分辨。
- 不能說「空白清單會自己恢復」或「不會自己恢復」：兩天加起來 3 個帳號事件都撐到 14 分鐘逾時；而 11-22／11-23 的截圖只覆蓋逾時前的開頭約 4–11 分鐘，之後的畫面不明，也沒有一個「在逾時前恢復」的樣本。
- 不能說空白清單造成 11-23 account1 後來的 OK 對話框：不同畫面、時間上先後。
- 不能說兩天連續代表趨勢：n=2 天。
- 不能說「已修復」：沒有任何修改。
### 待裁示
- （已被下一節取代）原候選「比 14 分鐘更早走復原，缺基線所以先記錄」——結尾詢問時使用者回「讀取 /initiative 之後重新判定」，依 `/initiative`（卡關自己查證、不只記錄、不拿時間門檻代替前期處理）重判，見下節。

## 2026-11-23 結尾重判（/initiative：查證後的建議，未動手）
### 事實（新查證）
- **畫面差異**：正常「收完」畫面（`181939_account2MRDone`、`180905_account1MRDone`）＝禮物盒、中央「**沒有可領取的道具。**」、右下灰「全部領取」鈕。空白畫面（`173806_account2MRDbgPo`）＝禮物盒標題＋「領取／領取紀錄」分頁，**中央沒有那行字、也沒有「全部領取」鈕**，清單區整片空。兩者不同；空白不是「信箱已空」。
- **腳本走法**（`PokeCard.py:1379-1387` `_claim_all_mail`）：先點「全部領取」鈕（點到才寫單獨一行 `mail_receive`）→ 再等「沒有可領取的道具」文字 10 秒 → 都沒有就點關閉鈕回 HOME → 下個循環重開。
- **日誌**：11-23 17:37:55～17:50 account2／account1 交錯約每 52 秒一輪，每輪只有 `accountN mail_receive`＋`unknown stage`，**整段沒有單獨一行 `mail_receive`**（＝一次都沒點到「全部領取」）。約 16 輪重開關信箱都沒恢復。
- **恢復方式**：逾時後「HOME timeout → recover → 重啟 MuMu」，重啟後兩帳號都沒再空白（account2 18:19:23 開信箱→18:19:35 收完；account1 18:09:05 `MRDone`，其間有包裹處理，非空白）。11-22 account2 同樣是 17:13:06 逾時復原後才解開（之後 17:19 起的 mail_receive 是包裹／別的畫面，沒逐一核對是否再空白）。
- **別把「mail_receive 很久」當成空白清單的指標**：量過 11-02～11-23 日誌，幾乎每天都有 9～14 分鐘的 mail_receive 連續進入（`n`＝10～33 次），多數是 11-19 之前還沒有滑包功能時的促銷包裹畫面。長度、循環次數都不能分辨空白清單；能分辨的只有「畫面是空白＋沒點到全部領取」。
### 重判後的建議（候選，另走 `/game-fix`，本次 review 不改程式碼）
- 做 `XxxNew`（規則 6：新函式、舊的保留）：在 `_claim_all_mail` 這個**已經走到最後一行**（沒點到「全部領取」、也沒等到「沒有可領取的道具」）的地方，記一次「空白候選」，帳號狀態連續累積；**連續 3 次**（≈2.5 分鐘）就直接走既有 `handle_home` 階梯（關窗重開，規則 10：復原重試、不跳過）。不用新樣板圖、不碰時間門檻。
- 為什麼不是「先記錄」：空白畫面是**畫面辨識**問題（有證據），不是時間問題；已查到的 3 個事件「重開信箱」都救不了、「重啟遊戲」救得了，所以前期就該換救法，而不是等 14 分鐘逾時。
- 為什麼 3 次：沒有自然值可推，這是我的選擇；理由只有「正常路徑每輪都會點到全部領取或看到空清單文字，連續 3 輪兩者都沒有」不曾出現在這 3 個事件之外（11-02～11-21 的長 mail_receive 是否曾含這種空輪**沒有逐一核對**，所以「不誤殺」尚未證明）。誤殺代價＝多一次關窗重開，不丟進度。
- 驗證條件（規則 7）：要等下一次自然出現空白清單才算 live 確認；最後交付版沒看到確認事件前不能說已修復。離線能做的只有編譯＋dup-check＋用現有 `MRDbgPo` 截圖確認走到最後一行的判斷。
### 不能說（補）
- 不能說空白清單的成因（伺服器沒回資料／連線／客戶端快取，三者無證據分辨）。
- 不能說「重啟遊戲一定救得了」：n=3，其中 11-22 重啟後的畫面沒核對到底。
- 不能說前 10 天沒有空白清單：只有逾時當下 `MRStuck` 截圖能判，沒有逾時就沒有圖。

## 2026-11-24 從 game-fix 併入（使用者裁示：不屬 game-fix 的 item 歸負責專案）
- game-fix 的 `todo-log-review-suggestion-tuned-timeout-20261123` 原含此症狀的建議；該建議（先量基線再訂比 14 分鐘更早的復原門檻）已撤回，不採用門檻方向（2026-09-17 使用者已裁示不往調 timeout 發展，見 `skills/game-fix/references/patterns-and-methods.md` 方法 3）。
- 待處理：查空白清單出現的前一步，在出現當下用畫面條件偵測並復原，走 `/game-fix`。

## 2026-11-24 /game-fix --all pokecard（使用者 11-23 裁示「可以，照這樣做（建議）」）
### 事實
- 新增 `mail_receive` 內的 `_claim_all_mail_new`（FLOW「ClaimAllMail」的 action；舊 `_claim_all_mail` 保留，獨立 `check` 不動）：禮物盒面板在＋「全部領取」鈕沒點到＋也沒有「沒有可領取的道具」文字 ＝ 空白清單 → 直接 `RecoverAndRetry(…, "MB")`，走既有 `handle_home` 階梯（關窗重開 → 重啟遠端）。**沒有次數門檻、沒有時間門檻**：上面 11-23 結尾重判提的「連續 3 次」是我自己的選擇、沒有使用者原話或 SPEC 出處，依 game-fix 規則 15 刪掉；條件只剩畫面。
- 離線驗證（現有截圖，`BlankScan`）：`173806_account2MRDbgPo` 等空白畫面＝面板在、全部領取鈕 NONE、「沒有可領取」文字 NONE → 會走復原；`181939_account2MRDone`、`180905_account1MRDone` 等正常收完畫面＝文字在 → 不走復原。
- log 關鍵字 `mail_receive blank list -> recover and retry`；`#DBG` 截圖 `MRBlankDbg`，live 驗證完再拔。邏輯寫進 `agent/PROJECT.md` §1。已登記晉升追蹤（STATE.md，計數 0）。
### 結果
- **待觀察，不能說已修復**：要等下一次自然出現空白清單，看到上述 log 之後 `mail_receive` 收完才算確認事件（規則 7）。

## 2026-11-25 /game-log-review pokecard（`_claim_all_mail_new` live 第一天）
- 11-24 `blank list -> recover and retry` 觸發 15 次（account1 14、account2 1），15 張 `MRBlank` 截圖中 14 張判定當下清單已載入；**空白路徑沒有被確認是真的空白清單救回來**，反而造成 account1 連續重啟循環。獨立症狀、事實與候選修法見 [blank-list-misjudged](todo-mail-receive-blank-list-misjudged-while-list-loading-20261125.md)。
- 這個 item 原本的「空白清單」現象（11-22／11-23 的 3 個事件）本日 15 張中那 1 張未載入的是否為真空白、其後如何，沒有追蹤，所以沒有確認的新樣本；不能說已修復。

## 2026-12-02 /game-log-review pokecard
- 2026-12-02：同一分支在另一種畫面觸發（「要送出「謝謝！」嗎？」確認框被當成郵件面板），不是本 item 的現象，另記 [thanks-dialog](todo-mail-receive-thanks-dialog-judged-as-mail-panel-20261202.md)；本 item 要的確認事件仍未出現。
