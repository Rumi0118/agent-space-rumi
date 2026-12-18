# 舊 TODO.md 第 158 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 158–195 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[遊戲點擊][Claude] 改善遊戲腳本執行效率(exists/while防呆 vs wait/while完整性的效率取捨)（家用機）**：**使用者原文**：這個工程會比較浩大也比較長期，我要改進遊戲腳本的運行效率，讓他花更少時間可以跑完。現在的為了防呆寫了while去包exists click，造成有很多是花在不存在的圖片。現在下一步是確定動作會用wait click，但是也偶爾會等不到步驟就整個失敗，然後又為了避免失敗沒跑完整又把整個流程包while，完整性是有了可是效率就很差。

**Claude的理解**：核心是「正確性/完整性」跟「效率」互相拉扯的問題，具體分兩層：

1. **`exists`+`while`防呆模式浪費時間**：為了防呆而用`while`包住`exists`檢查（`pic_click`的while模式或類似邏輯），如果那張圖其實常常不存在（例如檢查某個偶發彈窗），整個while迴圈都在「確認它真的不在」上面空轉，白白耗時間。

2. **`wait`必經步驟的失敗成本過高**：「確定動作」（一定要發生的步驟）用`wait`模式（等到出現才點），但偶爾等不到（可能圖片時機沒抓準、網路延遲、UI跳轉比預期慢）就直接觸發那個步驟失敗；為了不讓單一步驟失敗拖垮整個流程的完整性，又把**整段流程**包一層外層`while`重試——問題是：失敗通常是**局部**的（某一步沒等到），但重試機制是**全域**的（整段流程從頭來過），單一步驟的小失誤要付出「整段流程重跑」的代價，效率損失很大。

**可能的改善方向**（待後續深入規劃，非定案）：
- 用`game-log-query.ps1`（今天剛建的log查詢工具）+ 已經補強的`pic_click`詳細log，先**量測**實際瓶頸在哪——哪些「防呆檢查」的图片真的常態性不存在（可以考慮拿掉while或縮短逾時）、哪些「必經步驟」的wait逾時比例高、大概是哪個環節（可能只是`sec`參數設太短，不一定要動架構）
- 考慮更**局部化的重試**，而不是整段流程包while——`common.py`裡`detect_stage`/`run_flow`這組函式概念上已經是「往回檢查目前卡在哪個stage、只從那個stage開始重跑」的局部恢復機制，但目前不確定各遊戲腳本是否有一致採用，值得盤點現況
- 區分「防呆型exists檢查」（預期常態不存在，不該用while空轉）跟「必經型wait檢查」（預期一定會出現，逾時才是異常）兩種語意，可能需要在流程設計上更明確標示，而不是每個環節都用同一種保守寫法

**2026-07-24補充：使用者提出的具體卡點候選**（待用`game-log-query.ps1`實際量測驗證，非定案）：
1. `BackToTitle`流程裡`exists`檢查的圖片太多，跑一輪要花很久
2. 卡住到觸發reboot的地方——對應上面「整段流程包while重試」那類全域重試代價
3. `while`迴圈設定的觸發break次數太多，空轉太久才跳出
4. `wait click`有一個步驟等不到，會導致整個流程直接fail——對應上面「wait必經步驟失敗成本過高」那個問題的具體案例

**範圍評估**：這個工程橫跨全部現役遊戲腳本（Nikke/PokeCard/GF2/RebootV4），是今天完成的「舊一代函式退役到pic_click」之後的下一層優化，屬於流程/架構層級的改善，不是單純換函式呼叫。使用者已表明這是長期工程，不急著馬上動手，先記錄問題本質等後續規劃。

  **2026-07-26 補充：盤點結果 + 定案的下一步做法**：
  查證 `common.py` 確認上面第166點的疑問——`detect_stage()`+`run_flow()` 才是真正的局部恢復機制（`detect_stage`從FLOW清單尾端往回偵測目前卡在哪個stage，`run_flow`只從那個stage之後開始跑，失敗不會整段重來），但**目前只有 `PokeCard.py` 用了這組機制（4處）**，`Nikke.py`/`GF2.py` 完全沒用過。`Nikke.py`裡目前唯一在用的類似機制是 `StepsRun()`（僅2處，`FrontlineBaseRecycleRoomUpdate`那段），但那是不同、較弱的機制：失敗就把整份steps清單從頭重跑（最多5次），本質上還是全域重試，只是重試範圍縮小到子流程而非整個遊戲主流程，不是真正的「只從卡住那步接著跑」。

  使用者定案的下一步做法（因為是重構工程，要先試一段完整案例再把方法記下來，之後同樣模式套到其他段落不用每次重新推導，節省來回成本）：
  1. 先用 `game-log-query.ps1` 實際量測最近幾天 Nikke/GF2 log，找出真正最耗時/最常觸發重試的段落——不要用猜的，上面第169點列的4個候選卡點都還沒實測驗證過
  2. 挑量測出來、效益最明顯的那段當試行重構的完整小案例，套用 `run_flow`/`detect_stage` 模式（可參考 `PokeCard.py` 既有4處實際用法）
  3. 重構完把方法（如何設計每個stage的偵測函式、跟`StepsRun`/`exists`+`while`舊模式的取捨判斷準則）記下來，之後同樣套到其他段落時可以直接照做

  使用者這次先不動手，只把規劃記下來，之後再排時間做。

  **2026-07-27 第一輪試行完成（部署中，待驗證）**：`game-log-query.ps1` 新增第7個action `hotspots`（讀Detail log算相鄰事件時間差+Failed/Not Found次數排行，已排除跨run閒置與semaphore排隊等雜訊）。實測後依使用者指示排除`BackTitle()`/`EnterGame()`鏈（牽動面最大，這輪先不碰），選定`FrontlineBaseRecycleRoomUpdateEnter`/`Update`（`Nikke.py:519-541`，全檔案唯一已用`StepsRun`、且每天被呼叫8次的段落）當試行目標，把`FrontlineBaseRecycleRoomUpdateEnter`改成`common.run_flow`局部恢復。已依`game-sikulix-skl-deploy`SKILL部署（commit `f187a67`，已push origin+nas），**但部署當下尚未經過任何排程實跑驗證**，需等下一輪排程(21-24或04-08)跑完後用`game-log-query.ps1 search -Pattern "Enter_recycle_room|Enter_upgrade_tab|Select_category"`確認新程式碼真的執行。過程中意外發現「即時連遠端探測」的測試方法本身不安全（會跟`RebootV4`自己寫Detail log的動作產生檔案鎖衝突，實際造成`RebootV4`兩次`CapturePic Permission denied`），之後不再用這種方式測試，改成部署後被動查log驗證。完整細節見 `[[home/project_sikulix_game_automation]]` 「Nikke 加速計畫」章節。

  **2026-07-28驗證成功**：跨兩輪排程(04:02起跑、07:12watchdog重啟後那輪)的Detail log都出現`run_flow`/`detect_stage`專屬訊息(`check`/`detect`/`current stage`/`run` + 三個stage名稱)，全天無`[StepsRun][FrontlineBaseRecycleRoomUpdateEnter]`字樣、無相關Exception，證實新程式碼確實執行且穩定。第一輪試行完成。同一天log另外發現兩個跟本次改動無關的既有問題（`InfinitePass()`呼叫未定義的`InfinitePassGetCheck`、`CapturePic`偶發路徑拼接錯誤導致Permission denied），已如實記錄在project memory但**尚未另開TODO追蹤**。下一步：持續觀察1-2天確認長期穩定 + 整理run_flow適用性判斷準則供套用到其他候選段落。

  **2026-07-29補充：run_flow方案的stage判斷風險**：**使用者原文**：目前規劃就是往 run_flow 這裡去發展。可是會有一個問題，就是一個 stage 到下一個 stage 如果中間的 loading 太久或者轉場動畫太長，這邊沒辦法判斷現在是哪一個 stage 就會再重頭開始，結果就是浪費時間，這個考量也要算進去。
