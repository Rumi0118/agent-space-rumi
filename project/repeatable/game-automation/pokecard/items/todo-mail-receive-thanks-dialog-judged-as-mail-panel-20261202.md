# mail_receive：「要送出『謝謝！』嗎？」確認框被當成郵件面板 → 走到空白清單分支重啟（2026-12-02）

建立：2026-12-02 遊戲日 `/game-log-review pokecard`。狀態：**觀察中**（2026-12-05 check 已接進 `PokeCard.py`；確認框在 live 還沒出現過，不能說已修復）。

## 事實
- log（`PokeCard_2026-12-02_Log.txt`）：account1 19:37:45 `detect OpenMailPanel` → 19:37:56 `mail_receive blank list -> recover and retry`；account2 19:38:12 → 19:38:24 同樣。
- 當下兩帳號畫面都是「要送出「謝謝！」嗎？」確認框（謝謝！鍵、下方灰色 X、後面是模糊的禮物盒）：`Detail\193756_account1MRBlank.png`、`193824_account2MRBlank.png`、`193808_BackTitle_timeo.png`（兩窗同框）。
- 兩帳號都走 `ExitAPP`→重開（`EnterGame OPEN` 143 s／148 s），之後 `mail_receive` 完成（`195502_account1MRDone.png`、`195613_account2MRDone.png`）。
- `blank list` 分支 11-24 觸發 15 次（[20261125](todo-mail-receive-blank-list-misjudged-while-list-loading-20261125.md)），11-25 改版後到 11-30 的主 log 0 次，這 2 次是改版後第一次；觸發畫面不是原本要處理的空白禮物盒（[20261123](todo-mail-receive-blank-gift-box-list-grey-claim-20261123.md)）。

## 判定鏈（程式碼＋離線比對已存截圖，SikuliX Finder）
1. FLOW `OpenMailPanel` 的 check 只看下方灰色 X `1778061107345.png`（`PokeCard.py:1408`）。確認框也有這顆 X：比對分數 0.981（a1）／0.987（a2）→ 被判成郵件面板已開。
2. `_claim_all_mail_new`（:1386–1403）：`1782815449048.png` 0 命中、X 命中、`1782816052356.png`（全部領取）0 命中、沒點到任何東西 → 空白清單 → `RecoverAndRetry`。
3. 兩張「謝謝！」樣板在確認框上都命中（`1782815938424.png` 0.943／0.974、`1780456418811.png` 0.982／0.985）；在同時段 20 張沒有確認框的截圖上 0 命中；`193802_account2OKPost1.png` 右窗（清單內文有「收到「謝謝！」了」的已載入禮物盒）也沒有命中。
4. `ClaimAllMail` 這一步沒有任何地方點「謝謝！」；點它的兩處在 `_open_mail_panel`（:1366）與 `PassClick`（:612）。

## 不能說
- 確認框是怎麼開出來的：未查明。account2 的框在 19:38:02（`193802`，右窗是已載入清單＋轉圈）到 19:38:08（`193808`）之間出現，這段 log 沒有 account2 的點擊紀錄。
- account1 最後一次點擊是 19:37:34 `BattleReturn PassClick thanks`（`1780456418811` 命中），緊接著找下方 X（`1778061107345`）沒找到；10 秒後（19:37:45）account1 畫面判到那顆 X。是否由這一下開出框，當時沒有截圖、log 不記座標，無法判定。
- account2 在這之前最後一次「謝謝！」命中是 19:37:22（`_open_mail_panel` 的 `1782815938424`，19:37:24 接著點到「繼續」）。

## 其他觀察（未查證、不推因果）
- 19:32:00–19:37:46 兩張「謝謝！」樣板只有上面這 2 次命中。
- 19:34:34–19:37:56 有 7 次 `unknown after recover`。

## 構想（要修走 `/game-fix`）
把 `OpenMailPanel` 的 check（`PokeCard.py:1408`）看準：灰色 X 在、但「謝謝！」`1782815938424.png` 也在時，不算郵件面板已開。
- 出處：使用者 2026-11-23「我記得有要求要正面在運作前期解決問題讓步驟更精準而不是努力在事後補救」（`requirements-raw.md:540`）。
- 之後走的都是現有流程（讀碼確認，未實跑）：check 皆不成立 → `run_flow` 記 `unknown stage` → `BackTitle(acc)` → 其中 `PassClick`（:611–613）點 `1780456418811.png`「謝謝！」（本確認框比對 0.982／0.985）→ 再判斷畫面，仍認不出就從步驟 0 `_open_mail_panel` 跑起。
- 涵蓋範圍：確認框在進 `mail_receive` 判斷時已在畫面上（12-02 兩次都是 `detect OpenMailPanel`）。若框是在同一輪 `_open_mail_panel` 跑完之後才跳出，這個 check 管不到。
- 驗證方式：確認框自然出現時 log 有 `unknown stage` → `PassClick thanks`、沒有 `blank list`／`ExitAPP`，之後 `mail_receive` 完成。

## simply-check 紀錄
- 2026-12-02 第一版構想（在 `_claim_all_mail_new` 內加新分支）：`simply-1 | no | evidence: item「## 構想」26-29 行；PokeCard.py:1366-1367、1386-1403、1408；libs/common.py:739-775；game-fix/history/requirements-raw.md:540 | deviation: 「_claim_all_mail_new 一進來先看確認框、謝謝！→繼續、回 False」這個新分支沒有指到任何 SPEC 章節或使用者原話，而且可以併進現有機制取代：讓 OpenMailPanel 的 check（:1408）在 1782815938424.png 命中時不算「郵件面板已開」，就會走既有 recover，再由 _open_mail_panel（:1366-1367）執行同樣兩步，不必在第二處重複寫一次。`
- 2026-12-03 修正：新分支已刪除，改為上面的 check 看準寫法（併入現有機制、附使用者原話）。另第一版寫「回 `False` 讓 `run_flow` 重新判斷畫面」不正確：`run_flow` 遇 action 回 `False` 直接結束本次呼叫（`libs/common.py:772-774`）。
- 2026-12-03 複查（現行構想）：`simply-1 | yes | evidence: 目標 item「## 構想」26-31 行；唯一新增的條件（灰色 X 在、但「謝謝！」1782815938424.png 也在時，不算郵件面板已開）有使用者原話出處，skills/game-fix/history/requirements-raw.md:540，引文逐字相符。這是併進既有 PokeCard.py:1408 的 check，之後沿用現有流程：libs/common.py:756-775（run_flow）、PokeCard.py:498（BackTitle 呼叫 PassClick）、:611-613、:1366。涵蓋缺口已用註記寫明；live 驗證對應 SPEC-game-fix.md 規則 7；「要修走 /game-fix」對應 SPEC-game-log-review.md 規則 4。僅讀碼確認，未實跑 | deviation:`

## 相關
- [20261125 載入中誤判空白](todo-mail-receive-blank-list-misjudged-while-list-loading-20261125.md)（同一分支，不同畫面）
- [account2 卡個人頁](todo-account2-stuck-on-profile-page-home-loop.md)（戰鬥結果上的「要送出『謝謝！』嗎？」卡片）

## 2026-12-05 `/game-fix --all pokecard`（進行中：測試副本，`PokeCard.py` 未改）

### 離線比對（564 張已存截圖，SikuliX Finder，相似度 0.70）
- 下方灰色 X 命中 267 張；「謝謝！」`1782815938424.png` ≥0.7 命中 19 張。
- ≥0.9 的 13 張（163731／164753／164932／170312／170612／171225／172401／185941／193756／193758／193802／193808／193824）全是確認框。
- 另 6 張約 0.704（`MRDbgPr`／`MRDbgPo`）上面沒有灰色 X，加這個條件不改變判斷結果。
- `1780456418811.png` 在沒有「謝謝！」樣板命中的截圖上沒有命中；首頁標記不命中確認框畫面，`BackTitle` 走得到 `PassClick`。

### 測試副本
- `PokeCardMailTest.sikuli`：`OpenMailPanel` 的 check 改成 `_mail_panel_open_new`（灰色 X 在、且「謝謝！」不在）；舊 check 行保留註解。Jython 語法檢查通過。
- 單跑 1（12-05 03:46–03:57）：兩帳號 `unknown stage` → `OpenMailPanel` → `ClaimAllMail` 失敗；禮物圖示沒有紅點（沒東西可收）。**沒有走到確認框路徑**。過去 158 張 `MRDbgPo` 有 12 張同樣是首頁無 X，非本次改動造成。
- 單跑 2（12-05 04:03）：10 秒內無聲結束，沒有 `[init_paths]`、主 log 沒有任何行；已排除語法、編碼、啟動指令；原因未查明。
- 單跑 3：待排程空出螢幕。

### 2026-12-05 第 3 次實跑中斷與目前狀態
- 09:37:04 家中桌機（RUMI-V4）電源關閉事件（Windows 事件 id=1074），09:37 睡眠、10:54 恢復；測試的 java 在戰鬥段後就停了，**沒有跑到信件段，也沒有 `ExitAPP`**。孤兒鎖由排程器 10:54:55 清除。
- 同一輪也發現測試副本自己的戰鬥段上限 900 秒太短（`MTEST battle done=[] 906s`，其實兩邊 09:35 已打完）；測試副本改成 1800 秒，編譯通過，尚未重跑。
- 10:39 起遠端筆電在 CRD 顯示離線，重跑要等它上線；遠端 MuMu 視窗有沒有殘留未確認。
- `PokeCard.py` 沒有為本項改動。

### 單跑 4（12-05 11:18:30–11:45:37，測試副本）
- 結束：`PokeCardMailTest2 DONE`，兩帳號 `ExitAPP finish`，鎖已刪。
- 信件段：account1 `mail status=exit ticks=6 108s`（有 MRDone）；account2 `exit ticks=4 59s`。一般路徑沒看到退步。
- **每一個 tick 都是 `dialog=0`：確認框沒有出現**，兩邊禮物盒最後都是「沒有可領取的道具」。新條件（確認框不算面板）這次沒有被走到。
- 因此不算修好，`PokeCard.py` 未改；是否先套進正式腳本等自然出現，收尾時問使用者。

### 確認框過去出現的情形（12-05 查已存截圖）
- `163731_account2MRDone`（11-28）、`164932_account1MRDone`（10-14）、`170312_account2MRDone`（10-12）、`185941_account2MRDone`（10-18）：該帳號判定信件收完的截圖上，同帳號視窗開著確認框。所以不只 12-02 一次。
- 11-28 16:37 account2 的主 log 在 `MRDone` 前只有 `unknown stage`、`mail_receive done`，看不出是哪一下點出確認框；目前沒有可刻意重現的操作。

### 2026-12-05 接進正式腳本
- 使用者答 AskUserQuestion：「放進正式腳本（建議）」。
- `PokeCard.py` `mail_receive`：新增 `_mail_panel_open_new`（灰色 X 在、且「謝謝！」`1782815938424.png` 不在），`OpenMailPanel` 的 check 改用它；舊 check 行保留註解。diff 只有這一處，Jython 語法檢查通過，dup-check 無重複。
- 這個寫法和測試副本相同；測試副本單跑 4 走過一般路徑無退步。**接入版本身還沒實跑，確認框分支（測試版、接入版）都沒走到過。**
- live 確認事件：確認框出現時 log 有 `unknown stage` → `PassClick thanks`，沒有 `blank list`／`ExitAPP`，之後 `mail_receive` 完成。- 測試副本 `PokeCardMailTest.sikuli` 已封存 `<NAS-SMB>\OldData\game-fix\pokecard\2026-12-05`（核對一致後 `D:`／`R:` 兩邊刪除）。

## 2026-12-05 排程輪（15:52 起）
- `mail_receive` 兩帳號收完，確認框沒有出現（log 的 `PassClick thanks` 都來自 `BattleReturn`）；晉升追蹤維持 0。

## 2026-12-12、12-14：另一種畫面（好友卡片）蓋住禮物盒 → 空白清單重啟
- 12-12 17:18:25 account1、12-14 19:10:39 account2 `mail_receive blank list -> recover and retry`。
- 畫面不是 12-02 的確認框，是好友卡片（頭像、送出交友邀請、中央大字「謝謝！」、下方 ✕，後面模糊的禮物盒）：NAS `171825_account1MRBlank.png`、`Detail\191039_account2MRBlank.png`。12-12 `171956_account2MRDone.png` 右窗也有這張卡片，log 卻是 `mail_receive done`。
- 兩次 log 順序相同：`unknown stage` → `BattleReturn PassClick thanks`（命中 `1780456418811.png`，按確認框的「謝謝！」後點 ✕）→ 約 12 秒後 `detect OpenMailPanel` → `ClaimAllMail` → 約 11 秒後 `blank list`。
- 離線比對（`System.Drawing` 正規化相關，非 SikuliX 實跑）：卡片上 ✕ `1778061107345.png` 0.978／0.984；`1782815938424.png` 0.480／0.475、`1780456418811.png` 0.544／0.538。同樣兩張樣板在 12-02 確認框是 0.974／0.984。
- 所以 `_mail_panel_open_new`（✕ 在、灰色「謝謝！」不在）在這張卡片上會放行。卡片是在檢查當下就在、還是之後才跳出，沒有截圖可判定。
- 兩次重啟後收完（12-14 `192954_account2MRDone.png` 兩窗「沒有可領取的道具」）。每次約 4–5 分。
- 不算 `_mail_panel_open_new` 的確認事件（仍有 `blank list`），也不算 `_claim_all_mail_new` 的（畫面不是空白清單）。

構想（給 `/game-fix pokecard`，未實作）：信件步驟認得這張好友卡片，先點它的 ✕ 關掉，再判斷郵件面板／空白清單。依據同上（`requirements-raw.md:540`）。

## 2026-12-15 `/game-fix --all pokecard`：好友卡片分支（已改 `PokeCard.py`，未實跑）

- 改動：`_claim_all_mail_new` 在空白清單判斷前，沒點到任何東西且「謝謝！」`1780456418811.png` 命中（0.90）→ log `mail_receive friend card -> close`、`#DBG` 截圖 `MRCardDbg`、點下方 ✕ `1778061107345.png`、回 `False`；下一輪照原流程重判。`handle_mail_receive` 的 `SECONDARY_TIMEOUT` 復原不受影響（本分支不重設 `status_time`）。
- 出處：使用者「我記得有要求要正面在運作前期解決問題讓步驟更精準而不是努力在事後補救」（`requirements-raw.md:540`）；門檻出處：使用者 2026-09-17「而是要讓他圖片點擊更精準更確實」，數值依實測——SikuliX 掃 D: 截圖，好友卡片 0.970～1.000，戰鬥畫面誤中 0.73～0.76（預設 0.7 會收）。
- live 確認事件：log 有 `friend card -> close`、其後沒有 `blank list`／`ExitAPP`、`mail_receive` 完成。
- 快照：`D:\GameKnownGood\PokeCard\2026-12-15_0029\`。
- simply-1-A | yes | evidence: PokeCard.py:1536-1541；使用者原話 requirements-raw.md:540、門檻 2026-09-17 原話（commands\initiative.md） | deviation:

## 2026-12-15 單跑（好友卡片分支）

- 兩帳號 `mail_receive` 走完（`status=exit`，畫面「沒有已領取的道具」），未遇到好友卡片，新分支尚未觸發。
- 確認事件仍是：log `friend card -> close` 之後沒有 `blank list`／`ExitAPP`，且 mail_receive 完成。
