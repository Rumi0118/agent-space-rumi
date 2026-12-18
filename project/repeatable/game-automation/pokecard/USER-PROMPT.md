# USER-PROMPT

（append-only；以下依時間順序累積使用者原文，不修改、不刪減既有內容。2026-09-17由舊檔`requirements-raw.md`遷移，內容逐字保留，僅補上本行遷移說明。）

---

2026-09-03：

> pokecard 專案 他卡住了

> 修好問題
> 讀取專案
> 開subagent確認
> 你上次修也講得斬釘截鐵

> 讀取pokecard project
> 先更新資料進去

> 屬於longterm

---

2026-09-12：

> 處理每日任務收取失敗的問題
> 兩個帳號都確認收取成功才算完成
> 依照流程一次處理一個問題
> 其他都先記錄到待辦，等接著輪到了再處理

> 1. 收取還是失敗
> 2. RunSelfPVP(5) 結束後沒有把視窗關掉，造成跑 RunPool(target="limit", win_target=50) 的時候兩個 account 都還在，遠端筆電不堪負荷運作極慢
>
> 一樣先處理 1
> 2 先記起來待辦

> 所以你的問題就收斂了

---

2026-09-14：

> PokeCard.py 累積了很多近期修 bug 留下的超大行內註解——有些單一註解區塊 15-30 行，塞滿完整事故敘事、時間戳、margin 計算、推理過程，導致檔案很難讀，之後每次讀取（除錯/review/再修改）都浪費 token。要把這些肥大註解精簡到合理程度——而且重要的是，動手前要先確認這個專案是不是已經有處理這種情況的既定慣例，有的話照著做；如果照著慣例走需要順便建立支援結構（例如索引），也一併做。
> 現在要修的就是 BackTitle() 沒有回到首頁
> 記住這種收斂的作法
> 集中你的注意力
> 除了你要處理的事件以外的雜項
> 都先儲存到專案的待辦往後再處理
> 這個做法幫我儲存成 command 流程並綁在我們的解 bug 規則內

> daily_reward
> mail_receive
> 和前面的 FLOW 概念跑掉了欸
> 應該要用 PAGE 來當步驟吧

---

2026-09-13：

> 現在又卡住了
> 你是不是改掉了什麼原本可以跑的部分

> 查詢一下以前哪一個版本可以用
> 把那一段回復到那個版本
> 先把你查詢結果跟我說
> 先不要動手

> friend_click 也用頁面的方式做成 STATE
>
> 先把這個目標跟前面的查詢結果詳細存回專案
> 這樣以後就不用重複調查

> /project-run 先把 friend_click 也用頁面的方式做成 STATE

> 剛剛說的存到專案是存到
> C:\ClaudeCode\workflow-backup\project\repeatable\game-automation\pokecard
> 你存錯地方了

---

2026-09-17：

> POKECARD 我看了一下
> 加了一大堆 TIMEOUT
> 那只是讓程式不要卡住
> 對於實際運作的精準度完全沒有幫助
> 我希望之後不要繼續往這個方向發展
> 而是要讓他圖片點擊更精準更確實
> 才會真的順暢省時間

（處理結果：`sikulix-maintain-method`方法論3——優先修圖片點擊精準度，不預設用延長timeout當修法。）

---

2026-09-17：

> 我希望State 的範例改成這樣子
>
>         {
>             "name": "Enter_PVP",
>             "check": lambda: bool(region.exists("pvp_private_pvp_btn.png", 0)),
>             "action": lambda:
>                 common.pic_click("pvp_others_battle_btn.png", region=region)
>                 and common.pic_click("pvp_private_pvp_btn.png", sec=90, method="find"),
>         },
>
> 這樣子他沒有等到下一張圖就會自動截圖
> 方便判斷出了什麼狀況
> 一樣幫我加到
> C:\ClaudeCode\workflow-backup\project\repeatable\game-automation\sikulix-maintain-method

> 預期要出現的 exists 用 common.pic_click(Pic, method="find"),
> 不知道會不會出現的 exists 再用 region.exists

（處理結果：`sikulix-maintain-method`方法論4；套用到`Enter_PVP`並全面套用到`Enter_battle()`/`PersonalEnterSelfPVP()`，過程中發現並修正一次「轉換時遺漏原本`region=region`參數」的回歸——見[items/done-timeout-inflation-revert.md](items/done-timeout-inflation-revert.md)。）

---

2026-09-17：

> /project-run 先把過多的 timeout 精簡 依照我們的新方向處理問題

（處理結果：`plans/pokecard-timeout-inflation-revert/`，見[items/done-timeout-inflation-revert.md](items/done-timeout-inflation-revert.md)。）

---

2026-09-17：

> 這是一個範圍取捨，跟你給的範例不是逐項對照複製：更早期的37段歷史（F1-F10系列事故、多份Contract）目前仍留在凍結的PROCESS_LOG.md裡，沒有被逐一改寫成獨立items——如果你想要那部分也補齊成items格式，我可以另外處理，但那是一個相當大的工程（要逐段精確濃縮、確保不遺漏），這次先沒有自作主張展開。
>
> 這個要麻煩你做
> 把它整理出來

（處理結果：37段歷史全數濃縮進`items/done-*.md`，見STATE.md已完成索引。）

---

2026-09-17：

> 把
> C:\ClaudeCode\workflow-backup\project\repeatable\game-automation\pokecard
> 依照下面這個做為範例修改資料儲存樣式
> `<NAS-SMB>\download\claude-skills\02-project\repeatable\asset-maintain\project-running-maintain`

（第一輪處理：只把`runtime/RESUME.md`內容改成index格式，檔名保留不變，`INDEX.md`/`requirements-raw.md`也保留原名，`PROCESS_LOG.md`凍結不再新增。經跨session溝通得知Nikke/GF2選擇了不同變體——直接改檔名`INDEX.md`→`README.md`／`requirements-raw.md`→`USER-PROMPT.md`／`RESUME.md`→`STATE.md`、`PROCESS_LOG.md`繼續append不凍結。使用者後續透過另一個session裁示：統一比照Nikke/GF2的做法，見下方2026-09-17裁示條目。）

---

2026-09-17（透過另一session轉達的裁示）：

> 使用者已就三專案儲存樣式分歧做出裁示：統一成一種作法，用 Nikke／GF2 那個做法，待辦分成 items。也就是要改名 INDEX.md→README.md、requirements-raw.md→USER-PROMPT.md、RESUME.md→STATE.md（不是只改內容形狀、保留舊檔名），並把 RESUME.md 的內容拆成 items/done-*.md／items/todo-*.md 一項一檔，舊三檔用 git mv 搬進 archive/<日期>-old-storage-style/ 保留原始內容（不是刪除）。

（處理結果：`INDEX.md`/`requirements-raw.md`/`runtime/RESUME.md`已git mv進`archive/2026-09-17-old-storage-style/`；`README.md`/`STATE.md`/本檔（`USER-PROMPT.md`）已建立；`runtime/PROCESS_LOG.md`恢復為持續append狀態（不再凍結），與Nikke/GF2對齊；`agent/AGENT.md`讀取順序與收工前規則已同步更新指向新檔名。）

2026-10-05（`/game-log-review` 帶參數）：

> 剛剛卡很久哪在哪裡
> 試著處理一下
> 我手動把它停掉了
> 用 " /project-run " 處理

（處理結果：`plans/pokecard-battle-status-timeout-exit`，見 `items/done-battle-status-timeout-exit.md`。）

2026-10-06（`/game-log-review` 後）：

> 早上這一輪是失敗的
> 所以本來前幾天都可以完整收完的現在又改壞了
> 幫我用 /project-run 處理

（處理結果：`plans/pokecard-morning-run-completion-regression`，見 `items/done-region-none-guard-in-game-run.md`；O1 歸因結論：本 session 的 commit 皆非原因。）

2026-10-08（`/game-log-review pokecard` 後）：

> friend_click() 的效率超級差
> 需要改進

2026-10-08（回覆選項 A–D 後）：

> /project-run 先做 A

（處理結果：`plans/pokecard-friendclick-check-region-scope`，見 `items/todo-friendclick-slow-efficiency-measurement.md`；選項 B／C／D 與 F1 待裁示。）

2026-10-11（`/game-log-review` 後）：

> 檢查發現 account 1 每日禮物沒有確實領取完成

2026-10-11（回報後）：

> 用  /project-run  處理 items/todo-dailyget-claim-gift-step3-fail-but-done-logged.md

（處理結果：`plans/pokecard-dailyget-claim-gift-confirm-guard`，見 `items/todo-dailyget-claim-gift-step3-fail-but-done-logged.md`；O5 真實 run 驗證待使用者手動觸發 PokeCard，F3／F5 待裁示。）

2026-10-18（`/game-log-review pokecard` 後）：

> 預設模式已寫入：sop-default-fix-flow.md，
>
> 另一個 nikke session有修改了預設處理模式，你這邊記得跟進方法，之後pokecard也用一樣的概念處理問題

（處理結果：`agent/AGENT.md` §3 新增規則 10，指向 `sikulix-maintain-method/sop-default-fix-flow.md`。）

2026-10-22（`/project-run` 找有把握的修正）：

> /project-run 找一個有把握的問題修正
> 如果是點擊流程最好是可以修改成 STATE FLOW

（處理結果：`plans/pokecard-selfpvp-password-state-flow`，見 `archive/2026-10-30-done-items/todo-selfpvp-password-state-flow-passive-observation.md`；未實跑、遊戲 repo 未 commit，取捨與待裁示見該 item。）

2026-10-23（`/project-run` Self_pvp_password 收尾後）：

> 我把git刪掉了

> 在專案記下
> 現在沒有 git
> 沒有我的允許不准改我的程式碼
> 要試也是原程式碼以外另外建函式來試

（處理結果：`agent/AGENT.md` §3 新增規則 11（本機沒有 git）、規則 12（未經允許不改程式碼、試驗另建函式），並在規則 6、10 加註；未改任何程式碼。）
> APP 改版了
> 這一段的步驟要改
> 中間多了好幾段 STEP

> 照 C:\ClaudeCode\workflow-backup\project\repeatable\game-automation\sikulix-maintain-method 處理

> 反正舊的FLOW跑不了了
> 直接改舊的就好了

> 可以，現在跑 (Recommended)

（處理結果：改寫 `PersonalEnterSelfPVP`，見 `items/todo-selfpvp-private-room-newui-20261029.md`。）

> 兩邊都用加入
> 然後輸入密語
> 也可以作用
> 你試試看
> 這樣會簡單很多

（處理結果：改成兩帳號共用「參加→輸入密語」；單函式實跑兩邊 25/26 秒進房，見 items/todo-selfpvp-private-room-newui-20261029.md 的 2026-10-30 節。）

> 把12 min enter timeout拿掉

（處理結果：handle_enter 的 ENTER_TIMEOUT 檢查與常數已刪，見 items/todo-selfpvp-private-room-newui-20261029.md。）

> 單帳號和雙帳號的讀取速度差很多

（處理結果：Join_room 房間頁等待 30→90 秒，尚未實跑，見 items/todo-selfpvp-private-room-newui-20261029.md。）


> 停掉重跑

（處理結果：已停排程的 PokeCard java 並用新碼重跑；第一次因滑鼠被鎖 False，見 items/todo-selfpvp-private-room-newui-20261029.md 的 10:00–10:25 節。）

> 再重跑一次

（處理結果：兩帳號回首頁後重跑，account1 到密語對話框但 header 90 s 內沒找到、之後房間頁才出現；未觀察到 -> 1，見同一節。）

> 你自己重試到進房間成功

（處理結果：header 等待 90→300 s、Enter_battle 步驟補等「玩法」鈕 90 s；實跑 account1／account2 各 True，完整兩帳號連續一輪也都 True（172 s／211 s）；見 items/todo-selfpvp-private-room-newui-20261029.md 的 11:51–12:17 節。）

2026-10-30（孤兒鎖討論）：

> 為什麼會有孤兒鎖

> 怎麼避免這個疏漏
> 這很嚴重
> 沒發現就會一直卡下去

> 我要處理的是機制

> 重點是避免你忘記解鎖

（處理結果：AGENT.md 規則 14、`stop-java-with-lock.ps1`；見 AGENT.md。）

2026-10-30（limit 特別回顧版）：

> 現在的 limit 戰鬥
> 活動有開啟
> 但是現在是特別回顧版的
> 不是常態
> 原本的寫法在常態的應該可以通用
> 可是現在開的特別回顧版不能用
> 能夠寫成兩邊都通用嗎

（處理結果：見 items/todo-limit-review-layout-20261030.md。）
## 2026-11-16 新增長期任務 item

> 幫我記錄一個新的 item 做長期任務，不輕易完成，
> 一輪一輪不斷做改進
> 主要目標是加快流程，減少從開始到結束花費的總時間
> 可以先把上面調查的結果都存到這個 item 當作參考資料

（處理結果：見 items/todo-longterm-total-runtime-reduction.md；基線證據在 items/evidence-total-runtime-baseline-20261116/。）

## 2026-11-16 `/game-fix --all pokecard` 階段 B 裁示（AskUserQuestion 原話）

> 沒有活動鈕就是沒活動，之前的 item 應該有記錄到
> 你搜尋確認一下把他統整歸納一下

> 全部保留不動

> 算進去，第一輪只量測 pool50 細項（建議）

> 加，連續失敗到上限就重開遠端機

> 連續失敗 3 次（約 45 分鐘）（建議）

> 改字樣，並拿掉 11-15 加的截圖（建議）

> 做，抽成共用函式

（處理結果：見 items/todo-personalenterlimit-crd-gone-runpool.md、todo-find-games-timeout-recurring-20261110.md、todo-mail-receive-unswipeable-promo-pack.md、todo-longterm-total-runtime-reduction.md。）

## 2026-11-22 轉場動畫截圖規則（game-fix simply-check 逐條詢問）

> 剛剛好幾個說記在遊戲專案，不只是記在NIKKE。像這個是 pokecard，然後前一個大廳的是 nikke 的，然後有的是 GF2 的，還有一些可能是 GF 的

（對應規則：不要在還沒確認轉場動畫播完時就截圖、判斷「按鈕不存在」；先用分階段等待排除截太早。已從 game-fix 刪除。）


## 2026-11-22 PokeCard 不建 .skl（game-fix simply-check 逐條詢問）

> 記在 PokeCard 專案

（對應規則：PokeCard 不要建 .skl，直接對 `.sikuli` 執行；已從 game-fix 刪除。）


## 2026-11-27 MuMu 啟動方式、廣告分頁三種做法（/game-log-review pokecard）

> 啟用遊戲的路徑開起來會是啟動器
> "C:\Program Files\Netease\MuMuPlayer\nx_main\MuMuNxMain.exe" -p jp.pokemon.pokemontcgp -v 0
> "C:\Program Files\Netease\MuMuPlayer\nx_main\MuMuNxMain.exe" -p jp.pokemon.pokemontcgp -v 1
>
> 啟用遊戲也可以雙點擊桌面捷徑
>
> pokecard 開起來會在模擬器的第二分頁
> 發現廣告可能有幾種做法
> --不管哪種作法都得先點廣告讓他開出來，不然他還是都會再跳，有點過廣告會一段時間不再跳出來
> 1. 關掉遊戲模擬器重啟模擬器
> 2. 把廣告出現的第三分頁第四分頁關掉
> 3. 廣告點出來之後不理他，直接切換到第二分頁的遊戲分頁
> 目前想到上面三種解決流程，選一個速度快穩定度高的

> 這些運作細節有存在專案裡面嗎？還是只存在item裡面隨著封存被遺忘？

（對應：運作細節寫進常駐頁 `agent/PROJECT.md` 第 5 節；兩個 item 的 2026-11-27 補只放查證與比較。）
