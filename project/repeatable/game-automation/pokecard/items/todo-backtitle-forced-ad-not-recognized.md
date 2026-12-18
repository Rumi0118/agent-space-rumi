# TODO — account1 卡在全螢幕強制廣告（「江湖，我要玩真的!」），`BackTitle()` 既有廣告清單疑似認不得（2026-09-20發現）

## 現況

2026-09-20 01:40 左右，即時截圖（本機全螢幕截圖，非 `CapturePic` 共用資料夾）確認 account1 視窗停在遊戲標題畫面（「點擊畫面開始遊戲」字樣可見），但被一張**全螢幕第三方遊戲廣告**（「江湖，我要玩真的!」，武俠風格，有「立即下載」按鈕）完全蓋住。

**當下這不是一個正在卡住的事故**：account1 此時的 `Status` 是 `idle`（`handle_idle()` 本身不做任何事），代表它這輪已經完成自己的 self_pvp+daily-chain、正在等 account2 收尾，沒有任何自動化正在嘗試操作 account1 的畫面，所以廣告只是靜靜停在那裡沒被處理，**不影響當下進度**。

## 待查證（尚未確認，不是結論）

`BackTitle()`（`PokeCard.py` 343-364行附近）內建至少8種已知廣告畫面的偵測+關閉邏輯（`1787822134780.png`/`1780391987468.png`/`1780897946996.png`/`1779956013586.png`/`1779956094016.png`/`1789792800262.png`/`1788267355729.png`/`1789178531343.png`/`1780476935204.png`/`1782186046130.png`等）。抽查比對其中兩張（`1787822134780.png`是MUMU模擬器層級的CRIWARE小圖示，`1780391987468.png`是「繼續上次中斷對戰」文字對話框），**都跟這次「江湖」廣告的樣式對不上**，但沒有逐一核對完全部既有樣板圖，不能斷言這張廣告完全沒有被涵蓋到。

## 待裁示

1. 若之後 account1/account2 重新被排入自動化、且卡在這張廣告上（不是像這次一樣剛好是idle空等），才算真的卡住——屆時再進一步核對`BackTitle()`既有清單是否真的漏了這一款廣告，需要走`game-sikulix-template-recapture`SOP補新樣板圖。
2. 本項目前只記錄「有這個潛在風險存在」，不預設它一定會造成卡住，也不在沒有真實卡住案例前臆測性修改`BackTitle()`。

本項與「`RunSelfPVP(5)`後無條件`RebootRemote()`」（[done-runselfpvp-unconditional-reboot-workaround.md](done-runselfpvp-unconditional-reboot-workaround.md)）是兩個獨立問題，不合併討論——這次剛好都發生在同一晚，不代表兩者有因果關係。

## 2026-11-09 追加：實際查 183 張 BackTitle 逾時截圖＋核對 BackTitle 廣告清單

### 事實（截圖／原始碼證據）
- 掃 `Record\Detail\*_BackTitle_timeo.png`（09-30～11-09，共 183 張）。**確認有出現過全視窗第三方廣告**：「魔方寶貝 萬聖節快樂 立即下載」（金色美術圖＋頂端「ShortSergeant9768，你好！第 9 編」橫幅），蓋住 account2 的整個 MuMu 視窗，畫面在遊戲分頁內（分頁列的遊戲圖示＋✕ 仍在，不是另開分頁）。已看到的日期：10-14、10-15、10-29（15:09:34）、11-05（02:05:29）。這張圖上**看不到關閉用的 ✕**。
- 這張廣告跟 09-20 記的「江湖，我要玩真的!」**不是同一張**（江湖那張沒有在這 183 張裡找到）。
- 同一批截圖另有「應用程式有最新版本。請至商店下載。／無法更新的玩家請點這裡／前往商店」對話框，出現在 10-29、11-05、11-06、11-07、11-09；10-29 15:09 那張是 account1 顯示更新對話框、同時 account2 被魔方寶貝廣告蓋住。
- 11-09 15:55 逾時截圖：account1 是「取消對戰」確認框、account2 視窗是 Chromium 開的「Pokémon TCG Pocket 支援頁」（`app-ptcgp.pokemon-support.com`）；11-09 18:34 逾時截圖：account2 視窗是空白（載入中）。這兩張不是廣告，是別的覆蓋情況。
- `BackTitle()`（PokeCard.py:331–412）現有廣告／覆蓋清單，用樣板圖逐張看過：
  - `1785172034659.png`＝「MuMu商店」分頁（只在 `region` 為空時用）；`1790755161824/1790755102280`＝含「TRADING CARD GAME」字樣的覆蓋（點 -216,394 偏移後點 ☰ 圖示）；
  - 其餘 `1780391987468/1780897946996/1779956013586/1779956094016/1789792800262/1788267355729/1789178531343/1780476935204/1782186046130/1793960941610` 是遊戲內對話框（繼續對戰、開封結束遊戲、連線異常、選擇牌組、結束遊戲 OK），不是第三方廣告；
  - 4b 加的 `1794220000001/2`＝Google Play 分頁 ✕。
  - **沒有任何樣板圖對應「魔方寶貝」這張廣告，也沒有對應「應用程式有最新版本」對話框。**
- 結論（限於證據）：「BackTitle 廣告清單沒涵蓋魔方寶貝廣告」是**已證**（樣板圖與截圖逐張看過）；「江湖」那張有沒有涵蓋仍**未證**。

### 不能說
- 不能說魔方寶貝廣告是「強制」廣告或誰彈出來的（來源未知；頂端橫幅像 Google Play 遊戲登入提示，只是外觀，沒證據）。
- 不能說更新對話框跟廣告／Google Play 分頁有因果（只是同批截圖都有）。
- 不能說關閉方式：截圖上看不到 ✕，Android 返回鍵／點空白處能否關閉**沒有實機驗證**。
- 不能說「廣告造成停滯」的頻率：183 張逾時截圖中魔方寶貝只認得 4 張，其餘是別的原因；也沒統計過每張逾時對應的真正根因。

### 裁示結果(2026-11-09)
- 使用者原話：「問題還是沒有真的解決，現在廣告還是會出現，你還沒給我解決方案」。→ 決定：**這項不再只觀察**，要給解決方案並實作（走 `/game-fix`，快照先行，不合併其他項目）。方案細節見下一次詢問的結果；尚未動程式碼。
- 使用者再答（問「怎麼讓它自己關掉廣告」）：「廣告每次都不一樣，之後還會出現沒出現過的，找一個能夠通用的解決方法」。→ 決定：**不做逐張廣告樣板圖**，改找與廣告內容無關的通用處理（依「畫面不是已知狀態」判斷，而非認廣告）。設計尚在讀 BackTitle 逾時路徑與 log 中；仍未動程式碼。

### 2026-11-09 追加（續）：log 頻率與逾時路徑核對（供通用方案設計）
- 事實（NAS 封存 log，10-01～11-07 逐日計數）：`BackTitle ad found`（PokeCard.py:372–374 那條既有規則，樣板 `1790755161824`→`1790755102280`）幾乎每天都觸發，平常日約 19～50 次；明顯尖峰日：10-01=350、10-12=164、10-15=101、10-23=130、10-29=176（同日 `WhileForceBreak_Reboot`=8）；10-08 另有 `Close MUMUADV`=1150 次。`WhileForceBreak_Reboot` 10-01～11-07 共約 70 次，分散在 20 多天。
- 事實：11-05 02:05:29 那張魔方寶貝廣告截圖，是在 `EnterGame OPEN 129s`（02:05:27，遊戲剛開起來）之後 2 秒拍的；02:06:20 就出現一次 `BackTitle ad found`，之後流程繼續。→ 這張廣告在這次是**遊戲剛啟動時出現**、約一分鐘後被既有規則（或自行消失）處理掉，**不是**一直卡住到重開機。**哪個動作讓它消失沒有證據**（`ad found` 規則點的是哪個畫面位置我沒對照畫面驗證）。
- 事實（原始碼）：`BackTitle()` 逾時分支（:352–369）在**非 force** 時只有「`RunningCheck()` 找不到視窗」才會走 `RebootRemote`；視窗還在就只重設計時器、不升級。升級（關窗重開→重開機）只有 home 狀態的 `HOME_TIMEOUT`（20 分）會用 `force=True`（:1260–1264）。所以「畫面被不認得的東西蓋住、視窗仍在」且不在 home 狀態時，`BackTitle()` 本身沒有通用的升級路徑。
- 不能說：「不認得的廣告一定會造成停滯」（11-05 02:05 的案例一分鐘內就恢復）；「尖峰日的 ad found 次數＝廣告蓋住的次數」（是迴圈內每圈計一次，沒有逐次對照畫面）；「關窗重開能消掉廣告」（11-05 那張就是重開後才出現）；「返回鍵能關廣告」（無實機驗證）。
- 待裁示（通用方案，候選）：(a) 在 `BackTitle()` 加「不認廣告」的通用階梯：home 圖連續認不到且已知對話框都沒命中 → 先拍 `#DBG` 截圖 → 試 MuMu 返回鍵一次並記 log（`BackTitle generic: back key`）→ 再確認 home 圖；仍不行才沿用既有「關窗重開→重開機」。每階都寫 log，之後依 log 看哪一階真的有效再調整；(b) 只補「非 force 也升級」的時間門檻，不試返回鍵（最小幅度）；(c) 維持現狀、只觀察。
- 使用者裁示（2026-11-09，選「照這個做」）：走通用階梯 (a)——`BackTitle()` 認不到首頁時依序：拍 `#DBG` 截圖 → 試 MuMu 返回鍵並記 log → 確認首頁 → 仍不行才沿用「關窗重開→重開機」；每階寫 log。`待裁示` 已裁示。本項改走 `/game-fix`（第 5 輪，不與其他項目合併）；返回鍵有效與否須待廣告真實出現才能驗證，不能說已修復。

### 狀態（2026-11-09 19:45）：已裁示、尚未動程式碼
- 暫停原因：19:11 起 `RemoteRun_lock.txt` 被排程的 GF2／Nikke 腳本佔用（非本 session 的 java，不碰），無法單跑實機測試；SOP「時限內不部署未驗證改動」，所以 PokeCard.py **不先改**。
- 待鎖空後走 `/game-fix`：①新快照（現況含 4b，與 13:31 快照不同）；②實作通用階梯；③先在首頁實測「返回鍵」是否真的有反應（首頁按返回應跳出「離開遊戲？」類對話框，可當無廣告時的機制驗證）；返回鍵的實作方式（`type(Key.ESC)` 或點 MuMu 工具列返回圖示）**尚無證據**，要先在遠端機上看；④單跑→ExitAPP→清測試碼與截圖→寫回。

### 實作記錄（2026-11-17，`/game-fix --all pokecard`，通用階梯 (a)）
- 還原點：`D:\GameKnownGood\PokeCard\2026-11-17_1841\`（known-good 工具核可，有 11-17 完成標記證據，234 檔）。
- 改動（`PokeCard.py`）：
  - 新增常數 `BACKTITLE_BACKKEY_MISS_N=3`、`BACKTITLE_BACKKEY_MIN_SEC=60`、`BACKTITLE_BACKKEY_GAP_SEC=180` 與函式 `BackTitleGenericStep(acc, region)`（放在 `BackTitle` 之前）。
  - `BackTitle` 最後一行 `return False` 改成 `return BackTitleGenericStep(acc, region)`；首頁命中的兩處 `return True` 前都把 `acc["bt_miss"]` 歸零。既有規則、逾時→關窗重開→重開機（15 分鐘 escalation）原封不動，仍是最終升級路徑（規則 10）。
  - 階梯：連續 3 次 BackTitle 沒回首頁，且距第一次沒回首頁 ≥60 秒、距上次返回鍵 ≥180 秒 → `#DBG` 截圖 `_BTbackpre` → log `BackTitle generic: back key (miss xN)` → 點視窗標題列空白處（region+200,+25）取得焦點 → `type(Key.ESC)` → 10 秒內確認首頁 → log `BackTitle generic: home verify=...` → `#DBG` 截圖 `_BTbackpost`。
  - 設計理由（門檻）：BackTitle 在載入畫面／對戰中也會被叫到，單次沒回首頁不能直接按返回鍵。
- 驗證：Jython 編譯通過。**尚未實機**；鎖由 Nikke 持有（18:38 起，GF2／Ankulua 排隊），已啟動暫時測試腳本 `PokeCardTest.sikuli`（只量「首頁按 ESC 有沒有反應」，結束一定 BackTitle→ExitAPP→放鎖）一同排隊。
- 不能說：ESC 就是 MuMu 的返回鍵（待首頁實測）；階梯能關掉真實未知廣告（要等廣告真的出現且 log 出現 `BackTitle generic: back key` 後 `home verify=True`）。

### 單跑測試結果與調整（2026-11-17 晚，`/game-fix --all pokecard`，通用階梯 (a)）
- 測試方式：暫時腳本 `PokeCardTest.sikuli`（`PokeCard.py` 前 1687 行＋探測尾巴，只開 account1；EnterGame → 迴圈 `BackTitle` → 首頁標題列取焦點後 ESC ×2 → 前後截圖 → `ExitAPP()`、釋放鎖）。排隊等 Nikke／GF2／Ankulua 釋放鎖後 20:05 開跑，20:09:36 結束（鎖、java、遊戲畫面都已收）。
- 事實①（ESC 沒有可見效果）：首頁畫面 `_KEYpre`／`_KEY1post`（ESC 一次後）／`_KEY2post`（ESC 兩次後）三張畫面一致，**沒有跳出「離開遊戲？」之類對話框**（證據 [evidence/backtitle_esc_no_dialog_on_home_20261117.png](evidence/backtitle_esc_no_dialog_on_home_20261117.png)）。首頁包裹區當時仍有載入轉圈，不排除是載入中不接受返回。
- 事實②（階梯誤觸發）：20:09:12 log `BackTitle generic: back key (miss x3)`，截圖 `_BTbackpre`（20:09:10）是**一片空白＋轉圈圈＝遊戲開機載入中**（證據 [evidence/backtitle_generic_falsepositive_loading_20261117.png](evidence/backtitle_generic_falsepositive_loading_20261117.png)）；7 秒後 `home verify=1`（20:09:19），首頁是載入自己完成的，與 ESC 無法歸因。結論：原門檻（3 次、≥60 秒）在正常開機載入就會達到。
- 調整（`PokeCard.py`）：①`BACKTITLE_BACKKEY_MIN_SEC` 60 → **300**（實測開機載入就超過 60 秒；真正卡住的畫面 5 分鐘後仍認不到才按）；②`BackTitle` 在 `region` 為 None（遊戲重啟，走 EnterGame 分支）時把 `bt_miss` 歸零，避免跨次重啟累積。Jython 編譯通過。
- 6A 重複檢查（`dup-check.ps1 -Function BackTitle`）：4 筆 4 行×2 的重複全在使用者既有對話框規則（`BackTitle` 內 :429–446，樣板 `1780391987468`／`1780897946996`／`1779956013586` 等共用同一個 OK 鈕 `1780392001403`／`1779956027163`）。本次新增的 `BackTitleGenericStep` 無重複。**候選抽取（不改，規則 6）**：把「偵測圖→OK 鈕」成對規則抽成 `_dismiss(detect, ok)` 迴圈／表，重複 ≥4 次、差異僅圖檔名。
- 保留的 `#DBG`（保留理由）：`BackTitleGenericStep` 內 `_BTbackpre`／`_BTbackpost` 兩處截圖。階梯只會在「認不到首頁 ≥5 分鐘」時罕見觸發，之後唯一能判斷「是哪種畫面、按了返回鍵有沒有用」的證據就是這對前後截圖；等階梯自然觸發並判讀後再拔。
- 清理：測試資料夾 `PokeCardTest.sikuli`（183 檔）與測試截圖（`200910_BTbackpre`、`200920_BTbackpost`、`200921_KEYpre`、`200925_KEY1post`、`200929_KEY2post`）已複製到 `\<NAS-IP>\OldData\game-fix\pokecard\2026-11-17\`（檔數、位元組數一致，附 MANIFEST.txt）後刪除本機；兩張關鍵證據另存 `items/evidence/`。
- 不能說（**不寫「已修復」**）：ESC 是 MuMu 的返回鍵（首頁測不出，載入中也不確定）；階梯能關掉真實未知廣告（要等 log 自然出現 `BackTitle generic: back key` 且 `home verify=True`，並對照 `_BTbackpre`／`_BTbackpost`）；調整後 300 秒門檻在所有開機載入下都不誤觸發（只有一次樣本）。
- 後續（我的觀察工作，不是使用者待辦）：每次看 log 搜 `BackTitle generic`；自然出現時打開 `_BTbackpre`／`_BTbackpost` 判讀；若 ESC 在真實廣告上也無效，再評估 MuMu 工具列返回圖示（點擊）作為返回鍵的替代機制。
- 待裁示：無。

## 2026-11-18 /game-log-review：通用階梯（返回鍵）自然觸發 2 次——1 次無效、1 次有效
### 事實
- 11-17 實作的 `BackTitleGenericStep` 在 11-18 run 自然觸發 2 次（log 關鍵字 `BackTitle generic: back key (miss xN)`、`home verify=0/1`）：
  - **14:55:58** `back key (miss x7)` → 14:56:10 `home verify=0`（無效）。截圖 `145557_BTbackpre.png`／`145610_BTbackpost.png`：account1 視窗被 MuMu商店（Google Play 頁）分頁蓋住，前後畫面一致。之後 14:59:31 `find_games TIMEOUT` → `Reboot.bat`。這個畫面不是廣告，是商店分頁（見 [todo-mumu-store-window-covers-account2-startup-reboot.md](todo-mumu-store-window-covers-account2-startup-reboot.md) 11-18 節）。
  - **16:43:08** `back key (miss x5)` → 16:43:10 `home verify=1`（兩秒後回到首頁）。截圖 `164307_BTbackpre.png`／`164310_BTbackpost.png`：前＝錯誤對話框 `102-003-002`，後＝對話框已消失、回到遊戲畫面。
- `BackTitle ad found`（MuMu 強制廣告分支，已認得的那一種）11-18 全天出現 18 次（14:50:15、15:25:45 … 17:17:57），跨整個 run；沒有逐次對照畫面，不代表 18 次蓋住。
- 門檻實際值：`BACKTITLE_BACKKEY_MIN_SEC=300`（11-17 調整）下，14:55:58 與 16:43:08 都有越過門檻才按，沒有在正常開機載入時誤觸發（只有這兩個樣本）。
### 不能說
- 不能說 ESC 就是有效的返回鍵：16:43 那次對話框消失與 ESC 同時，但沒有「不按 ESC 是否也會消失」的對照；對話框也可能自己逾時消失。
- 不能說「返回鍵對未知廣告有效」：這兩次的畫面是商店分頁與錯誤對話框，都不是 11-05 02:05 那種不認得的廣告，這個 item 原始症狀（不認得的強制廣告）仍沒有自然樣本。
- 不能說階梯「已驗證」：2 個樣本、1 有效 1 無效、機制不同；本 item 不寫「已修復」。
### 待裁示
- 無新增（11-09 已裁示走通用階梯；後續仍是「看 log 判讀 `_BTbackpre`／`_BTbackpost`」）。商店分頁無效這筆的後續（階梯下一階要不要關商店分頁）已在 MuMu 商店 item 的 11-18 待裁示列出，不重複。
- `#DBG` `_BTbackpre`／`_BTbackpost` 仍保留：已看到 2 組樣本，但尚無「不認得的廣告」那一型；暫不拔。

### 2026-11-22 `/game-log-review pokecard`（第二輪）：14:25:37→14:31:51 兩個帳號 `home` 迴圈約 6 分鐘
#### 事實
- 14:25:37 `EnterGame OPEN 286s` 之後，兩帳號輪流 `Status: home` 約每 20 秒一圈，直到 14:31:51 account1 才 `enter`；期間 `BackTitle ad found`（14:26:03、14:27:51）、`BackTitle close GooglePlay tab`（14:26:22、14:28:10），14:31:15 `back key (miss x8)` → 14:31:27 `home verify=0`。
- 截圖 `143114_BTbackpre.png`（14:31:14）：account1 視窗上蓋著 Chromium 分頁（寶可夢客服頁 `app-ptcgp.pokemon-support.com`），底下是遊戲首頁；`143127_BTbackpost.png` 已存但這輪沒有打開。
- 14:31:29 account2 `home`、14:31:51 account1 `enter`，之後流程往下走。
#### 不能說
- 不能說客服頁是誰開的、為何出現（沒有 14:25–14:31 之間的畫面）。
- 不能說 `verify=0` 之後是返回鍵還是別的動作讓畫面回來（`BTbackpost` 沒開）。
- 不能說這跟 11-18 的 MuMu商店分頁是同一種；只有「瀏覽器分頁蓋住遊戲」這一點相似。
#### 待裁示
- 無新增（沿用既有：看 `_BTbackpre`／`_BTbackpost` 判讀）。這是第 3 筆「瀏覽器類分頁蓋住」樣本，`#DBG` 繼續保留。

## 已搬至（2026-12-05 領域規則掃描）

- agent/AGENT.md 規則 16
