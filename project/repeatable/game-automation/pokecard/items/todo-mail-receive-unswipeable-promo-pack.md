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

## 2026-11-01 參照（Contract pokecard-claim-completion；本 item 計數 0 筆）
- 10-30 16:42:50 account2 `mail_receive timeout -> STATUS_EXIT`（O1-07）的 `164250_account2MRStuck.png`（NAS，1491184 B）右視窗為「橫向滑動來開封」的包裹畫面，與本 item 同型；該 finding 的主 item 為 [done-mailreceive-claimallmail-confirm-not-found.md](done-mailreceive-claimallmail-confirm-not-found.md)，列為邊界案例 B1（維持 defer；落實需 `mail_receive_v2` 與 R2，信箱狀態現況不可重現）。
- 這是 10-30 的樣本，不改變本 item「未修復」的狀態。
## 2026-11-01 19:08–19:11 再次重現（game-log-review pokecard）
### 事實
- 17:24:58 新一輪啟動（scheduler PID 12456）→ 5/5 勝利 18:14:22/18:14:27 → friend_click（18:14–18:49，約 64 次 `friend_click` 行，`detect ProcessFriendQueue` 反覆）→ `daily_get done` 18:50 → daily_reward v2 18:50–18:56（`DRv2 end total_claims=5 final_ok=False`，之後兩次 `claims=0 final_ok=True`）→ `mail_receive` 18:57 起兩帳號交替印 `unknown stage`（約每 24 秒一輪）→ 19:09:24 / 19:10:09 account1 `mail_receive timeout -> STATUS_EXIT`、19:11:00 account2 同。
- 19:11:03 `RunSelfPVP: secondary phase timed out for ['account2','account1'] -> daily_reward NOT locked`。
- 截圖 `Detail\191009_account1MRStuck.png`（07:10）、`191100_account2MRStuck.png`（07:11）：兩個視窗都停在「橫向滑動來開封」＋ MEGA 高級擴充包（B4b）畫面，與本 item 同型。
### 不能說
- 不能說 mail_receive 前的 daily_reward v2 成功與否（`final_ok=False` 後兩次重跑為 True，領取結果未逐項對畫面核對）。
- 不能說包裹是本輪才出現還是早已在信箱（同日 15:50 的歷史是 09-18 的觀察，不代表今天）。
### 待裁示
- 與上方「待裁示」1、2 相同；今天再次付出兩帳號各約 14 分鐘，且 `daily_reward` 因此沒被鎖，下次重跑會再從 `RunSelfPVP(5)` 開始（今日對戰已用 5 場）。

## 2026-11-01 22:56–22:59 同一天稍後的 run：mail_receive 兩帳號正常結束（game-log-review pokecard）
### 事實
- account1 `mail_receive` 22:56:53 → 22:57:05 log 出現 `mail_receive`，22:57:37 進 `exit`；account2 22:59:23 → 22:59:34，22:59:41 進 `exit`；兩次都沒有 timeout、沒有 `MRStuck`。截圖 `225709_account1MRDone.png`（已開）：account1 窗在「禮物盒」，「沒有可領取的道具」，account2 窗在首頁；`225938_account2MRDone.png` 未開。
- 當輪 `daily_reward` 隨後鎖定：22:59:42 `PokeCard_daily_reward_2026-11-01_Log.txt created`。
### 不能說
- 19:09–19:11 兩帳號卡的 MEGA 包裹後來怎麼被開封的：無證據（19:11 與 22:57 之間 log 沒有該動作）。不能說這個問題已消失——只是這次信箱是空的。
### 待裁示
- 無新增；原本的「是否自動化滑動開封」仍照前段。

## 2026-11-04 夜～11-05 凌晨的手動正式 run：mail_receive 四次逾時（game-log-review pokecard）
### 事實
- 主 log `PokeCard_2026-11-04_Log.txt`（run 起始日 11-04，跨午夜）。每次都先有 `unknown stage` 反覆，再 `mail_receive timeout -> STATUS_EXIT`，並各留一張 `*MRStuck.png`：
  - RunSelfPVP 階段（兩帳號平行）：account1 00:37→00:51:15；account2 00:43→00:57:47。00:57:49 `RunSelfPVP: secondary phase timed out for ['account2','account1'] -> daily_reward NOT locked`，00:57:53 `Reboot.bat`，01:03:16 完成，01:03:20 進 RunPool(limit)。
  - RunPool(limit) 階段（單帳號依序）：account1 01:48:22→02:02:43（截圖 02:02:44）；account2 03:18:25→03:32:28（截圖 03:32:29）。
- 已開截圖：`Detail\005114_account1MRStuck.png`（00:51）兩個 MuMu 視窗都停在「橫向滑動來開封」＋ MEGA 高級擴充包（B4b）畫面，與 11-01 19:09 同型；`Detail\033228_account2MRStuck.png`（03:32）右側視窗停在「橫向滑動來開封」＋ PROMO-B（Vol.12）包裹畫面。未開：`005747_account2MRStuck.png`、`020243_account1MRStuck.png`。
- 四次合計約 56 分鐘牆鐘（RunSelfPVP 階段兩帳號平行，約 14 分鐘；RunPool 階段兩次各約 14 分鐘）。
### 不能說
- 不能說 `020243`、`005747` 兩張的畫面（未開）。
- 不能說包裹的來源／何時進信箱（11-01 同款問題的結論不變：無證據）。03:32 這張是 PROMO-B 而不是 MEGA，只能說「停在滑動開封畫面」，包裹種類不同。
- 不能說這幾次與同夜的 account2 `home` 空等（見 [todo-mumu-store-window-covers-account2-startup-reboot.md](todo-mumu-store-window-covers-account2-startup-reboot.md) 11-05 節）有因果關係：只是同一個 run 內獨立發生。
### 待裁示
- 與上方「待裁示」1、2 相同（是否自動化滑動開封／`mail_receive` 看到包裹畫面就提前離開而不等 14 分鐘）。補一筆代價：這個 run 內 `mail_receive` 逾時累計約 56 分鐘，且 00:57 的逾時使 `daily_reward` 沒被鎖。

## 裁示結果(2026-11-06)
- 問題:要橫向滑動才能開封的宣傳包裹腳本滑不開,拖慢領信。使用者選「走 /game-fix 處理」→ 決定:fix,另走 `/game-fix`;本 review 未動程式碼。

## 2026-11-08 /game-log-review 追加：11-08 那輪 RunPoolNew 兩次逾時
### 事實
- `21:57:24_account1 mail_receive timeout -> STATUS_EXIT`；截圖 `215724_account1MRStuck.png` 畫面停在要滑動開封的宣傳包裹（PROMO-B Vol.2）。
- `22:09:08_account2 mail_receive timeout -> STATUS_EXIT`；截圖 `220908_account2MRStuck.png` 同型畫面（PROMO-B Vol.9）。
- 兩次都是 `RunPoolNew` 階段（能量用完 `Finish -> win count: 99/50` 之後的 friend_click → daily_get → daily_reward → mail_receive 鏈），逾時上限 840 秒（14 分鐘）；`22:09:12 RunPoolNew COMPLETE target=limit` 隨後完成，沒有擋住整輪結束。這一輪兩帳號各一次，合計約 28 分鐘的等待。
### 不能說
- 不能說包裹的來源或何時進信箱（沿用前面各節結論）。
- 同一輪 20:19／20:20 的兩次 `mail_receive` 逾時（SelfPVP 階段）畫面**不是**這個包裹，另記在 [todo-selfpvp-mailreceive-timeout-home-screen-20261108.md](todo-selfpvp-mailreceive-timeout-home-screen-20261108.md)，兩者不併成同一個原因。
### 待裁示
- 無新增。11-06 已裁示「走 /game-fix 處理」，這次是同型再現，滑動開封尚未修。

## 裁示結果(2026-11-09,item 狀態盤點)
- 問題:宣傳包裹要橫滑才能開封,11-08 再現兩次。使用者在「這一輪先用 /game-fix 處理哪幾個」選「宣傳包裹橫滑開封 (Recommended)」→ 決定:fix,本輪第 1 個走 /game-fix。本次只記錄,尚未動程式碼;依序走 /game-fix,每個 item 各自一輪,不合併。

## 2026-11-09 /game-fix 追加（第 1 輪：未驗證，程式碼已還原）
### 事實
- 開工前快照:`D:\GameKnownGood\PokeCard\2026-11-09_1207\`(含 KNOWN-GOOD.txt)。
- 草擬做法(未部署):用「橫向滑動來開封」文字樣板(186x36,存在 `items/evidence/mail_pack_swipe_text_20261109.png`,取自 `215724_account1MRStuck.png` 螢幕座標 x482,y284)偵測包裹畫面;偵測到就從 `y = 比對點 y + 222`、`region.x+60` 橫拖到 `region.x+460`(沿用 DRv2 橫拖寫法 `dragDrop(Location(x1,ty),Location(x2,ty))`);拖完 `sleep(3)` 再交回 `mail_receive`。草稿函式:
  ```python
  def mail_pack_swipe(account_name, acc):
      region = acc["region"]
      m = region.exists("mail_pack_swipe_text.png", 0)
      if not m: return False
      common.write_log('{} mail_pack_swipe detect'.format(account_name))
      ty = m.getY() + 222
      dragDrop(Location(region.x + 60, ty), Location(region.x + 460, ty))
      sleep(3)
      return True
  ```
- 單跑測試(臨時 `MailSwipeTest`,只跑 account1,8 輪迴圈 `mail_pack_swipe`/`mail_receive`):12:11 起跑,EnterGame OPEN 130s,12:21:19 `mail_receive OK round 1`,全程**沒有** `mail_pack_swipe detect`。信箱目前已沒有那個宣傳包裹,無法重現包裹畫面。
- 收尾:ExitAPP／CloseRemote 已走、鎖已釋放、無 java;測試碼與臨時樣板已從 PokeCard.py 移除,檔案 hash 與快照相同;測試截圖已清(`122117_account1MRDone.png` 為正常完成畫面,留在 Detail)。
### 不能說
- 不能說滑動開封可行或座標正確(拖曳 y 偏移 +222、x 60→460 都只依 11-08 截圖推算,沒有實拖過)。
- 不能說這個問題已修復;11-08 兩次再現仍是最新證據。
### 待裁示
- 無新增。下一步觸發條件:下次 log 再出現 `mail_receive` 逾時且截圖是宣傳包裹時,在**包裹畫面還在**的狀況下單跑驗證草稿;屆時再決定是否部署。

## 2026-11-12 /game-log-review（11-11 run B 再現）
### 事實（log＋截圖）
- 對應目標項：每日任務最後一步 `mail_receive`（收取成功才算兩帳號每日任務完成）。
- `PokeCard_2026-11-11_Log.txt`（11-11 16:09–18:42 一輪）：account2 `mail_receive` 逾時 17:55:41、account1 18:00:47；之後 `RunSelfPVP: secondary phase timed out … -> daily_reward NOT locked`，`PokeCard_daily_reward_2026-11-11_Log.txt` 標記未產生。
- 截圖：`175541_account2MRStuck.png`、`180047_account1MRStuck.png`——兩個窗口都停在宣傳包裹「橫向滑動來開封」畫面。17:46 的 `174631_account2MRDbgPr.png`／`174641_account2MRDbgPo.png` 顯示 account2 禮物箱已開、有「領取」項目。
- 之後 RunPool(limit) 正常跑完（GREEN LIGHT ×2、最後 complete run），不受影響。
- 觸發條件：本項上次寫的「下次 mail_receive 逾時且截圖是宣傳包裹」**已發生**（兩帳號各一次）。
### 不能說
- 不能說宣傳包裹為何出現、為何兩帳號同時出現；不能說滑動草稿可行（仍是未實拖的推算座標，已還原）；不能說包裹現在還在信箱（未看現況畫面）。
- 11-11 的 mail_receive 逾時與同日其他症狀（run A 的重開機後啟動失敗）分屬不同 run，不代表有因果。
### 待裁示
- 是否趁包裹還在時，單跑 account 驗證滑動草稿（`mail_pack_swipe`，需先快照、驗完拔碼；包裹可能已被後續流程處理掉）。

### 裁示結果（2026-11-12）
- 使用者選「其他」，原話：「昨天傍晚那個是被我手動按掉了」。
- 記錄：11-11 傍晚（run B）卡住的宣傳包裹，是使用者手動處理掉的，信箱現況不再有該包裹（依使用者陳述；我未另外看畫面驗證）。因此「趁包裹還在單跑驗證滑動草稿」目前沒有可驗證的對象；本項維持未修復，滑動草稿仍是未實拖、已還原狀態。
- 上方 `待裁示` 標為已裁示；下一步＝等下次 `mail_receive` 逾時且截圖又是宣傳包裹時再提（觸發條件不變）。使用者沒有選修／不修，故此項沒有新的程式碼動作。
- 不能說：手動處理的方式（點哪裡、是否滑開）與當時用了幾步沒有記錄，不能拿來當滑動座標的證據。

## 2026-11-12 11:2x 補記：使用者問「昨天領信沒跑完怎麼就結束、今天又跑一次」（事實）
- 昨天 run B 時間線（`PokeCard_2026-11-11_Log.txt`）：account2 17:41:12 進 `mail_receive`、之後 `unknown stage` 反覆（該窗口 26 次）；17:46:43 唯一一次 `mail_receive`（點到領取鈕）；17:55:41 逾時（距進入約 14.5 分）。account1 17:46:58 進、18:00:47 逾時。
- 逾時處理（`PokeCard.py:1439–1446`）：`SECONDARY_TIMEOUT`=14 分，到了印 `mail_receive timeout -> STATUS_EXIT`、截 MRStuck、設 `secondary_timeout=True`，**只換狀態、不重試領信**。
- `handle_exit`（`:1455–1458`）：`target=self_pvp` 且 `win_count>=win_target`（昨天 5/5）→ 直接 `STATUS_IDLE`，不 `ExitAPP`、不回 ENTER（回 ENTER 重試只在勝場未達標時）。所以昨天領信沒做完，流程就結束、接著進 RunPool。
- `RunSelfPVP`（`:1569–1573`）：有任何帳號 `secondary_timeout` → 不寫 `daily_reward` 標記。標記是全部帳號全鏈完成才寫，沒有「單步已完成」的紀錄。
- 今天 10:44:24 啟動（排程器 `10:44:02 Triggered PokeCard`）仍在 11-11 遊戲日（14:00 換日）→ `daily_reward NOT done` → `RunSelfPVP(5)`；`daily_win_count` 已 5，跳過打牌，friend_click→daily_get→daily_reward→mail_receive 對兩帳號整條重做（11:10 仍在 friend_click，已 19 輪）。
### 不能說
- 不能說 `unknown stage` 是宣傳包裹造成（只有 17:55／18:00 兩張 MRStuck 截圖證明逾時當下是包裹畫面）；不能說包裹何時出現、是否由領取動作觸發。
- 不能說昨天信件是否其實已被領走（使用者說他手動按掉了包裹，腳本沒有確認紀錄）。
### 待裁示
- 「mail_receive 逾時只放棄、不重試、整條重做」是否要處理（例如：逾時後重試領信、或標記只缺領信時只補領信）。使用者尚未裁示方向；需要走 /game-fix 才動程式碼。

### 裁示結果（2026-11-12，上段 11:2x 補記的「逾時只放棄、不重試」待裁示）
- 使用者原話：「之前應該指示過了／我接受逾時重試／不接受逾時跳過／/game-fix 裡面應該要有／沒有的話幫我補上」，接著「1. 先改 game-fix 機制　2. 再用 game-fix 把違規的逾時改掉」。
- 上方 `待裁示` 標為已裁示。方向＝逾時改成「復原後重試」，不得 `STATUS_EXIT` 跳過。先前使用者說的「逾時拿掉、要讓他跑完」（單純拿掉）已被此裁示取代。
- 本次拆成兩步：①game-fix 加硬性規則 10（`skills/game-fix/SKILL.md`）；②套用到 PokeCard。

## 2026-11-12 實作記錄（game-fix 規則 10 第一個案例）
- 快照：`D:\GameKnownGood\PokeCard\2026-11-12_1118`（`-Force -Reason`；含 P1＋AccountNameByX 改動，這些尚未整輪驗證）。
- 規則 10 稽核（`grep -n timeout PokeCard.py`）：
  - **違規、本次已改**：`handle_daily_get`、`handle_daily_reward`、`handle_mail_receive` 三處逾時分支（原本設 `STATUS_EXIT` ＋ `secondary_timeout=True`）。
  - **違規但只記錄、未動**：`WheelToTarget` 3 分鐘到了 `return False`；`find_games` timeout；`WaitWindows`。需使用者另行裁示。
  - 不屬逾時：`PersonalEnterLimit` 找不到 CRD → `STATUS_EXIT`（條件不同，未動）。
- 改法（PokeCard.py 約 1396–1450，三處同構）：逾時時印 `<帳號> <步驟> timeout -> recover and retry`，保留 `CapturePic(...DGStuck/DRStuck/MRStuck)`，然後 `status=STATUS_HOME`、`home_since = now - HOME_TIMEOUT - 1`（讓 `handle_home` 立即判定逾時）、`status_time=now`、return。移除 `STATUS_EXIT` 與 `secondary_timeout=True`。**沒有新增函式或 fallback**，走 `handle_home` → `BackTitle(force=True)` 既有階梯：第一次關窗重開（`ExitAPP(strict=True)`），再不行 `RebootRemote`，回到 ENTER 後整條重做該帳號流程。
- 副作用（預期、尚未觀察）：這三條路徑不再設 `secondary_timeout`，所以 `RunSelfPVP` 只有在整條鏈真的做完才寫 `daily_reward` 標記。`secondary_timeout` 在 `:1467`、`:1562`、`:1569` 的其他引用沒動。
- 離線驗證（非 live）：Jython `compile()` OK；以 stub 模擬三個 handler——逾時時狀態變 `home`、`secondary_timeout=False`、`home_since` 已過期、`status_time` 重設；未逾時行為不變。
- 6A dup-check：`handle_daily_get`／`handle_daily_reward`／`handle_mail_receive` 內有 8 行 ×3 的重複（`common.write_log(account_name + " daily_get")` 起，`:1397–1407`、`:1422–1432`、`:1439–1449`）。使用者要求最小幅度，**只報告不抽取**，候選抽取：三個 handler 的「逾時復原」區塊。
- **尚未 live 驗證，不寫已修復。** 目前 10:44 起的一輪仍在跑，載入的是舊程式碼，新碼下次啟動才生效。確認方式＝實跑中看到 `... timeout -> recover and retry` → `home timeout -> recover` → `BackTitle recover: close window` → 重新 ENTER → 最後該步驟成功完成並寫出 `daily_reward` 標記。
- 風險（待使用者知情）：重試期間 `RemoteRun_lock.txt` 一直被持有，會擋住 Nikke／GF2；階梯本身若持續失敗，重開機次數沒有上限（先前 reboot_count>3 不再導向 EXIT）。沒有證據顯示會發生，但卡死時鎖會被佔到有人處理為止。
- 不能說：宣傳包裹為什麼會讓步驟卡住（本改動不處理包裹，只讓逾時後重開重做）；重開重做之後包裹是否會再出現、是否會再逾時；`BackTitle` 階梯在真實逾時下實際表現。

## 2026-11-12 16:4x 追加：規則 10 重試分支第一次在 live 被觸發（account2 又停在「橫向滑動來開封」）
### 事實（`PokeCard_2026-11-12_Log.txt`；截圖 `Detail\164255_account2MRStuck.png`）
- 14:33 起這一輪（`RunSelfPVP START win_target=5`）載入的是新碼；account2 自 16:07:40 起進 `mail_receive`，之後每 ~23 秒一次 `account2 mail_receive`。
- 16:42:55 `account2 mail_receive timeout -> recover and retry`（新碼的印字）→ 16:42:57 `home timeout -> recover` → 16:43:00 `ExitAPP closeMUMU` → 16:43:03 `BackTitle recover: close window` → 16:43:32 `EnterGame launching account2`（正在重開，16:46 仍 `EnterGame OPEN 160s`）。
- 逾時當下截圖：右視窗 account2 全螢幕是 PROMO-A 宣傳包裹「橫向滑動來開封」；左視窗 account1 禮物盒顯示「沒有可領取的道具」（account1 信已領完）。
- 使用者 16:4x 目測同一畫面，並問「處理不掉的話重開 account2 是否比較快」＝正是這個復原階梯。
### 不能說
- 不能說重開後包裹不會再出現（信箱裡那份禮物還在，11-11 的包裹也是逾時前後才出現，原因未知）；不能說重試最後能領完；不能說「已修復」——目前只看到「逾時改走重試」這一段 live 觸發，沒有看到領信完成。
- 不能說 16:07:40→16:42:55 的 35 分鐘與 `SECONDARY_TIMEOUT=14*60` 的關係（此處沒查）。
### 待裁示
- 無新增。要看的確認事件＝重開後 account2 再進 `mail_receive` 並走到 `MRDone`／標記寫入；若再卡在包裹，才需要另議（例如腳本如何橫向滑開），此時仍不新增動作。

## 2026-11-12 /game-log-review 核對：14:33→17:01 這輪 mail_receive 全過程（含更正）
### 更正
- 上一節「account2 自 16:07:40 起進 mail_receive、之後每 ~23 秒」只對第一次進入成立；實際分兩段：第一段 16:07:13(account1)／16:07:40(account2) → 逾時 16:20:51／16:21:24；第二段 account2 自 16:28:50 重進 → 16:42:55 逾時（約 14 分），與 `SECONDARY_TIMEOUT=14*60` 對得上。
### 事實（`PokeCard_2026-11-12_Log.txt`；截圖 `Detail\` 的 162051／162124／163557／164255／165430）
1. 第一段兩個帳號都逾時：16:20:51 account1、16:21:24 account2 各印 `mail_receive timeout -> recover and retry`，之後 `home timeout -> recover`、`ExitAPP closeMUMU`、`BackTitle recover: close window`、16:21:53 `EnterGame launching account1`。
2. 16:20:51 截圖：account1（左）停在 PROMO-B 宣傳包裹「橫向滑動來開封」；account2（右）在首頁。16:21:24 截圖：account1 視窗已被關、account2 仍在首頁（這張看不到包裹）。
3. 第二段：account1 重做後 16:35:57 `MRDone`（截圖 163557 禮物盒「沒有可領取的道具」）→ 16:36:20 `exit`；同張截圖 account2（右）停在 PROMO-A 包裹。
4. 16:42:55 account2 第二次逾時（截圖 164255，同一種 PROMO-A 包裹）→ 復原 → 16:43:32 `EnterGame launching account2` → friend_click → daily_get（16:54:03）→ daily_reward（16:54:15）→ mail_receive → 16:54:30 `MRDone`（截圖 165430 兩個帳號禮物盒都「沒有可領取的道具」）→ 16:54:32 `RunSelfPVP COMPLETE`，`Detail\PokeCard_daily_reward_2026-11-12_Log.txt` 建立（mtime 16:54:32）。
5. 這輪規則 10 的重試分支共被觸發 3 次（account1 一次、account2 兩次），每次都走完 recover 階梯並回到流程；最後兩個帳號都領完、標記寫入。

### 不能說
- 不能說「已修復」：包裹本身沒被處理，這輪它在 account1（PROMO-B）、account2（PROMO-A）共出現至少 3 次，每次都靠逾時重開才過。
- 不能說 account2 第一次逾時（16:21:24）是包裹造成——唯一那張截圖是首頁，account2 當時 14 分鐘都印 `unknown stage` 的原因未查。
- 不能說重開後包裹不會再出現、也不能說逾時 14 分鐘是合適的等待長度。
- 這輪沒有量到鎖佔用總長之外的副作用（鎖 14:33:21 起到 17:01:38，含兩次 mail 復原共約 35 分鐘空等）。

### 待裁示
- 重試分支本身：live 已觀察到可走完，維持現狀。
- 每次包裹都要乾等 14 分鐘才重開（本輪累計約 35 分鐘）——是否要另外處理「卡在包裹畫面」的偵測（例如縮短此畫面的等待、或腳本橫向滑開）？這是新增動作，須使用者裁示，本次只記錄。

### 裁示結果（2026-11-12，/game-log-review 結束後詢問）
- 使用者選「縮短包裹畫面的等待」：看到「橫向滑動來開封」畫面就提早走既有的逾時復原（recover-and-retry），不必等滿 `SECONDARY_TIMEOUT` 14 分鐘。方向＝fix；`待裁示` 已裁示。
- 約束（寫給 /game-fix）：①仍是「重試」不是「跳過」（規則 10）；②縮短的是這個畫面的等待，不新增橫向滑動動作／新函式／fallback（使用者 10-15「只加截圖不新增動作」與最小幅度原則）；③需要先確認包裹畫面的辨識圖不會誤判（首頁／禮物盒不得命中），這輪 account2 16:21:24 首頁那次不能被誤算成包裹；④動手前過 sikulix-maintain-checklist、做 known-good 快照。本次只記錄，尚未動程式碼。


## 2026-11-15 追加：兩個帳號同時卡在包裹畫面，rule-10 重試救回，但「縮短等待」仍未實作
### 事實
- 11-15 主 log：account2 `mail_receive timeout -> recover and retry` 17:18:56、account1 17:22:58；兩者都帶 `unknown stage` 反覆出現。逾時值＝`SECONDARY_TIMEOUT = 14*60`（`PokeCard.py:124`），status 起點未直接看到，約 14 分鐘是由此推得。
- 截圖：`171856_account2MRStuck.png`（兩個帳號都停在 B3 包裹「橫向滑動來開封」畫面）、`172258_account1MRStuck.png`（account1 仍在包裹畫面；account2 白屏重載中）。
- 之後 `home timeout -> recover`（17:19:27／17:23:22）→ `ExitAPP closeMUMU` → `BackTitle recover: close window` → `EnterGame`（見 [todo-entergame-account2-first-launch-no-window-12min.md](todo-entergame-account2-first-launch-no-window-12min.md) 同日節）→ 重新走流程。
- 重啟後第二輪：account2 `mail_receive` 17:49:59、`175003_account2MRDone.png`；account1 `175036_account1MRDone.png`。兩張截圖都是禮物盒「沒有可領取的道具」。marker `PokeCard_daily_reward_2026-11-15_Log.txt` 17:50:38 建立。
- 這是該症狀第 3 個有 live 發生的日期（11-11、11-12 ×3、11-15 ×2）。11-12 裁示「縮短包裹畫面的等待」：`PokeCard.py` 內沒有任何包裹畫面偵測，`SECONDARY_TIMEOUT` 仍是 14 分鐘，**尚未實作**，所以兩個帳號各等滿約 14 分鐘才進重試。

### 不能說
- 不能說已修復：本次是既有 rule-10 重試把它救回來的，不是新機制。
- 不能說包裹畫面為什麼出現（沒有證據）；也不能說兩個帳號同時發生有因果（可能是同一份禮物箱內容，未驗證）。
- 不能說「縮短等待」會讓兩個帳號省多少時間：包裹畫面的辨識圖還沒做，還沒測它會不會誤命中首頁／禮物盒。

### 待裁示
- 11-12 已裁示方向（縮短包裹畫面的等待）；這次只是再次證明它值得做。待辦＝用 `/game-fix` 實作（約束同上一節）。無新的裁示項。


## 2026-11-15 /game-fix --all：實作「縮短包裹畫面的等待」（11-12 裁示）
### 事實
- 還原點：`D:\GameKnownGood\PokeCard\2026-11-15_2257\`（234 檔，`KNOWN-GOOD.txt`）。
- 改動（`PokeCard.py` `handle_mail_receive`，約 :1454-1474）：新增常數 `PACK_STUCK_SEC = 3 * 60`；每個 tick 用新樣板 `mail_pack_swipe_text.png`（186×36，由 `items/evidence/mail_pack_swipe_text_20261109.png` 複製）`similar(0.85)`、零等待偵測「橫向滑動來開封」。連續偵測到超過 3 分鐘（`pack_since` 記起點，畫面消失或換 status 即歸零），或原本的 `SECONDARY_TIMEOUT` 到，就走**同一個**復原出口：寫 log `mail_receive pack screen -> recover and retry`、`MRStuck` 截圖、`status=STATUS_HOME` 並把 `home_since` 設成已逾時 → 既有 `home timeout -> recover` → `BackTitle(force)` → 關窗 → `EnterGame` → 重做。沒有新增滑動動作、新函式或 fallback；仍是重試不是跳過（規則 10）。
- 離線比對（scratchpad 自寫 C# normalized-correlation，機器沒有 Python/OpenCV；已封存 `template-match\`）：403 張截圖、0 張讀取失敗；13 張正樣本 0.946–0.981，最高負樣本 0.608。`similar(0.85)` 落在間隙內。
- live（11-15 23:22–23:33，單跑，借 `#TMP` 驅動直接進 `handle_mail_receive`，已拆除）：兩帳號都走 `unknown stage` 一次 → `mail_receive`（禮物盒「沒有可領取的道具」，`MRDone` 截圖）→ `ExitAPP closeMUMU` → `All account idle, stop loop`；無 `pack screen` 分支、無 Exception、鎖由腳本自己釋放（23:33:28）。
- 6A 重複檢查（只報告，使用者「最小幅度」）：`handle_mail_receive` 唯一重複是 `DGStuck` 風格的「逾時→復原重試」5 行區塊，在 `handle_daily_get`（1418-1423）、`handle_daily_reward`（1443-1448）、`handle_mail_receive`（1466-1471）共 3 份，屬 11-12 規則 10 改動留下的既有樣式。**候選抽取**：同結構 ≥2 次、差異只在 status 名稱／log 字串，建議簽名 `_recover_and_retry(acc, account_name, reason)`；由使用者裁示，本輪不改。

### 不能說
- **未 live 驗證包裹畫面命中路徑**：包裹畫面無法在需要時產生（信箱當下沒有包裹），本次 live 只證明新碼在正常路徑「不誤判、不報錯」。不能說已修復。
- 不能說 3 分鐘門檻合適：沒有量到包裹畫面真正需要多久才算「確定卡住」；使用者可再調 `PACK_STUCK_SEC`。
- 偏離：本輪 (a) 與 (b) 共用同一次 live 單跑，不是每項各跑一次。

### rule-10 重試升級路徑與鎖佔用（規則 10 ③ 要求）
- 升級路徑：包裹畫面 3 分鐘 → `STATUS_HOME`（home_since 已逾時）→ `BackTitle(force)` → 關窗 → `EnterGame` → 該帳號從頭重做；`EnterGame` 自己有 `WaitWindows` 逾時後 `retry missing`，再失敗才進入既有的重開機升級（該升級仍是「等使用者」，見 [todo-entergame-account2-first-launch-no-window-12min.md](todo-entergame-account2-first-launch-no-window-12min.md)）。
- 鎖：整段重試期間腳本一直持有 `RemoteRun_lock.txt`，**排在後面的 GF2／Nikke／Ankulua 都被擋住**；重開機那一層沒有上限。11-15 實例（舊碼）：account2 逾時 17:18:56 → 復原後 `MRDone` 17:49:59，約 31 分鐘；新碼把「發現卡住」從 14 分鐘縮到約 3 分鐘，預期每個帳號少空等約 11 分鐘，但復原本身的長度不變。

### 待裁示
- 11-12 已裁示（縮短包裹畫面的等待），本次已實作；`待裁示` 已結案。新增一項：6A 的「候選抽取」要不要做。

### 裁示結果（2026-11-16，`/game-fix --all pokecard` 階段 B）
- 題目：6A「候選抽取」——領信幾個處理「滑不開的促銷包裝」的重複片段，要不要抽成共用函式。
- 使用者選「**做，抽成共用函式**」。`待裁示`（11-12 結案後新增的那一項）標為已裁示；授權修改 PokeCard.py（規則 6）。抽取後必須重跑 mail_receive 到實跑成功（步驟 4～6），目前 `RemoteRun_lock.txt` 由 Nikke 持有，排在最後。

### 實作記錄（2026-11-16，`/game-fix --all pokecard`，6A 抽取）
- 改動（`PokeCard.py`，規則 6 已獲裁示授權）：新增共用函式 `RecoverAndRetry(account_name, acc, tag)`（:1428），取代三個 secondary handler 內逐字重複的逾時復原區塊（截圖 `_<帳號><tag>Stuck`、`status=STATUS_HOME`、`home_since` 設成已逾時、更新 `status_time`）：
  - `handle_daily_get`（:1439，tag `DG`）、`handle_daily_reward`（:1459，tag `DR`）、`handle_mail_receive`（:1477，tag `MR`）。
  - 各 handler 保留自己的 `write_log("... recover and retry")` 行，呼叫後 `return`；行為（逾時→復原→整條重做，不跳過）與抽取前一致。
- 還原點：`D:\GameKnownGood\PokeCard-preedit\2026-11-16_crdgone-rename-6a\`（改前，非 known-good）。
- 驗證：Jython 編譯通過；離線測 `RecoverAndRetry`：`status` 變 `home`、`home_since` 早於 `HOME_TIMEOUT` 之前、`status_time` 更新，截圖標籤 `account1DGStuck`／`account2MRStuck`／`account2DRStuck` 正確。dup-check 對這三個函式已無新增重複。
- **未 live 驗證**：要等 live 看到正常的每日四項鏈（friend_click → daily_get → daily_reward → mail_receive）仍能跑完，以及逾時復原路徑實際被觸發一次，才能算確認；目前鎖由 Nikke 持有（Ankulua、GF2 排隊），不自行單跑。本項不寫「已修復」。
- 殘留 `#DBG`（`mrdbg`／`bedbg`／`pwdbg`）不是本項的測試碼，屬其他 open item，保留：`todo-selfpvp-mailreceive-timeout-home-screen-20261108`、`todo-runpool-limit-battle-end-stall-after-energy-out-20261106`、`done-selfpvp-password-typed-wrong-20261114`。

## 2026-11-17 /game-log-review：`PACK_STUCK_SEC`＋`RecoverAndRetry` 第一次 live 命中
### 事實
- 11-17 run（`PokeCard start.` 15:00:57 → `GREEN LIGHT complete run` 17:26:07，約 145 分）。mail_receive 兩帳號同時停在包裹畫面：`17:07:48 account1 mail_receive pack screen -> recover and retry`、`17:07:50 account2 …` 同款字樣（出處 `PokeCard.py` handle_mail_receive :1469-1476，由 `PACK_STUCK_SEC = 3*60`（:126）觸發）。
- 接著 `17:07:57`、`17:08:03` 兩次 `BackTitle recover: close window`，之後重進遊戲、整條鏈（friend_click → daily_get → daily_reward → mail_receive）重做，17:23:09 重做完成；從包裹畫面卡住到重做完約 18 分鐘。
- 截圖（`Detail\`）：`170748_account1MRStuck.png`、`170750_account2MRStuck.png`（`RecoverAndRetry` 的 `_<帳號>MRStuck` 標籤），兩窗口都停在「橫向滑動來開封」（B3 包裹），畫面證據與 11-11／11-12 相同。
- 這是 11-16 6A 抽出的 `RecoverAndRetry`（:1428）第一次 live 命中，也是 `PACK_STUCK_SEC` 3 分鐘門檻第一次實際觸發（先前 11-12 是舊的 15 分鐘逾時分支）。run 沒有 Exception／RebootRemote／EnterGame fail。
### 不能說
- 不能說「已修復」：包裹本身仍沒被處理（沒有橫向滑開），只是 3 分鐘就走復原重做；重做後這輪 mail_receive 是否真的領到信，log 上只看到鏈走完，沒有逐封信的領取確認。
- 不能說這 18 分鐘是最優：重做時 friend_click（約 33 分鐘的固定塊）有沒有被整條重跑、有沒有跳過已完成的步驟，這輪沒有逐步核對。
- 不能說兩帳號同時卡包裹是巧合還是同一原因（兩窗口開信後都進到同款包裹）。
### 待裁示
- 無新增（沿用 11-12「包裹畫面是否縮短等待／橫向滑開」的裁示；「縮短包裹畫面等待」已由使用者在 11-12 選定並實作為 `PACK_STUCK_SEC`）。要再省時間的方向（重做時跳過已完成步驟）屬 [長期 item](todo-longterm-total-runtime-reduction.md) 的下一輪候選，不在此動手。

## 2026-11-18 /game-log-review：包裹畫面連續第二天命中 `PACK_STUCK_SEC`（兩帳號各一次）
### 事實
- 11-18 run（`PokeCard start.` 14:43:36 → `GREEN LIGHT complete run` 17:18:18，約 155 分，1 start／1 end）。mail_receive 兩帳號先後停在包裹畫面：`16:51:44 account1 mail_receive pack screen -> recover and retry`、`17:00:44 account2 …` 同款字樣（`PokeCard.py` handle_mail_receive，`PACK_STUCK_SEC = 3*60`）。
- 這次兩帳號**不是同時**：account1 先（16:51:44），account2 約 9 分鐘後（17:00:44），各自走一次 `RecoverAndRetry` → `home timeout -> recover` → `ExitAPP closeMUMU` → 重進遊戲：account1 16:52:03 `home timeout`；account2 17:01:13 `home timeout -> recover`、17:01:18–17:01:21 `ExitAPP`／`BackTitle recover: close window`、17:02:22 `EnterGame launching account2`、17:04:56 `EnterGame OPEN 155s`，17:04:59 log 出現 `account1 WIN TARGET REACHED 5/5` → `account1 enter`（之後 account1 做了什麼沒有逐行核對）。從第一次命中 16:51:44 到 17:04:59 約 13 分。
- 畫面（`Detail\`，已開）：`165144_account1MRStuck.png`＝account1 在「橫向滑動來開封」PROMO-C 包裹畫面；`170044_account2MRStuck.png`＝account2 同一畫面，此時 account1 已在標題畫面；`165241_P(1785172034659.png`（Failed 截圖）＝account2 顯示「獲得道具」對話框（OK），account1 視窗已關。
- 與 11-17 比較（只並列事實）：11-17 兩帳號同時（17:07:48／17:07:50）、重做完約 18 分；11-18 兩帳號各 1 次、合計約 13 分（16:51:44→17:04:59，account2 的 17:00:44 之後也在這段）。**連續 2 個排程日出現**（11-17、11-18）。
- 復原過程中兩次 `pic_click wait Failed: P(1785172034659.png) S:0.7 T:67,0`（16:52:41、17:01:50）：這是 `BackTitle` 的 MuMu商店分頁 ✕ 圖（見 [todo-mumu-store-tab-close-click-no-effect-endless-closemumuadv-3h.md](todo-mumu-store-tab-close-click-no-effect-endless-closemumuadv-3h.md)），在關窗重開的過程中被探測找不到；沒有證據顯示它與包裹畫面有因果。
- 兩次復原之後 mail_receive 是否真的領到信：log 只看到整條鏈重做，沒有逐封信的領取確認（同 11-17）。
### 不能說
- 不能說「已修復」：包裹本身仍沒有被處理（沒有橫向滑開），只是 3 分鐘門檻後走復原重做；連續 2 天命中，代表這個畫面在當前信箱內容下是常態，不是偶發。
- 不能說兩帳號卡的是同一個包裹、或同一封信：11-17／11-18 都是 PROMO-C 畫面，但沒有逐封比對。
- 不能說 3 分鐘門檻合適或不合適：本次 account1 從 `pack screen` 到 `home timeout` 約 19 秒，沒有量到畫面實際需要多久才算確定卡住。
- 不能說 16:58–16:59 的 `BackTitle close GooglePlay tab`（3 次）與包裹畫面有關：另列於 [todo-mumu-store-window-covers-account2-startup-reboot.md](todo-mumu-store-window-covers-account2-startup-reboot.md)，同一時間窗內的獨立觀察，不合併（方法論 5）。
### 待裁示（候選；屬行為變更，需先過 `sikulix-maintain-checklist.md`，不在此動手）
- (a) 維持現狀：每次 3 分鐘門檻→復原重做（已有；成本每天約 13–18 分）。
- (b) 讓包裹畫面真的被處理（橫向滑開）：先前 11-12 的方向是「縮短等待」而不是「滑開」，這次是連續第 2 天；若要改，需先證明滑動手勢在這個畫面真的有效（本 item 既有節點稱這個畫面「滑不開」，這次沒有重新驗證滑動）。
- (c) 重做時跳過已完成步驟（11-17 節記為「整條重做」，這次沒有逐步核對哪些步驟被重跑），屬 [長期 item](todo-longterm-total-runtime-reduction.md) 的下一輪候選；先量重做每一段耗時才決定。
### 11-18 §4 檢查清單核對（`sikulix-maintain-checklist.md`，候選 (b)(c)）
- 群組 9：候選 (c)「重做時跳過已完成步驟」屬有界重試設計，必須維持「確認成功才推進」，不能因為有 marker 就假設完成；需先逐步核對重做時哪些步驟其實已完成（本輪沒有逐步核對）。群組 3：不涉及延長 timeout。未動手，等裁示。

## 裁示結果（2026-11-18，`/game-log-review` 結尾詢問）
- 題目：包裹畫面連續兩天卡住、每次重做約 13～18 分，要怎麼處理。
- 使用者原話：「參考 /game-fix 之後再一次給我方案」。
- 據此（只記錄，未動手）：**這不是選定修法**，是要我照 `/game-fix` 的流程（步驟 0 檢查清單與快照、步驟 1 讀函式與呼叫鏈並列出 timeout 出口、步驟 2 蒐集事實）整理出具體方案後再給使用者選。方案草稿見下，使用者尚未選定，`待裁示` 維持未裁示。
### 方案草稿（依 game-fix 流程整理，未動手）
- 已有證據：`165144_account1MRStuck`、`170044_account2MRStuck`、`165241_P(1785172034659` 三張截圖與 11-17 的同型截圖；不需要再為了「看畫面」加 `#DBG`。
- 步驟 1 要查清：`mail_receive` 與 `RecoverAndRetry`（`PokeCard.py:1428`）重做時從哪一步開始；包裹畫面「橫向滑動來開封」的樣板圖與滑動動作在哪個函式；這條呼叫鏈內所有 timeout 出口（規則 10）。
- 候選方案：(b) 偵測到包裹畫面直接做開封動作（需先確認滑動動作安全、可重現）；(c) 重做時跳過已完成步驟（先逐步核對哪些真的做完，群組 9 要求仍須「確認成功才推進」）。
- 限制：單跑需要遊戲裡真的有未開封的包裹，不是隨時可重現；單跑拿不到時只能等自然事件，驗證計入晉升追蹤式的連續觀察。

## 裁示結果（2026-11-19，`/game-fix --all` 階段 B）
- 題目：包裹畫面連續 2 天卡住、每次重做約 13～18 分，要怎麼處理（選項：先查不改／直接滑開／重做跳步驟／維持現狀）。
- 使用者選擇：「做『直接滑開包裹』」。`待裁示` 標為已裁示（候選 (b)）。
- 據此決定：走 `/game-fix` 流程，新建 `MailReceive` 相關的 `XxxNew` 新函式（規則 6，不改舊函式），偵測到包裹畫面就做橫向滑動；步驟 1 先讀 `mail_receive`／`RecoverAndRetry`（`PokeCard.py:1428`）、包裹畫面樣板圖與滑動動作，並列出呼叫鏈 timeout 出口（規則 10）；滑動是否有效目前沒有證據（本 item 既有節點稱「滑不開」），必須實測確認。
- 限制：單跑需要遊戲裡真的有未開封包裹；單跑拿不到就只能等排程日自然事件，不得說已修復（規則 7）。

## game-fix 處理（2026-11-19，`/game-fix --all`，依 11-19 裁示「做『直接滑開包裹』」）
### 事實
- 步驟 0：known-good 快照 `D:\GameKnownGood\PokeCard\2026-11-19_0859`（今天改 `PokeCard.py` 前已做）。本項目目前**沒有改 `PokeCard.py`**，只在測試副本動手。
- 步驟 1 timeout 出口（`PokeCard.py`，mail_receive 呼叫鏈）：`handle_mail_receive` :1510-1512（`pack_stuck` 或 `SECONDARY_TIMEOUT` → `RecoverAndRetry`，是「復原後重做」，符合規則 10）；`mail_receive` 內 `run_flow(FLOW, lambda: BackTitle(acc))` 走 BackTitle 15 分鐘升級（既有）；沒有跳過／`STATUS_EXIT` 式的 timeout 出口（:1516 的 `STATUS_EXIT` 是 `mail_receive` 回傳 True 的正常完成）。
- 新函式 `MailPackSwipeNew`（測試副本 `Sikulix-new\PokeCardPackTest.sikuli\PokeCardPackTest.py`，主流程 `handle_mail_receive` 開頭呼叫、最多試 4 次）：偵測 `mail_pack_swipe_text.png`(0.85) → `dragDrop` 於 `match.y+320`（包裹金色封口位置，來源 `165144_account1MRStuck.png` 量測）、x 由視窗左 +68 到 +450；每次記 `#DBG` 截圖 `PKPre/PKPost0..3`；偶數次失敗改分段 `mouseDown/mouseMove/mouseUp` 備援。語法檢查（Blender Python `ast.parse`）通過。
- 單跑（`runsikulix.cmd -r ..\PokeCardPackTest.sikuli`，只跑 `STATUS_MAIL_RECEIVE`）：account1（09:15–09:20）與 account2（09:21–09:26）**兩個帳號的信箱今天都沒有促銷包裹**，`MailPackSwipeNew` 一次都沒觸發，`mail_receive` 正常結束、`ExitAPP` 完成、`CloseRemote`、`RemoteRun_lock.txt` 釋放，沒有留下 java 行程（09:18 起中間有 Ankulua 排程接手鎖，已等它結束才跑 account2）。`Detail` 內沒有 `PK*` 截圖。
### 不能說
- 不能說滑動有效或無效：從未在真的包裹畫面執行過。`dragDrop` 能否被 CRD→MuMu 當成滑動、`y+320`／x 範圍是否正確、開封後出現什麼畫面，全部沒有證據。
- 不能說「今天沒有包裹」代表之後不會出現：11-09 單跑沒有、11-17／11-18 兩天都有，來源不明（可能是定期贈禮或某活動），沒有證據。
### 狀態與待裁示
- 狀態：**未 live 驗證；條件客觀上做不到（遊戲裡沒有未開封包裹）**。依 `/game-fix --all` 限制不停下來、不宣稱已修復，也**不接進 `PokeCard.py` 主流程**（規則 6：`XxxNew` 要實跑成功後才接入）。
- 測試副本 `PokeCardPackTest.sikuli` **暫時保留**（還要等有包裹那天再跑），尚未封存；等驗證完成再依規則 8 封存到 OldData。
- 待裁示（收尾集中問）：沒有包裹可驗證前，要不要先把 `MailPackSwipeNew`（最多試 2 次、失敗仍走既有 3 分鐘復原、保留 `#DBG` 截圖）直接放進正式腳本，讓下一次自然出現包裹時就能取得證據；或維持只在測試副本，等有包裹時我再手動單跑。

### 裁示結果（2026-11-19 收尾，`/game-fix --all` 結尾詢問）
- 問題：沒有包裹可驗證前，`MailPackSwipeNew` 要不要先放進正式腳本。使用者選「**先放進正式腳本（建議）**」→ 決定：接入，`待裁示` 標為已裁示。
- 已做：`PokeCard.py` 新增 `PACK_SWIPE_MAX = 2` 與 `MailPackSwipeNew`；`handle_mail_receive` 偵測到包裹先試滑開（第 2 次起失敗再試分段拖曳），試滿仍在包裹畫面才走既有 `PACK_STUCK_SEC`（3 分鐘）→`RecoverAndRetry`（規則 10：仍是復原重試，不跳過）；包裹消失、或進復原時 `pack_tries` 歸零。保留 `#DBG`（`PKPre`／`PKPost`／`PKStep`）取樣。已登記 STATE.md 晉升追蹤表（0）。
- 升級仍失敗時的代價（規則 10 ③）：沒變——最壞情況＝2 次滑開（各約 10 秒內）＋既有 3 分鐘包裹判定＋`RecoverAndRetry`→home 階梯；`RemoteRun_lock.txt` 由本輪 PokeCard 持有，期間擋其他腳本，與接入前相同量級。
- 不能說：滑動有效（兩帳號今天信箱都沒有包裹，滑動從未實際執行）；拖曳起訖座標（pack 螢幕 y＝match.y+320、x＝視窗 x+68→+450）在真實包裹上是否正確。下一次自然出現包裹時看 log `MailPackSwipeNew try … still=False` 與 `Detail\*PKPre*／PKPost*` 截圖。
- 保留：`Sikulix-new\PokeCardPackTest.sikuli`（測試副本，待有包裹日手動單跑；驗證後依規則 8 封存到 OldData）。

## 2026-11-20 `/game-log-review pokecard`：`MailPackSwipeNew` 首次 live 樣本（log 檔 `PokeCard_2026-11-19_Log.txt`，11-19 15:43–16:21）
### 事實
- account2（15:43:34 `PKPre1`／15:43:49 `PKPost1`）：`MailPackSwipeNew try 1` 一次就 `still=0`，`PKPre1` 為禮物盒清單載入中、`PKPost1` 為「獲得道具」對話框（PROMO-C 包 ×3＋另一包 ×1）→ 後續正常領完。
- account1（15:45:08 `PKPre1`、15:45:23 `PKPost1`；之後 `PKPre2`／`PKStep2` 到 15:46:23）：`try 1`、`try 2`、分段拖曳（stepwise）三次後 `still=1`。`PKPre1` 為包裹畫面（「橫向滑動來開封」，封口線在畫面中央）；`PKPost1` 同一畫面，封口線已被拖到右側、光暈在右緣，但「橫向滑動來開封」文字仍在、包裹未拆開（已開 `PKPre1`／`PKPost1` 兩張截圖確認）。
- 之後路徑：BackTitle／unknown stage → `ExitAPP`（15:51）→ 兩帳號重開；account1 `mail_receive` 到 16:21:54 才完成，這一段約 36 分。同段內 `wait-Failed 1794220000003.png`（BackTitle 關 MuMu 商店分頁樣板）15:51:07、15:54:49 各一次；15:51:07 截圖顯示左側 MuMu 視窗不在桌面上（只剩右側視窗在顯示開包卡面），沒有商店分頁可關（另見 [mumu-store](todo-mumu-store-window-covers-account2-startup-reboot.md)，這筆不算新症狀、不併入本 item）。
- 同一時段兩帳號走同一支函式，結果不同：一個 1 次成功、一個 3 種拖法都沒拆開。
### 不能說
- 不能說 account1 失敗的原因：只有 `PKPost1` 一張「封口線被拖到右側但沒拆開」的畫面，沒有 account2 成功當下「封口線」位置與 account1 的對照量測；拖曳終點（x＋450）、拖曳速度、起點 y（`match.y+320`）、兩帳號視窗位置差異都未驗證。
- 不能說 `MailPackSwipeNew` 有效：n=2（1 成功／1 失敗），而且兩帳號畫面狀態不同（account2 進場時是 loading 轉圈中的禮物盒、account1 是已進入包裹畫面）。
- 不能說「36 分損耗」都是滑開失敗造成：期間包含 ExitAPP→兩帳號重開→EnterGame 的固定成本，沒有拆開量測。
- 兩窗口哪一個是 account1／account2：截圖本身沒標註，這裡的帳號歸屬依 log 檔名 `account1PK*`／`account2PK*` 標籤。
### 待裁示
- 這是 [目標：兩個帳號的每日任務都收完] 的 `mail_receive`：滑開成功率 1/2，要怎麼處理：(a) 再等幾次自然樣本、保留 `#DBG` 取樣不改；(b) 以 `PKPre1`／`PKPost1` 兩張為依據離線量封口線位置，再決定是否調拖曳終點（`/game-fix`，要先過 `sikulix-maintain-checklist.md`，不先放寬等待）。
- 保留 `PKPre`／`PKPost`／`PKStep` 的 `#DBG`（到有穩定成功樣本為止）；`STATE.md` 晉升追蹤計數仍 0（失敗一次歸零；只算有包裹日且成功的輪）。

### 裁示結果（2026-11-20，`/game-log-review pokecard` 結尾詢問）
- 問題：滑開首批樣本 1 成功／1 失敗，要怎麼處理。使用者選「**再等幾次樣本（建議）**」→ 決定：defer，不改程式碼；保留 `PKPre`／`PKPost`／`PKStep` `#DBG`；下次有包裹日再看成功率。`待裁示` 標為已裁示。

## 2026-11-20 第二批 live 樣本（`/game-log-review pokecard` 第二輪，11-20 遊戲日 Run D，log 檔 `PokeCard_2026-11-20_Log.txt`）
### 事實
- 目標對應：[兩個帳號的每日任務都收完] 的 `mail_receive`。這天仍有「特典卡牌包」包裹（PROMO-C），兩帳號都走到 `MailPackSwipeNew`。
- account2（18:19:46）：try 1 `match=(1283,284)`、`drag y=604 x 1182->1564`，18:20:02 `dragDrop -> pack text still=0`＝一次成功。截圖 `181946_account2PKPre1`、`181950／181952／181956／182001_account2PKPost1`。
- account1（18:21:59 起）：try 1 `match=(605,284)`、`drag x 503->885`，18:22:15 `still=1`；try 2 同座標，18:22:59 `still=1`；18:23:10 `stepwise` 仍 `still=1`（`PACK_SWIPE_MAX = 2` 用完）。截圖 `182159_account1PKPre1`、`182214_account1PKPost1`、`182244_account1PKPre2`、`182247_account1PKPost2`、`182309_account1PKStep2`。
- 看過 `182159`／`182214`：account1 的包裹滑動後仍是封口畫面（提示「橫向滑動來開封」），封口光暈從 x≈620 移到 x≈800；沒有開封動畫。
- 之後該帳號 `mail_receive` 逾時 → recover and retry → `ExitAPP`／重啟（`EnterGame OPEN` 161 秒、175 秒）；重新進遊戲後 `mail_receive` 約 12 秒走完，沒有包裹字樣。
- 累計樣本（兩天各一次）：11-19 account1 失敗／account2 成功；11-20 account1 失敗／account2 成功。n=4（每帳號 2 次）。
### 不能說
- 不能說「是 account1 這個帳號／視窗的問題」：n=2，且沒比較兩視窗位置、進入 mail 的時間點、包裹出現的時機；只是兩天結果同向。
- 不能說拖曳終點不夠或封口線位置不對：目前只看到「滑完仍封口、光暈有移動」，沒量過封口線座標，也沒對照 account2 成功那次的 Pre／Post 光暈位置。
- 不能說失敗與 DRv2（account1 18:17 `final_ok=False` 後重跑）有關：只是同一時段先後發生，沒有證據連結。
### 待裁示
- 這是 [目標：兩個帳號的每日任務都收完] 的 `mail_receive`：滑開成功率累計 2/4，且兩天失敗都落在 account1。候選：(a) 再等樣本、保留 `#DBG` 不改（11-20 上一輪裁示的延續）；(b) 離線量 account1 `PKPre1`／`PKPost1` 與 account2 成功那組的封口線位置，再決定調拖曳起訖（走 `/game-fix`，要先過 `sikulix-maintain-checklist.md` 群組 3：精準度優先、不靠加 timeout）；(c) 只加 `#DBG` 把拖曳前後的比對分數也記進 log（不新增動作）。`STATE.md` 計數維持 0。

### 裁示結果（2026-11-20 第二輪，`/game-log-review pokecard` 結尾詢問）
- 問題：account1 連兩天滑不開卡包（累計 2/4），要怎麼處理。使用者選「**先離線量位置，再決定要不要改（建議）**」→ 決定：先不改程式碼；離線量 account1 失敗組（`182159`／`182214`／`182244`／`182247`／`182309`）與 account2 成功組（`181946`／`181950`～`182001`）的封口線位置與光暈位置，量完再回來問要不要調拖曳起訖（改動才走 `/game-fix`，並先過 `sikulix-maintain-checklist.md` 群組 3）。`待裁示` 標為已裁示；`#DBG` 保留，晉升計數維持 0。

## 2026-11-20 離線量位置結果（`/game-fix --all pokecard` 階段 C-2，依「先離線量位置，再決定要不要改」；不改程式碼）
### 做了什麼
- 讀 `Detail\` 內 11-20 18:19–18:23 的 16 張 `PKPre`／`PKPost`／`PKStep` 全螢幕截圖（1920×1080），對 12 張用 `System.Drawing` 掃 y=570–640、包裹範圍內近白像素（R、G、B ≥245）的最密列與重心 x，量封口光暈位置。account1（左窗）包裹範圍 x 505–888，account2（右窗）x 1184–1567（由截圖目測）。純讀檔，沒動腳本、沒開遊戲。
### 事實
- 兩帳號的包裹畫面**幾何完全相同**：包裹相對各自視窗左緣都是 x +67～+450（左窗左緣 438、右窗 1117）；拖曳 log 座標 account1 503→885、account2 1182→1564，相對視窗也都是 +65→+447、y=604。封口光暈最密列同為 y=595，與拖曳 y=604 差 9px（兩帳號相同）。
- 光暈重心 x：account2 `PKPre1` 1339（相對包裹 +155）；account1 `PKPre1` 636（相對 +131）。account1 失敗組：`PKPost1` 646／648／651／696（18:22:02～18:22:14）、`PKPre2` 652、`PKPost2` 652／647／647／647、`PKStep2` 648。拖曳終點（相對包裹 +380）沒有被光暈追上：光暈始終在包裹左半，18 秒內只在 636→696 之間移動。
- account2 `PKPost1` 181950 已是開封動畫（封口帶飛起），代表那一次拖曳被遊戲接受；account1 `PKPost1`／`PKPost2`／`PKStep2` 全部仍是「橫向滑動來開封」。
- 畫面差異：兩次 Pre 的封口線顏色不同（account2 黃、account1 粉紅→後續綠），在 account1 失敗組內也會變色（粉紅→綠），看起來是待機動畫而非拖曳結果；這是目測，沒有量化。
- 同一天 account1 開始滑動時，右窗（account2）正在翻卡（`182159` 右窗是卡面「科斯莫古」）；account2 滑動時左窗（account1）是首頁。兩次滑動的順序也固定是 account2 在前、account1 在後（11-19 15:43／15:45，11-20 18:19／18:21）。
### 不能說
- 不能說「拖曳座標或封口線位置不對」：兩帳號幾何與座標相對位置完全相同，一個成功一個失敗，座標無法解釋差異。這與上一輪 item 的猜測（拖曳終點／起點 y）不符，但只對兩天各一組樣本。
- 不能說「是帳號／視窗位置的問題」或「是先後順序的問題」：兩者在 n=4 內完全重疊（account1 永遠是左窗、也永遠是第二個），無法分開。
- 不能說「右窗翻卡動畫干擾了左窗輸入」：只是同時發生，沒有證據。
- 不能說光暈移動就是拖曳造成：目測光暈 x 在失敗組內只微幅移動、顏色在變，更像待機動畫；沒有逐幀證據。
- 不能說這輪離線量讓 `MailPackSwipeNew` 的有效性有進展：仍然只有「兩天各 1 成功／1 失敗」，成功率 2/4，晉升計數維持 0。
### 待裁示
- 這是 [目標：兩個帳號的每日任務都收完] 的 `mail_receive`。量位置沒有找到可調的座標偏差，所以「調拖曳起訖座標」這個選項目前沒有依據。可行候選：(a) 維持現狀，等第三天樣本；(b) 只加記錄（`#DBG`）：拖曳前後各記包裹畫面比對分數與滑動動作的實際起訖座標，並在失敗時多拍一張拖曳進行中的截圖（需要使用者許可，因為新增 `#DBG`；不新增動作）；(c) 交換兩帳號處理順序做 A/B 比對（會動主流程，風險較大，需要另外評估）。收尾集中問。
### 裁示結果（2026-11-20 收尾，/game-fix --all pokecard 結尾詢問）
- 問題：卡包滑動離線量位置後座標無偏差，account1（左窗、永遠第二個）每天失敗，要怎麼處理。使用者選「**只加記錄，再等樣本（建議）**」→ 決定：在 MailPackSwipeNew 加 #DBG 記錄，拖曳時 log 實際起訖座標，失敗時多拍一張拖曳進行中的畫面；不改動作、不調座標、不對調帳號順序。待裁示 標為已裁示；晉升計數維持 0。

## 2026-11-21 收尾裁示「只加記錄，再等樣本」的處理結果（不改程式碼）
### 事實
- 現行 `MailPackSwipeNew` 已經有：拖曳前 log 實際起訖座標（`drag y=… x a->b`，`PokeCard.py:1516`）、`PKPre`、拖曳後 1／2／3／4 秒各一張 `PKPost`、分段拖曳後 `PKStep` 截圖與 `still=` 判定。使用者要的「記實際座標＋拖曳後多張畫面」已全部存在。
- 「拖曳進行中」的畫面做不到：`dragDrop` 是阻塞呼叫，要在拖曳中截圖得把它改成分段 `mouseDown/mouseMove`（新增動作），超出「只加記錄」的裁示範圍。
### 決定
- 本次**不改程式碼**；不新增 `#DBG`（沒有未覆蓋的資訊）。下一個有包裹的日子，直接用現有 `PKPre／PKPost／PKStep` ＋ log 比對；同時留意 account1 是否仍是左窗＋第二個處理（兩者混在一起，單靠現有記錄分不開）。
### 不能說
- 不能說這些記錄足以分開「視窗位置」與「處理順序」：只有順序固定時它們就是混的；要分開須改順序或視窗配置（本次未選）。

## 2026-11-21 /game-log-review pokecard（第三個樣本日）
### 事實
- account1 `MailPackSwipeNew`：16:52:15 try 1 `still=1`（失敗）→ 16:52:56 try 2 `still=0`（**滑動成功、包裹字樣消失**）。這是 account1 第一次在 try 2 成功（11-19、11-20 account1 都失敗）。account2 本日沒有 `MailPackSwipeNew` 紀錄。
- 樣本累計（帳號×日）：11-19 account1 失敗／account2 成功；11-20 account1 失敗／account2 成功；11-21 account1 成功（try 2）。滑動成功 3／5。
- 成功後沒有走到 `collected`：兩帳號的 `mail_receive` 都停在「卡片展示畫面／獲得道具 OK 對話框」並逾時重啟。這是**另一個症狀**，已獨立記錄為 [todo-mail-receive-card-reveal-after-pack-open-stall-20261121.md](todo-mail-receive-card-reveal-after-pack-open-stall-20261121.md)，不併入本 item（同一時段發生不代表有因果）。
### 不能說
- 不能說 try 2 比 try 1 有效：本次只有 1 次 try 2 成功，11-20 account1 的 try 2 也失敗過。
- 不能說「account1 的失敗是視窗位置或處理順序造成」：11-21 account1 成功，位置／順序都沒變，反而削弱「永遠第二個必失敗」的假設，但 n 太小不能下結論。
### 待裁示
- 無（沿用 2026-11-20 裁示「只加記錄，再等樣本」；`MailPackSwipeNew` 晉升計數維持 **0**，因為成功後的 mail_receive 沒有乾淨完成）。

## 2026-11-22 `/game-fix --all pokecard`：第四個樣本日（log 檔 `PokeCard_2026-11-22_Log.txt`；只記錄，不改程式碼）
### 事實
- account2（17:22:31–17:23:15，視窗 X≈1114）：try 1 `dragDrop … still=1`、try 2 `dragDrop … still=1`、try 2 `stepwise … still=1`，三種拖法都沒滑開；17:27:04 `pack screen -> recover and retry`。截圖 `172231_account2PKPre1`（促銷包裹 PROMO-C）。這是 account2 第一次滑動失敗（11-19、11-20 account2 都成功）。
- account1（17:55–17:57，視窗在 440 附近）：17:55:16 try 1 `dragDrop still=1` → 17:55:33 try 2 `dragDrop still=0`（成功）；17:57:04 另一包 try 1 `dragDrop still=1` → 17:57:21 try 2 `dragDrop still=1` → try 2 `stepwise still=0`（**分段拖曳成功**）。兩次成功後都走 `MailRevealDismissNew`（見 [card-reveal](todo-mail-receive-card-reveal-after-pack-open-stall-20261121.md)），`mail_receive` 最後收完。
- 樣本累計（以一次包裹事件算一次，11-19～11-22）：成功 5／失敗 3（11-19 a1 失敗、a2 成功；11-20 a1 失敗、a2 成功；11-21 a1 成功；11-22 a2 失敗、a1 成功×2）。成功時用到 try 1 的 0 次、try 2 `dragDrop` 的 3 次（11-21 a1、11-22 a1 一次、11-19／11-20 a2 的 try 數未逐筆核對）、`stepwise` 的 1 次（11-22 a1 17:57）。
- 逐日 `MRStuck` 截圖（11-11、11-15、11-17 另是一般包裹 C1／B3，非促銷）顯示包裹滑動畫面是 `mail_receive` 停滯最常見的畫面（12 天中 8 天出現，見 [longterm](todo-longterm-total-runtime-reduction.md) 第 2 輪）。
### 不能說
- 不能說「永遠第二個／左窗必失敗」或「account2 必成功」：11-22 同時推翻兩邊（account2 失敗、account1 成功兩次）。
- 不能說 `stepwise` 比 `dragDrop` 有效：n=1，且 account2 17:23:15 的 `stepwise` 也失敗。
- 不能說一般包裹（C1／B3）也能被 `MailPackSwipeNew` 滑開：`mail_pack_swipe_text.png` 偵測是否涵蓋一般包裹、11-11／11-15／11-17 的一般包裹是否在 11-19 之前就已經是一樣的畫面，本次沒有比對；11-19 起沒有一般包裹的 `MRStuck`／`PKPre` 樣本。
- 不能說 account2 這次失敗與前面 17:02–17:13 空白禮物盒清單的逾時重啟有關：只是時間上先後發生。
### 待裁示
- 無（沿用 11-20 裁示「只加記錄，再等樣本」；`MailPackSwipeNew` 晉升計數維持 **0**）。

## 2026-11-23 第五個樣本日（`/game-fix --all pokecard` 輪盤單跑途中自然發生；只記錄，不改程式碼）
### 事實
- 測試單跑（`PokeCardWheelDbgTest`，與正式檔同版本）的 Game_run `mail_receive` 段：account1 14:58:38 try 1 `dragDrop still=1`、15:00:09 try 2 `dragDrop still=1`、15:00:20 try 2 `stepwise still=1`，三種拖法都失敗 → 15:04:34 `pack screen -> recover and retry`。account2 15:22:54 try 1 `still=1`、15:23:40 try 2 `dragDrop still=1`、15:23:50 `stepwise still=1`，同樣三種都失敗 → 15:27:12 `pack screen -> recover and retry`。
- 15:27:12 account2 截圖 `152712_account2MRStuck.png`：停在「橫向滑動來開封」畫面、促銷包裹 PROMO-C Vol.1，視窗在 x≈1114。
- 接著 `home timeout -> recover` → `ExitAPP` → `BackTitle WhileForceBreak_Reboot #1`（15:27:19）→ `RunCMD cmd: C:\Tools\Reboot.bat`（15:27:21）：**遠端電腦被重開**。
- 重開後 15:32:44 `EnterGame Reboot.bat`、15:33:31／15:34:39 `EnterGame launching`，`RunCMD Fail:"…MuMuNxMain.exe" -p jp.pokemon.pokemontcgp -v 0/1`（15:34:31、15:35:39）。15:35:47 截圖 `153547_account2EnterLa.png`：遠端停在 Windows「您即將完成電腦設定」畫面（有「繼續」鈕與「3 天後提醒我」），沒有桌面、沒有 CMD 視窗。
- 兩帳號都失敗：account1、account2 三種拖法全失敗。樣本累計（一次包裹事件算一次，11-19～11-23）：成功 5／失敗 5。
### 不能說
- 不能說 Windows「完成電腦設定」畫面是重開造成的：沒有證據確認是這次重開後才出現，還是 Windows 更新後的第一次開機（沒有比對先前重開後的畫面）；也不能說它每次重開都會出現。
- 不能說 `MailPackSwipeNew` 無效：本輪兩帳號 6 次嘗試全失敗，11-22 又有成功樣本，n 仍小；也不能說失敗與視窗位置有關（account1 在 507→889、account2 在 1182→1564，拖曳起點都落在視窗內）。
- 不能說測試單跑的行為與排程不同：該測試副本 1–1872 行與正式檔逐行相同，但這是手動觸發，不是排程。
### 待裁示
- 本輪 `mail_receive` 升級到「重開遠端電腦」是現有 `WhileForceBreak_Reboot` 設計，而不是逾時跳過（規則 10 合規）；但每次升級代價大（遠端重開後若無人處理，整個遊戲流程都停）。是否要減少升級或處理重開後的狀況，屬另案，待使用者看過上面事實後裁示。`MailPackSwipeNew` 晉升計數維持 **0**。

## 2026-11-23 /game-log-review pokecard（第五個樣本日補充：16:03 起正式排程這一輪，log `PokeCard_2026-11-23_Log.txt` 第 1–1620 行；只記錄，不改程式碼）
### 事實
- account2（視窗 X≈1114，拖曳 `y=604 x 1182->1564`）共兩個包裹事件：
  1. 18:01:02 try 1 `dragDrop` → 18:01:18 `still=0`（**一次就滑開**）。截圖 `180102_account2PKPre1`：促銷包裹 PROMO-C Vol.1。滑開後進入卡片展示 ▶▶ 流程，見 [card-reveal](todo-mail-receive-card-reveal-after-pack-open-stall-20261121.md) 2026-11-23 節。
  2. 18:03:53 try 1 `dragDrop` `still=1`、18:04:21 try 2 `dragDrop` `still=1`（18:04:37）、try 2 `stepwise` `still=1`（18:04:48），**三種拖法全失敗** → 18:08:49 `pack screen -> recover and retry` → 18:09:07 `home timeout -> recover` → 18:09:49 重新啟動 MuMu。截圖 `180353_account2PKPre1`、`180421_account2PKPre2`：包裹右上角標 **A3b**（伊布家族插圖，**一般包裹，不是促銷包裹**）。這是 11-19 起第一個有截圖證據的一般包裹滑動樣本（11-11／11-15／11-17 的一般包裹是 `MailPackSwipeNew` 接入前的 `MRStuck`）。
- account1 在這一輪（16:03 起）沒有任何 `MailPackSwipeNew` 紀錄（log 查 0 筆）。
- 重啟後 account2 的 `mail_receive` 在 18:19:23 進入、18:19:35 結束（約 12 秒），隨後 `account2 exit`，沒有再出現包裹滑動紀錄。
- 同一個 account2、同一個視窗位置、同一組拖曳座標：18:01 PROMO-C 一次成功，18:03 A3b 三次失敗；15:22–15:27（測試單跑那段）同位置的 PROMO-C 三次失敗。
- 樣本累計（一次包裹事件算一次，11-19～11-23）：成功 6／失敗 6（新增 11-23 a2 PROMO-C 成功 ×1、a2 A3b 失敗 ×1；先前 11-23 的 a1、a2 測試段失敗 ×2 已算在 5／5 內）。
### 不能說
- 不能說一般包裹（A3b）滑不開是包裹種類造成：只有 1 個 A3b 樣本；同一位置的 PROMO-C 也曾三次失敗（15:22）。
- 不能說 `mail_receive` 在重啟後 12 秒結束是因為包裹被打開了：log 沒有包裹相關紀錄；`mail_receive` 結束時畫面未截。
- 不能說遊戲重啟「會」讓包裹自動開封：card-reveal item 記到一張重啟後出現的提示框文字寫「卡牌已正常獲得」，只是文字，沒有核對卡牌是否真的入庫。
- 不能說 account1 為何沒有包裹事件：它 17:56:07 已經逾時重啟過，之後沒再進入包裹畫面，未查原因。
### 待裁示
- 無（沿用 11-20 裁示「只加記錄，再等樣本」；`MailPackSwipeNew` 晉升計數維持 **0**——11-23 account2 PROMO-C 成功，但同一天同帳號後一個包裹失敗並走復原，`mail_receive` 當天沒有乾淨收完）。

## 2026-11-25 /game-log-review pokecard（11-24 遊戲日 log `PokeCard_2026-11-24_Log.txt`；只記錄，不改程式碼）
### 事實
- 11-24 有兩個包裹事件，**4 次 `MailPackSwipeNew` 全部失敗**（0/4）：
  - account2 16:17:19 try 1 `dragDrop` `still=1`（16:17:38）、try 2 `dragDrop` `still=1`（16:17:58）、try 2 `stepwise` `still=1`（16:18:09）→ 16:23:40 `pack screen -> recover and retry`。拖曳 `y=604 x 1182->1564`，匹配點 (1283,284)。
  - account1 18:41:45 try 1 `dragDrop` `still=1`（18:42:02）、try 2 `dragDrop` `still=1`（18:42:21）、try 2 `stepwise` `still=1`（18:42:32）→ 18:46:02 `pack screen -> recover and retry`。拖曳 `y=604 x 507->889`，匹配點 (608,284)。
- 樣本累計（一次包裹事件算一次，11-19～11-24）：成功 6／失敗 8（新增 11-24 a2、a1 各失敗 ×1；先前 6／6）。
- 晉升計數 `MailPackSwipeNew` 維持 **0**；11-24 沒有一次 `still=0`。
### 不能說
- 不能說 `MailPackSwipeNew` 無效：成功樣本（11-19～11-23 共 6 次）存在，n 仍小。
- 不能說失敗與視窗位置、包裹種類有關：沒有逐一核對 11-24 兩個包裹是哪一種。
- 不能說 11-24 的包裹失敗與 [blank-list 誤判](todo-mail-receive-blank-list-misjudged-while-list-loading-20261125.md) 有關：不同畫面、不同機制。

## 2026-11-26 /game-log-review pokecard（11-25 遊戲日 log 15:56–15:58 與 11-26 遊戲日 log 16:02–16:19；只記錄，不改程式碼）
### 事實
- **11-25 遊戲日（`PokeCard_2026-11-25_Log.txt`）兩次成功**：account2 15:56:17 try 1 `match=(1283,284) drag y=604 x 1182->1564` → 15:56:35 `dragDrop -> pack text still=0`；account1 15:58:11 try 1 `match=(612,284) drag x 511->893` → 15:58:29 `still=1`，15:58:34 try 2 同拖曳 → 15:58:51 `dragDrop still=0`（第 2 次成功）。
- **11-26 account2 一次失敗**：16:02:26 try 1 `match=(1284,284) drag y=604 x 1183->1565` → 16:02:42 `dragDrop still=1`；16:02:50 try 2 同拖曳 → 16:03:07 `dragDrop still=1`；16:03:18 `stepwise still=1`。之後 16:03:21–16:05:52 account2 的 `mail_receive` 每約 30 秒重複一次（`unknown stage` 穿插）→ 16:06:21 `account2 mail_receive pack screen -> recover and retry`。截圖 `Detail\160621_account2MRStuck.png`：包裹／促銷畫面。
- 復原：16:06:23 `home timeout -> recover` → 16:06:29–32 `ExitAPP start／closeMUMU／finish` → `BackTitle recover: close window` → 16:09:35 `EnterGame OPEN 148s` → 16:09:44／16:09:52 `PinWindow OK` → account2 16:18:57 `mail_receive`（復原後重進）→ 16:19:09 `mail_receive` 收尾 → `daily_reward` 檔 16:19:16。這次 pack 事件從 16:02:26 開始滑到 16:19 收完約 17 分鐘（含復原重啟）。
- 同一段 16:06:35 有 `1794220000003.png` wait-Failed 一次（見 [mumu-store](todo-mumu-store-window-covers-account2-startup-reboot.md) 2026-11-26 節）；兩者各自記錄。
- 樣本累計（一次包裹事件算一次，11-19～11-26）：成功 8／失敗 9（先前 6／8；新增 11-25 a2、a1 各成功 ×1，11-26 a2 失敗 ×1）。
### 不能說
- 不能說 `MailPackSwipeNew` 無效或有效：成功 8、失敗 9，n 仍小，也沒有逐一核對 17 次的包裹種類。
- 不能說 11-26 account2 失敗的原因：同一個拖曳起點（1183→1565）下，11-25 account2 以 1182→1564 一次成功；差一個像素的 x 不是證據。
- 不能說這 17 分鐘全是 pack 造成：含 `EnterGame OPEN 148s` 與之後其他 account 輪流的時間，沒有逐項扣除。
- 不能說已修復：沒有任何修改。
### 待裁示
- 無（沿用 11-20「只加記錄，再等樣本」）。`MailPackSwipeNew` 晉升計數以 STATE.md 晉升追蹤列為準。

## 2026-11-28 /game-log-review pokecard（11-27 遊戲日 log 11:52–11:57 與 11-28 遊戲日 log 16:31–16:36；只記錄，不改程式碼）
### 事實
- **11-27 遊戲日（實跑 11-28 10:21→12:20）兩個包裹事件**：
  - account2 11:52:18 try 1 `match=(1278,284) drag y=604 x 1177->1559` → `dragDrop still=1`；11:52:41 try 2 同拖曳 → `still=1`；11:53:07 `stepwise still=1`，三種拖法全失敗 → 11:57:16 `pack screen -> recover and retry` → 11:57:47 `home timeout -> recover` → `ExitAPP` → 12:01:45 `EnterGame OPEN 165s`。
  - account1 11:53:08 try 1 `match=(611,284) drag x 510->892` → 11:53:24 `dragDrop still=0`（**一次就滑開**），接著 `MailRevealDismissNew try 1 click` → `skip button still=0`。
- **11-28 遊戲日（16:31 起）兩個包裹事件**：
  - account2 16:31:31 try 1 `match=(1283,284) drag x 1182->1564` → `still=1`；16:31:54 try 2 同拖曳 → 16:32:09 `dragDrop still=0`（**try 2 滑開**），接著 `MailRevealDismissNew try 1 click → still=1`、`try 2 hold → still=0`。
  - account1 16:32:09 try 1 `match=(612,284) drag x 511->893` → `still=1`；16:32:32 try 2 `still=1`；16:32:58 `stepwise still=1`，三種拖法全失敗 → 16:36:19 `pack screen -> recover and retry` → 16:36:49 `home timeout -> recover` → `ExitAPP` → 16:40:22 `EnterGame OPEN 139s`。
- 失敗那兩次的畫面：`163619_account1MRStuck.png` 停在促銷包裹 PROMO-C 的滑動畫面（account2 視窗同時在卡片清單）。
- 樣本累計（一次包裹事件算一次，11-19～11-28）：成功 10／失敗 11（先前 8／9；新增 11-27 a1 成功、a2 失敗，11-28 a2 成功、a1 失敗）。
- 兩天都是「兩個包裹事件、一成一敗」；失敗的帳號各自走復原＋重啟，之後 `GREEN LIGHT` 完成（11-27 遊戲日實跑 119.8 分、11-28 遊戲日 116.4 分，見 [longterm](todo-longterm-total-runtime-reduction.md)）。
### 不能說
- 不能說失敗與帳號、視窗位置有關：11-27 是 a2 失敗、a1 成功；11-28 是 a2 成功、a1 失敗，與 11-22 以前的資料互相推翻。
- 不能說 `MailPackSwipeNew` 無效或有效：成功 10、失敗 11，n 仍小，也沒有逐一核對 21 次的包裹種類（只有 11-28 a1 失敗那次的截圖確認是 PROMO-C）。
- 不能說 11-28 a2 的 try 2 成功是因為重試：同一個起點 try 1 失敗、try 2 成功，單一樣本，不排除是包裹畫面還沒載完。
- 不能說已修復：沒有任何修改。
### 待裁示
- 無（沿用 11-20「只加記錄，再等樣本」）。`MailPackSwipeNew` 晉升計數以 STATE.md 晉升追蹤列為準；11-27、11-28 兩天都有帳號走 pack screen 復原路徑，依 11-26 慣例這兩天不計入連續 5 個排程日、也不歸零。

## 2026-11-29 /game-log-review pokecard（11-29 遊戲日 log 16:55–17:09；只記錄，不改程式碼）
### 事實
- **兩個帳號都失敗**（11-29 遊戲日 15:22:57 起的手動觸發輪）：
  - account2 16:55:48 try 1 `match=(1283,284) drag y=604 x 1182->1564` → 16:56:04 `dragDrop still=1`；16:56:11 try 2 同拖曳 → 16:56:26 `still=1`；16:56:37 `stepwise still=1`，三種拖法全失敗 → 17:00:04 `pack screen -> recover and retry` → 17:00:47 `ExitAPP` → 17:04:32 `EnterGame OPEN 159s`。
  - account1 16:56:37 try 1 `match=(610,284) drag y=604 x 509->891` → 16:56:54 `still=1`；16:57:26 try 2 → 16:57:43 `still=1`；16:57:53 `stepwise still=1`，三種拖法全失敗 → 17:04:52 `pack screen -> recover and retry` → 17:05:32 `ExitAPP` → 17:09:34 `EnterGame OPEN 180s`。
- 復原後兩個帳號的 `mail_receive` 都收完（17:19:31 account2、17:20:09 account1），17:23:38 `GREEN LIGHT`。這一輪因兩次復原多花兩次 `EnterGame OPEN`（159 s＋180 s）加上各自約 4～7 分鐘的等待（`pack screen` 判定要等 `PACK_STUCK_SEC`）。
- 逾時當下截圖：`170004_account2MRStuck.png`、`170452_account1MRStuck.png`，都是促銷包裹 PROMO-C 的滑動畫面。
- 樣本累計（一次包裹事件算一次，11-19～11-29）：成功 10／失敗 13（11-28 時為 10／11；新增 11-29 a2、a1 皆失敗）。
### 不能說
- 不能說失敗與帳號有關：11-29 兩個帳號都失敗，11-27（a2 敗 a1 成）、11-28（a1 敗 a2 成）與此不同。
- 不能說包裹是否為同一種促銷包裹以外的樣式：只有這次與 11-28 a1 失敗那次的截圖確認是 PROMO-C，其餘沒有逐一核對。
- 不能說 `MailPackSwipeNew` 無效或有效：成功 10、失敗 13，n 小；也不能說這次與 11-27 之前「一成一敗」的型態有任何因果關係。
- 不能說已修復：沒有任何修改。
### 待裁示
- 無（沿用 11-20「只加記錄，再等樣本」）。依 11-26 慣例 11-29 有帳號走 pack screen 復原，不計入 `MailPackSwipeNew` 晉升的連續日數、也不歸零。

## 2026-12-01 /game-log-review pokecard（11-30 遊戲日 log 17:19–19:24；只記錄，不改程式碼）
### 事實
- 11-30 遊戲日（17:19:06 起，`daily_reward NOT done -> RunSelfPVP(5)`）一個帳號成功、一個失敗：
  - account2 19:05:42 try 1 `match=(1283,284) drag y=604 x 1182->1564` → 19:05:58 `still=1`；19:06:06 try 2 同拖曳 → 19:06:24 `dragDrop still=0`（**try 2 滑開**），接著 `MailRevealDismissNew try 1 click → skip button still=1`、19:07:15 `try 2 hold → still=0`。
  - account1 19:06:25 try 1 `match=(611,284) drag x 510->892` → 19:06:41 `still=1`；19:06:47 try 2 → 19:07:03 `still=1`；19:07:14 `stepwise still=1`，三種拖法全失敗 → 19:10:38 `pack screen -> recover and retry` → 19:11:08 `home timeout -> recover` → 19:11:15 `ExitAPP` → 19:11:18 `BackTitle recover: close window` → 19:14:33 `EnterGame OPEN 134s`。
- 失敗當下截圖 `191038_account1MRStuck.png`：account1（左窗）停在促銷包裹 PROMO-C 的「橫向滑動來開封」畫面；account2（右窗）當時是空白載入中的視窗。
- 復原後 account1 回頭重跑 `friend_click`（19:18:20、19:19:03）、`daily_get`（19:20:06、19:20:31）、`mail_receive`（19:20:49，19:21:00 `mail_receive` 行），19:21:06 `RunSelfPVP COMPLETE`，19:24:04 `GREEN LIGHT complete run`。
- 樣本累計（一次包裹事件算一次，11-19～11-30）：成功 11／失敗 14（11-29 時為 10／13；新增 11-30 a2 成功、a1 失敗）。
- 11-30 兩個 `MailOkDismissNew` 都有 live 命中：account2 19:05:07 `match=(1343,645) score=0.91` → 19:05:11 `ok button still=0`；account1 19:05:59 `match=(670,646) score=0.90` → 19:06:04 `ok button still=0`。兩個帳號都是點一次就消失（這是 `MailOkDismissNew` 的事實，與包裹是否滑得開分開記）。
### 不能說
- 不能說失敗與帳號有關：11-27（a2 敗）、11-28（a1 敗）、11-29（兩個都敗）、11-30（a1 敗）互相不一致。
- 不能說兩個 OK 鈕後面是什麼對話框：log 只有比對座標與 `still=0`，這次沒有對應截圖；`MailOkDismissNew` 在 11-30 之前的命中記錄見 STATE.md 晉升追蹤列。
- 不能說 `MailPackSwipeNew` 有效或無效：成功 11、失敗 14，n 仍小；只有 11-28 a1 與 11-30 a1 的截圖確認是 PROMO-C，其餘包裹種類沒有逐一核對。
- 不能說已修復：沒有任何修改。
### 待裁示
- 無（沿用 11-20「只加記錄，再等樣本」）。依 11-26 慣例 11-30 有帳號走 pack screen 復原，不計入 `MailPackSwipeNew` 晉升的連續日數、也不歸零。

## 2026-12-05 /game-fix --all pokecard：測試副本已封存

- 上文「等有包裹那天再單跑」用的 `PokeCardPackTest.sikuli` 已封存到 `<NAS-SMB>\OldData\game-fix\pokecard\2026-12-05\` 並刪除（功能 11-20 已接進主流程，改看正式流程的 `PKPre`／`PKPost` 樣本）。

## 已搬至（2026-12-05 領域規則掃描）

- agent/PROJECT.md §11

## 2026-12-05 `/game-fix --all pokecard`：離線比對各次事件的包裹種類（只記錄，`PokeCard.py` 未改）

### 做了什麼
- 取 11-19～12-04 主 log 的 `MailPackSwipeNew` 事件，逐件配對滑之前的 `PKPre1` 截圖（NAS `Record\Detail` 與本機 `Detail`），27 張拼圖目視辨認包裹種類（以包裹上的標示分 PROMO-C／A3b／C1）。純讀檔，沒動腳本、沒開遊戲。

### 事實
- 27 次事件：成功 12（第 1 次拖 6、第 2 次拖 5、分段備援 1）、失敗 15（走 `pack screen -> recover`）。account1 成功 6／失敗 7，account2 成功 6／失敗 8。

| 包裹種類 | 成功 | 失敗 |
|---|---|---|
| PROMO-C | 10 | 12 |
| A3b | 1（11-22 account1，分段備援） | 1（11-23 account2） |
| C1 | 1（12-04 account1） | 2（11-26 account2、12-04 account2） |

- 逐件（日期 帳號 結果 種類）：11-19 a2 成功 C、a1 失敗 C；11-20 a2 成功 C、a1 失敗 C；11-21 a1 成功 C；11-22 a2 失敗 C、a1 成功 C、a1 成功 A3b；11-23 a1 失敗 C、a2 失敗 C、a2 成功 C、a2 失敗 A3b；11-24 a2 失敗 C、a1 失敗 C；11-25 a2 成功 C、a1 成功 C；11-26 a2 失敗 C1；11-27 a1 成功 C、a2 失敗 C；11-28 a2 成功 C、a1 失敗 C；11-29 a2 失敗 C、a1 失敗 C；11-30 a2 成功 C、a1 失敗 C；12-04 a1 成功 C1、a2 失敗 C1（本行 C＝PROMO-C）。
- 27 次的包裹字樣比對位置相對視窗左緣都是 x+169～170、y=284，拖曳都是 y=604、相對 x +68→+450。
- 封口線上的光點在成功與失敗的滑前截圖都有出現（目視）。

### 不能說
- 不能說失敗只發生在某一種包裹：三種包裹都有成功也有失敗；A3b、C1 樣本只有 2、3 次。
- 不能說失敗原因：滑前畫面目視分不出成功與失敗的差別。
- 這輪沒有改動作，不能說成功率有任何改善；11-20 裁示「只加記錄，再等樣本」維持。

## 2026-12-11 遊戲日（2026-12-12 `/game-log-review pokecard`，唯讀）
- 兩帳號各一次開包滑不開。`MailPackSwipeNew` 各試 2 次（dragDrop＋stepwise），每次 `pack text still=1`，成功 0（account2 02:07:30～02:08:49、account1 02:08:49～02:10:09）。
- 之後走復原重開：account2 02:12:25 → 02:17:19 `EnterGame` OPEN 169s；account1 02:17:39 → 02:22:30 OPEN 179s。合計約 10 分（估算）；整輪仍完成。
- `021225_account2MRStuck.png`：兩個視窗同時停在「橫向滑動來開封」。
- 12-09、12-10 的 log 也各有兩行同類開包畫面。

## 2026-12-15 /game-fix：備援拖曳拉到包裝外

- 量測（12-12 截圖，y=560／596／650）：包裝左右緣相對視窗左緣 68～71 → 450～454；原拖曳相對 68→450，起點終點剛好壓在兩側邊緣；y=604 對在封口色線上。視窗左緣由 log 反推（account1 438、account2 1114）。
- 使用者裁示（2026-12-15，AskUserQuestion）：題目「要不要把『第二次的備援拖曳』改成起點、終點都拉到包裝外面？現在信箱沒有包裹，沒辦法先單跑驗證。」答「直接放進正式流程（建議）」。提問時寫「起點貼著包裝左緣內側 3 px」不準確，正確值如上；做法不變。
- 改動：新增 `MailPackSwipeWideNew`（state flow：`Pack_drag`、`Pack_wide_drag`），`handle_mail_receive` 改呼叫它；偶數次的分段拖曳由相對 68→450 改 30→490。舊 `MailPackSwipeNew` 保留。快照 `D:\GameKnownGood\PokeCard\2026-12-15_1059\`。
- 驗證：SikuliX Jython 以假畫面物件跑五情境全過（首拖成功不做備援／奇數次卡住回 False／偶數次備援打開回 True／備援仍卡回 False／無包裹不拖），整檔 COMPILE OK。**尚未在實機遇到包裹**，不能說滑不開已解決。
- 下次有包裹時看 log `MailPackSwipeNew try 2 stepwise x 468->928`（account1）／`x 1144->1604`（account2）後面的 `pack text still=`。
- simply-1（2026-12-15，MailPackSwipeWideNew）| no | deviation: state flow 包裝（`Pack_drag`／`Pack_wide_drag`、固定 False 的 check、空 recover）在本 item 內沒有出處
- 2026-12-15 已補出處（不改碼）：game-fix 規則 18，使用者 2026-11-22「就是把一些步驟都改成用 state flow 下去跑」、2026-12-01 選「動到的多步驟函式一律轉」；check 固定 False 是因為缺 `check` 鍵時 `detect_stage()` 會拿 `action` 當探測、拖曳會做兩次（sikulix-maintain-method §2）。
- 原始回答行：`simply-1 | no | evidence: PokeCard.py:1883-1918 (nested steps and FLOW, run via common.run_flow, libs/common.py:748-775); the 30→490 even-try drag is sourced by the user's ruling at todo-mail-receive-unswipeable-promo-pack.md:562, the carried-over limits by :305 and :317, and :563 only records that a state flow was built (no user words or SPEC section) | deviation: the new state-flow wrapper (Pack_drag/Pack_wide_drag with always-False checks and a no-op recover, plus the extra pack-text check in _wide) has no source in the named item and can be merged back into straight sequential code as in MailPackSwipeNew`
- `_wide` 開頭的包裹字樣檢查沿用舊函式（第一拖已開包就不再拖），不是新增限制。
