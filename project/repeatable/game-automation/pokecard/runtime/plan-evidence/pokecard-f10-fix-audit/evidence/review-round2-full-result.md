# 第二輪獨立審核（審核對象：commit bb3216d）— 完整逐字結果

> 來源：本 session 派出的 Agent「Verify F10 followup fix in PokeCard.py」（agentId aa42e59f27e1ff938）task-notification 完整內容，逐字複製，未經改寫或摘要。

---

# bb3216d 審核結果（PokeCard.py）

已直接讀取現行檔案（friend_click / daily_get / daily_reward / mail_receive / BackTitle / 四個 handle_* / handle_exit）、四張相關模板圖（`1780840242900.png`=「社群」banner、`1780562096236.png`=「他人的收藏」、`1780562135525.png`=「朋友的收藏」、`1780562428575.png`=讚/收下鍵、`1780562075422.png`=好友圖示、`1778643843124.png`=首頁圖示、`1778643797854.png`=標題判定用「商店/兌換處」）以及卡點截圖 `105256_account1DGStuck.png` 本身，交叉比對後回答如下。

## Q1：friend_click() 是否真的解掉 Gap B

**是，就截圖捕捉到的那個卡點狀態而言，修法有效。** 卡點截圖顯示畫面停在「他人的收藏」頁（含「朋友的收藏」列表），畫面上**沒有**「社群」banner（`1780840242900.png`）。這代表：
- `friend_click()` line 713 `if not region.exists("1780840242900.png", 0):` 判斷為真 → 進入 line 720 `if not BackTitle(acc): return False`
- 若 BackTitle 這次沒能回到標題，function 在 line 721 就 return False，**不會**執行到 line 722/723 對「1780562075422.png」「1780562096236.png」的點擊 —— 也就是不會把帳號再拖回好友頁/他人收藏頁。
- 卡點截圖底部 nav bar 確實有「首頁」圖示（`1778643843124.png`），跟 BackTitle line 338 的逃脫點擊目標吻合，所以 BackTitle 每次被呼叫時，確實有機會透過這顆按鈕逐步脫困。
- 每個 tick 都是重新呼叫 `friend_click(acc)` from scratch，guard 邏輯每次都重新判斷，沒有任何路徑會在 BackTitle 失敗的同一 tick 內搶先點回好友頁。

**但要指出一個修法本身沒消除的結構性風險（跟 Q3 相關）**：line 723 的 `common.pic_click("1780562096236.png"...)`（點「他人的收藏」，正是通往卡點頁的按鈕）位在 line 713 那個 `if` block **外面**，是無條件執行的。也就是說，這個新加的 guard 只保護「從社群 landing page 要不要先做 BackTitle」這一段；一旦 `1780840242900.png`（社群 banner）判斷為「已存在」（例如卡點若發生在剛進社群 landing page、他人收藏 tab 尚未點入的更早一格），guard 整段會被跳過，直接無條件執行 line 723 起的點擊/40 迴圈，這段路徑上完全不呼叫 BackTitle。目前實測截圖顯示的卡點狀態下這條路徑不會觸發（因為此時 banner 確實不在畫面上），但這代表保護是「條件式」而非「全路徑式」——見 Q3。

## Q2：daily_reward() 的修法是否正確關閉 Gap A

**部分關閉：解決了原本「無條件 return True」的死結風險，但引入了一個新的、較輕微的「靜默漏抓」風險，屬於 (a) 類型。**

現行程式碼（line 752-773）：
```
754  common.pic_click(Pattern("1778643797854.png").targetOffset(90,128), region=region)
755  if common.pic_click("1780563024597.png", region=region): ...
757  if common.pic_click("1780563265646.png", region=region): ...
759  if region.exists("1778061107345.png", 0):
760-764   common.pic_click(...) x5  # 廣告+領取鏈，彼此不互相 gate 成功與否
773  return BackTitle(acc)
```

- **(a) 提前推進風險：存在。** 舊版只有在 line 759 popup 存在**且**最終 `1780843837230.png` 領取鍵確實點擊成功時，才呼叫 BackTitle 並 return True；BackTitle 的副作用點擊（尤其 line 338 的首頁圖示、以及各種彈窗關閉點擊）只會在「已知有領取成功」之後才執行。新版把 `BackTitle(acc)` 改成**每次呼叫 daily_reward() 都無條件執行**，即使 line 759 的 `region.exists("1778061107345.png", 0)` 是 0 秒即時判斷、彈窗還沒渲染出來、或領取鏈中任一步驟沒找到目標而silently失敗，BackTitle 仍然會被呼叫並執行它自己的逃脫邏輯（關廣告、點首頁圖示、PassClick）。如果這些逃脫動作剛好把帳號帶離了「等待彈窗出現」的中介畫面，daily_reward() 之後的 retry 就再也看不到那個 popup 了；一旦某次 tick BackTitle 因此（或單純因為已經回到標題）回傳 True，`handle_daily_reward()`（line 981-983，未改動：`if daily_reward(acc): advance`）就會直接推進到 STATUS_MAIL_RECEIVE —— **獎勵可能從未真正被領取，卻被判定完成**。
  - 更直接的是：line 760-764 這五個點擊彼此不 gate 成功/失敗（跟舊版「只在最後領取鍵點擊成功時才算數」不同），最終 `return BackTitle(acc)` 完全不參考這條鏈是否真的走完，只要 BackTitle 最終回到標題就會回傳 True。
- **(b) 死路風險：不存在，或者說沒有比原本更差。** BackTitle 本身設計成可重複呼叫、內建 15 分鐘強制 reboot（line 318-334）與 reboot_count&gt;3 直接 STATUS_EXIT 的保底，加上 `handle_daily_reward` 外層本來就有 SECONDARY_TIMEOUT（10 分鐘）保底。所以不會真的卡死，只是可能「靜默跳過這次獎勵」而不是「卡住整條 chain」——用一個中等嚴重度的漏抓風險換掉了原本的 hang 風險，方向是對的，但沒有完全排除新問題。

## Q3：friend_click() 更深層的 40 次迴圈是否仍可能造成 livelock（跟 BackTitle 修法無關）

**是，這個風險確實還在，而且跟 Q1 指出的 guard 覆蓋範圍缺口是同一件事。**

line 723-737：
```
723  common.pic_click("1780562096236.png", ...)          # 點「他人的收藏」
724  m = region.exists("1780562135525.png", 30)           # 等「朋友的收藏」出現
725  if m:
726-728  hover / wheel / wait
729  for _ in range(40):
730      common.pic_click("1780562428575.png", method="click_all")  # 點讚全部
731      if region.exists(...targetOffset(344,403), 0):
732          dragDrop(...)                                  # 往下拖捲
733      else:
734          return False                                    # 找不到更多內容
735      wait(2)
736  return True
737  return False
```
這整段（line 723 起）完全不呼叫 BackTitle，也不受 line 713-722 那個新加 guard 保護（如 Q1 所述，guard 只包在 `if not region.exists("1780840242900.png",0):` 這個 block 裡，line 723 在 block 外）。只要 retry 發生時「社群」banner（`1780840242900.png`）恰好判斷為「存在」（例如卡點若是發生在剛進社群頁、還沒點進他人收藏、或某些畫面過場瞬間 banner 短暫可見），guard 就會被整段跳過，直接落到這段迴圈——每個 retry tick 都重新執行一次「點他人的收藏→等朋友的收藏出現→hover/wheel/40 次點讚拖拉」的完整動作序列，**沒有任何一步呼叫 BackTitle**，也沒有累積狀態（每次都是全新的 40 次迴圈，不記得上次拖到哪）。若遊戲畫面對這個操作序列的反應是穩定可重現的「無新內容可拖→line 734 return False」，這條路徑就會在每個 tick 重複做完全相同的動作卻永遠 return False，直到外層 10 分鐘 SECONDARY_TIMEOUT 才會被迫 STATUS_EXIT——這正是「retry 沒有進度」的 livelock 特徵，只是被移到了比 Gap B 原本描述更深一層、且不受本次 bb3216d 保護的路徑上。

（就目前這張卡點截圖而言，因為當下「社群」banner 確實不可見，所以實際觸發的是 Q1 分析的、有 guard 保護的路徑；但這不代表所有可能導致卡在「他人的收藏／朋友的收藏」頁的路徑都會滿足「banner 不可見」這個前提條件。）

## Q4：檔案中還有沒有同款「內部呼叫 BackTitle、丟棄回傳值、無條件往下走」的模式

- **`daily_get()` line 746**：`BackTitle(acc)` 呼叫後回傳值確實被丟棄，但**這裡不算同款缺陷**——daily_get() 自己的 return 值（line 748-750）是根據另一個獨立 marker（`1780563047420.png`）判斷，不依賴這次丟棄的 BackTitle 結果；而且外層 `handle_daily_get()`（line 963-967，d88628a 已修）本身在 `if daily_get(acc):` 之後還會再自己呼叫一次 `if BackTitle(acc): advance`，所以就算內部這次呼叫被丟棄，外層仍有獨立的 BackTitle gate 把關。這是冗餘/可讀性問題，不是functional bug。
- **`mail_receive()` line 775-793**：完全**沒有**呼叫 BackTitle，所以不屬於「呼叫後丟棄」模式；但也代表它跟其他三個 worker 用了不同的收尾方式。`handle_mail_receive()`（line 985-998）在 `if mail_receive(acc):` 為真後直接 `acc["status"] = STATUS_EXIT`，沒有像其他三個 handler 那樣在推進前再檢查一次 BackTitle。因為 STATUS_EXIT 是整條 chain 的終點，目前功能上看不出問題，但這是這條 chain 裡唯一一個「推進不受 BackTitle 把關」的收尾點，跟其他三步的修復邏輯不對稱，值得記一筆、但目前沒有證據顯示它是 active bug。
- 檔案中另外幾處（line 572、578、585）也有「呼叫 BackTitle 後丟棄回傳值」的模式，但都不屬於 friend_click/daily_get/daily_reward/mail_receive 這條每日任務鏈，而是屬於 `PersonalEnterLimit()`（戰鬥相關函式），且這幾處呼叫後都固定 `return False`，不受 BackTitle 結果影響，不構成同款「無條件 return True/推進」缺陷，不在本次 bug chain 範圍內。

## Q5：總體結論

**CORRECT-BUT-INCOMPLETE。**

明確關閉的部分：
- Gap B（friend_click 無條件拖回好友頁）：對截圖捕捉到的實際卡點狀態，已正確關閉（Q1）。
- Gap A（daily_reward 內部丟棄 BackTitle 回傳值、無條件 return True 的死結風險）：已關閉，不會再無條件 return True 造成假性完成無限迴圈。

仍缺的部分（依風險排序）：
1. **daily_reward() 新增的靜默漏抓風險（Q2-a）**：`return BackTitle(acc)` 讓 BackTitle 的副作用點擊在「彈窗還沒出現/領取鏈任一步驟失敗」的 tick 也會執行，可能導致獎勵未真正領取就被判定完成、推進到 STATUS_MAIL_RECEIVE。嚴重度中等（不會 hang，但可能悄悄漏掉當天獎勵），建議至少讓領取鏈的成功與否（例如最終 `1780843837230.png` 點擊結果）也一併影響回傳值，而不是純粹依賴 BackTitle 的結果。
2. **friend_click() 的 guard 覆蓋範圍不完整（Q1 尾段 / Q3）**：新加的 `if not BackTitle(acc): return False` 只包在 `if not region.exists("1780840242900.png",0):` block 內，line 723 起的「點他人收藏→40 次拖拉迴圈」在 block 外無條件執行、完全不呼叫 BackTitle。目前卡點截圖顯示的具體狀態下這條路徑沒有被觸發，但只要卡點發生在「社群 banner 仍可見」的畫面，guard 會被整段繞過，重新出現跟原始 Gap B 相同性質的「無進度重複 retry」問題，只是換了一層。建議把 line 723 起的邏輯也納入某種「有沒有真的前進」的檢查，或至少讓 40 次迴圈提前失敗時（line 734）也去呼叫一次 BackTitle 讓外層有機會判斷是否該撤退，而不是靜默 return False 靠 10 分鐘 timeout 兜底。
3. **mail_receive() 收尾路徑跟其餘三步不對稱（Q4）**：目前看不出是 active bug，但建議之後若這條路徑出現類似卡點，優先檢查這裡。

**行號依據**：friend_click 711-737、daily_get 739-750、daily_reward 752-773、mail_receive 775-793、BackTitle 307-355、handle_friend_click 917-946、handle_daily_get 948-967、handle_daily_reward 969-983、handle_mail_receive 985-998。
