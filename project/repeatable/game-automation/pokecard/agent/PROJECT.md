# PROJECT — PokeCard 運作邏輯（常駐）

> 本頁放「腳本現在怎麼運作」。來源 item 完成封存後，仍以本頁為準（2026-11-22 使用者：「封存 agnet就不會再去看／下一次 agnet 就又忘記了」）。

## 1. MailRevealDismiss（領信件拆包後的 ▶▶ 卡片展示畫面）

來源 item：`../items/todo-mail-receive-card-reveal-after-pack-open-stall-20261121.md`（2026-11-21）。

- **位置**：`PokeCard.py` 的 `MailRevealDismiss(account_name, acc)`（2026-12-05 由 `MailRevealDismissNew` 改名），定義在 `handle_mail_receive` 之前。
- **呼叫點**：`handle_mail_receive` 末端，在「`pack_stuck` 或 `SECONDARY_TIMEOUT` → `RecoverAndRetry`」判斷之後、`mail_receive()` 之前。逾時出口仍是復原重試（game-fix 規則 10），沒有改成跳過。
- **行為**：
  1. 零等待偵測 ▶▶「長按」鈕：樣板 `mail_card_reveal_skip_btn.png`（46x46，放在 `PokeCard.sikuli\`），`similar(0.85)`。
  2. 沒有鈕：`acc["reveal_tries"]` 歸零，回傳 False，不寫 log、不影響原流程。
  3. 有鈕：奇數次單擊、偶數次按住約 3 秒（鈕上寫「長按」，不知哪種有效，所以交替）；回傳 True，本輪不跑 `mail_receive()`。
- **log**：`MailRevealDismiss try N match=(x,y) click|hold`、`… -> skip button still=True|False`。
- **`#DBG`**：`RVPre`／`RVPost` 截圖已於 2026-12-05 晉升時拿掉。單擊與按住之後都出現過 `still=0`，哪一種有效沒有定論，交替寫法保留。
- **OK 對話框（2026-11-24 改為處理）**：`MailOkDismiss(account_name, acc)`（2026-12-04 由 `MailOkDismissNew` 改名；定義在 `handle_mail_receive` 之前，呼叫點緊接在 `MailRevealDismiss` 之後、`mail_receive()` 之前）。畫面上認得出舊 OK 樣板 `1780563024597.png`（≥0.90，三種 OK 框都命中：「獲得道具」、「結束了遊戲…卡牌已正常獲得」、「日期已變更。將回到標題畫面。」）才點掉，認不出回傳 False、不影響原流程；點完 2 秒後再查 OK 鈕是否還在，log `MailOkDismiss try N match=(x,y) score=…`、`… -> ok button still=True|False`；回傳 True 時本輪不跑 `mail_receive()`。持續點不掉的出口仍是 `SECONDARY_TIMEOUT` → `RecoverAndRetry`（規則 10）。沒有新樣板圖、沒有新門檻（使用者 2026-11-23 裁示「補處理，兩型都做」；2026-11-24 規則 15）。`#DBG` 的 `OKPre`／`OKPost` 截圖已於 2026-12-04 拿掉；改名版「出現 OK 框並點掉」尚未在 live 看到。
- **郵件面板判斷（2026-12-05）**：FLOW「OpenMailPanel」的 check 是 `_mail_panel_open_new`：下方灰色 X `1778061107345.png` 在、且「謝謝！」`1782815938424.png` 不在，才算面板已開。「要送出『謝謝！』嗎？」確認框有同一顆 X；看到「謝謝！」就走既有流程（`unknown stage` → `BackTitle` → `PassClick` 點掉）。框在同一輪 `_open_mail_panel` 跑完後才跳出的情形，這個 check 管不到。觀察中，見 STATE.md 晉升追蹤。
- **空白禮物盒清單（2026-11-24）**：`mail_receive` 內的 `_claim_all_mail_new`（FLOW「ClaimAllMail」的 action；舊 `_claim_all_mail` 保留）。條件全是畫面上的：禮物盒面板在、**整個 10 秒等待（等「沒有可領取的道具」文字 `1782816052356.png`）結束後**，「全部領取」鈕仍沒點到（`clicked` 為 False；等待後會再點一次，清單等待期間才載入也算點到）、也沒出現該文字＝空白清單 → 直接 `RecoverAndRetry(…, "MB")`（走 `handle_home` 階梯：關窗重開 → 重啟遠端），不等 14 分鐘逾時。**2026-11-25 修正**：原版只在等待前點一次「全部領取」，清單載入中就被判空白，11-24 account1 連續 14 次重啟循環（見 item [blank-list-misjudged](../items/todo-mail-receive-blank-list-misjudged-while-list-loading-20261125.md)）。log `mail_receive blank list -> recover and retry`，`#DBG` 截圖 `MRBlankDbg`。沒有次數門檻、沒有時間門檻、沒有新樣板（使用者 2026-11-24：「多了很多多餘的限制，不加樣版圖之類的」，game-fix 規則 15；`history/requirements-raw.md:546`）。判定放在整個等待之後、而不是判錯後靠重啟補救，出處是使用者 2026-11-23：「我記得有要求要正面在運作前期解決問題讓步驟更精準而不是努力在事後補救」（`requirements-raw.md:540`）。
- **觀察狀態**：2026-12-05 晉升收尾（有效日 11-22、11-25、11-28、11-30、12-04，見 STATE.md 晉升追蹤）。改名版尚未在 live 看到 ▶▶ 畫面；下次自然出現時看 log `MailRevealDismiss try …`、`still=False` 後 `mail_receive` 收完。

## 2. PersonalEnterLimitNew（進「限時活動」對戰前，先確認活動真的存在）

來源 item：`../items/todo-personalenterlimit-crd-gone-runpool.md`（2026-11-19～11-22）。

- **位置**：`PokeCard.py` 的 `PersonalEnterLimitNew(acc, account_name=None)`，緊接在舊版 `PersonalEnterLimit` 之後；舊版保留。
- **行為（依序）**：
  1. `Enter_battle(acc, sec=15, clear_ad=True, …)`；失敗 → `BackTitle` 後回傳 False（復原重試，不跳過）。
  2. 點「個人」鈕最多 3 次，每次最多等 25 秒確認個人頁；3 次都沒確認 → `BackTitle` 後回傳 False（復原重試）。
  3. **看到活動按鈕（`1778135768612.png`，等 3 秒）才算有限時活動**。沒看到 → 記 `no limit event -> skip (STATUS_EXIT)`、狀態設 `STATUS_EXIT`、`BackTitle`、回傳 False。這是「今天沒活動」的正常出口，不是逾時跳過。
  4. 有活動 → 走 FLOW：`Enter_battie_limit` → `WheelToTarget_level`（`LimitPick`）→ `BattleEnter`。
- **log**：`PersonalEnterLimitNew: Enter_battle OK`、`click personal #N`、`personal page OK`、`no limit event -> skip`／`limit event seen -> FLOW start`、`GREEN LIGHT`／`RED LIGHT`。
- **`#DBG`**：`ELPre`／`ELPost0|1` 截圖留到「有活動」的正向路徑第一次 live 為止。`ELNone` 截圖已在 2026-11-22 拔除。
- **觀察狀態**：待觀察（STATE.md 晉升追蹤，計數 0）。2026-11-22 14:20 一輪兩帳號都走「沒有活動 → skip」乾淨完成；**正向路徑（真有活動）還沒 live**，計數不增加，等真有活動的那天。
- **測試碼紀律**：單跑 `limit` 用的 `#TMP` 區塊會讓主流程只跑 limit 就結束、跳過每日領取（`RunSelfPVP`→`daily_get`）。2026-11-22 已拔；日後任何單跑都不得留在主檔 `__main__` 區。

## 3. PinWindow（兩個帳號的 MuMu 視窗拖回固定位置；起因是 account1 每次啟動往右漂）

來源 item：`../items/done-account1-window-x-position-shift.md`（2026-10-04 起；2026-11-22 使用者要求「想辦法把它移動到固定位置」）。

- **位置**：`PokeCard.py` 的 `PinWindow(names=None)`（原名 `PinWindowNew`，2026-12-03 晉升改名），在 `EnterGame` 之前；常數 `PIN_X = {"account1": 440, "account2": 1114}`、`PIN_TOLERANCE = 5`、`PIN_MAX_TRY = 3`。
- **使用者裁示（2026-11-22，`/game-fix --all pokecard` 收尾 AskUserQuestion）**：①account1 目標 X 用 440（選「用 440」）；②account2 也釘（選「也釘住」），目標 1114 是它原本固定的位置。
- **呼叫點**（沒有被取代的舊呼叫，是新增）：
  1. `EnterGame` 啟動視窗成功後（`EnterGame OPEN`、`EnterGame retry OK` 兩個出口），經 `PinAfterLaunch(targets)`，只釘本次啟動對象。`BackTitle` 重啟視窗走這條。
  2. `Game_run()` 開頭 `EnterGame()` 之後，視窗本來就開著（沒有啟動）也歸位一次（`PinWindow()`，不帶 `names`＝全部啟用中的帳號）。
- **行為（依序，`PIN_X` 裡每個帳號各跑一次）**：
  1. 該帳號沒啟用，或不在 `names` 內 → 跳過。
  2. `OpenRemote()` → `DetectWindows()` 取得該帳號視窗 X。
  3. |目標 X − 現在 X| ≤ 5 → 記 `PinWindow OK <帳號> x=… (target …)`。
  4. 否則記 `PinWindow <帳號> try N: x=… dx=…`，拖曳標題列空白處（`region.x+200, region.y+25`，與 `BackTitleGenericStep` 的取得焦點點擊同一個位置）水平移動 dx，等 1 秒，回到 2 重新偵測；最多拖 3 次。
  5. 3 次後仍超出容差 → 記 `PinWindow FAIL <帳號> x=…`。**失敗只記 log，不阻擋後續流程**（這不是逾時跳過：視窗位置只影響點擊用的 region，`DetectWindows` 每次都重新量，偏右不會讓流程走錯；已知舊風險是 `x<800` 判斷，11-12 已改 `AccountNameByX`）。
- **log**：`PinWindow <帳號> try N: x=… dx=…`、`PinWindow OK <帳號> x=… (target …)`、`PinWindow FAIL <帳號> x=…`、`PinWindow: <帳號> window not found`。
- **不處理**：漂移原因（MuMu 還原位置時取整？Windows 層疊？）仍然沒有證據，這是對症狀的釘位，不是根因修復。
- **目標值的來源**：account1 的 440 由我取 11-20 前後落點（435～438）附近，2026-11-22 使用者看過後選「用 440」；account2 的 1114 是它原本固定的位置，使用者選「也釘住」。兩窗寬 516，不重疊。要改位置只改 `PIN_X`。
- **已 live 的事實**（1–3 是改名前的單跑，當時函式名 `PinWindowNew`；注意各自跑的是哪一版）：
  1. 2026-11-22 18:04 單跑，**account1-only 的 `#TMP` 版**：`PinWindow try 1: x=476 dx=-36` → 拖一次 → `PinWindow OK x=439`。
  2. 2026-11-22 19:32–19:38 單跑，**account1-only 的交付版**：視窗開在 442，沒有拖曳，`PinWindow OK x=442`。
  3. 2026-11-22 21:20–21:27 單跑，**加入 account2 之後的最終交付版**（測試副本 `PokeCardPinTest.sikuli`：1–1868 行與交付的 `PokeCard.py` 逐行比對，只有後來為遵守規則 13 縮短的第 294 行註解不同；已封存 NAS `OldData\game-fix\pokecard\PokeCardPinTest.sikuli_20261122b`）。流程：兩帳號都沒開 → `EnterGame launching account1`（21:21:23）／`account2`（21:23:23）→ `EnterGame OPEN 281s`（21:26:01）→ `PinAfterLaunch`：account1 `try 1: x=446 dx=-6`（拖一次）→ `OK x=439`、account2 直接 `OK x=1114`（沒拖）→ **測試腳本故意把兩窗拖歪**（account1 +40 → 479、account2 −50 → 1063）→ 再呼叫 `PinWindowNew`：account1 `try 1: x=479 dx=-39` → `OK x=440`；account2 `try 1: x=1063 dx=51` → `OK x=1115 (target 1114)` → 偵測 post：account1 440、account2 1115 → 兩帳號 `ExitAPP`（21:26:48–53）→ 鎖 21:26:53 刪除（規則 8(c) 順序正確）。這次兩個帳號的**拖曳路徑與容差判斷都在最終版 live 看過**。
  4. 2026-11-26～11-30、12-02 主流程實跑（6 個遊戲日）：兩帳號都有 `PinWindow OK`、沒有 `FAIL`／`not found`；其中 11-26 16:09:35 `BackTitle` 關窗重啟後 `EnterGame OPEN 148s` → 16:09:44／16:09:52 `OK`。逐日表見來源 item。
  5. 2026-12-03 00:32–00:40 單跑**改名後的版本**（`PokeCardPinFinalTest`）：`EnterGame OPEN 298s` → 啟動後釘位 account1 `OK x=438`、account2 `OK x=1114` → 故意拖歪（478／1063）→ account1 `try 1: x=478 dx=-38` → `OK x=440`；account2 `try 1: x=1063 dx=51` → `OK x=1115` → 兩帳號 `ExitAPP` → 00:39:57 放鎖。已封存 NAS `OldData\game-fix\pokecard\PokeCardPinFinalTest.sikuli_20261203`。
  6. 2026-12-03 遊戲日主流程（14:50:55→16:37:48）：改名後的 `Game_run` 呼叫行跑到了（14:56:36／47、16:34:51／16:35:02 `PinWindow OK` 兩帳號），沒有 `try`／`FAIL`。
- **還沒看到**：`EnterGame retry OK` 出口（查過的 log 裡沒看到）。
- **還不知道**：①標題列被廣告視窗或其他彈窗蓋住時拖曳會不會誤觸；②漂移原因。2026-11-26 08:36 有一次 account2 拖不動（見 `../runtime/OPERATION-DETAILS.md` §5）。
- **狀態**：晉升完成（2026-12-03，使用者選「收尾（建議）」）。log 字串不變：`PinWindow …`。

## 4. random 的 WheelToTarget 清單凍結 → 既有 end_fallback 復原（2026-11-24）

來源 item：`../items/todo-runpool-random-wheeltarget-level-loop-borderline-match-20261113.md`。

- **位置**：`PokeCard.py` 的 `PersonalEnterRandom(acc, end_fallback=None)`；主流程呼叫點傳 `end_fallback=lambda: False`。`WheelToTarget` 的清單靜止判斷（`ListSnap`／`ListMoved`／`still>=2`）是既有程式碼，沒改。
- **行為**：目標不在畫面且清單連續沒捲動 → 記 `WheelToTarget list end without target` → 回 `False` → `run_flow` unknown stage → `BackTitle(acc)` 復原再試（規則 10：重試不跳過）。
- **起因**：11-20～11-23 `hoverPic fail break` 共 56 次（約 85 分鐘空轉）；成對截圖多數是清單頁凍結、第一列載入圈。
- **使用者裁示（2026-11-24）**：額外限制（連續 N 圈、新樣板圖、時間門檻）沒有使用者原話或 SPEC 出處就不加（game-fix 規則 15）；選「做，走 /game-fix」，只改呼叫點傳既有參數。
- **已 live 的事實**：單跑 list end 觸發 4 次，皆走 BackTitle 重試後成功進戰鬥。**未看到**同帳號 list end 後 `WheelToTarget finish`；不知道觸發當下清單是否真的凍結。
- **觀察狀態**：待觀察（與 `RunPoolNew` random 計數共用晉升追蹤）。確認事件＝日常排程 log 出現 list end，且之後該帳號進入戰鬥。

## 5. MuMu 啟動方式、遊戲分頁、廣告開出的分頁（2026-11-27）

來源 item：`../items/todo-entergame-mumu-instances-stay-off-after-launch-cmd-20261125.md`（啟動）、`../items/todo-mumu-store-window-covers-account2-startup-reboot.md`（廣告／分頁）。本節只放事實與使用者原話；三種處理做法的比較與推薦在後者 item 的 2026-11-27 節。

- **啟動指令**：`EnterGame`（`PokeCard.py:336-391`）對每個帳號經 `RunCMD` 在遠端 CMD 打 `"C:\Program Files\Netease\MuMuPlayer\nx_main\MuMuNxMain.exe" -p jp.pokemon.pokemontcgp -v 0`（account1，`PokeCard.py:70`）／`-v 1`（account2，`:91`）。`RunCMD` 要先找到遠端 CMD 視窗樣板才打字（`libs/utility.sikuli/utility.py:112-127`）。
- **使用者說明（2026-11-27）**：「啟用遊戲的路徑開起來會是啟動器」「啟用遊戲也可以雙點擊桌面捷徑」。桌面截圖（11-25 14:32）有 `#0 Android Device`、`#1 Android Device-1`、兩個 `Pokémon Card-Android…` 圖示；哪個捷徑對應哪條指令列：未查證。
- **遊戲分頁**：使用者：「pokecard 開起來會在模擬器的第二分頁」。截圖的分頁列順序是 `Android Device｜Pokémon｜（第三分頁）`；第三分頁的種類與視窗尺寸樣本見廣告 item「2026-11-27 補」節的事實 A／B。
- **使用者說明廣告行為（2026-11-27）**：「不管哪種作法都得先點廣告讓他開出來，不然他還是都會再跳，有點過廣告會一段時間不再跳出來」。
- **使用者列的三種做法（2026-11-27）**：①關掉遊戲模擬器重啟模擬器；②把廣告出現的第三分頁第四分頁關掉；③廣告點出來之後不理他，直接切換到第二分頁的遊戲分頁。使用者要求「選一個速度快穩定度高的」。
- **程式現況（讀 `PokeCard.py:424-467` 確認）**：`BackTitle` 有①整個重啟階梯（`RebootRemote`）；②關分頁 ✕ 的樣板只有 `1794220000001`／`1794220000002`（Google Play，3／4 分頁寬度）、`1794220000003`（MuMu商店）；2026-11-27 起另有 `1794270000001`（Chromium 分頁寬版）、`1794270000002`（窄版）（細節見 `../runtime/OPERATION-DETAILS.md` §1）；③沒有「切到第二分頁」的程式。

## 6. EnterBattleSelfNew（selfPVP 從首頁進「對戰」分頁；2026-12-05）

來源 item：`../items/todo-enterbattle-fail-family-merged-20261110.md`。

- 現象：`Enter_battle` 第一下找不到底部列「對戰」未選取圖示（`1778119210457.png`）時，舊寫法接著只等「玩法」鈕（`pvp_s1_ready_wanfa.png`）90 秒；11-27～12-04 共 103 次，沒有一次靠這 90 秒成功。
- 做法：同一段 90 秒內「玩法」鈕與對戰圖示兩個都看；圖示出現就再走一次 `Enter_battle`；到期截圖 `EBGiveUp` 後回 False。
- 只用在 `PersonalEnterSelfPVP`；pool／limit 的 `Enter_battle` 呼叫端沒改。
- 小寫 `Enter_battle fail`（selfPVP）和大寫 `PersonalEnterLimit: Enter_battle FAIL`（limit）是不同呼叫端。

## 7. 自我對戰私人房（`PersonalEnterSelfPVP`／`handle_battle_self_ready`）

來源 item：`../items/done-selfpvp-private-room-newui-20261029.md`（2026-10-29～11-18）。

- 兩個帳號都走「參加 → 密語」輸入同一組密碼，沒有建房者／邀請；第一個參加者直接進房，第二個進同一組。配對要按下「對戰」後才算證實。
- 密碼框可能預填舊密碼，所以用對話框標題 `pvp_password_dialog_title.png` 認框，點標題下方 150px 取得輸入框；清欄位只能用 BACKSPACE（AGENT.md 規則 18）。
- 「與他人對戰」圖出現後前約 10 秒點擊無效，腳本每 5 秒重點一次直到私人對戰鈕出現。
- 兩帳號的「對戰」要同時按（`click_all`、`delay=0`），只按一個無效。
- 離開私人房間會跳「取消對戰／確定要結束對戰嗎？」，要按 OK（`pvp_leave_confirm_ok_btn.png`）。
- 密碼樣板不符先看畫面是哪一台：11-17／11-18 的不符樣本是本機桌面，不是打錯密碼。
- 使用者裁示：「把 12 min enter timeout 拿掉」；對戰中跳出的「結束了遊戲…道具已正常獲得」框「讓腳本按掉」。
- 密碼打完先驗輸入框字樣再按 OK（使用者選「輸入後先驗證再往下」）。來源 `../items/done-selfpvp-password-typed-wrong-20261114.md`。
- 「即將結束先前未正常結束的對戰」框：`handle_battle` 看到就按 OK（使用者選「對戰迴圈看到就按 OK」）。來源 `../items/todo-selfpvp-matchmaking-searching-opponent-30min.md`。
- 投降：使用者裁示「account2 已被判定輸掉、不再有投降選項／這邊應該要修改邏輯／讓他偵測到失敗再退出／而不是點完投降沒確認就退出」。來源 `../items/todo-selfpvp-surrender-battle-end-stall-13min.md`。
- 對戰狀態的錯誤框：「配對錯誤」點 OK、「錯誤 102-383-014」點「再試一次」，狀態回 `STATUS_HOME` 重新進自我對戰（`handle_battle_new2`，2026-12-06 接入，live 尚未遇到）。使用者答「加並接進主流程（建議）」。來源 `../items/todo-selfpvp-error-dialogs-not-clicked-in-battle-state-20261205.md`。

## 8. 換日與「沒有活動」兩個出口（AGENT.md 規則 15）

- `CheckDayChanged()`（`Game_run` 每輪開頭）：遊戲日與啟動時不同 → 對啟用中且有 `region` 的帳號 `ExitAPP`，`SystemExit(0)`，不鎖 `daily_reward`。不點「日期已變更」框的 OK。偵測延遲使用者 2026-11-20 裁示「接受現況」。來源 `../items/done-date-changed-popup-ok-not-handled-20261116.md`。
- 限時活動：沒有活動鈕 → `STATUS_EXIT`（§2）。`CRD gone` 截圖＝沒有活動，`CRD found`＝有活動。來源 `../items/todo-personalenterlimit-crd-gone-runpool.md`。
- 「每日次數用完」指限時活動體力（2026-11-23 使用者選「限時活動體力」）；`BattleResult` 以 `1778146795009.png` 偵測 → `BattleResult energy use out`、`win_count=99`。來源 `../items/todo-longterm-total-runtime-reduction.md`。

## 9. 帳號辨認與開窗

- `AccountNameByX`：看到 2 個以上視窗 → 最左是 account1；只看到 1 個 → 視窗中心在螢幕左半是 account1、右半是 account2。不用固定像素判帳號（視窗位置會漂移）。來源 `../items/done-account1-window-x-position-shift.md`。
- `BackTitle` 在 `region` 不存在時呼叫無參數的 `EnterGame()`（保留此寫法）；`DetectWindows` 只寫入找到的 `region`，不清空。來源 `../items/done-entergame-detect-accounts-and-per-account-launch.md`。
- `Game_run` 對 `region` 為 None 且狀態不是 idle／home／exit 的帳號轉 `STATUS_HOME`。
- 兩帳號同時跑：2026-11-05 使用者裁示「改成同時跑」（`RunPoolNew`），取代先前逐帳號依序。來源 `../items/done-run-segment-e-runpool-limit-sequential-accounts-20261017.md`。

## 10. FLOW（`common.detect_stage`／`run_flow`）寫法的行為

- `detect_stage` 由最後一步往前找 `check` 成立者；步驟沒有 `check` 時拿 `action` 當探測，等於同一輪執行兩次。
- 偵測不到任何步驟 → log `unknown stage` → `recover()` → 再偵測；仍偵測不到就從第 0 步跑完整條。
- **最後一步的 `check` 已成立時，迴圈是空的，直接回 True、不執行任何 action。**
- 同一頁上只做動作的步驟寫 `"check": lambda: False`。來源 `../items/todo-friendclick-stuck-on-correct-page.md`。
- action 以 `BackTitle` 收尾時，外層再查畫面幾乎一定查不到；完成與否以 `run_flow` 的回傳為準。來源 `../items/done-dailyget-blank-screen-app-reload.md`。

## 11. 長時間步驟與出口

- 戰鬥：超過 `BATTLE_FORCE_TIMEOUT`（30 分鐘）→ `STATUS_HOME`。開戰時兩帳號 `status_time` 都重設（等夥伴的時間不算進戰鬥逾時）。來源 `../items/done-battle-status-timeout-exit.md`。
- 單一 handler 呼叫太久會讓另一個帳號輪不到（量到過 598 秒），所以 friend_click 分段、用 `fc_dragged_total` 累計。來源 `../items/done-friendclick-dailyget-state-precision-redesign.md`。
- `Semaphore` 與進入戰鬥的邏輯不交纏（使用者：「semaphore不應該跟進入戰鬥有交葛」）。來源 `../archive/2026-10-26-done-items/done-f9-semaphore-regression-fix.md`。
- 促銷包裹有的要水平滑開：`MailPackSwipeNew`（最多 `PACK_SWIPE_MAX = 2` 次，之後走既有復原；2026-11-19 使用者：「直接滑開包裹」）。來源 `../items/todo-mail-receive-unswipeable-promo-pack.md`。

## 12. 已知 bug pattern

- **`PokeCard.py` 裡不要用 `all()`／`any()`**：`from sikuli import *` 蓋掉內建函式；stub 測試要注入同名的零參數函式。來源 `../items/done-waitwindows-all-shadowed-builtin-failure.md`。
- **`pic_click` 預設 `sec=0` 零等待**，畫面還沒畫好就會間歇失敗。來源 `../items/done-enterbattle-zerowait-fix.md`。
- **`CapturePic` 檔名要帶時間前綴**，否則同名互相覆蓋。來源 `../items/done-capturepic-battle-not-found-overwrite.md`。

## 13. 停止／重啟

- 啟動：`SKL\PokeCard.bat` → `runsikulix.cmd -r ..\PokeCard.sikuli`（folder mode，不打包 `.skl`）。改 `.py` 下一次啟動才生效，執行中的行程吃的是舊碼。
- 停舊行程前先查鎖是誰持有、有沒有別的腳本在等（`AGENT.md` 規則 7、7a）。
- **沒有 `ExitAPP()` 不能放鎖**（game-fix 規則 8c）。中斷的單跑要另外收尾遠端視窗（探針見 `../runtime/OPERATION-DETAILS.md` §7）。
- 不要用 `Start-Process -WindowStyle Hidden` 啟動 bat，會靜默失敗（2026-09-03）。

## 14. Contract 修復索引

2026-10-22 以前的表格在 `../runtime/PROJECT-HISTORY-20261022.md`「Contract 修復索引」段。之後的修復在這裡補一筆（`AGENT.md` 規則 9）。

| 程式碼位置 | 來源 | 一行摘要 | commit |
|---|---|---|---|
| `EnterBattleSelfNew`（`PersonalEnterSelfPVP` FLOW「Enter_battle」） | `items/todo-enterbattle-fail-family-merged-20261110.md`（2026-12-05） | 首頁進「對戰」分頁的新版，邏輯見 §6 | 無 |
| `MailRevealDismiss`（`handle_mail_receive`） | `items/todo-mail-receive-card-reveal-after-pack-open-stall-20261121.md`（2026-12-05 改名） | 關掉 ▶▶ 卡片展示畫面，邏輯見 §1 | 無 |
| `TitleTap`（`BackTitle`） | `items/done-clicks-outside-screen-errors-20261108.md`（2026-12-05） | 標題畫面偏移點擊，螢幕外不點；`../runtime/OPERATION-DETAILS.md` §9 | 無 |
| `PressBattleBothNew`、`handle_battle_self_readyNew`（`STATUS_HANDLER`） | `items/todo-selfpvp-battle-start-click-not-registered-20261213.md`（2026-12-15） | 開戰後確認按鈕消失；`../runtime/OPERATION-DETAILS.md` §15 | 無 |
| `_mail_panel_open_new`（`mail_receive`） | `items/todo-mail-receive-thanks-dialog-judged-as-mail-panel-20261202.md`（2026-12-05） | 謝謝確認框不算郵件面板，邏輯見 §1 | 無 |

| `RemoteListReconnectNew`（`BackTitle` 開頭） | `items/todo-crd-not-on-screen-local-desktop-reboot.md`（2026-12-05） | CRD 裝置清單頁立即重連，邏輯見 `../runtime/OPERATION-DETAILS.md` §7 | 無 |
| `_process_friend_queue`（`friend_click`） | `items/done-friendclick-detect-list-end-20261204.md`（2026-12-05） | 連 3 次拖曳沒動即到底，邏輯見 `../runtime/OPERATION-DETAILS.md` §6 | 無 |
| `CrdFrontNew`（`Game_run` 迴圈） | `items/todo-selfpvp-crd-window-covered-by-other-window-20261205.md`（2026-12-06） | 遠端桌面不在畫面上就叫回，邏輯見 `../runtime/OPERATION-DETAILS.md` §7 | 無 |
| `handle_battle_new2`（`STATUS_BATTLE`） | `items/todo-selfpvp-error-dialogs-not-clicked-in-battle-state-20261205.md`（2026-12-05） | 對戰錯誤框點掉回首頁，邏輯見 §7 | 無 |