# RESUME — 最權威進度／下一步

> **最新（2026-09-22）：3 個 game-sikulix-* SOP SKILL 搬遷完成，O1-O6 全部 GREEN**——
> 依 `plans/sikulix-maintain-method-consolidate-sop-skills/`Contract（QA計畫審核5輪，
> 第1-4輪CHANGES REQUIRED、第5輪APPROVED，commit`807546b`）完成：(1) 新增
> `sop-run-validate.md`／`sop-template-recapture.md`／`sop-nikke-limited-event-recapture.md`
> 三份檔案，完整收錄原本分散在`game-sikulix-run-validate`／`game-sikulix-template-recapture`／
> `game-sikulix-nikke-limited-event-recapture`三個SKILL裡的抓圖/執行驗證/樣板圖重抓方法（42個
> 標題+2個版本沿革區塊+template-recapture觸發段落夾帶的2段方法論，逐字保留具體數字/commit
> hash/案例細節）；(2) 三個來源SKILL.md瘦身——frontmatter與「適用範圍/觸發條件」判斷準則
> 逐字不變（`Skill()`載入行為/觸發判斷不受影響），其餘內容改成指標段落指向對應sop-*.md；
> (3) `INDEX.md`/`agent/AGENT.md`同步更新，納入這3份sop-*.md進本專案「管」的範圍（單一腳本
> 具體樣板圖/座標仍排除）。**依使用者裁示，19個跨專案引用檔案（pokecard/nikke/gf2/
> game-scheduler）與`TAXONOMY.md`/`CONTRACT.md`全程不觸碰**（O1c執行前`git hash-object`
> baseline、O6執行後重新核對21個檔案hash完全一致）；兩階段掃描（關鍵詞錨點+人工核對）找出
> 9筆既有引用會因本次搬遷失準（多數是`§3`/`§B-3/B-4`/「開頭第一條」這類位置性引用），全部
> disposition=accept、記錄於`evidence/no-touch-baseline.md`，不越權修改。完整Contract執行
> 細節見`plans/sikulix-maintain-method-consolidate-sop-skills/sikulix-maintain-method-consolidate-sop-skills.md`
> Evidence段落。**下一步**：送回QA subagent做執行後審核（第4步），不要重新調查。

> **最新（2026-09-21）：`agent/PROJECT.md` 重組完成＋新增 checklist command**——使用者指出
> 原文件已累積到8條方法論＋2個Pattern＋1個觀察（11個top-level項目，438行），靠session一次性
> 通讀記住全部規則容易漏掉、每次做不完整。依`plans/sikulix-maintain-method-reorganize-checklist/`
> Contract（QA計畫審核3輪APPROVED）完成：(1) `agent/PROJECT.md`重組——加TOC索引、方法論依1-8
> 統一編號順序物理重排（原方法論5曾排在方法論8之後）、依主題分組（方法論/Pattern/觀察三段），
> **內容本身逐字保留，未刪減任何具體數字/commit hash/原話引用/例外但書/教訓**（O1窮舉11項目
> 全部具體事實點為比對基準，O2逐項核對比對成功）；(2) 新增`commands/sikulix-maintain-checklist.md`
> ——11個群組（對應11個項目）＋57個子checkbox（各項目的修法設計原則/診斷方法/判斷準則子點），
> 供實際觸碰Nikke/GF2/PokeCard/GF/common.py前逐條核對；(3) `agent/AGENT.md`新增指向這份checklist
> 的入口（見該檔）。**建議跨專案入口指標（不越權代改）**：pokecard／nikke／gf2／gf 各自的
> `agent/AGENT.md` 之後可自行加入指向 `commands/sikulix-maintain-checklist.md` 的入口指標，本專案
> 依`agent/AGENT.md`硬性規則2不越權代為修改其他專案檔案，僅在此記錄建議。完整Contract執行細節見
> `plans/sikulix-maintain-method-reorganize-checklist/sikulix-maintain-method-reorganize-checklist.md`
> Evidence段落與`evidence/baseline-inventory.md`／`evidence/skeleton-files-baseline.md`。

> **最新（2026-09-14 深夜，交接用摘要——使用者要求存檔後開新session）**：
> `pokecard-friendclick-cross-account-starvation-root-fix`的O1稽核+O2
> 修復已完成並commit（詳見`../pokecard/runtime/RESUME.md`最上方完整
> 摘要，這裡不重複），**下一個session的第一件事是把完整Contract送回
> QA subagent `aeec5b9809c283bb9`做執行後審核**，不要重新調查。
>
> **本次稽核過程新確認的方法論重點（值得沉澱）**：
> 1. **「成功後單次確認閘」Pattern 1出現了第3個變體**——不是BackTitle
>    確認閘本身失效（前2個案例是這個），這次是確認閘失效**之後**，
>    外層逾時判定用的時鐘（`status_time`）沒有反映「核心工作本體
>    已經成功過」這件事，導致下一輪被舊時鐘誤殺。教訓：檢查一個
>    「成功後需要確認」的設計時，不能只看確認本身有沒有重試機制，
>    還要往外一層檢查——確認失敗後，外層任何逾時/退出判定用的時間戳
>    有沒有在「核心工作已成功」那一刻被正確更新，否則同一個核心bug
>    會在完全不同的層級（不是確認閘、是逾時判定起算點）重演。
> 2. **委派subagent做機械化log資料蒐集時，仍需要自己抽查驗證**——
>    本次委派一個general-purpose subagent做item2/3的log拆分統計，
>    subagent的工作本身相當紮實（正確抓到Contract自己「796秒」引用
>    錯誤的真正原因），但後續在subagent報告基礎上直接讀`handle_
>    friend_click()`原始碼時，找到了subagent資料蒐集範圍之外、更
>    嚴重的獨立bug（F1的status_time問題）——分工得當（機械化資料
>    蒐集交給subagent、關鍵邏輯判讀自己來）是本次能發現這個bug的
>    關鍵，純粹委派而不自己交叉核對程式碼，很可能會錯過。
>
> **最新（2026-09-14 稍晚）**：累積到3個真實案例後，使用者裁示接手
> 處理「跨帳號長呼叫佔用單執行緒主迴圈」的更根本解法（不再只是墊高
> timeout預算）。已開`../pokecard/plans/pokecard-friendclick-cross
> -account-starvation-root-fix/`Contract，QA計畫審核進行中。這是本輪
> 風險等級最高的Contract，涉及重新設計已穩定的`friend_click()`核心
> 迴圈邏輯，刻意設計成允許O1稽核後得出「暫不修改」這個合法結論。

> **最新（2026-09-14 16:38）：跨帳號飢餓觀察累積到第3個真實案例，
> 證實780秒margin修復是緩解不是消除**——今天下午（15:20:43全新
> process）account1完整成功跑完每日鏈路，但account2再次
> `daily_get timeout`（16:28:43，821秒 vs 780秒預算，超出41秒），
> 根因是account1這次的friend_click() 40-loop耗時約11分鐘，比先前
> 測到的582-613秒更長。確認不是confirmation閘bug復發、不是修復
> 失效，是已知殘留結構性風險的第3次真實發生。詳見`agent/PROJECT.md`
> 「跨帳號長呼叫佔用單執行緒主迴圈」觀察區。**是否該投入更根本解法
> （打斷40-loop改可分段恢復、或調整排程架構），累積到3個案例後
> 留給使用者裁示。**

> **最新（2026-09-14）：新增「方法論」類別，收錄方法論1（Contract修復
> 的程式碼註解紀律）**——使用者直接指出PokeCard.py被本session多次
> Contract修復塞爆長篇註解（完整根因推導/時間戳/margin計算都複製進
> 程式碼），造成難讀+每次讀取都浪費token。新規則：程式碼註解只留一行
> 指標（`# plans/<name>（日期）：<摘要>`），完整推導留在Contract檔案，
> 另外在各腳本自己的`agent/PROJECT.md`建立「Contract修復索引」表格
> 供查詢。已在`../pokecard/agent/AGENT.md`加入規則9作為發現入口。
>
> **待驗證**：使用者要求清掉本次對話記憶、用一個全新（無上下文）的
> session單靠這些文件去執行PokeCard.py的實際清理，測試這個方法論是否
> 真的可被發現、可被正確遵循。這次測試的執行記錄見
> `runtime/PROCESS_LOG.md`「2026-09-14（續）」節與
> `../pokecard/runtime/PROCESS_LOG.md`對應節次。**盲測已完成，成功**：
> 全新subagent靠`pokecard/agent/AGENT.md`規則9一路連到本方法論，正確
> 執行清理（PokeCard.py 1508→1345行，建立Contract修復索引表格）。
>
> **`PersonalEnterLimit`卡住迴圈修復完成，O1+O2 GREEN、QA執行後審核
> APPROVED（計畫審核3輪+執行後審核2輪，commit`e13f390`）**：確認
> `WheelToTarget()`486行`region.exists(clickCheck)`零/短等待（實測
> 3-4秒）是根因，比照`game-sikulix-template-recapture` skill已記載的
> `common.pic_click()` sec=0陷阱的變體（這次是bare`region.exists()`
> 無明確timeout參數，不是`pic_click`）。執行後審核抓到2處Evidence
> 文件用字缺陷（時間戳算錯、行號未標註查詢基準commit），均為文件
> 缺陷非程式碼缺陷，已修正。
>
> **額外發現一個更通用、更重要的設計陷阱，已記錄為方法論2**（見
> `agent/PROJECT.md`）：`common.py`的`detect_stage()`「check缺席時
> fallback用action當探測」設計，會讓FLOW裡任何一個沒有獨立`"check"`
> 鍵的步驟，其`action`在同一週期內被呼叫兩次（一次探測、一次真正
> 執行）——若要幫這種步驟的等待時間調長，必須先確認它有沒有獨立
> `"check"`，沒有的話要先補上（沿用原本短等待）才能安全加長`"action"`
> 的等待，否則會誤傷探測本身、拖慢健康路徑。這是本次QA審核三輪才抓到
> 的一個容易被忽略的設計細節。

> **最新（2026-09-14）：兩項修復的O3真實情境同時驗證成功，完整閉環**
> ——`handle_daily_get()`確認閘修復（案例2）與跨帳號飢餓
> `SECONDARY_TIMEOUT`調整，今晨08:33:02全新process啟動後首次真正被
> 執行，兩帳號完整跑完整條每日任務鏈路，全程無timeout，系統自己判定
> `daily_reward`成功上鎖。**兩者現在都是完整走完「發現→根因→修復→
> QA審核→真實驗證成功」全週期的確認成果**。附帶發現一個FLOW設計的
> 通用觀察（完成訊號透過被動check確認時可能沒有新截圖，非bug）。詳見
> `agent/PROJECT.md`案例2與跨帳號飢餓觀察區、`runtime/PROCESS_LOG.md`
> 「2026-09-14」節。

> **建立日期**：2026-09-13，使用者要求把當天 `friend_click` 修復過程中發現的
> 通用 pattern（成功後單次確認閘）沉澱進獨立專案，之後要整理進 SKILL。

## 現在進行到哪

- `agent/PROJECT.md` 已收錄 **Pattern 1：成功後單次確認閘**，含**2個已
  確認案例**：PokeCard `handle_friend_click()`（已修復，commit `0fb9a1b`）
  ＋ PokeCard `handle_daily_get()`（2026-09-13稍晚已確認為同一pattern，
  修復尚未實作，見下方）。
- 新增「跨帳號長呼叫佔用單執行緒主迴圈」獨立觀察（2個真實案例，尚未
  達到正式pattern收錄門檻，累積中）。

## 下一步（使用者明確要求的方向）

1. **已完成：`handle_daily_get()`修復**——`plans/pokecard-dailyget
   -completion-timing/` O1+O2已GREEN、QA執行後審核APPROVED（兩輪：第
   一輪抓到`independent_review`欄位字面placeholder，補回後第二輪核准）。
   commit`2253264`已push origin+nas。O3（真實情境驗證）尚未發生，維持
   RED。完整推導見`agent/PROJECT.md`案例2、`../pokecard/runtime/
   PROCESS_LOG.md`「2026-09-13（四續）」節。**Pattern 1目前累積2個確認
   案例（friend_click＋daily_get），兩次都是走同一套fix pattern（有界
   重試），SKILL化累積門檻是否已到，留待使用者裁示。**
2. **已完成：跨帳號飢餓修復（`SECONDARY_TIMEOUT`預算調整）**——
   `plans/pokecard-secondarytimeout-cross-account-margin/` O1+O2已
   GREEN、QA計畫審核3輪+執行後審核2輪全部APPROVED（過程中修正了2次
   量測方法/引用數字對不上的缺陷、1次「宣稱完成早於實際完成」的文件
   缺陷）。`SECONDARY_TIMEOUT`從600秒提高到780秒，跟`FRIEND_CLICK_
   TIMEOUT`對齊，commit`fe6a2dc`已push origin+nas。O3尚未發生，維持
   RED，跟`handle_daily_get()`修復的O3卡在同一個原因（process尚未
   重啟）。完整推導見`agent/PROJECT.md`「觀察」區、`../pokecard/
   runtime/PROCESS_LOG.md`「2026-09-13（六續）」節。**這個觀察目前
   累積2個真實案例（同帳號版+跨帳號版），是否已達正式Pattern收錄
   門檻，待O3真實驗證後再評估。**
2. **待辦：檢查`daily_reward()`/`mail_receive()`是不是也可能有類似風險**
   ——這兩個函式的handler目前沒有額外的巢狀`BackTitle`確認閘（`daily_
   reward()`把BackTitle結果直接當自己的回傳值、`mail_receive()`完全沒有
   這層confirm），但`daily_reward()`自己內部也是單次呼叫`BackTitle()`，
   只是有`daily_reward_claimed`旗標讓後續呼叫可以便宜地重試——這個「旗標
   快取＋便宜重試」的安全性尚未像`friend_click`案例那樣被真實情境完整
   驗證過，值得留意但目前沒有真實案例佐證有問題，不列入待修清單。
3. **累積更多案例後，考慮整理成正式SKILL**（使用者原話「之後要整理出來
   儲存進SKILL」）——目前只有1個確認案例，累積門檻由使用者之後裁示，
   本專案目前先當作暫存/累積用途，不急著包裝。

## 給下一個接手的 session

先讀`agent/PROJECT.md`的Pattern 1完整內容，再讀`../pokecard/runtime/
PROCESS_LOG.md`「2026-09-13（續）」節看完整推導過程，避免重複調查。
