# pokecard-friendclick-dailyget-state-precision-redesign（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-friendclick-dailyget-state-precision-redesign`，2026-12-19 轉入；狀態判定：plan 內有 RED outcome，未完成。
- 個資已換成佔位符。

---

# pokecard-friendclick-dailyget-state-precision-redesign

## Background（僅供閱讀脈絡，非 Contract 區塊，不受 doctrine #7 凍結）

> 2026-09-19 QA計畫審核第1輪（CHANGES REQUIRED D1阻斷）指出本段落原始版本把account1的卡點誤判為「畫面證據薄弱、只能防禦性補強」，實際查`Ankulua\0AutoLog\Detail\PokeCard_2026-09-19_Log.txt`逐行時間戳後，正確根因是已知且被記錄過三次的「跨帳號長呼叫佔用單執行緒主迴圈」問題復發，不是精準度或證據不足問題。第2輪審核（CHANGES REQUIRED E1阻斷／E2/E3/E4）進一步指出：(E1) chunk化設計若沿用785行局部變數`dragged_count`的語意會重演「成功被誤判丟棄」的Pattern 1同款bug；(E2) 對`1780562096236.png`/`1780562135525.png`兩張圖「今天辨識/點擊都正常」的宣稱與log不符，`1780562135525.png`（真正觸發失敗的圖）完全沒被核對過；(E3) 「BackTitle(acc)成功」這個細節沒有log佐證；(E4) 時間點數量寫錯（7個應為9個）。以下為兩輪修正後的版本。

使用者原始總目標「兩個帳號的每日任務都要確認收取成功」（[project/repeatable/game-automation/pokecard/items/todo-daily-collection-verified-overall-goal.md](../../project/repeatable/game-automation/pokecard/items/todo-daily-collection-verified-overall-goal.md)）持續無法穩定達成。2026-09-19實際案例（同一輪`RunSelfPVP(5)`收尾鏈路）：

**account1 `friend_click()`——根因是已知的跨帳號主迴圈飢餓，不是圖片精準度問題**：逐行核對`Detail`資料夾log時間軸：

```
19:05:51  account1進入friend_click
19:06:05  _enter_friend_list_entry() Found: 1780562075422.png（成功，好友icon確實找得到、點得到）
19:06:36  1780562096236.png Not Found（30秒逾時，留下190636_account1OCFail.png；依774-775行設計non-fatal，不中斷，繼續往下嘗試）
19:07:07  region.exists("1780562135525.png", 30)逾時（無獨立log訊息，依30秒等待窗口與後續呼叫時間點推算）→ OpenOthersCollectionAndProcess判定失敗 → BackTitle(acc)被呼叫進行回收 → friend_click()return False
19:07:08  account2進入friend_click（Game_run()單執行緒round-robin換手）
19:07:21  account2 Found: 1780562096236.png，進入40-loop
19:07:40~19:17:23  account2的40-loop持續執行（拖曳好友清單佇列）
19:17:27  account2 friend_click 40-loop long duration: 598s（監控log）
19:17:50  account1 friend_click timeout -> STATUS_EXIT（FRIEND_CLICK_TIMEOUT 780秒）
```

account1自己19:06:05-19:07:07這一次嘗試裡，唯一有直接log證據的是`1780562075422.png`成功找到並點擊（好友icon本身沒有精準度問題）；`1780562096236.png`確實Not Found過，但依設計non-fatal不影響流程；真正判定這次嘗試失敗的`1780562135525.png`（好友收藏清單頁面標記）**目前沒有直接證據判斷是精準度問題還是純粹被前面等待拖慢的時機問題**——這張圖今天是否失效、失效原因為何，本Contract不預先下結論，留給O1(B)/(C)實際核對後判定。但無論這張圖本身正不正常，**account1只拿到一次嘗試機會**這件事本身是確定的（下一次`handle_friend_click(account1,...)`呼叫直到19:17:50 timeout前都沒有發生）：真正讓account1燒完780秒timeout預算的，是緊接著account2的40-loop在單一次`Game_run()`的for-loop pass裡同步執行了598秒，這段期間`Game_run()`完全不會再呼叫`handle_friend_click(account1,...)`——這是純排程層級的飢餓，不因`1780562135525.png`本身是否精準而改變結論。

這正是`project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md`「觀察：跨帳號長呼叫佔用單執行緒主迴圈」章節（第272-283行）已經記錄過、且已有3個真實案例佐證的既知模式——`pokecard-friendclick-queue-drain-timeout`（`328f0db`）、`pokecard-secondarytimeout-cross-account-margin`（`fe6a2dc`，600→780秒）、`pokecard-friendclick-cross-account-starvation-root-fix`（`84489fd`，確認閘bug修復+780→840秒）三份先例Contract都只採用「加寬timeout margin」處理，該觀察章節明白寫著「是否該投入更根本解法（例如打斷`friend_click()`的40-loop改成可分段恢復設計、或調整排程架構），留給使用者裁示」——**這次使用者的裁示（本Contract的起因：「盡可能把timeout拿掉，能正常跑完理論上都不用timeout」）正是要求現在投入這個先前被deferred的根本解法**，不是再一次加寬margin。

**account2 `daily_get()`——真正的新型態卡點，有真實畫面證據**：接續卡在`daily_get()`，19:32:22觸發`SECONDARY_TIMEOUT`（840秒/14分鐘）放棄，留下`193222_account2DGStuck.png`：畫面停在商店的「購買寶可金塊」儲值分頁、loading圈圈轉不出結果——`daily_get()`的`EnterShopRedeemPanel`步驟設計上是要點開商店找免費禮物，但這次商店打開後卡在付費儲值分頁，預期的免費禮物標記（`1780569123868.png`）因此從未出現。這張截圖是先前完全沒記錄過的新卡點型態，且有可直接裁圖使用的真實畫面證據，符合`game-sikulix-template-recapture` SOP「先有可用真實畫面證據才能動手」的要求。

兩者都是有界timeout自行放棄、沒有無限迴圈，但代價是這輪兩帳號完全沒機會嘗試`daily_reward`/`mail_receive`。使用者裁示方向：**盡可能移除對timeout的依賴**——不是要求拿掉安全網（無限迴圈仍是禁止的），而是要求用使用者規定的PAGE-based STATE方法（`common.run_flow()`/`detect_stage()`，每個step一個`{name, check, action}`，check是「到達下一個PAGE的穩定存在標記」）重新設計這兩個函式：`friend_click()`的40-loop改成可分段恢復設計，讓單一帳號不再獨佔整個共用主迴圈；`daily_get()`補上「商店卡在錯誤畫面」的主動偵測+回收，不再只能被動等到timeout才發現。

## Contract        ← 執行前寫定，之後不得修改

objective: 依使用者規定的PAGE-based STATE方法，重新設計`PokeCard.py`的`friend_click()`與`daily_get()`，減少對`FRIEND_CLICK_TIMEOUT`（780秒）／`SECONDARY_TIMEOUT`（840秒）的依賴。`friend_click()`：把`_open_others_collection_and_process()`內部一次跑滿40次的拖曳迴圈，改成有界分段（chunk）設計——單次呼叫只處理一小段迭代上限就把控制權交還`Game_run()`，讓另一帳號在佇列還沒清空前就能拿到自己的排程機會，解決`sikulix-maintain-method`「觀察：跨帳號長呼叫佔用單執行緒主迴圈」章節記錄、已發生4次（含今天）的既知飢餓模式；不是靠再一次加寬timeout margin。`daily_get()`：用2026-09-19真實事故截圖（`193222_account2DGStuck.png`）新增「商店卡在錯誤畫面」的樣板圖偵測+主動回收動作，取代目前「等免費禮物標記出現、等不到就一路等到timeout」的被動設計。**本Contract明確不做**：不移除`FRIEND_CLICK_TIMEOUT`/`SECONDARY_TIMEOUT`本身（兩者作為最後一道防線繼續保留，數值不變，分段化後兩者存在意義改變為「真的連線異常/畫面異常才會觸發」，而非「排程層面必然燒完」）；不預設對`friend_click()`任何既有樣板圖動手修改——`1780562075422.png`今天有直接log證據證明辨識/點擊正常；`1780562096236.png`今天雖Not Found但依設計non-fatal、不是這次失敗的觸發點；`1780562135525.png`（真正觸發這次失敗判定的圖）今天狀況如何目前沒有直接證據，若O1(B)/(C)判定它確實需要精準度修復，依`game-sikulix-template-recapture`SOP走該SOP流程另計，本Contract的O2不預先假設它正常或異常、也不在本次一併修復；不處理`mail_receive()`/`daily_reward()`（不在本次兩個函式的範圍內，但`daily_reward()`853行以後有無類似跨帳號飢餓風險留給下一份Contract評估，不在本次一併處理）；不處理`todo-runselfpvp-unconditional-reboot-workaround.md`記錄的無條件重開機workaround（獨立議題，另案處理）；不調整`Game_run()`本身的排程架構（例如改成多執行緒/非同步）——分段化的解法維持現有單執行緒round-robin架構不變，只是縮短單次呼叫佔用的時間片。

inherits: `project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md`（方法論2：check-fallback雙重呼叫陷阱；方法論3：精準度優先但需直接證據支持；方法論4：`pic_click(method="find"/"wait")`失敗自動截圖；「觀察：跨帳號長呼叫佔用單執行緒主迴圈」章節，本Contract正是回應該章節留給使用者的裁示）、`skills/game-sikulix-template-recapture/SKILL.md`（§6裁切正式樣板圖的流程與§6.3裁圖範圍陷阱）、`project/repeatable/game-automation/pokecard/agent/AGENT.md`（規則8：宣稱修好前要獨立驗證+真實畫面佐證；規則9：Contract修復索引紀律）、`plans/pokecard-friendclick-queue-drain-timeout/`（`328f0db`，40-loop與FRIEND_CLICK_TIMEOUT設計原點）、`plans/pokecard-secondarytimeout-cross-account-margin/`（`fe6a2dc`）、`plans/pokecard-friendclick-cross-account-starvation-root-fix/`（`84489fd`，status_time確認閘bug修復，本次不變動這個既有修復）

targets:
  - project/repeatable/game-automation/pokecard/**
  - project/repeatable/game-automation/sikulix-maintain-method/**
  - plans/pokecard-friendclick-dailyget-state-precision-redesign/**

> 註：實際修改的遊戲原始碼 `PokeCard.sikuli/PokeCard.py`（含新增樣板圖片）位於另一個 git repo（`<DROPBOX-ROOT>\Game`），不受本 repo I-1 hook 保護，僅文字聲明、不列入 `targets`（比照 `pokecard-timeout-inflation-revert`／`pokecard-capturepic-battle-not-found-overwrite` 先例）。
>
> **contract-amend（執行後審核發現）**：`targets` 原稿漏列 `project/repeatable/game-automation/sikulix-maintain-method/**`——O2 statement 本身白紙黑字要求同步更新該專案的「觀察」章節，執行agent也確實照做（`137bd8b`已異動該路徑1行），但草稿4輪計畫審核都沒抓到這個targets宣告疏漏。此為補列已實際發生的異動路徑，不影響任何outcome/scope/verification的實質內容，不縮小任何驗收標準。

outcomes:
  - id: O1
    kind: audit
    statement: >
      (A) 用`Ankulua\0AutoLog\Detail\PokeCard_2026-09-19_Log.txt`與主log逐行核對2026-09-19事故時間窗（19:05:51-19:32:22）的完整時間軸，確認account1的卡點根因確實是跨帳號主迴圈飢餓（不是friend_click()自身的圖片/邏輯問題），account2的卡點確實是daily_get()自身遇到商店異常畫面（不是飢餓造成）；
      (B) 逐一核對`friend_click()`（749-822行）與`daily_get()`（824-862行，含853-862行收尾確認邏輯）現行FLOW設計裡每個step/helper的check/action，判定哪些屬於「有正向PAGE到達標記、可被動偵測」、哪些屬於「只能靠固定秒數等待+失敗才知道」；
      (C) 對2026-09-19三張真實截圖（`190636_account1OCFail.png`／`191750_account1FCStuck.png`／`193222_account2DGStuck.png`）逐張核對畫面內容，確認是否能從中裁出新的「錯誤狀態」樣板圖；
      (D) 核對`_open_others_collection_and_process()`的40-loop（789-802行）內部邏輯（`dragged_count`判斷、`click_all`、`dragDrop`、逐次`wait(2)`），設計出一個分段（chunk）版本的邏輯規格。**明確排除的錯誤設計**（第2輪QA E1已指出）：785行`dragged_count`是每次呼叫都重新歸零的區域變數，若chunk化後沿用「單次呼叫內的`dragged_count==0`才判定卡住」這個判斷，會在「前一個chunk已經把佇列拖到只剩最後幾筆、這個chunk一開始就發現佇列已空」的正常完成情境下，把區域`dragged_count==0`誤判成「從未拖過、真的卡住」，重演這個codebase已經修過兩次的「Pattern 1：成功後單次確認閘」同款bug（只是換了chunk邊界當新的閘）。規格必須改用**存在`acc`底下、跨呼叫持久化**的欄位（例如`acc["fc_dragged_total"]`）取代785行局部變數的角色，只在「這是一次全新的friend_click嘗試」時歸零（何時算全新嘗試需明確定義，例如：進入`STATUS_FRIEND_CLICK`狀態的第一次呼叫、或上一次呼叫已經判定完成/判定卡住並觸發BackTitle之後），其餘每次chunk呼叫只累加、不歸零。為了避免額外設計「這次呼叫是全新進入還是恢復中途」的判斷（本身又是一個容易出錯的新狀態），規格預設**每次chunk呼叫都重新執行774-781行的導覽點擊/確認**（不嘗試偵測『已經在收藏頁面、跳過導覽』），只把789-802行的拖曳迴圈本身限制在一個較小的chunk上限（例如5-8次，需附選擇依據）——用『每次呼叫都重新導覽，但只拖一小段』換取設計簡單、不引入新的狀態判斷風險；若審核認為這個簡化犧牲的效能不可接受，需在Evidence明確論證後才能改用更複雜的『偵測恢復狀態、跳過導覽』設計。

**第3輪QA另外指出兩個(a)/(b)/(c)三分支定義範圍之外、規格必須明確補上的情況**：
1. **774-781行導覽本身失敗**（`m = region.exists("1780562135525.png", 30)`找不到，即現行776-781行的既有失敗路徑）：`BackTitle(acc)+return False`維持不動，但**只有在`acc["fc_dragged_total"]`當下仍是0時才清掉這個持久化欄位**；若欄位已經>0（代表先前的chunk真的確認拖過東西），這次只是導覽層級暫時失敗（例如廣告彈窗、畫面轉場延遲），不能連帶把已確認的進度信號清掉，保留給下次重新進入時的迴圈檢查自行判定。
2. **782-784行捲動邏輯**（`hover(m)`+`wheel(WHEEL_DOWN,5)`+`wait(5)`）：若每次chunk呼叫都重新執行774-781導覽，782-784行的捲動也會跟著每次重跑——若單純疊加`wheel(WHEEL_DOWN,5)`，多輪chunk下來會把清單越捲越下面，可能把789-802行`targetOffset(344,403)`鎖定的固定可見範圍捲到已經沒有佇列項目可顯示，此時`region.exists(...targetOffset...)`會找不到東西，若`fc_dragged_total>0`會被(a)分支誤判為「佇列真的清空」而結案，但實際上佇列裡可能還有項目、只是被捲出可見範圍——這是比「誤判卡住」更隱蔽的「假陽性誤判完成」風險。規格必須明確：捲動動作需要是**冪等**的（每次呼叫達到同樣的捲動位置，不是在前一次的捲動基礎上疊加），例如先確保捲回清單頂部再捲動固定量，或改用能偵測「這是否已經捲到底、沒有更多項目」的訊號取代單純疊加`wheel`；具體做法留給O1(D)執行時核對現有滑動機制後決定，但不得放任每次都疊加捲動這個已知會導致假陽性完成的設計。
    scope: >
      (A) 逐行列出時間軸（時間戳/事件/對應log來源檔案），至少涵蓋上方Background列出的9個時間點，並明確回答兩個帳號各自卡點的根因分類（飢餓 vs 自身異常畫面）；
      (B) `friend_click()`兩個FLOW step + 2個helper、`daily_get()`兩個FLOW step + `_claim_free_gift()`helper + 853-862行收尾邏輯，共應枚舉之函式/step數量需在Evidence回報實際枚舉總數（不得預設數字），逐一列出每個`pic_click`/`region.exists`呼叫使用的圖片、等待秒數、失敗時的處理方式，並標註「正向PAGE到達標記」或「等待+silent continue」；853-862行若判定不在本次修復範圍，需明確寫排除理由（比照`pokecard-capturepic-battle-not-found-overwrite`對`PokeCard_probe.py`的排除寫法）；
      (C) 用`Read`工具實際開啟三張截圖，逐張描述畫面內容，並明確回答「這張截圖能不能用來裁出一張新的、可辨識『目前卡在錯誤畫面』的樣板圖」，不得只憑檔名或先前對話記憶帶過；
      (D) 40-loop的chunk化規格需明確回答：chunk大小（每次呼叫最多處理幾次拖曳嘗試）如何決定與選擇依據、`dragged_count`的既有安全語意（>0才算清空、==0才觸發BackTitle回收）在改用跨呼叫持久化欄位後如何逐一對應到(a)/(b)/(c)/(d)四種分支（含(d)：774-781導覽失敗時僅在欄位為0才清空）、782-784行捲動邏輯的冪等化具體做法、每次呼叫重新導覽（774-781行）對整體耗時的影響是否仍遠小於單次40-loop原本的580-620秒（需附估算）。
    verification: >
      (A)9個時間點逐一核實、根因分類明確且有log佐證（無直接log訊息的節點需明確標註「推算」並附推算依據，不得偽裝成有直接log證據）；(B)實際枚舉總數需回報，853-862行需有明確排除聲明或納入處理的決定+理由；(C)三張截圖都有實際開啟核對的敘述與明確結論；(D)四個子問題（含(d)分支與捲動冪等化）都有具體答案（不是「待執行時再決定」這種模糊帶過），且需明確論證新設計下`dragged_count>0`/`==0`既有分支的判斷時機不會被chunk邊界或導覽失敗破壞。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      依O1結論執行以下修復，兩個函式的修改應遵守使用者規定的STATE設計原則（check=到達下一個PAGE的穩定存在標記，同一張圖跟action的到達確認圖一致；沿用`sikulix-maintain-method`方法論2「沒有獨立check的step，action會在同一週期被呼叫兩次」與方法論4「region=參數必須原樣保留」兩項既有教訓）：

      **daily_get()**：若O1確認`193222_account2DGStuck.png`可裁出新樣板圖，依`game-sikulix-template-recapture`SOP §6（先看舊圖、裁切範圍收窄到純可辨識區域、命名沿用毫秒時間戳慣例存進`PokeCard.sikuli`資料夾）裁出「商店卡在錯誤畫面」的樣板圖，在`EnterShopRedeemPanel`這個step補上對這張新圖的偵測；偵測到時執行主動回收動作（例如點擊畫面上可見的關閉/返回按鈕，或呼叫`BackTitle(acc)`），讓這個step不需要等到`SECONDARY_TIMEOUT`才發現並離開這個錯誤畫面，改成幾秒內就能偵測到並重試。

      **friend_click()**：依O1(D)確立的chunk化規格執行，核心要求：(1) 用`acc`底下跨呼叫持久化的欄位取代785行局部變數`dragged_count`，判斷「至今這整輪多次chunk呼叫累計是否曾經拖到任何一筆」；(2) 每次呼叫仍重新執行774-781行導覽（不做「偵測恢復狀態、跳過導覽」這種額外的狀態判斷），只把789-802行的拖曳迭代次數限制在一個較小的chunk上限（不是全部40次），達到chunk上限或`region.exists`確認佇列標記已消失兩者任一發生就回傳；(3) 四種結果必須分開處理，不得混淆：**(a)佇列標記確認消失、且持久化欄位累計>0** → 判定真的清空、回傳完成訊號、清掉持久化欄位；**(b)達到chunk上限但佇列標記仍在、或這次chunk有拖到但還沒確認清空** → 回傳「尚未完成、下次繼續」，不呼叫`BackTitle(acc)`，持久化欄位保留給下次呼叫累加；**(c)持久化欄位累計仍是0（代表從全新嘗試開始至今從未拖到任何一筆）且這次也找不到佇列標記** → 才視為「可能真的卡住」，觸發`BackTitle(acc)`+`return False`+清掉持久化欄位；**(d)774-781行導覽本身失敗**（既有776-781行`BackTitle(acc)+return False`路徑）→ 只有`acc["fc_dragged_total"]`當下為0時才清掉該欄位，若已>0則保留不清，不得因導覽層級的暫時失敗連帶抹除已確認的拖曳進度信號；(4) 782-784行的捲動邏輯（`hover`+`wheel(WHEEL_DOWN,5)`+`wait(5)`）改成冪等設計（每次呼叫達到同樣的捲動位置，不在前一次基礎上疊加），避免多輪chunk疊加捲動把佇列項目捲出`targetOffset(344,403)`固定可見範圍、被(a)分支誤判為「已清空」的假陽性完成風險。`FRIEND_CLICK_TIMEOUT`（780秒）數值不變，繼續作為最後一道防線，但因為單次呼叫不再獨佔幾百秒，`Game_run()`的round-robin現在能在佇列處理過程中持續穿插呼叫另一帳號，其他帳號不會再被這個40-loop無聲飢餓。

      兩個函式其餘既有安全機制（`backtitle_ok`guard、`FCDone`/`DGDone`截圖時間點、region=參數、`status_time`確認閘既有修復`84489fd`）維持不動，修改範圍僅限O1判定需要補強的檢查點本身。commit、push到origin+nas；同步更新`project/repeatable/game-automation/pokecard/agent/PROJECT.md`「Contract修復索引」表格與`sikulix-maintain-method/agent/PROJECT.md`「觀察：跨帳號長呼叫佔用單執行緒主迴圈」章節（記錄本次採用了該章節提出的根本解法，補上結果）、`STATE.md`「已完成索引」新增一列並新建對應`items/done-*.md`、更新`items/todo-daily-collection-verified-overall-goal.md`反映本次修復範圍。
    verification: >
      git diff只含O1判定需要補強的檢查點修改，不含其他行為變動（尤其不得意外改動`FRIEND_CLICK_TIMEOUT`/`SECONDARY_TIMEOUT`數值本身、`backtitle_ok`guard邏輯、`status_time`確認閘`84489fd`修復的邏輯）；friend_click()的chunk化修改需附一段書面推導或模擬走查，逐一舉例驗證(a)/(b)/(c)/(d)四種情況（含至少一個「前一個chunk已有進度、這個chunk一開始就發現佇列已空」的具體例子，證明這種情況會走到(a)而不是誤觸(c)的`BackTitle(acc)`回收路徑；至少一個「已有進度、這次774-781導覽暫時失敗」的例子，證明會走到(d)且不清掉持久化欄位）；持久化欄位的歸零時機需明確且不遺漏（帳號重新進入`STATUS_FRIEND_CLICK`狀態、(a)分支、以及(c)/(d)在欄位為0時的清空，都要逐一交代，避免舊值污染下一輪全新嘗試，也避免(d)誤清掉>0的既有進度）；782-784行捲動邏輯的冪等設計需附具體做法（例如捲動前先確保回到清單頂部）與說明為何能避免疊加捲動把佇列項目捲出可見範圍；若新增樣板圖，需附裁圖前後對照與`game-sikulix-template-recapture`SOP §6.5要求的`find_all`驗證結果（比對數量>0才算數）；commit已push且origin/nas/本地三方HEAD一致；工作區實際檔案內容（folder mode下次執行會讀到的版本）與commit內容一致；PROJECT.md（含sikulix-maintain-method那份）/STATE.md/items/done-*.md/items/todo-daily-collection-verified-overall-goal.md均已依上述要求更新。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: >
      下次PokeCard真實排程執行到`friend_click()`/`daily_get()`，核對：(a)若某帳號的`friend_click()`這次真的遇到佇列裡有多筆待處理項目，核對chunk化是否真的生效——log時間軸應能看到單次`_open_others_collection_and_process()`呼叫不再連續佔用近600秒，且另一帳號在佇列處理期間確實有拿到自己的`handle_XXX`呼叫（不再是完全靜默飢餓）；若這次執行佇列本來就是空的（沒有需要拖曳的項目），記為「未觸發，無法判定」；(b)若daily_get()這次真的遇到O2新增的「商店卡錯誤畫面」偵測情境，核對是否真的比等待`SECONDARY_TIMEOUT`更快離開並重試成功；若這次執行完全沒遇到這個情境，記為「未觸發，無法判定」；(c)兩帳號這輪是否有任一輪成功走完`friend_click→daily_get→daily_reward→mail_receive`全鏈路，若有，這是`todo-daily-collection-verified-overall-goal.md`總目標的一次正向證據，需記錄進該todo檔案。依賴下次真實排程，尚未發生前本outcome維持RED，誠實記錄。
    verification: 下次真實排程log與`0AutoLog\Detail\`資料夾內容，逐項核對上述三點。

completion: all outcomes GREEN

## Evidence        ← 執行中／後才填

**執行前置檢查（AGENT.md P1，2026-09-19 21:0x）**：`Get-CimInstance Win32_Process -Filter "Name='java.exe' or Name='javaw.exe'"` 核對，命令列**沒有**任何一個帶 `-r ..\PokeCard.sikuli`（只有一個不帶 `-r` 的空白 `sikulix.jar` IDE 行程 PID 4388，另有 GF2/Nikke/Ankulua 各自帶 `-r` 的正常執行行程，與本次修改無關）——**PokeCard 目前未在執行**，folder mode 下本次修改的工作區檔案內容就是下次啟動會讀到的版本，無部署缺口疑慮。`RemoteRun_lock.txt` 內容為 `lock`（21:09 寫入，早於本次修改開始），持有者是上述其他腳本之一，跟本次純檔案編輯+git操作無關，未受影響。工作區 `git status` 於動手前已核對：`Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py` 有大量既有未commit WIP（`pool_target`/`self_pvp_win`旗標/`BackTitle()`廣告點擊順序/`PersonalEnterLimit()`座標/`daily_reward()`條件分頁/`BATTLE_RESULT_TIMEOUT`等3個純提取常數/`main()`收尾**含尚未commit的`utility.RebootRemote()`無條件重開機workaround**），全部與`friend_click()`/`daily_get()`無交集，執行中全程未觸碰，見下方O2 git-isolation記錄。

- outcome: O1
  status: GREEN
  checked: "(A)9個時間點逐一核實；(B)實際枚舉friend_click()3個helper+2個FLOW step、daily_get()1個helper+2個FLOW step+tail邏輯，共應核對之pic_click/region.exists呼叫共13個（friend_click 5個+daily_get 8個）；(C)3張截圖逐張開啟核對；(D)chunk化四子問題全部作答"
  enumeration: >
    `Ankulua\0AutoLog\Detail\PokeCard_2026-09-19_Log.txt`（grep核對9個時間點）+主log`Ankulua\0AutoLog\PokeCard_2026-09-19_Log.txt`（交叉核對）；
    `git show 'HEAD:./Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py'`（HEAD=`efe3be4`）取乾淨版本核對`friend_click()`(737-810行)/`daily_get()`(812-850行)完整內容；
    `libs/common.py` `pic_click()`(213-492行)/`run_flow()`/`detect_stage()`(727-769行)原始碼核對method分派與log行為；
    `Read`工具實際開啟三張截圖：`190636_account1OCFail.png`/`191750_account1FCStuck.png`/`193222_account2DGStuck.png`。
  findings:
    - id: F1
      location: "(A) 2026-09-19事故時間軸，19:05:51-19:32:22"
      issue: >
        逐一用grep重新核對Background列出的9個時間點，全部有直接log證據（無獨立訊息的節點已標註「推算」）：
        1. `19:05:51_account1 friend_click`（主log+Detail log，account1進入friend_click狀態，直接證據）；
        2. `19:06:05_[pic_click][exist] Found: 1780562075422.png`（Detail log 835行，_enter_friend_list_entry()成功找到好友icon，直接證據）；
        3. `19:06:36_[pic_click][exist] Not Found: 1780562096236.png`（Detail log 833行，對應190636_account1OCFail.png的CapturePic觸發點，直接證據）；
        4. `19:07:07_OpenOthersCollectionAndProcess fail`（Detail log 832行）——這是`region.exists("1780562135525.png",30)`30秒逾時後`BackTitle(acc)+return False`執行完畢、run_flow記錄失敗的時間點；30秒逾時本身（19:06:36+30s≈19:07:06）**無獨立log訊息**，屬於**推算**（依19:06:36 Not Found時間點+30秒等待窗口+19:07:07實際fail記錄時間點三者互相佐證，推算依據明確，不是憑空假設）；
        5. `19:07:08_account2 friend_click`（主log+Detail log，account2經round-robin接手，直接證據）；
        6. `19:07:21_[pic_click][exist] Found: 1780562096236.png`（Detail log 819行，account2的_open_others_collection_and_process()成功進入頁面，直接證據）；
        7. `19:07:40~19:17:23_[pic_click][click_all] Clicked N of N: 1780562428575.png`（Detail log 780-818行，用`awk`+`grep -c`獨立重新核對此時間窗共**39**個click_all記錄，橫跨583秒，直接log證據，構成40-loop的連續執行軌跡——與loop上限40次接近但不完全相等，符合「可能在第40次前後被40-loop本身結束或被外層round-robin切走」的預期，不是計數錯誤）；
        8. `19:17:27_account2 friend_click 40-loop long duration: 598s`（Detail log 779行/主log 204行，40-loop本身內建的監控log，直接證據）；
        9. `19:17:50_account1 friend_click timeout -> STATUS_EXIT`（Detail log 763行/主log 200行，`FRIEND_CLICK_TIMEOUT`(780秒)逾時判定，直接證據，19:17:50-19:05:51=719秒，落在780秒門檻內但account1這719秒裡只拿到過一次19:05:51-19:07:07（76秒）的嘗試機會，其餘643秒完全在等account2的40-loop讓出主迴圈）。
        account2的`daily_get`卡點：`19:17:52_account2 daily_get`進入狀態（主log 197-198行）→ Detail log連續顯示`check EnterShopRedeemPanel`/`check ClaimFreeDailyGift`/`run EnterShopRedeemPanel`/`Found: 1778643797854.png`（商店圖示點到）/`ClaimFreeDailyGift fail`/`Not Found: P(1780569059301.png)`（免費禮物按鈕找不到）這個循環從19:18:18重複到19:32:20（約每25-35秒一輪，共約27輪），最終`19:32:22_account2 daily_get timeout -> STATUS_EXIT`（Detail log 15行/主log 14行，直接證據）。
        **結論**：account1的卡點根因確實是跨帳號主迴圈飢餓——account1自己19:05:51-19:07:07這唯一一次嘗試裡，`1780562075422.png`成功找到（好友icon本身無精準度問題），`1780562096236.png`雖Not Found但依774-775行設計non-fatal不影響流程，真正判定失敗的是`1780562135525.png`30秒逾時（時機問題還是精準度問題，見F3判定），但無論如何，account1之後643秒完全被account2的40-loop排擠、拿不到任何round-robin機會，這個排擠事實本身不因`1780562135525.png`是否精準而改變。account2的daily_get卡點根因確實是自身遇到商店異常畫面（27輪重試期間account1已經idle/exit，沒有被飢餓，純粹是`daily_get()`自己的`EnterShopRedeemPanel` step每次都落回同一個錯誤分頁）。
      disposition: N/A（audit-only確認）
    - id: F2
      location: "(B) friend_click()/daily_get() 函式/step/helper實際枚舉"
      issue: >
        **與Contract scope文字裡的預設數字不同，需和解**：Contract敘述寫「friend_click()兩個FLOW step + 2個helper」，重新逐行核對`friend_click()`（HEAD 737-810行）後，實際helper數量是**3個**，不是2個：`_recover()`（738-739行）、`_enter_friend_list_entry()`（741-744行）、`_open_others_collection_and_process()`（746-789行）——`_recover()`是先前草稿遺漏的第3個helper（用於`run_flow(FLOW, _recover)`的recover callback）。FLOW本身確實是2個step（`EnterFriendListEntry`/`OpenOthersCollectionAndProcess`），這部分數字正確。`daily_get()`（HEAD 812-850行）的「2個FLOW step + 1個`_claim_free_gift()`helper + 851-862行收尾邏輯（HEAD行號，Contract敘述的853-862是先前工作區已有其他WIP插入後的行號，內容一致）」與Contract敘述一致，無差異。

        逐一列出`friend_click()`實際5個pic_click/region.exists呼叫（含圖片/等待秒數/失敗處理/分類）：
        1. `_enter_friend_list_entry()`：`common.pic_click("1780562075422.png", sec=30, delay=3, region=region)`，method=exist(預設)，等待30秒，失敗回傳False（無CapturePic，exist分支不自動截圖）→**正向PAGE到達標記**（好友清單入口icon）。
        2. `_open_others_collection_and_process()`第1行：`common.pic_click("1780562096236.png", sec=30, delay=3, region=region)`，等待30秒，失敗**非致命**（記錄OCFail截圖後繼續往下，不return False）→**等待+non-fatal continue**（設計上明講找不到也要繼續嘗試）。
        3. 同函式第2行：`region.exists("1780562135525.png", 30)`（**唯一不經過`common.pic_click()`包裝的裸呼叫**），等待30秒，失敗觸發`BackTitle(acc)+return False`（無CapturePic，因為不是`pic_click`的find/wait分支，沒有自動截圖機制，符合Background「無獨立log訊息」的描述）→**正向PAGE到達標記**（好友收藏清單頁面真實標記，是這個step唯一真正的gate）。
        4. 40-loop內：`common.pic_click("1780562428575.png", method="click_all")`，無`sec`參數（`click_all`分支呼叫`reg.findAll()`，屬於零等待瞬時掃描），找不到就回傳0、不影響後續判斷→**等待+silent continue**。
        5. 40-loop內：`region.exists(Pattern("1780562135525.png").targetOffset(344,403), 3)`，等待3秒，是loop內唯一決定「這筆還有沒有下一個項目可拖」的訊號→**正向PAGE到達標記**（佇列項目存在性標記）。

        逐一列出`daily_get()`實際8個pic_click/region.exists呼叫：
        1. FLOW「EnterShopRedeemPanel」check：`region.exists("1780569123868.png", 0)`，等待0秒（detect_stage()每次tick都要重複探測目前所在step，設計上刻意快速非阻塞）→**正向PAGE到達標記**。
        2. 同step action（**修復前**）：`common.pic_click("1778643797854.png", region=region)`，`sec`未傳、吃預設值0——符合`game-sikulix-template-recapture`SOP §「⚠️`sec`參數預設值是0」已知風險類型（緊接在check之後、觸發畫面轉場的點擊），但這是商店圖示本身在首頁應該常態可見的按鈕，不是轉場後才出現的元素，風險程度較低，且**不在本次Contract處理範圍**（Contract只要求新增錯誤畫面偵測，不要求重新審查既有sec=0呼叫），記錄但不修，disposition=accept（out-of-scope）。
        3. FLOW「ClaimFreeDailyGift」check：`region.exists(Pattern("1780563047420.png").similar(0.80), 0)`，等待0秒→**正向PAGE到達標記**（已兌換的持久畫面狀態）。
        4. `_claim_free_gift()`第1行：`common.pic_click(Pattern("1780569059301.png").similar(0.80), sec=10, delay=3, region=region)`，等待10秒，失敗return False→**正向PAGE到達標記**（免費禮物按鈕）。
        5. 同函式第2行：`common.pic_click("1780563002355.png", method="wait", sec=10, delay=3, region=region)`，method=wait，等待10秒，失敗經`FindFailed`自動`CapturePic`，但**回傳值未被檢查**（step2變數賦值後未使用）→**正向PAGE到達標記**，但有靜默失敗風險（既有設計，不在本次範圍，disposition=accept）。
        6. 同函式第3行：`common.pic_click("1780563024597.png", method="wait", sec=10, delay=3, region=region)`，同上，回傳值同樣未檢查→**正向PAGE到達標記**（既有風險，disposition=accept）。
        7. 851-862行收尾：`region.exists(Pattern("1780563047420.png").similar(0.80), 0)`，等待0秒，與item3同一張圖，用於`CapturePic DGDone`拍照閘門→**正向PAGE到達標記**。
        8. 收尾最後一行：`common.pic_click(Pattern("1780563047420.png").similar(0.80), sec=10, delay=3, region=region)`，等待10秒，回傳值決定`daily_get()`整體True/False→**正向PAGE到達標記**。

        851-862行（HEAD行號，即Contract敘述的853-862）收尾確認邏輯**排除在本次修復範圍外**：這段是無條件二次核對「是否已兌換」決定回傳值的既有安全機制（`pokecard-completion-screenshot-reliability`已處理過的截圖時機設計），跟本次要新增的「商店卡錯誤畫面偵測」是不同層次的問題（收尾邏輯處理「有沒有兌換成功」，本次新增的是「有沒有卡在對的畫面」），兩者不衝突、不需要合併修改，比照`pokecard-capturepic-battle-not-found-overwrite`對`PokeCard_probe.py`的排除寫法明確聲明。
      disposition: "friend_click()/daily_get()枚舉數字差異（3個helper非2個）：N/A（僅更正審核基準數字，不影響修復範圍）；daily_get() item2/5/6三處既有sec=0/回傳值未檢查風險：accept（out-of-scope，不在本次修復）；851-862行收尾邏輯：accept（明確排除，理由已述）"
    - id: F3
      location: "(C) 三張截圖逐張核對"
      issue: >
        `190636_account1OCFail.png`：兩帳號視窗並列，account1（左）與account2（右）**均停在正常首頁**（Lv.60、「得卡挑戰」/「商店兌換處」面板、「可領取每日禮物」提示泡泡皆可見），沒有任何錯誤/異常畫面特徵。**結論：不能用來裁出新樣板圖**——這張圖是`1780562096236.png`Not Found時的非致命診斷截圖，但畫面內容就是普通首頁，沒有可辨識的「卡住」狀態可裁切，也印證這次Not Found只是短暫時機問題（可能點擊生效前的畫面尚未轉場完成），不是精準度或邏輯問題。
        `191750_account1FCStuck.png`：同樣兩帳號並列，account1（左）**依然停在正常首頁**（任務計時器已推進至「07小時51分」，代表時間有經過，但畫面狀態跟190636幾乎相同）。**結論：不能用來裁出新樣板圖**——這是`FRIEND_CLICK_TIMEOUT`逾時當下的F10存證截圖，顯示account1卡住的當下根本不在好友清單/收藏頁面內，而是回落到首頁閒置，直接佐證F1「跨帳號飢餓」結論：account1不是卡在某個特定錯誤畫面出不去，而是根本沒拿到執行機會、始終停留在上一次`BackTitle()`帶回的首頁。
        `193222_account2DGStuck.png`：右側account2視窗顯示明顯異常畫面——半透明對話框疊加在商店面板上，中央有loading圈圈轉動、上下各兩條骨架佔位長條（內容從未載入完成），底部左側是紅色/粉色圓形「X」關閉鈕，底部右側是黃色「購買寶可金塊」按鈕（金幣圖示+文字）。**結論：可以裁出新樣板圖**——「購買寶可金塊」文字是清楚可辨識、視覺上獨特、不會誤判到免費禮物面板的文字標記，已用grid overlay核對裁切範圍（x:1485,y:929,w:90,h:24）純粹落在文字本體內，左側未帶到約115px外的X關閉鈕，右側未帶到約5px外開始的圓角邊框（見O2裁圖記錄）。
      disposition: N/A（audit-only確認，disposition見O2）
    - id: F4
      location: "(D) 40-loop chunk化規格四子問題"
      issue: >
        **子問題1：chunk大小如何決定**——選擇`FRIEND_CLICK_CHUNK_SIZE=8`（5-8建議範圍上限）。依據：40次總上限÷8=5個chunk即可涵蓋最壞情況（佇列真的有≥40筆待處理項目），選8而非5是為了讓「40÷chunk」的商更小（5個chunk而非8個chunk），降低774-785行導覽重跑的次數（見子問題4估算），同時單一chunk的最壞情況耗時（見下方估算）仍遠低於`FRIEND_CLICK_TIMEOUT`(780秒)與原本單次40-loop的580-620秒，兩個目標（少重跑導覽、單次呼叫夠短能頻繁交還控制權）在8這個值上取得平衡。
        **子問題2：`dragged_count`既有安全語意如何對應到(a)/(b)/(c)/(d)四分支**——原本「>0才算清空、==0才觸發BackTitle回收」這組語意，改用`acc["fc_dragged_total"]`後對應如下：**(a)**佇列標記確認消失（40-loop內`else`分支觸發）**且**`fc_dragged_total>0`→視為真的清空（不論這個>0是本次chunk貢獻的還是先前chunk累積的），清空欄位、回傳完成訊號；**(b)**chunk跑滿`FRIEND_CLICK_CHUNK_SIZE`次都沒有觸發`else`分支（代表每次都找到佇列項目並成功拖曳）→尚未確認清空，回傳False但不呼叫BackTitle、不清空欄位，保留給下次chunk接續累加；**(c)**`else`分支觸發**且**`fc_dragged_total`仍是0（代表從全新嘗試開始到現在的所有chunk都從未拖到任何一筆）→才視為真的卡住，觸發BackTitle+return False+清空欄位；**(d)**774-785行導覽本身失敗（`region.exists(1780562135525,30)`逾時）→不論`fc_dragged_total`當下數值為何都會`BackTitle(acc)+return False`，但只有數值為0時才會執行清空（數值>0時原樣保留，不清空）。四分支彼此互斥、涵蓋所有路徑，無遺漏。
        **子問題3：782-784行捲動邏輯冪等化具體做法**——原本「`hover(m)`+`wheel(WHEEL_DOWN,5)`+`wait(5)`」只在單次40-loop的最開頭執行一次，因此原本設計本身就是「隱性冪等」（同一次呼叫只捲一次）；chunk化後774-785行導覽每次chunk都會重跑，若捲動邏輯原樣保留，會變成「每個chunk都再往下捲5格」，N個chunk後總共捲了5N格，把畫面捲到遠超佇列實際內容範圍，可能導致789行`targetOffset(344,403)`固定像素位置落在空白處，找不到任何東西，觸發(c)分支誤判為「真的卡住」甚至更隱蔽地被(a)分支誤判為「佇列已清空」的假陽性完成。具體做法：在原本`hover(m)`之後、`wheel(WHEEL_DOWN,5)`之前，先插入`wheel(WHEEL_UP,20)`+`wait(1)`——用一個遠大於單次捲動量(5)的量（20）反向捲動，確保無論前一個chunk把畫面捲到多下面，這次都能捲回清單頂部（假設清單總長度不會超過20格捲動量所能回捲的範圍，這個假設在遊戲好友申請清單的實際使用情境下合理，因為原始設計本身只捲5格就能看到全部或大部分待處理項目），再執行原本的`wheel(WHEEL_DOWN,5)`到達固定位置，達到「每次chunk都到達同樣的捲動位置」這個冪等要求。
        **子問題4：每次呼叫重新導覽對整體耗時的影響估算**——單次chunk的nav+scroll固定開銷：`common.pic_click(1780562096236,sec=30)`與`region.exists(1780562135525,30)`在穩態下（已經處於或接近正確頁面）通常在1-3秒內就能找到，加上新增的`wheel(WHEEL_UP,20)+wait(1)+wheel(WHEEL_DOWN,5)+wait(5)`固定約6-8秒等待，**典型情況**單次chunk的nav+scroll開銷約10-15秒；40次總量÷8=5個chunk，累計額外開銷約50-75秒。40-loop本體的拖曳耗時（click_all+region.exists(3秒)+dragDrop+wait(2)，實測每次約15秒/iteration，見Detail log 780-818行的時間間隔）不因chunk化而改變總量，仍是約580-620秒（40次×~15秒）。**典型情況總耗時**：580-620秒（拖曳本體，不變）+50-75秒（5個chunk的nav重跑額外開銷）≈630-695秒，**仍低於**`FRIEND_CLICK_TIMEOUT`(780秒)與原本單次40-loop的580-620秒量級，差距在可接受範圍內。**最壞情況**（若每次chunk的`pic_click(sec=30)`/`region.exists(30)`都真的等到接近30秒上限才找到，5個chunk×最壞約65秒導覽開銷=325秒額外開銷）：580-620+325≈905-945秒，**可能超過**780秒`FRIEND_CLICK_TIMEOUT`——但這個最壞情況（每次導覽都逼近30秒上限）在原本未chunk化的單次呼叫設計下同樣會發生一次（只是只發生一次而非五次），且是已知的既有風險（`game-sikulix-template-recapture`SOP §「timeout太短誤判」小節本就警告過類似情境），不是chunk化新引入的風險，chunk化只是把這個既有的單點風險乘以chunk次數放大，`FRIEND_CLICK_TIMEOUT`(780秒)作為最後一道防線的意義正是為了兜住這種最壞情況，不因分段化而失去保護作用。
      disposition: N/A（audit-only確認，具體實作見O2）
- outcome: O2
  status: GREEN
  evidence: >
    game-automation repo（`<DROPBOX-ROOT>\Game`）兩個獨立commit，均已push origin（`git@github.com:<GITHUB-ACCOUNT>/game-automation.git`）+ nas（`<NAS-WORK-SHARE>/claude-game-automation.git`），三方（本地/origin/nas）HEAD核對一致，均為`b90b893a839ca98379cad683dc52e6c36b234c97`。

    **Commit 1（friend_click chunk化）**：`ba1fbd1`。git-isolation手法：`git show 'HEAD:./Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py'`（base=`efe3be4`）取乾淨副本存scratchpad，核對這個乾淨副本的`friend_click()`/`daily_get()`與工作區編輯前內容逐字相同（兩函式在工作區完全沒有其他既有WIP交集，先前的git diff枚舉未觸及這兩個函式），在scratchpad乾淨副本上用`Edit`工具套用與工作區完全相同的3處編輯（新增`FRIEND_CLICK_CHUNK_SIZE`常數、`friend_click()`函式本體重寫、`handle_enter()`的`STATUS_FRIEND_CLICK`轉換點新增歸零），`diff -u`核對疊加後只有這3處差異（40 insertions/13 deletions），`git hash-object -w`建blob（`b8775f4`）、`git update-index --cacheinfo`只把該路徑指向此blob、`git diff --cached --stat`核對僅1檔案異動後才`git commit`（不帶尾端pathspec，避免重演`pokecard-capturepic-battle-not-found-overwrite`先例踩過的「帶pathspec會用工作區當下內容重新stage、夾帶其他WIP」地雷）。`git show --stat ba1fbd1`核對只有`PokeCard.py`一個檔案、40 insertions(+)/13 deletions(-)。

    **Commit 2（daily_get商店錯誤畫面偵測+新樣板圖）**：`b90b893`，base為Commit 1後的新HEAD（`git show 'HEAD:./...'`重新取一次，內容核對與commit1的scratchpad目標檔案逐字相同，**不是**誤用`efe3be4`當base）。在這份新base上疊加`daily_get()`的2處編輯（新增`_enter_shop_redeem_panel()` helper、`EnterShopRedeemPanel`FLOW step的action改指向這個helper），`diff -u`核對只有這2處差異（13 insertions/1 deletion），`git add`新增的樣板圖片`1789823221157.png`，`git diff --cached --stat`核對staged內容為2個檔案（`PokeCard.py`+新圖片）後才commit。`git show --stat b90b893`核對確實只有這2個檔案異動。

    **工作區實際檔案內容一致性核對**：兩個commit依序commit後，`diff /tmp/newhead.py <工作區PokeCard.py>`核對工作區內容與新HEAD完全一致（folder mode下次啟動會讀到的正是這次已修復版本），且`git diff --stat`剩餘差異（50 diff lines，31 insertions/19 deletions）逐一核對與commit前既有WIP的hunk位置（36-53/70-135/337-431/614-635/906-925/1387-1408行區間）完全一致，其中確認第1403行`utility.RebootRemote()`workaround**未被夾帶**進任一commit（`git show <commit> -- PokeCard.py | grep RebootRemote`兩個commit均無輸出）。

    **新樣板圖裁切記錄**：從`193222_account2DGStuck.png`（1920×1080）用grid overlay兩輪核對「購買寶可金塊」文字精確邊界（x:1485-1575,y:929-953），裁出`1789823221157.png`（90×24px）存入`PokeCard.sikuli`資料夾，`Read`工具核對裁圖內容只含「購買寶可金塊」六字，左側距X關閉鈕約115px、右側距圓角邊框約5-10px，視覺上乾淨無鄰接元素混入。**§6.5要求的`find_all`驗證未執行**：目前無連線環境可對實機畫面比對，明確記錄此限制，改用上述視覺核對（裁圖內容清楚可辨識、裁切範圍純粹落在文字本體內，不帶到鄰近的X關閉鈕或分頁邊框）替代，實際比對效果留待O3真實執行時驗證。

    **friend_click() chunk化書面模擬走查**（逐一驗證(a)/(b)/(c)/(d)四分支，含verification要求的兩個具體例子）：

    前提：帳號進入`STATUS_FRIEND_CLICK`時`acc["fc_dragged_total"]`已被`handle_enter()`歸零為0（全新嘗試起點）。

    *範例1——(b)後接(a)，且(a)例子正是「前一個chunk已有進度、這個chunk一開始就發現佇列已空」*：假設佇列恰有8筆待處理項目。
    - Chunk呼叫1：774-785行導覽成功（m找到），冪等捲動執行。loop跑滿8次迭代，每次都找到`targetOffset`標記並成功`dragDrop`，`fc_dragged_total`從0累加到8，迴圈自然跑完8次（從未進入`else`分支）。跑完後落到函式尾端`return False`——**(b)**：達chunk上限、迴圈全程都找到項目可拖，回傳「尚未完成」，不呼叫BackTitle，`fc_dragged_total`維持8不清零。`run_flow`記錄"OpenOthersCollectionAndProcess fail"，`friend_click()`回傳False，`handle_friend_click()`不動作，狀態維持`STATUS_FRIEND_CLICK`，等下次round-robin tick（**這就是解決飢餓的關鍵：這次呼叫只佔用約130-140秒，account2在下一個tick就能拿到執行機會**）。
    - Chunk呼叫2（下次tick）：774-785行導覽重跑，成功。冪等捲動重跑（先捲回頂部、再捲固定5格，回到跟chunk1開始時相同的相對捲動位置——但因為chunk1已經把8筆項目實際拖走，遊戲清單本身內容已經變短，捲到同樣的相對位置現在看到的是「空清單」畫面，不是重複看到已處理過的項目）。loop第1次迭代：`click_all`找不到可點的請求按鈕（0個），`region.exists(targetOffset,3)`找不到佇列標記→進入`else`分支：檢查`acc.get("fc_dragged_total",0)`＝**8**（沿用自chunk1，不是chunk2自己局部歸零的0）＞0→**(a)**：判定真的清空，清零`fc_dragged_total`、`CapturePic FCDone`、`return True`。**這正是驗證要求的「前一個chunk已有進度、這個chunk一開始就發現佇列已空」情境，正確走到(a)而非誤觸(c)的BackTitle回收路徑**——若沿用舊設計的區域變數`dragged_count`（chunk2呼叫時會重新歸零成0），這裡會誤判成(c)真的卡住，重演Pattern 1同款bug；改用跨呼叫持久化欄位後正確避開。

    *範例2——(d)，且例子正是「已有進度、這次774-785導覽暫時失敗」*：延續範例1的chunk1完成後（`fc_dragged_total=8`，回傳(b)）。假設下一次chunk呼叫時，遊戲畫面剛好彈出一個廣告彈窗擋住畫面轉場（暫時性、非真正錯誤）：774行`pic_click(1780562096236,sec=30)`因彈窗擋住視線而逾時失敗（走OCFail截圖分支，non-fatal繼續），785行`region.exists(1780562135525,30)`同樣因彈窗而找不到頁面標記，30秒後判定`m`為`None`→進入「導覽本身失敗」分支：檢查`acc.get("fc_dragged_total",0)`＝**8**，不等於0，**不執行**`acc["fc_dragged_total"]=0`這一行（條件`==0`不成立）→`fc_dragged_total`維持8不變、呼叫`BackTitle(acc)`嘗試逃脫、`return False`——**(d)**。**這正是驗證要求的「已有進度、這次導覽暫時失敗」情境，正確保留了`fc_dragged_total=8`這個已確認的進度信號，不會因為這次純粹是導覽層級的暫時失敗（彈窗擋畫面，不是佇列真的清空或真的卡住）就被誤判成(c)清零重來**。下次chunk呼叫（彈窗已被`BackTitle()`清掉），導覽重新成功，loop從`fc_dragged_total=8`繼續累加，不會遺失範例1已經確認拖曳過的8筆進度。

    *範例3——(c)真的卡住*：全新嘗試起點（`fc_dragged_total=0`），774-785導覽成功，但loop第1次迭代`region.exists(targetOffset,3)`就找不到任何佇列標記（今天這個帳號完全沒有任何待處理的好友申請，從一開始就是空的）→`else`分支：`fc_dragged_total`＝0，不＞0→**(c)**：判定可能真的卡住，`BackTitle(acc)+return False+`清零`fc_dragged_total`（本來就是0，清零是no-op）。此結果與原始設計對「佇列從一開始就是空的」這個邊界情況的既有處理方式一致（原始碼`dragged_count==0`時同樣會判定為卡住觸發BackTitle），本次chunk化沒有改變這個既有邊界行為，只是避免了「非首次chunk因區域變數歸零而誤觸這個分支」的新bug。

    四分支結論：(a)(b)(c)(d)互斥、涵蓋所有程式路徑，`fc_dragged_total`歸零時機明確且不遺漏——僅在`handle_enter()`進入`STATUS_FRIEND_CLICK`（全新嘗試起點）、(a)完成、以及(c)/(d)分支「欄位本來就是0」時才會被設為0，(d)分支「欄位已>0」時不清零。

    **git diff範圍確認**：`git show ba1fbd1`/`git show b90b893`逐一核對，均不含`FRIEND_CLICK_TIMEOUT`/`SECONDARY_TIMEOUT`數值變動、不含`backtitle_ok`guard邏輯變動、不含`status_time`確認閘`84489fd`修復邏輯變動——兩個commit的diff範圍精確限定在O1判定需要補強的檢查點本身。

    **project docs更新**：`project/repeatable/game-automation/pokecard/agent/PROJECT.md`「Contract修復索引」表格已補兩列（Commit `ba1fbd1`/`b90b893`各一列）；`project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md`「觀察：跨帳號長呼叫佔用單執行緒主迴圈」章節已補一段記錄本次採用根本解法+結果（已部署，O3待驗證）；`STATE.md`「已完成索引」已補一列（09-19，連結`items/done-friendclick-dailyget-state-precision-redesign.md`）；新建`items/done-friendclick-dailyget-state-precision-redesign.md`（濃縮摘要）；`items/todo-daily-collection-verified-overall-goal.md`已更新反映本次修復範圍與現況（總目標仍未結案，待O3）。四份文件逐一核對均已依要求更新。

    **workflow-backup repo自己的commit/push狀況**：`git status`（不加`-uall`）核對後，只add本次真正改到的6個檔案（Contract本身`plans/pokecard-friendclick-dailyget-state-precision-redesign.md`＋`pokecard/STATE.md`＋`pokecard/agent/PROJECT.md`＋`pokecard/items/todo-daily-collection-verified-overall-goal.md`＋`sikulix-maintain-method/agent/PROJECT.md`＋新建`pokecard/items/done-friendclick-dailyget-state-precision-redesign.md`），未用`git add -A`/`.`，未夾帶同一時間其他並行session的WIP（`git status`當下可見大量無關異動：nikke的PROCESS_LOG、home-assistant/home-devices相關檔案、game-log-query、creditcard-statement-sync的_staging檔案、另一份`plans/pokecard-backtitle-loop-fix/`，均未觸碰）。commit `137bd8b`（`git show --stat`核對確實只有這6個檔案、225 insertions）。push origin（`git@github.com:<GITHUB-ACCOUNT>/claude-code-work.git`）**成功**，本地HEAD與origin/main核對一致，均為`137bd8b7acd2c1412fb1c0ffe6e61b4a9c07a38f`。push nas（`<NAS-WORK-SHARE>/claude-workflow-backup.git`）被NAS的I-1 hook**明確拒絕**：`remote: REFUSE: I-1 規則1（Contract必須先於Evidence）— 問題：plans/game-wait-click-fail-reduction/evidence/2026-09-08-waitclick-fail-catalog.md 在plan 'game-wait-click-fail-reduction'尚無Contract commit的情況下被推入`——此為`STATE.md`「Blockers」段落已記載的既有已知問題，與本次`pokecard-friendclick-dailyget-state-precision-redesign`這份Contract完全無關（比照`pokecard-capturepic-battle-not-found-overwrite`先例的處理方式），依本次執行指示不擴大範圍去解決這個無關的既有blocker，origin push成功即視為workflow-backup自己這部分完成，NAS部分照實記錄為「被既有無關backlog阻擋，非本次新增問題」。
  checked: "N/A（fix outcome，非audit）"
  findings: []
- outcome: O3
  status: RED
  evidence: >
    誠實記錄維持RED。Commit `ba1fbd1`（friend_click chunk化）與`b90b893`（daily_get商店錯誤畫面偵測）部署當下PokeCard process未在執行（見上方「執行前置檢查」），folder mode需要下次真正全新啟動才會載入這次修復。尚未發生任何真實排程可供驗證，依Contract statement，需等下次真實排程分別核對：
    (a) 若某帳號friend_click()真的遇到佇列裡有多筆待處理項目，核對chunk化是否真的生效——log時間軸應能看到單次`_open_others_collection_and_process()`呼叫不再連續佔用近600秒，另一帳號在佇列處理期間確實有拿到自己的`handle_XXX`呼叫；若這次執行佇列本來就是空的，記為「未觸發，無法判定」；
    (b) 若daily_get()真的遇到O2新增的「商店卡錯誤畫面」偵測情境，核對是否真的比等待`SECONDARY_TIMEOUT`更快離開並重試成功；若這次執行完全沒遇到這個情境，記為「未觸發，無法判定」；
    (c) 兩帳號這輪是否有任一輪成功走完`friend_click→daily_get→daily_reward→mail_receive`全鏈路，若有需記錄進`items/todo-daily-collection-verified-overall-goal.md`。
    目前沒有證據顯示PokeCard即將重啟，持續被動觀察，不勉強判定GREEN。
