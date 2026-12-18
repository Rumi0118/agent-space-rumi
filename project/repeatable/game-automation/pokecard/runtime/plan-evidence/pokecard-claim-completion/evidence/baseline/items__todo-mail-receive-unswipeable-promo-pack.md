# TODO — mail_receive() 遇到「橫向滑動來開封」促銷包裹卡住，CRD 難以模擬滑動（2026-09-18發現）

## 現況

account1 今天（09-18）在 `RunPool(target="limit", win_target=50)` 這輪快結束時（進入 `daily_reward`→`mail_receive` 收尾鏈路）卡在一個實機畫面：`PROMO-B Vol.12` 促銷包裹，畫面提示「橫向滑動來開封」。即時截圖確認（本機全螢幕截圖，非 `CapturePic` 共用資料夾）內容如下：Pokémon TCG Pocket 品牌的包裹卡片，需要手勢滑動才能拆封，`mail_receive()`/`_claim_all_mail()` 現有的點擊式操作對這個畫面完全無效。

## 時間軸（用 log 逐項核對，非推測）

- 15:50:09 account1 第一次進入 `mail_receive`（`RunSelfPVP` 收尾鏈路），15:52:52 順利 `exit`——**這次沒有卡住**，代表這個促銷包裹當時可能還沒出現在信箱裡。
- 15:58:23 `RunPool account=account1 START`（使用者報告的 `RunPool(target="limit", win_target=50)`）。
- 16:44:54 account1 第二次進入 `daily_reward`→`mail_receive` 鏈路收尾，這次卡住。
- 16:59:14 觸發 `SECONDARY_TIMEOUT`（840秒/14分鐘，即 handle_mail_receive() 既有的逾時保護）→ `STATUS_EXIT` → 16:59:17 `account1 exit` → `RunPool account=account1 DONE`。**沒有無限迴圈**：因為 `target != "self_pvp"`，`handle_exit()` 走 `ExitAPP(acc)` 直接進 `STATUS_IDLE` 收尾，不會像 self_pvp 那樣退回 `STATUS_ENTER` 重試——這點跟 [todo-selfpvp-win-holo-reveal-not-recognized.md](todo-selfpvp-win-holo-reveal-not-recognized.md) 那次事故的無限迴圈機制不同，這次是「有界卡住、自己準時放棄」，沒有卡住 Ankulua/GF2/Nikke 的排隊（本次寫入時已核對 `RunPool` 緊接著 16:59:46 開始跑 account2，process 本身沒有被這次卡住拖住）。
- **代價**：這 14 分鐘裡 account1 完全沒有在做別的事、也沒有真的清空郵件，且這個包裹只要沒被手動滑開，**未來每一次 mail_receive() 被觸發都會重演同樣的 14 分鐘卡住**（`mail_receive()` 沒有daily lock，一天內只要跑完一輪battle chain就會再檢查一次信箱）。

## 排除了「是不是某次session改動弄壞的」這個懷疑

使用者原始懷疑：「不知道哪一次session改動動到了我的行為」。查證結果：
- `git log --oneline -- PokeCard.py` 最近 5 個 commit（`26cccc6`/`572f0c9`/`1607709`/`2a9dd06`/`53290f0`）全部只動到 `Enter_battle()`/`BattleSurrender()`/`BattleResult()` 與 timeout 常數，跟 `mail_receive()`／`handle_mail_receive()`／`RunPool()`／`Game_run()` 的 dispatch 邏輯完全沒有交集。
- `mail_receive()` 本身最後一次被改動是 `ece2ec1`（2026-09-14，MRDone截圖時間點調整），跟今天（09-18）中間隔了好幾天，且改動內容跟這次卡住的畫面辨識無關。
- `RunPool(target="limit", win_target=50)`收尾會經過`friend_click→daily_get→daily_reward→mail_receive→exit`這整條鏈路，是`pokecard-daily-chain-state-refactor`（2026-09-12）就確立的既有設計（`handle_enter()`偵測`win_count>=win_target`後統一導向`STATUS_FRIEND_CLICK`，不分是`RunSelfPVP`或`RunPool`呼叫的），**不是新行為**。

**結論（現有證據支持的最可能解釋）**：這是**真的促銷包裹**（帳號收到一個新的、之前沒發過的獎勵型態）第一次出現在信箱，不是任何一次程式改動造成的行為改變——找不到任何程式碼層面的因果連結。

## 後續確認（2026-09-18 當天稍後）：account2 也撞到了同一款卡住

同一輪 `RunPool(limit,50)` 換 account2 執行完後，17:57:18 log 出現「`account2 mail_receive timeout -> STATUS_EXIT`」——**跟 account1 一樣的 14 分鐘逾時放棄**，時序緊接在 account2 自己的 `WIN TARGET REACHED 99/50`（17:26:31）之後。兩帳號各自的信箱都收到了這個促銷包裹，不是 account1 特有。整輪 `RunPool` 最終仍在 17:57:22 打出「`GREEN LIGHT complete run`」——兩次卡住都只吃掉各自 14 分鐘，沒有互相影響、也沒有讓整輪任務失敗。

（同一輪另外側記：16:13:48 出現一次 `PersonalEnterLimit: RED LIGHT - FLOW failed`，屬於既有 [todo-battleenter-unowned-failure.md](todo-battleenter-unowned-failure.md) 追蹤的型態B已知模式，自行復原、未影響整輪結果，不算新問題。）

## 待裁示

1. 要不要自動化這個滑動手勢：程式碼裡 `friend_click()`（PokeCard.py 約790行）已經有 `dragDrop()` 的既有用法（拖曳好友清單卡片），證明 SikuliX 的拖曳手勢在這台 CRD 環境是可行的——如果要處理，這是現成可參考的實作模式，但橫向滑動整個包裹畫面跟拖一張小卡片的手感/距離可能差很多，需要另外測試可靠度，不是直接照抄就能用。
2. 或者維持現狀：接受這個包裹只能手動處理，兩帳號**每輪**都會各自付出 14 分鐘的已知代價，不特別自動化（因為使用者原話「CRD的順暢度要滑動開封過於困難」，暗示可能已經評估過覺得不值得自動化）。
3. ~~account2 稍後跑到同一個 `RunPool` 收尾鏈路時，要留意是否也會撞到同一個或類似的促銷包裹~~ ——已確認撞到，見上方「後續確認」。

本項目前純記錄＋根因排除，未修復，未評估優先順序。
