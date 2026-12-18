# pokecard-friendclick-collection-page-split（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-friendclick-collection-page-split`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 個資已換成佔位符。

---

# pokecard-friendclick-collection-page-split

## Background（僅供閱讀脈絡，非 Contract 區塊，不受 doctrine #7 凍結）

> 2026-09-20 QA計畫審核第1輪（CHANGES REQUIRED D1/D2/D3阻斷、D4措辭）指出：拆分成3步FLOW後，`detect_stage()`反向掃描+`run_flow()`從`idx+1`開始執行的既有機制，會讓`ProcessFriendQueue`在`detect_stage()`偵測到`idx=1`時被**直接呼叫、完全跳過`EnterFriendListEntry`跟`EnterOthersCollectionPage`**——這條路徑在拆分前（第二步check恆假、`idx`永遠不可能是1）結構上不存在，是本次拆分**新引入**的執行路徑，且這條路徑目前會繞過`backtitle_ok`安全閘（只有`_enter_friend_list_entry()`會檢查它）。以下Background與Contract區塊已依審核意見修正。

2026-09-20 兩次即時卡住事故（記錄於 [pokecard/items/todo-remote-screen-frozen-card-detail-view.md](../../project/repeatable/game-automation/pokecard/items/todo-remote-screen-frozen-card-detail-view.md)）：兩帳號的`friend_click()`卡在一個顯示「長按卡牌看看吧！」提示的卡片預覽畫面，log完全停止寫入3分46秒以上，懷疑是`dragDrop()`對著非預期畫面做拖曳互動、卡住沒有返回。**這個事故的根因目前仍是「待查證」，本Contract不宣稱解決它**。

使用者看完現行`friend_click()`程式碼（`PokeCard.py` 751-846行附近，含2026-09-19剛完成的chunk化重構）後，指出一個獨立於根因調查、但直接相關的設計缺口：

```python
FLOW = [
    {
        "name": "EnterFriendListEntry",
        "check": lambda: bool(region.exists("1780840242900.png", 0)),
        "action": _enter_friend_list_entry,
    },
    {
        "name": "OpenOthersCollectionAndProcess",
        "check": lambda: False,   # ← 恆假，等於沒有PAGE check
        "action": _open_others_collection_and_process,
    },
]
```

第二個FLOW step的`check`寫死`lambda: False`——`detect_stage()`永遠無法主動判斷「現在是不是真的站在好友收藏頁面上」。真正的頁面到達標記`1780562135525.png`目前只被埋在`_open_others_collection_and_process()`內部當一次性探測用，不是FLOW層級的state。結果是：整個STATE系統沒有任何機制能偵測「目前畫面飄到非預期的地方」，`dragDrop()`就這樣對著任何畫面（包含今天觀察到的卡片預覽畫面）硬做拖曳互動。

這正是使用者一路要求的「PAGE-based STATE方法」（`common.run_flow()`/`detect_stage()`，每個step一個`{name, check, action}`，check是「到達下一個PAGE的穩定存在標記」）尚未落實完整的地方——2026-09-19那次Contract只重構了迴圈內部的chunk化邏輯，沒有動這一層FLOW step切分。

**本Contract明確定位為設計補完工程，不是根因修復**：不保證解決今天的「卡在卡片預覽畫面」事故（那個事故的根因待另外查證，可能需要調查`dragDrop()`本身在SikuliX裡是否有已知的卡住情境），只確保**未來**再遇到類似「飄到非預期畫面」的情況時，STATE系統至少有機會主動偵測到並觸發回收，不是像現在這樣完全沒有訊號、一路悶頭做到底。

## Contract        ← 執行前寫定，之後不得修改

objective: 把`friend_click()`的第二個FLOW step「OpenOthersCollectionAndProcess」拆成兩個完整的PAGE-based STATE：(1)「EnterOthersCollectionPage」——真正的PAGE check（用`1780562135525.png`存在與否判斷），action負責點擊`1780562096236.png`導覽進入；(2)「ProcessFriendQueue」——沿用2026-09-19已完成的chunk化拖曳迴圈設計（`FRIEND_CLICK_CHUNK_SIZE`、`acc["fc_dragged_total"]`跨呼叫持久化、(a)/(b)/(c)/(d)四分支、冪等捲動，這部分內部邏輯不變），但action開頭要**依序**做兩件事：①檢查`backtitle_ok[0]`——若為False直接回傳False（比照`_enter_friend_list_entry()`既有的guard語意，防堵QA第1輪指出的「`detect_stage()`偵測`idx=1`時繞過`backtitle_ok`安全閘直接呼叫本step」這條拆分後新出現的路徑）；②`backtitle_ok[0]`為True時，才重新確認`1780562135525.png`是否存在（沿用現行30秒等待，不縮短成零等待，避免正常轉場延遲被誤判成「非預期頁面」）——若不存在，視為「偵測到非預期頁面」，觸發`BackTitle(acc)`回收並回傳False（比照既有(d)分支「只在`fc_dragged_total`為0時才清空」的安全語意）。**本Contract明確不做**：不調查/修復今天「卡在卡片預覽畫面」事故本身的根因（該事故的根因調查另開todo/Contract處理，本次拆分是為了讓STATE系統未來有機會偵測到「非預期頁面」這種情境，不是說現行程式碼本身有跳過頁面確認的問題——現行`_open_others_collection_and_process()`本來就會先確認頁面才進拖曳迴圈，這次要防的是**拆分本身**若沒處理好`backtitle_ok`會新引入的繞過風險）；不修改`dragDrop()`本身的行為或SikuliX呼叫方式；不修改`FRIEND_CLICK_TIMEOUT`數值或`Game_run()`排程架構；不修改`EnterFriendListEntry`這個既有第一步的程式碼本身（已經是正確的PAGE-based state，不需要動，僅供`ProcessFriendQueue`參照同一個`backtitle_ok[0]`guard語意）；不修改`daily_get()`或其他函式。

inherits: `project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md`（方法論2：check-fallback雙重呼叫陷阱——新增的「EnterOthersCollectionPage」step有真正的check，不會落入這個陷阱；方法論4：PAGE到達標記的判準與`region=`參數保留教訓）、`plans/pokecard-friendclick-dailyget-state-precision-redesign/`（2026-09-19，本次要拆分的chunk化設計原始出處，(a)/(b)/(c)/(d)四分支與冪等捲動邏輯需逐一移植不得遺漏或改變語意）、`project/repeatable/game-automation/pokecard/items/todo-remote-screen-frozen-card-detail-view.md`（本次設計補完的起因事故，但不是本次要解決的根因）

targets:
  - project/repeatable/game-automation/pokecard/**
  - plans/pokecard-friendclick-collection-page-split/**

> 註：實際修改的遊戲原始碼 `PokeCard.sikuli/PokeCard.py` 位於另一個 git repo（`<DROPBOX-ROOT>\Game`），不受本 repo I-1 hook 保護，僅文字聲明、不列入 `targets`（比照既有先例）。

outcomes:
  - id: O1
    kind: audit
    statement: 逐行核對`friend_click()`現行實作（含2026-09-19 chunk化重構後的最新版本，不得沿用Background引用的舊行號）、`detect_stage()`/`run_flow()`的既有機制，設計出拆分後兩個PAGE step的精確規格，確保(a)/(b)/(c)/(d)四分支與冪等捲動邏輯在拆分後語意不變、`acc["fc_dragged_total"]`的歸零/保留時機不因拆分成兩步而改變，並**明確稽核拆分本身新引入的resume-skip路徑**（見下方(5)）。
    scope: >
      (1) 重新讀取`friend_click()`全函式現況，列出實際行號與現行`FLOW`陣列、`_open_others_collection_and_process()`的完整內容（不沿用Background的行號引用）；
      (2) 設計「EnterOthersCollectionPage」step的具體check/action：check用`region.exists("1780562135525.png", 0)`（零等待被動探測，比照方法論4判準——這是「預期會出現」但屬於FLOW步驟自身check的常態零等待探測，不需要`method="find"`那種失敗自動截圖，因為沒到那個階段本來就會找不到）；action要包含現行`common.pic_click("1780562096236.png", sec=30, delay=3, region=region)`那次嘗試+`common.CapturePic(...OCFail)`診斷截圖邏輯，逐一核對現行OCFail截圖的觸發條件在拆分後是否需要調整。**回傳值語意（第2輪QA E1指出的阻斷缺陷）**：現行783-784行`pic_click`不論成功與否都**沒有`return`**、直接往下繼續執行，是明確的non-fatal設計（原始碼780-782行註解：「這個點擊即使找不到也不視為失敗，仍然繼續往下嘗試」）——`EnterOthersCollectionPage.action()`拆成獨立FLOW step後，**不論這次`pic_click`成功與否都必須回傳`True`**，維持現行non-fatal語意，**不得**比照`_enter_friend_list_entry()`寫成`return common.pic_click(...)`（那樣會把non-fatal的一次嘗試變成`run_flow()`的致命gate，一旦這次Not Found就會讓`ProcessFriendQueue`完全不被執行，比拆分前更早放棄——09-19事故log的`19:06:36 Not Found: 1780562096236.png`就是這個情境曾經真實發生過的案例）；
      (3) 設計「ProcessFriendQueue」step的具體check/action：check維持`lambda: False`（沿用現行理由——佇列是否清空沒有廉價正向check，這部分不變）；action開頭依序新增兩個檢查，**兩者失敗時的處理方式不同、不得合併敘述**：①`backtitle_ok[0]`是否為True（見下方(5)）——**若為False，單純回傳False，不呼叫`BackTitle(acc)`、不改動`fc_dragged_total`**（這次呼叫的`_recover()`已經失敗過一次，guard的用意就是不要在明知recover失敗時又疊加一次BackTitle嘗試）；②只有①通過（`backtitle_ok[0]`為True）時，才`region.exists("1780562135525.png", 30)`重新確認頁面（**明確沿用現行30秒等待，不得改成零等待或其他秒數**，避免正常轉場延遲被誤判成非預期頁面）——**若②找不到，才是「偵測到非預期頁面」，比照現行(d)分支呼叫`BackTitle(acc)`並依`fc_dragged_total`是否為0決定要不要歸零**；
      (4) 核對(a)/(b)/(c)/(d)四分支與冪等捲動（`wheel(WHEEL_UP,20)`+`wheel(WHEEL_DOWN,5)`）邏輯在拆分後，哪些歸屬到新的「ProcessFriendQueue」step內部，哪些（如果有）需要移到「EnterOthersCollectionPage」，逐一列出對應關係；
      (5) **resume-skip路徑稽核（第1輪QA D1指出的核心風險）**：用`detect_stage()`（反向掃描找check為True的最後一步）+`run_flow()`（從`idx+1`開始執行`range`內所有step的action）的實際程式碼，逐步走查「`idx`被偵測為1」這個情境——這代表`EnterFriendListEntry`與`EnterOthersCollectionPage`兩步的action都不會被呼叫，`ProcessFriendQueue.action()`是這次呼叫裡**唯一**會執行的action。具體要回答：(a)這個情境在拆分前（第二步check恆假）是否可能發生（現有程式碼下`idx`永遠不可能是1，需佐證）；(b)拆分後這個情境何時會發生（例如`_recover()`已呼叫且`BackTitle(acc)`回傳False、但畫面仍殘留`1780562135525.png`標記，導致第二次`detect_stage()`判定`idx=1`）；(c)這個情境下`backtitle_ok[0]`的值是什麼、`EnterFriendListEntry`原本的guard為何救不到這條路徑；(d)明確結論：**`backtitle_ok[0]`guard必須加在`ProcessFriendQueue.action()`本身**（不是加在`EnterOthersCollectionPage`，因為`idx=1`情境下這一步同樣不會被呼叫，guard加在這裡形同虛設）。
    verification: >
      (1)實際行號需與重新讀取的結果一致；(2)(3)兩個新step的check/action都要有具體、可執行的規格描述（不是「待執行時再決定」），(2)的action回傳值需明確寫死「不論pic_click成功與否都回傳True」，(3)的兩個檢查順序、30秒等待秒數、以及①②各自失敗時的處理方式（①單純回傳False不呼叫BackTitle；②才是呼叫BackTitle的非預期頁面回收）均需分別明確寫死、不得合併敘述；(4)四分支與冪等捲動的歸屬需完整列出，不得遺漏任一分支；(5)(a)(b)(c)(d)四個子問題都要有具體答案並附程式碼依據（不是憑推測），(d)的guard歸屬結論需與O2 statement的實際設計一致。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      依O1規格，把`friend_click()`的`FLOW`陣列從現行2步改成3步：`EnterFriendListEntry`（程式碼逐字不變）、`EnterOthersCollectionPage`（新增，真PAGE check，action不論`pic_click("1780562096236.png",...)`成功與否都回傳`True`，維持現行non-fatal語意，不得寫成`return common.pic_click(...)`）、`ProcessFriendQueue`（重命名自`OpenOthersCollectionAndProcess`，內部邏輯依O1(3)(4)調整，action開頭依序新增兩個檢查，失敗處理方式不同：①`backtitle_ok[0]`guard檢查（O1(5)(d)結論：guard加在這一步，不是`EnterOthersCollectionPage`）——若為False，單純回傳False，不呼叫`BackTitle(acc)`、不改動`fc_dragged_total`；②只有guard通過才做的30秒等待重新確認`1780562135525.png`頁面標記——只有這一步找不到，才算「偵測到非預期頁面」，觸發`BackTitle(acc)`回收）。(a)/(b)/(c)/(d)四分支的既有安全語意（`fc_dragged_total`何時歸零/保留、何時觸發`BackTitle`）必須逐一對應到新設計裡，不得因為拆分而改變任何一條既有分支的判斷結果。直接編輯工作區實際檔案（folder mode），動手前依`AGENT.md`P1檢查PokeCard process是否正在跑，Evidence記錄檢查結果；用git-isolation手法隔離進commit，commit訊息需明確包含「設計補完、非根因修復」這句定位聲明（回應使用者對PAGE-based STATE完整性的具體指正）。push origin+nas，核對三方HEAD一致。更新`project/repeatable/game-automation/pokecard/agent/PROJECT.md`「Contract修復索引」新增一列；`STATE.md`「已完成索引」新增一列、新建對應`items/done-friendclick-collection-page-split.md`；更新`items/todo-remote-screen-frozen-card-detail-view.md`加一句說明「PAGE-based state設計缺口已補完，但這不代表今天事故的根因已解決，根因仍待查證」（不得刪除或標記該todo為已處理）。
    verification: >
      git diff只含`friend_click()`函式內部的FLOW拆分與相關helper調整，不含`FRIEND_CLICK_TIMEOUT`數值、`dragDrop()`呼叫方式、`Game_run()`排程邏輯的任何變動；`_enter_friend_list_entry()`函式本體程式碼需逐字核對與拆分前完全相同（不得順手調整）；需附一段書面模擬走查，逐一驗證(a)/(b)/(c)/(d)四分支在新的3步FLOW下，實際觸發的分支與拆分前完全一致（至少各舉一個具體情境例子）；額外驗證三個新情境：①「`detect_stage()`偵測`idx=1`、但`backtitle_ok[0]`為False」時，`ProcessFriendQueue.action()`是否真的在檢查頁面標記之前就先被guard擋下、直接回傳False（不觸發`BackTitle`重複呼叫，不做頁面校驗，也不改動`fc_dragged_total`）；②「`backtitle_ok[0]`為True但頁面標記重新確認30秒後仍找不到」時，是否正確觸發(d)分支既有回收邏輯，且不會誤觸(a)/(b)/(c)其他分支；③（第2輪QA E1）模擬「`1780562096236.png`點擊逾時Not Found、但`1780562135525.png`頁面標記其實已經存在」這個09-19實際發生過的情境，驗證`EnterOthersCollectionPage.action()`仍回傳`True`、`ProcessFriendQueue`確實會被繼續執行到，不會因為這次點擊Not Found就讓整條FLOW提前中止；commit訊息需包含「設計補完」與「非根因修復」對應字樣；`git show --stat`核對只有`PokeCard.py`一個檔案異動；commit已push且origin/nas/本地三方HEAD一致；工作區實際檔案內容與commit內容一致；PROJECT.md/STATE.md/done-*.md/todo-remote-screen-frozen-card-detail-view.md均已依上述要求更新。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: >
      下次PokeCard真實排程執行到`friend_click()`，核對：(a)正常情境下（佇列有東西可拖、或佇列本來就空），新的3步FLOW是否能正常走完，行為跟拆分前一致（不會因為多了一步而卡住或變慢）；(b)若這次執行真的再次遇到「非預期頁面」的情境，核對`ProcessFriendQueue`是否真的偵測到並觸發`BackTitle`回收，而不是像今天一樣悶頭卡住；若這次執行完全沒遇到(b)的情境，記為「未觸發，無法判定」，不算失敗。依賴下次真實排程，尚未發生前本outcome維持RED，誠實記錄。
    verification: 下次真實排程log與`0AutoLog\Detail\`資料夾內容，逐項核對上述兩點。

completion: all outcomes GREEN

## Evidence        ← 執行中／後才填

### P0. AGENT.md P1 process 存活檢查（動手編輯`PokeCard.py`之前）

執行時間：2026-09-20（本次執行開始）

```powershell
Get-CimInstance Win32_Process -Filter "Name='java.exe' or Name='javaw.exe'" | Select-Object ProcessId, CreationDate, CommandLine
```

結果：

```
ProcessId    : 4720
CreationDate : 2026/9/20 下午 01:33:16
CommandLine  : "C:\Program Files (x86)\Java\jre1.8.0_503\bin\javaw.exe" -jar "<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\SKL\sikulix.jar"
```

判讀（依AGENT.md P1判準「命令列有`-r ..\PokeCard.sikuli` = PokeCard正在執行中」）：這個javaw.exe命令列**沒有**`-r`參數，只是單純啟動`sikulix.jar`（SikuliX IDE本體，非folder mode排程執行），因此判定**PokeCard自動化目前沒有在跑**，可以安全直接編輯工作區`PokeCard.py`。

---

### O1. Audit（逐項自行重新核對，不沿用Background/使用者訊息既有敘述）

**(1) 重新讀取現況**：`friend_click()`實際定義在`PokeCard.py`第**751行**（非Background引用的舊行號，行號用`grep -n "^def friend_click"`重新核對），函式本體到第**845行**`return common.run_flow(FLOW, _recover)`結束（修改前）。內部結構：
- `region = acc["region"]`（763行）
- `backtitle_ok = [True]`（768行）+ `_recover()`（770-771行，`backtitle_ok[0] = BackTitle(acc)`）
- `_enter_friend_list_entry()`（773-776行）：`if not backtitle_ok[0]: return False`，否則`return common.pic_click("1780562075422.png", sec=30, delay=3, region=region)`
- `_open_others_collection_and_process()`（778-826行）：完整內容已逐行讀取確認，見下方(2)(3)(4)引用
- `FLOW`（828-844行，修改前2步）：
  ```python
  FLOW = [
      {"name": "EnterFriendListEntry", "check": lambda: bool(region.exists("1780840242900.png", 0)), "action": _enter_friend_list_entry},
      {"name": "OpenOthersCollectionAndProcess", "check": lambda: False, "action": _open_others_collection_and_process},
  ]
  ```
  第二步`check`確認為`lambda: False`（恆假），與Background描述一致，已用實際檔案內容核對，非抄述。

**(2) EnterOthersCollectionPage設計**：
- check：`region.exists("1780562135525.png", 0)`——零等待被動探測，比照方法論4判準（FLOW步驟自身check的常態零等待探測，不需要`method="find"`那種失敗自動截圖）。
- action：包含現行`common.pic_click("1780562096236.png", sec=30, delay=3, region=region)`一次嘗試 + `common.CapturePic("{}_{}OCFail"...)`診斷截圖（原783-784行邏輯逐字保留），**不論`pic_click`成功與否都回傳`True`**——不得寫成`return common.pic_click(...)`。
- **回傳值語意查證**：原始碼783-784行`pic_click`呼叫確實**沒有`return`陳述式**，`if not ...: CapturePic(...)`是唯一的條件分支，往下直接繼續執行`m = region.exists(...)`，證實這是non-fatal設計（原始行內註解「這個點擊即使找不到也不視為失敗，仍然繼續往下嘗試」）。
- **09-19事故log查證**（`<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\PokeCard_2026-09-19_Log.txt`，非只看主log）：實際搜尋確認第1939行存在
  ```
  19:06:36_[pic_click][exist] Not Found: 1780562096236.png
  ```
  往下（log為新到舊排列，時間需反向讀）核對上下文（1925-1943行）：19:06:01「unknown after recover, start from step 0」→19:06:02「run EnterFriendListEntry」→19:06:05「Found: 1780562075422.png」→19:06:05「run OpenOthersCollectionAndProcess」→19:06:36「Not Found: 1780562096236.png」→19:07:07「OpenOthersCollectionAndProcess fail」（約31秒後，時間差與`region.exists(...,30)`的30秒等待吻合）→19:07:08新一輪呼叫→19:07:13「Found: 1780562075422.png」→19:07:21「Found: 1780562096236.png」（下一次呼叫兩個pic_click都成功）。這筆真實紀錄顯示：click Not Found後函式**沒有立即中止**，而是接著跑完30秒的頁面標記重新確認，兩者都失敗才觸發`fail`——**結構上**證實了non-fatal設計（click失敗不直接return），但這筆特定log沒有出現「click Not Found、頁面標記卻已存在」的組合（本log中兩者同時失敗）；O2驗證要求的③號情境（點擊Not Found但頁面標記已存在）在現行程式碼下**理論上可能發生**（兩者是各自獨立的探測，沒有因果強制），但這次log巧合是兩者一起失敗，不構成③號情境的直接log佐證，③號情境改用書面模擬走查驗證（見下方O2驗證）。

**(3) ProcessFriendQueue設計（重命名自`_open_others_collection_and_process`）**：
- check：維持`lambda: False`（原因不變：佇列是否清空沒有廉價正向check）。
- action開頭依序兩個檢查，**明確分開**：
  - ①`backtitle_ok[0]`是否為`True`——**若為`False`，單純`return False`，不呼叫`BackTitle(acc)`、不改動`fc_dragged_total`**。
  - ②只有①通過才做：`region.exists("1780562135525.png", 30)`（30秒等待，不縮短）重新確認頁面——**若找不到，才是「偵測到非預期頁面」**，比照現行(d)分支邏輯（`fc_dragged_total`為0才維持0）呼叫`BackTitle(acc)`並回傳`False`。
- 其餘chunk化拖曳迴圈（hover/wheel冪等捲動、(a)/(b)/(c)分支）逐字沿用原789-826行邏輯，不變。

**(4) 分支/冪等捲動歸屬列表**（逐一列出，無遺漏）：

| 邏輯 | 拆分後歸屬 |
|---|---|
| 一次性導覽點擊`1780562096236.png`+`OCFail`診斷截圖 | `EnterOthersCollectionPage.action()` |
| 頁面標記`1780562135525.png`30秒重新確認 | `ProcessFriendQueue.action()`（guard②） |
| (d) 頁面確認失敗→`BackTitle`+視`fc_dragged_total`決定歸零 | `ProcessFriendQueue.action()` |
| 冪等捲動 `hover`+`wheel(WHEEL_UP,20)`+`wheel(WHEEL_DOWN,5)` | `ProcessFriendQueue.action()` |
| chunk迴圈本體（`FRIEND_CLICK_CHUNK_SIZE`次） | `ProcessFriendQueue.action()` |
| (a) 佇列清空+`fc_dragged_total`>0→歸零+`FCDone`截圖+回傳`True` | `ProcessFriendQueue.action()` |
| (c) 佇列找不到+`fc_dragged_total`==0→`BackTitle`+歸零+回傳`False` | `ProcessFriendQueue.action()` |
| (b) chunk上限到達，佇列仍在→回傳`False`，不呼叫`BackTitle`/不歸零 | `ProcessFriendQueue.action()` |
| chunk耗時監控`loop_start_time`計時+長耗時log | `ProcessFriendQueue.action()` |

結論：沒有任何既有分支或冪等捲動邏輯移到`EnterOthersCollectionPage`；後者只新增了一個真PAGE check，action範圍縮小成單一次導覽嘗試。

**(5) resume-skip路徑稽核（用實際`detect_stage()`/`run_flow()`程式碼逐步走查，`common.py` 727-769行）**：

```python
def detect_stage(FLOW):
    for i in reversed(range(len(FLOW))):
        step = FLOW[i]
        checker = step.get("check", step["action"])
        if checker():
            return i
    return -1

def run_flow(FLOW, recover):
    idx = detect_stage(FLOW)
    if idx == -1:
        recover()
        idx = detect_stage(FLOW)
    for i in range(idx + 1, len(FLOW)):
        step = FLOW[i]
        if not step["action"]():
            return False
    return True
```

- **(a) 拆分前是否可能發生`idx=1`**：拆分前2步FLOW，index1是`OpenOthersCollectionAndProcess`，其`check`寫死`lambda: False`。`detect_stage()`用`reversed(range(2))`，先檢查`i=1`：`checker()`固定回傳`False`，永遠不會在`i=1`時`return i`；掃描必然continue到`i=0`。**結構上`idx`不可能等於1**（`i=1`的checker恆假，`return i`那行程式碼在`i=1`時永遠不會被執行到）——不是機率低，是完全不可達的路徑，已用程式碼邏輯本身（非執行觀察）證實。
- **(b) 拆分後何時會發生`idx=1`**：拆分後index1是新的`EnterOthersCollectionPage`，`check = lambda: bool(region.exists("1780562135525.png", 0))`——這是**真**check，會依畫面實際狀態變化。情境範例：第一次`detect_stage()`呼叫時所有check都為`False`（`idx=-1`，畫面在未知狀態）→`run_flow()`呼叫`recover()`→`_recover()`執行`backtitle_ok[0] = BackTitle(acc)`，這次`BackTitle(acc)`因故回傳`False`（例如317-344行`BackTitle()`內部進入`reboot_count`升級分支或其他失敗路徑回傳`False`，但畫面實際上已經停在（或漂到）顯示`1780562135525.png`的頁面——`BackTitle()`回傳值只反映它自己的成功判準，不代表畫面沒有變化）→`run_flow()`緊接著再呼叫一次`detect_stage(FLOW)`，這次`EnterOthersCollectionPage.check()`偵測到`1780562135525.png`存在→`return 1`→`idx=1`。
- **(c) 此情境下`backtitle_ok[0]`的值、`EnterFriendListEntry`的guard為何救不到**：`backtitle_ok[0]`此時是`False`（上一步`_recover()`剛設定，尚未有機會被任何其他呼叫改回`True`）。`run_flow()`的`for i in range(idx+1, len(FLOW))`在`idx=1`時是`range(2,3)`，**只會呼叫`FLOW[2]["action"]`（`ProcessFriendQueue.action`）**，`FLOW[0]`（`EnterFriendListEntry`）與`FLOW[1]`（`EnterOthersCollectionPage`）的`action`**都不會被呼叫**——`_enter_friend_list_entry()`裡的`if not backtitle_ok[0]: return False`guard程式碼本身完全沒有執行機會，跟`backtitle_ok[0]`的實際值無關，這條guard在這次呼叫裡是死碼。
- **(d) 結論**：`backtitle_ok[0]`guard必須加在`ProcessFriendQueue.action()`本身。加在`EnterOthersCollectionPage`同樣無效——`idx=1`時`FLOW[1]`的action也不會被呼叫，range從`idx+1=2`開始，跳過了index0與index1兩步。這個結論已用O2實際程式碼採用（見下方O2）。

**findings（含disposition）**：

| # | finding | disposition |
|---|---|---|
| F1 | 拆分前`idx=1`結構上不可達，拆分後`EnterOthersCollectionPage`的真check使其變為可達，且會在`backtitle_ok[0]=False`時完全繞過兩個既有guard點 | fix（O2已加guard①） |
| F2 | `_open_others_collection_and_process()`現行783-784行`pic_click`為non-fatal設計（無`return`），沿用到`EnterOthersCollectionPage.action()`時必須明確回傳`True`，不得改成致命gate | fix（O2已依此實作） |
| F3 | (d)分支「只在`fc_dragged_total`為0時才清空」那行程式碼本身是no-op寫法（`if x==0: x=0`），但這是現行既有語意（保留非0值），拆分不應更動其行為 | accept（逐字沿用，不視為需要修正的bug，非本Contract範疇） |
| F4 | 09-19事故log查到的實際案例（19:06:36 Not Found）是點擊與頁面確認**同時失敗**，不是O2驗證③要求的「點擊失敗但頁面標記已存在」組合；③號情境目前只能用書面模擬驗證，沒有現成log佐證 | accept（如實記錄，不勉強聲稱有log佐證；不影響O2實作正確性，因為程式碼本身結構已保證non-fatal語意與log是否恰好出現這個組合無關） |

---

### O2. Fix（依O1規格修改`friend_click()`）

**動手前確認**：P0 process檢查已完成（見上方），確認安全後直接編輯工作區`<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCard.sikuli\PokeCard.py`。

**實作內容**（新FLOW，3步）：

```python
FLOW = [
    {"name": "EnterFriendListEntry", "check": lambda: bool(region.exists("1780840242900.png", 0)), "action": _enter_friend_list_entry},
    {"name": "EnterOthersCollectionPage", "check": lambda: bool(region.exists("1780562135525.png", 0)), "action": _enter_others_collection_page},
    {"name": "ProcessFriendQueue", "check": lambda: False, "action": _process_friend_queue},
]
```

`_enter_others_collection_page()`：
```python
def _enter_others_collection_page():
    if not common.pic_click("1780562096236.png", sec=30, delay=3, region=region):
        common.CapturePic("{}_{}OCFail".format(time.strftime('%H%M%S'), account_name))
    return True
```

`_process_friend_queue()`（guard部分，其餘chunk迴圈邏輯逐字沿用原`_open_others_collection_and_process()`789-826行）：
```python
def _process_friend_queue():
    if not backtitle_ok[0]:
        return False
    m = region.exists("1780562135525.png", 30)
    if not m:
        if acc.get("fc_dragged_total", 0) == 0:
            acc["fc_dragged_total"] = 0
        BackTitle(acc)
        return False
    # ...（hover/wheel冪等捲動 + chunk迴圈(a)/(b)/(c)分支，逐字沿用）
```

`_enter_friend_list_entry()`**逐字核對**：拆分前後兩份程式碼（773-776行 vs 新版同段）byte-diff結果為**完全相同**，未被順手調整。

**書面模擬走查**（O2 verification明確要求，逐一驗證(a)/(b)/(c)/(d) + 三個新情境，共7種情境）：

1. **(a) 佇列標記確認消失、`fc_dragged_total`>0**：假設此次呼叫guard①②皆已通過（`backtitle_ok[0]=True`、頁面標記存在），進入chunk迴圈第N次疊代：`region.exists(Pattern(...).targetOffset(344,403), 3)`為`False`（卡片項目已被拖完）、`acc.get("fc_dragged_total",0)`為正值（先前疊代已累積）→執行`acc["fc_dragged_total"]=0`、`CapturePic("...FCDone")`、`return True`。`run_flow()`收到`step["action"]()`為`True`，`for`迴圈跑到`i=2`（最後一步）後自然結束，`run_flow()`整體`return True`，`friend_click()`回傳`True`。**跟拆分前完全一致**（拆分前同一段程式碼在`_open_others_collection_and_process()`內部，`run_flow()`的`for i in range(idx+1,2)`同樣只跑到`i=1`後結束回傳`True`，外部可觀察行為相同）。
2. **(b) chunk上限到達，佇列標記仍在**：`for _ in range(FRIEND_CLICK_CHUNK_SIZE)`跑滿8次，每次都命中`region.exists(...)`為真（有卡片可拖）或不觸發else分支，迴圈自然結束，落到`if time.time()-loop_start_time>500: ...`（可能觸發長耗時log，不影響流程），最後`return False`（不呼叫`BackTitle`、不歸零）。`run_flow()`收到`False`→寫"ProcessFriendQueue fail"log→`run_flow()`回傳`False`→`friend_click()`回傳`False`。下一次呼叫`friend_click()`時，因為畫面仍停在收藏頁（`1780562135525.png`仍存在），`detect_stage()`會偵測到`EnterOthersCollectionPage.check()`為`True`→`idx=1`→`run_flow()`從`range(2,3)`直接呼叫`ProcessFriendQueue.action()`，跳過重新點擊導覽（因為已經在頁面上，這正是PAGE-based STATE設計要達到的效率——不是bug）。**跟拆分前一致**：拆分前同樣是`return False`不觸發BackTitle不歸零，下次呼叫`_open_others_collection_and_process()`會重新執行一次導覽點擊（多餘但無害的操作），拆分後省略了這次多餘點擊，行為結果一致、效率更好。
3. **(c) 累計仍是0、佇列標記找不到**：chunk迴圈第一次疊代`region.exists(...)`為`False`且`acc.get("fc_dragged_total",0)==0`→呼叫`BackTitle(acc)`、`acc["fc_dragged_total"]=0`、`return False`。`run_flow()`收到`False`→回傳`False`→`friend_click()`回傳`False`。**跟拆分前一致**（同一段程式碼邏輯，只是現在被guard①②包在外層，這次情境假設guard①②皆已通過，所以外層guard不影響這個分支本身的判斷結果）。
4. **(d) 頁面確認失敗（guard②本身）**：`backtitle_ok[0]=True`（guard①通過）、`m = region.exists("1780562135525.png", 30)`30秒後仍為`False`（頁面未到達）→`if acc.get("fc_dragged_total",0)==0: acc["fc_dragged_total"]=0`（no-op，若非0則保留）→`BackTitle(acc)`→`return False`。`run_flow()`→`friend_click()`回傳`False`。**跟拆分前一致**：拆分前同一段程式碼結構完全相同，只是現在多了guard①在它之前（這次guard①通過，不影響這個分支的判斷本身）。
5. **①guard①失敗（`backtitle_ok[0]=False`）**：情境見O1(5)(b)——`detect_stage()`判定`idx=1`，`run_flow()`只呼叫`ProcessFriendQueue.action()`。進入`_process_friend_queue()`第一行`if not backtitle_ok[0]: return False`立即成立，函式在**進行任何頁面確認之前**就直接`return False`——不呼叫`region.exists(...)`（不做30秒等待）、不呼叫`BackTitle(acc)`（不疊加一次已知會失敗的recover嘗試）、`fc_dragged_total`完全未被觸碰。`run_flow()`收到`False`→`friend_click()`回傳`False`。**驗證通過**：guard①確實在頁面確認之前擋下，不觸發重複`BackTitle`，不動`fc_dragged_total`。
6. **②guard②失敗（guard①通過，頁面重新確認30秒後仍找不到）**：`backtitle_ok[0]=True`（guard①通過，例如這是`idx=-1`→`recover()`成功→`idx`變成0或維持-1從頭跑、或`idx=1`但這次`BackTitle`剛好成功的情境），進入`m = region.exists("1780562135525.png", 30)`，30秒等待後仍為`False`→觸發(d)分支：視`fc_dragged_total`決定是否歸零（no-op語意不變）→`BackTitle(acc)`→`return False`。**驗證通過**：guard②失敗的處理路徑就是既有(d)分支，不會誤觸(a)/(b)/(c)（那三支都在`m`為真、進入chunk迴圈後才可能發生，`m`為假時直接在迴圈外`return False`，不會執行到`for`迴圈本體）。guard①與guard②的失敗處理**明確不同**：guard①失敗不呼叫`BackTitle`，guard②失敗才呼叫`BackTitle`——兩者在新程式碼裡是兩個獨立的`if`區塊，不會被誤合併。
7. **③（第2輪QA E1情境）點擊`1780562096236.png`逾時Not Found，但`1780562135525.png`頁面標記其實已存在**：`_enter_others_collection_page()`執行`common.pic_click("1780562096236.png", sec=30, delay=3, region=region)`逾時回傳`False`→觸發`CapturePic("...OCFail")`診斷截圖→**接著執行`return True`**（不受`pic_click`失敗影響，程式碼裡沒有任何提前`return False`的路徑）。`run_flow()`收到`EnterOthersCollectionPage.action()`回傳`True`→繼續執行`for`迴圈下一輪`i=2`，呼叫`ProcessFriendQueue.action()`——`_process_friend_queue()`正常執行：guard①（假設`backtitle_ok[0]=True`）通過→guard②`region.exists("1780562135525.png", 30)`因為頁面標記其實已經存在，幾乎立即回傳真值（不需要等滿30秒）→繼續往下執行冪等捲動+chunk迴圈，跟正常情況完全一樣。**驗證通過**：`EnterOthersCollectionPage.action()`確實回傳`True`，`ProcessFriendQueue`確實被繼續執行到，不會因為這次點擊Not Found就讓整條FLOW提前中止——这正是O1(2)裡強調「不得寫成`return common.pic_click(...)`」要防堵的情境，新程式碼已正確處理。

**git diff範圍驗證**：見上方「git-isolation commit」段落，`git show --stat`確認只有`PokeCard.py`一個檔案異動，`43 insertions(+), 12 deletions(-)`，diff內容逐行核對只涉及`friend_click()`函式內部（見下方完整diff），不含`FRIEND_CLICK_TIMEOUT`、`dragDrop()`呼叫方式、`Game_run()`排程邏輯的任何變動。

---

### git-isolation commit 記錄（game-automation repo：`<DROPBOX-ROOT>\Game`）

**背景**：工作目錄`PokeCard.py`當時已有大量與本Contract無關的既有WIP（`git diff --stat`顯示73 insertions/31 deletions，涵蓋`pool_target`/`pool_team_check`/`pool_team_select`切換、`self_pvp_win`旗標互換、`BATTLE_RESULT_TIMEOUT`/`BATTLE_FORCE_TIMEOUT`/`Battle_Return_TIMEOUT`常數提取、`BackTitle()`廣告清單擴充、`PersonalEnterLimit()`/`WheelToTarget`座標更新、`daily_reward()`任務頁導覽條件式跳過、`__main__`收尾註解行移除），比照先例採git-isolation手法只隔離`friend_click()`這一段。

**步驟**：
1. `git show HEAD:Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py` 取HEAD乾淨副本（HEAD blob `632f9c7`，1424行）到scratchpad `base_HEAD.py`。
2. 複製為`isolated_target.py`，用與工作區檔案**完全相同**的Edit操作（同一組old_string/new_string）套用到這份乾淨副本上（`friend_click()`在乾淨副本中的行號是739，與工作區771/751的差異純粹來自前面其他WIP行數位移，函式內容本身核對一致）。
3. `diff -u base_HEAD.py isolated_target.py`確認只有friend_click段落的43插入/12刪除，逐行核對與O2「實作內容」段落描述完全吻合。
4. `git hash-object -w isolated_target.py` 建立新blob `1b93e7b65d05c83d7501220e1fcf83ac142d237a`。
5. `git update-index --cacheinfo 100644 1b93e7b... Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py` 只暫存這個blob；`git diff --cached --stat`確認暫存區只有這一個檔案的43插入/12刪除異動。
6. **commit時刻意不加pathspec**（比照`pokecard-runselfpvp-conditional-reboot`先例踩過的地雷，該次加pathspec會讓工作區當下內容覆蓋掉已隔離的index）：`git commit -m "..."`，產出commit **`94f65ec`**。
7. `git show --stat 94f65ec`核對：**只有`PokeCard.py`一個檔案異動，43 insertions(+), 12 deletions(-)**，與隔離後的index完全吻合。
8. 驗證commit後工作區實際檔案未受影響：`git diff --stat`顯示剩餘工作區差異變成30 insertions/19 deletions（=原73/31減去本次commit的43/12，數字吻合，證實commit精確切走了friend_click段落，沒有多切或少切任何一行其他WIP）；額外用`awk`從工作區實際檔案抽出`friend_click()`函式本體，與`git show HEAD:...`取出的新HEAD版本逐行`diff`，結果**完全相同（IDENTICAL）**，證實工作區實際檔案（folder mode下次啟動會讀到的版本）與commit內容一致。

**push與三方HEAD核對**：
```
git push origin main   # 36a7f3e..94f65ec
git push nas main      # 36a7f3e..94f65ec
git rev-parse HEAD origin/main nas/main
# 94f65ece18acbea06d473ebc43d68c67ff3c0a18（三者皆相同）
```
三方（本地/origin `git@github.com:<GITHUB-ACCOUNT>/game-automation.git`/nas `<NAS-WORK-SHARE>/claude-game-automation.git`）HEAD一致，commit `94f65ec`已確認push成功。

---

### workflow-backup repo commit 記錄（本repo，兩個commit，比照先例拆分）

**已知風險與處理**：本repo工作目錄有多個並行session共用同一個git index（MEMORY: `feedback_git_shared_index_concurrency`）。第一次嘗試commit Contract檔案時，`git status --short`顯示`project/repeatable/game-automation/nikke/items/todo-2026-09-17-logcheck-fails.md`與`todo-f13-residual-followups.md`兩個檔案是**已被其他session暫存的刪除**（`D ` 前綴，非`git add`造成），`git add <本次檔案>` + 不帶pathspec的`git commit`意外把這兩個無關的刪除也一併打包進commit（`063c685`，3 files changed）。**發現後立即核對`git branch -r --contains 063c685`確認尚未push到任何remote（安全）**，`git reset --soft HEAD~1`撤銷（保留index原狀），改用**帶pathspec**的`git commit -m "..." -- <本次檔案路徑>`重做（**與game-automation repo的地雷方向相反**：那邊index是手動隔離出的乾淨blob、pathspec會用工作區覆蓋掉它；這裡index是別的session合法暫存的內容，pathspec才能只挑出本次真正要commit的路徑、不動其他人的暫存），確認`git status --short`顯示那兩個檔案的`D `暫存狀態原封不動保留給該session。

**Contract commit**：`29acc04`（`plan: pokecard-friendclick-collection-page-split Contract（4輪QA審核核准）`），`1 file changed, 74 insertions(+)`，只有Contract檔案本身（此時Evidence段落仍是空的，符合「Contract commit先於Evidence commit」慣例）。

**Evidence + docs commit**：見下方（本次收工前執行，commit hash另外記錄）。

---

### O3. 真實排程驗證

**狀態：RED（誠實記錄，依賴下次真實觸發，不勉強判定GREEN）**

尚未發生下一次PokeCard真實排程執行到`friend_click()`。依Contract定義：
- (a) 正常情境下3步FLOW是否正常走完、不卡不變慢——未觀察，待下次真實排程。
- (b) 若真的再次遇到「非預期頁面」，`ProcessFriendQueue`是否偵測到並觸發`BackTitle`回收——未觀察，待下次真實排程；若這次執行完全沒遇到這個情境，依Contract定義記為「未觸發，無法判定」，不算失敗。

驗證方式（待下次執行後補）：`0AutoLog\Detail\PokeCard_*_Log.txt`與主log逐項核對上述兩點。

---

### Outcome狀態總結

| Outcome | 狀態 |
|---|---|
| O1 | GREEN（audit完整執行，5項scope逐一核對，findings F1-F4已記錄disposition） |
| O2 | GREEN（fix已實作、書面模擬走查7種情境完成、commit `94f65ec`已push三方HEAD一致、docs已更新） |
| O3 | RED（誠實記錄，依賴下次真實排程） |

`completion: all outcomes GREEN` 尚未達成（O3為RED）——這是Contract設計本身的預期狀態（O3明確定義為「依賴下次真實排程」），不代表O1/O2有缺失。
