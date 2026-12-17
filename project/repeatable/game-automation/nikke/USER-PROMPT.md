# USER-PROMPT

（append-only；以下依時間順序累積使用者原文，不修改、不刪減既有內容。2026-09-17 由舊檔 `requirements-raw.md` 遷移，內容逐字保留，僅補上本行遷移說明。）

---

2026-08-28：

> 建立一個 long term 的 project
> 叫做 NIKKE 是協助我修改維護遊戲點擊的
> 你先把你知道的資訊跟我校對有沒有問題
> 先讀 WIKI

（Claude 讀完 wiki + `game-sikulix-index` SKILL，並實地掃描 `Nikke.py` 源碼後，提出 A 區源碼實測事實、B 區待確認事實、C 區 3 個源碼發現、D 區 5 處文件互相打架）

---

2026-08-29：

> D 區以 wiki 為準，先建檔，兩個 bug 記進 RESUME

**解讀**：
- D-1~D-5 全部以 `llm-wiki/wiki/game-automation-system.md` 為準，`game-sikulix-index` SKILL 的架構數字標為過期。
- 「兩個 bug」= C-1（`MissionSpe` 開關被 `def` 覆蓋）與 C-2（`InfinitePassGetCheck` 未定義），這輪不修，記入待辦（見 [items/todo-missionspe-dead-switch.md](items/todo-missionspe-dead-switch.md) / [items/todo-infinitepassgetcheck-undefined.md](items/todo-infinitepassgetcheck-undefined.md)）。
- C-3（`.skl` 是死檔）使用者未回覆 → 保留為 open finding，不影響建檔（見 [items/done-nikke-skl-dead-files.md](items/done-nikke-skl-dead-files.md)）。

**結構沿用**：與 `../gf2/` 完全相同的六檔骨架（使用者 2026-08-28 建 GF2 專案時指定）。2026-09-17 再改採 `README.md`/`STATE.md`/`USER-PROMPT.md`/`items/` 樣式（見下方 2026-09-17 條目）。

---

2026-09-17：

> 檢查一下nikke這幾天的log把fail的部分記錄起來，存在 C:\ClaudeCode\workflow-backup\project\repeatable\game-automation\nikke 的待辦事項，分成條列的條目

（處理結果：原本記錄進 `runtime/RESUME.md` 新增章節，隨下方指示搬遷到 `items/done-2026-09-17-logcheck-fails.md`；2026-09-20 依 `sikulix-maintain-method` 方法論5 再拆成四個獨立症狀項目：[items/todo-2026-09-16-run-silent-termination.md](items/todo-2026-09-16-run-silent-termination.md)／[items/todo-2026-09-16-peoplecheck-fail-repeat.md](items/todo-2026-09-16-peoplecheck-fail-repeat.md)／[items/done-1780481669791-infinitepass-location-lead.md](items/done-1780481669791-infinitepass-location-lead.md)／[items/done-1778550144057-context-mismatch.md](items/done-1778550144057-context-mismatch.md)）

---

2026-09-17：

> 把 `C:\ClaudeCode\workflow-backup\project\repeatable\game-automation\nikke` 依照下面這個做為範例修改資料儲存樣式
> `\\192.168.14.14\download\claude-skills\02-project\repeatable\asset-maintain\project-running-maintain`

（處理方式：只採用該範例的「資料儲存樣式」——`README.md`（目標）／`STATE.md`（index：摘要表＋連結）／`USER-PROMPT.md`（本檔，逐字保留使用者原文）／`archive/2026-10-26-done-items/done-*.md`／`items/todo-*.md`（一項一檔，狀態＋日期 header＋逐字保留敘事）——不引入該範例所屬的 `claude-skills` repo 治理機制本身（QA subagent gate、`/project-run`、`execute-item`、synology-git backend 等，那套系統跟 Nikke 的腳本自動化領域無關）。原 `INDEX.md`／`requirements-raw.md`／`runtime/RESUME.md` 三檔內容已分別遷移進 `README.md`／本檔／`STATE.md`+`items/*.md`，並移除原檔。`agent/AGENT.md`（硬性規則）、`agent/PROJECT.md`（CODE INDEX）、`runtime/PROCESS_LOG.md`（逐 session 紀錄）、`runtime/evidence/`（事故截圖）維持原位不動——這四份文件在範例專案裡沒有對應物，是 Nikke 領域本身需要的內容，不屬於這次「儲存樣式」遷移的範圍。）

---

2026-09-20：

> 請比照這個新方法論，重新整理你這個專案自己的待辦清單。
> 背景：今晚 PokeCard 那邊一晚出現兩個症狀（無條件重開機 workaround、account1 卡在強制廣告），對方在對話裡把兩者兜成一個因果故事（還編了一個「逾時→重開機→daily_reward 沒鎖→重跑→又逾時→又重開機」的推論），使用者直接糾正：「你不要把事情全部都兜再一起處理，根本理不清楚。把它分開歸類存成 item 處理」。已記錄成 `sikulix-maintain-method` 方法論5（`project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md`，commit `80f22ab`）。請照同一套方法論掃描並重新整理本專案裡已經記錄的待辦項目，看有沒有類似的 bundling 需要拆開。方法論本身已經是通用的（不限 PokeCard），直接引用即可，不用重新發明一套。

（處理結果：掃描全部 28 個 `items/*.md`，找到兩處違反方法論5的 bundling——`done-2026-09-17-logcheck-fails.md` 把 6 個不同症狀塞進一個檔案，拆成 [items/todo-2026-09-16-run-silent-termination.md](items/todo-2026-09-16-run-silent-termination.md)／[items/todo-2026-09-16-peoplecheck-fail-repeat.md](items/todo-2026-09-16-peoplecheck-fail-repeat.md)／[items/done-1780481669791-infinitepass-location-lead.md](items/done-1780481669791-infinitepass-location-lead.md)／[items/done-1778550144057-context-mismatch.md](items/done-1778550144057-context-mismatch.md)（其餘兩項不算獨立症狀，分別折進 [items/todo-wait-click-fail-reduction-pointer.md](items/todo-wait-click-fail-reduction-pointer.md) 的補充說明與 `STATE.md` 的 log 摘要備註）；`done-f13-residual-followups.md` 把「彈窗卡死根因未查」跟「修復當下疑似有人同時改動同一段程式碼」兩個無關發現塞在一起，拆成 [items/todo-f13-popup-hang-rootcause.md](items/todo-f13-popup-hang-rootcause.md)／[items/done-f13-concurrent-file-edit-mystery.md](items/done-f13-concurrent-file-edit-mystery.md)。新拆出的檔案都補上「這次剛好同一輪/同一時段發生，沒有證據證明因果關係」的明確聲明。`todo-buy-series-f12.md`（BuyNormal/BuyPVP/BuyJunk）評估後維持合併——三者是同一個已驗證根因（樣板圖過期，各自有截圖佐證）的三個獨立案例，屬於方法論5明文允許的「有證據的因果/同根因才合併」情形，不是無憑據的因果故事。`STATE.md`「新項目如何記錄」補上第 5 點，把這條方法論的判準寫進本專案的收工規範。）

---

2026-09-27：

> 讀取log並記錄一下運作狀態

（處理結果：查 09-26/09-27 兩天 log，發現本專案查證史上第一次真正的 Exception 級錯誤（`CapturePic()` PermissionError，共 42 次），拆成 [items/todo-capturepic-permission-denied-fullpath.md](items/todo-capturepic-permission-denied-fullpath.md)；另記錄 [items/todo-2026-09-26-27-runs-incomplete.md](items/todo-2026-09-26-27-runs-incomplete.md)；即時查證發現已知的空白 SikuliX IDE（F5）仍存在、已存活 3.8 天；過程中也發現查證期間 09-20 拆分出的兩個 item 檔案被別的 session 無 pathspec 的 commit 意外掃走又復原，已重新刪除。）

---

2026-09-27：

> 和pokecard討論一下修復方式，看現在有甚什麼可以增加運作效率讓一輪跑完需要的時間變短的，用規定好的方式處理，先不要急著做，先給我討論結果讓我評斷

（處理結果：追出 `RebootRemoteByChrome()` 09-27 觸發 52 次、固定 `sleep(300)` 燒掉 4.3 小時，根因是既有已知的 `RunCMD` CMD 視窗依賴問題；同時發現 `CapturePic()` PermissionError 的確切根因（`utility.sikuli` 的 `img()` 回傳完整路徑）。跟 PokeCard 討論，記錄雙方意見於 [items/todo-rebootremotebychrome-sleep300-efficiency.md](items/todo-rebootremotebychrome-sleep300-efficiency.md)／[items/todo-capturepic-permission-denied-fullpath.md](items/todo-capturepic-permission-denied-fullpath.md)，雙方均未動手修改任何程式碼，彙整回報使用者裁決。）

---

2026-09-27（同日）：

> 問題一的問題不是300秒本身，如果他會過300秒只會多等，不需要一直重複，他會一直重複有其他原因你沒理解到，300秒卡52次，把他改成150秒，他就卡104次，事情不會解決。你沒有去讀解決方法是的專案和skill嗎？該不會pokecard也沒有吧，他已經踩雷超多次，我以為他會學乖才叫你問他

（處理結果：使用者糾正正確——問題框架選錯了，真正的槓桿是「為什麼 `RunCMD Fail`/CMD 視窗消失一直重複發生」，不是「失敗後要睡多久」。查證 `llm-wiki/wiki/game-automation-system.md`「RunCMD 依賴 CMD 視窗」節第 301 行早就記載兩個既有修法方向（開機自動開 CMD 視窗／`RunCMD` 找不到視窗時用 Win+R 自動補開），跟 PokeCard 討論時完全沒讀到這頁，PokeCard 的回覆也沒有主動指出。已在 [items/todo-rebootremotebychrome-sleep300-efficiency.md](items/todo-rebootremotebychrome-sleep300-efficiency.md) 更正問題框架，標題與內容改為聚焦「降低 RunCMD Fail 發生頻率」，原本圍繞 `sleep(300)` 的討論保留記錄但標註為繞遠路，不刪除。）

---

2026-10-22：

> 找一個有把握的問題修正
> 如果是點擊流程最好是可以修改成 STATE FLOW

（處理結果：/project-run 選定 InterceptionBOSS() 當日次數用完仍進場的浪費（10-21 run2 0/3）；因 STATE FLOW 化需新樣板且 AGENT.md 規則 4 禁即時探測，本次縮小範圍只加「當日完成標記」（Nikke.py +5 行，非 STATE FLOW），詳見 [items/todo-interceptionboss-daily-lock-0of3.md](items/todo-interceptionboss-daily-lock-0of3.md)／plans/nikke-interceptionboss-daily-lock；尚未被真實排程執行、效果未驗證；STATE FLOW 化列為待裁示。）

---

2026-10-22（第 2 次 /project-run，同引數）：

> 找一個有把握的問題修正
> 如果是點擊流程最好是可以修改成 STATE FLOW

（處理結果：選定 CloseRemoteChrome() 迴圈無上限（10-22 約 20 分鐘）；依既有 audit 判為遠端連線層、不做 STATE FLOW，只加迴圈上限（Nikke.py +7 行，非 STATE FLOW）；詳見 [items/todo-2026-10-22-closeremotechrome-20min-loop-0153-1413.md](items/todo-2026-10-22-closeremotechrome-20min-loop-0153-1413.md)／plans/nikke-closeremotechrome-loop-cap；尚未被真實排程執行、效果未驗證。）

---

2026-10-22（第 3 次 /project-run，同引數）：

> 找一個有把握的問題修正
> 如果是點擊流程最好是可以修改成 STATE FLOW

（處理結果：選定 MissionSpeEnter() 的 timeout 註解錯字（F9，`15 分鐘` 改 `5 分鐘`）；純註解、非 STATE FLOW、無執行期行為變更；詳見 [items/done-missionspe-comment-typo-f9.md](items/done-missionspe-comment-typo-f9.md)／plans/nikke-missionspe-comment-typo-f9。）

---

2026-10-25（晚，/project-run）：

> 都記錄到專案
> 並用 /project-run 解決
> 記得依照修改流程處理

（處理結果：F1～F5 已寫入 items；尚未處理成因，詳見 [items/todo-2026-10-25-evening-interceptionboss-backtitle-ark-lobby-stall.md](items/todo-2026-10-25-evening-interceptionboss-backtitle-ark-lobby-stall.md)／plans/(done)nikke-20261025-evening-stall。）

## 2026-11-22 偵察腳本 import 規則（game-fix simply-check 逐條詢問）

> 這個要記錄在遊戲專案不是 game-fix

（對應規則：寫偵察腳本時不要 `import Nikke`/`import GF2` 借用函式，會把整套生產流程真的跑一遍；已從 game-fix 刪除。）


## 2026-11-22 遠端畫面導航（game-fix simply-check 逐條詢問）

> 記在遊戲專案

（對應規則：遠端遊戲畫面不要走「側邊選單→清單頁往下捲動找目標」，遠端拖曳不順；改從大廳直接點該功能自己的橫幅/入口圖示。已從 game-fix 刪除。）


> 補充（2026-11-22）：剛剛好幾個說記在遊戲專案，不只是記在NIKKE。像這個是 pokecard，然後前一個大廳的是 nikke 的，然後有的是 GF2 的，還有一些可能是 GF 的（此處「遠端畫面導航」與「import 規則」的歸屬以此為準：大廳導航＝nikke；import 規則＝nikke＋gf2。）

## 2026-12-09 鑽石不准花（常駐規則：agent/AGENT.md 規則 14）

> 鑽石是我抽卡用的
> 千萬不要花掉了
> 其他商店也是
> 這件事情幫我記錄起來
