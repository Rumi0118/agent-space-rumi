# nikke-log-review-round2-efficiency（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/nikke-log-review-round2-efficiency`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 個資已換成佔位符。

---

## Contract        <- 執行前寫定後不得修改
objective: 重新讀取 Nikke 目前可取得的全部 log（09-28／09-29，2026-09-28 三項修復部署後的第一輪真實資料），窮盡列出新出現的症狀／既有修復的驗證結果，並對「確定可做、不需要看實際畫面就能判斷」的效率改善項目直接實作，需要看畫面才能判斷的一律列為 defer 待使用者裁示，不得動手
inherits: project/repeatable/game-automation/nikke/STATE.md（既有待辦索引，避免重複記錄已知項目）；commands/sikulix-maintain-method.md（8條流程規範，尤其方法論5「同時症狀分開記錄不編因果故事」與方法論3「精準度優先於timeout」）；commands/game-shared-change-guard.md（動手前必讀 `Skill("game-sikulix-index")`、共用檔案改動協作流程）
targets:
  - project/repeatable/game-automation/nikke/STATE.md
  - project/repeatable/game-automation/nikke/items/**
  - project/repeatable/game-automation/nikke/runtime/PROCESS_LOG.md
  - project/repeatable/game-automation/nikke/agent/PROJECT.md
  - <DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/Nikke.sikuli/Nikke.py
  - <DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/libs/common.py
  - plans/nikke-log-review-round2-efficiency/**
outcomes:
  - id: O1
    kind: audit
    statement: Nikke 目前 Dropbox 0AutoLog 現存的全部 log 天數（截至執行當下為 2026-09-28、2026-09-29 共 2 天）都用 game-log-query.ps1 的 summary／list-runs／errors／hotspots 四種 action 檢查過，每一筆異常（真正 Exception、run 未正常結束、新的高頻 wait-Failed/Not-Found 目標）都被列為獨立 finding 並判定 disposition；同時對照 2026-09-28 部署的三項修復（F15 BalalinkPostClick、F14殘留計數器改時間制、CapturePic basename 消毒）在這兩天 log 裡有沒有被真實觸發、觸發結果是否符合預期
    scope: 2 天（09-28、09-29）× 4 種 game-log-query.ps1 action = 8 次查詢；scope 範圍以執行當下 `Test-Path` 實際存在的 Nikke_<date>_Log.txt 為準，若執行時已有第 3 天可查則一併納入並在 evidence 註明實際天數
    verification: evidence 逐日列出 4 種 action 的執行輸出摘要或原始輸出路徑；每筆真正異常（不含 pic_click 正常 Not Found/Failed 噪音）都有一個對應 finding 與 disposition（fix/accept/defer）；三項既有修復各自的驗證狀態（已觸發且符合預期／已觸發但不符預期／這兩天未觸發，無法驗證）逐項寫明，不得省略任一項
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: O1 中 disposition=fix 且「確定可做、不需要看實際遠端畫面就能判斷做法」的 finding，已完成程式碼修改／文件記錄並部署（commit+push 到 game-automation repo，或寫入 nikke 專案 item 檔案）；需要看畫面才能判斷的 finding 一律 disposition=defer，明確記錄「需要看畫面，未動手」，不得自行假設畫面內容後動手
    verification: 每個 disposition=fix 的 finding 都有對應的程式碼 diff／commit hash，或（若是純文件/記錄類）對應的 item 檔案路徑，**且該 finding 必須引用具體的 log 行/程式碼位置作為「確定可做、不需要看畫面」判斷依據的證據**（不能只憑主觀認定，要能回頭核對這個判斷本身站不站得住腳）；每個 disposition=defer 的 finding 都明確寫出「需要確認的畫面內容是什麼」；改動 `libs/common.py` 需額外核對是否依 `commands/game-shared-change-guard.md` §A 通知 PokeCard/GF2（ListAgents 確認忙碌與否，附 commit hash 通知的紀錄）；改動的程式碼註解依 `commands/sikulix-maintain-method.md` 規則1 只留一行指標，且對應的 `agent/PROJECT.md` 程式碼修復索引表格要同步新增列
completion: all outcomes GREEN

## Evidence

- outcome: O1
  checked: 8（2 天 × 4 action，`Test-Path` 確認 Dropbox `0AutoLog` 現存只有 2026-09-28、2026-09-29 兩天，執行當下無第 3 天可查，scope 與實際查得的天數一致）
  enumeration: |
    - `summary -Date 2026-09-28`：Runs started 2, End 2, Real errors 0, Not-found noise 41
    - `summary -Date 2026-09-29`：Runs started 2, End 1（[FINDING] 1 run 未達 clean End）, Real errors 0, Not-found noise 27
    - `list-runs -Date 2026-09-28`：04:02:19 Start→06:24:47 End；23:49:11 Start→01:28:45 End（跨日，兩輪都乾淨結束）
    - `list-runs -Date 2026-09-29`：04:04:14 Start→06:42:23 End；22:21:26 Start→（無 End）
    - `errors -Date 2026-09-28`：0 筆（無輸出）
    - `errors -Date 2026-09-29`：0 筆（無輸出）
    - `hotspots -Date 2026-09-28`：Top gap 61s（23:xx 一系列「Semaphore lock race, retrying...」60s 級距，發生在 23:49 Nikke run 開始前，屬於等鎖噪音非 Nikke 自身流程卡頓）；Top Failed：`1778040700414.png` 9x（F15 目標圖）、`1778550144057.png` 4x（既有 [[todo-1778550144057-context-mismatch]]）、`1753454920453.png`/`1753454523555.png` 各 4x（既有系統層 [[todo-wait-click-fail-reduction-pointer]] 追蹤範圍）
    - `hotspots -Date 2026-09-29`：Top gap 301s×2（04:07-04:12、05:22-05:27）；**QA 覆核修正**：初版把這寫成「屬已知 CRD/RunCMD 慢速類已知問題範疇，非新現象」，但這個標籤沒有實際核對過任何既有 item 或二次查證，是未經查證的臆測，已修正——正確講法是：兩次 gap 都出現在 `EnterGame()`/`BackTitle()` 迴圈內（`Nikke.py:100-143,160`，`BackTitle()` 每次迴圈都呼叫 `EnterGame()`），推測是登入器/客戶端冷啟動等待，但沒有實際核對 log 逐行內容或截圖佐證，不算已驗證的排除，也沒有因此新開 finding（gap 本身不是 Exception/未結束run/wait-Failed目標，不落在 O1 statement 明確列舉的異常類型內），維持不特別處理，但收回「已知問題」這個沒有查證基礎的用詞；Top Failed：`1778040700414.png` 10x（F15 目標圖，同上）
    - 額外查證（O1 statement 要求逐項驗證三項既有修復）：
      - `search -Pattern "1778040700414" -Days 2`：09-28 9 筆（01:23:32~01:27:49，晚於 F15 commit 88845a0 18:28:45，確定吃到新版）、09-29 10 筆（06:36:43~06:41:29），19 筆全部是 `[pic_click][wait]...Failed`
      - `search -Pattern "over time|GetRewardOpenFail" -Days 2`：0 筆
      - `search -Pattern "CapturePic Error|Permission denied" -Days 2`：0 筆
      - `search -Pattern "RunCMD Fail|RebootRemoteByChrome" -Days 2`：0 筆（CapturePic 修復的觸發前提本身沒發生）
      - `search -Pattern "over time|GetRewardOpenFail"`（F14殘留觸發前提）：0 筆
    - 讀 `Nikke.py` 原始碼核對 `EnterGame()`(89-143)/`GetRewardOpen()`(377-386)/`BalalinkPostClick()`(1117-1226) 確認三項修復程式碼確實部署且邏輯與 done item 描述一致
    - 即時重查（23:04）：`Win32_Process` 無 `-r ..\Nikke.sikuli` 行程、`RemoteRun_lock.txt` 不存在、Detail log 22:21:26 後無新行、`Get-WinEvent`（Application + TaskScheduler/Operational，22:15-23:05）查無 java/sikuli/Nikke 相關項目、`Sikulix-new` 目錄下查無 `hs_err_pid*.log`
  findings:
    - id: F17
      location: "`Nikke.py:1183-1185`（`BalalinkPostClick()`），確認圖 `1778040700414.png`；log 證據：09-28 01:23:32~01:27:49（9 筆）、09-29 06:36:43~06:41:29（10 筆），皆為 `[pic_click][wait]...Failed`；自動截圖證據：`Ankulua\0AutoLog\Detail\HHMMSS_1778040700414.p.png`，19 筆全部存檔成功，實際比對 5 筆（012332/012609/012646/063643/064050）"
      issue: |
        F15 修復（改真的 `sec=10, method="wait"` 等待/重試）已於 09-28 18:28:45 部署並在 09-28/09-29 被真實排程觸發 19 次，19 次全部未命中（100% Failed）。等待/重試機制確實執行（間隔約 28~38 秒符合設計），不是時機問題。

        **QA 覆核追加查證（同日）**：初版把「查看自動截圖」列為未執行的下一步就直接 defer，覆核時發現這步驟其實不需要連線遠端就能做，於是實際找出並看了 5/19 張失敗截圖，加上樣板圖本身（`Nikke.sikuli\1778040700414.png`，281 bytes，最後修改 2026-05-06，內容是「讚」小圖示）。結果：5 張截圖都成功轉場到不同的真實貼文頁面，全部停在頁面頂端（標題＋首圖），沒有捲動到下方。**這推翻了「點擊偏移沒點中、頁面沒轉場」這個可能性**，收斂成「讚圖示位置在畫面下方，等待視窗內根本沒捲動下去，所以看不到」最可能——但只驗證 5/19 個樣本，且沒看過捲動後畫面確認圖示真的在那裡，貿然加捲動量還是在賭畫面結構，故仍未動手，只是把「需要看畫面才能判斷」的範圍從「三種可能性都要看」收斂成「補看剩餘 14 張截圖＋抓對捲動量才能實作」。
      disposition: defer
    - id: F18
      location: "`Nikke_2026-09-29_Log.txt` 22:21:26 起（`Nikke_Start`／`RemoteRun_lock.txt created.`），基本 log 與 Detail log 之後皆無新行"
      issue: 09-29 22:21:26 這輪 run 拿到 semaphore 鎖、寫下 Start 標記後完全靜默，42+ 分鐘無任何後續 log；即時重查行程已不存在、鎖檔案已消失、Windows Application/TaskScheduler 事件記錄與 JVM crash dump 皆查無本機端痕跡。跟既有 [[todo-2026-09-16-run-silent-termination]]／[[todo-2026-09-26-27-runs-incomplete]] 表面症狀相同（run 未正常結束）但細節不同（更早、更乾淨、無本機端崩潰跡證），依方法論5/game-shared-change-guard §C-1 判定為第三次獨立事故，分開記錄不假設因果。
      disposition: defer
    - id: F15-verify
      location: "`Nikke.py:1183-1185`；F15 done item [[done-balalinkpostclick-sec0-risk-f15]]"
      issue: 既有修復驗證狀態＝已觸發但不符預期（詳見 F17，兩者是同一組證據的兩個角度：F17 是「新發現的問題本身」，這條是「對應到 Contract O1 要求的『既有修復逐項驗證』義務」，避免遺漏三項修復逐項寫明的要求）
      disposition: accept
    - id: F14-residual-verify
      location: "`Nikke.py:118-143`（`EnterGame()`）/`377-386`（`GetRewardOpen()`）；F14殘留 done item [[done-counter-threshold-time-conversion-f14]]"
      issue: 既有修復驗證狀態＝這兩天觸發前提（逾時分支）都沒發生，無法驗證行為是否符合預期。非負面結果，純粹沒有機會驗證。
      disposition: accept
    - id: CapturePic-verify
      location: "`libs/common.py` `CapturePic()`；`done-capturepic-permission-denied-fullpath.md`"
      issue: 既有修復驗證狀態＝這兩天觸發前提（`RunCMD Fail`/`RebootRemoteByChrome`）本身 0 次發生，無法驗證修復是否生效。連帶好消息：09-26/27 那種高頻 RebootRemoteByChrome（52次/天規模）這兩天沒有重現。
      disposition: accept
- outcome: O2
  evidence: |
    audit_ref: O1。O1 窮盡稽核後，沒有任何 finding 落在「確定可做、不需要看畫面就能判斷」的門檻內——F17（三種可能根因無法只憑文字 log 區分，需看畫面/自動截圖）與 F18（本機端可查診斷已窮盡，仍缺即時/畫面證據）皆明確需要看實際遠端畫面才能判斷，disposition=defer，已在對應 item 檔案（[[todo-balalinkpostclick-f15-fix-triggered-still-failing-f17]]／[[todo-2026-09-29-2221-run-silent-termination-f18]]）逐項寫明「需要確認的畫面內容是什麼」（F17：確認圖對應畫面元素是否存在/位置是否偏移/點擊座標是否點中；F18：run 靜默期間遠端桌面/CRD連線實際狀態）。

    O1 中另外三筆（F15-verify/F14-residual-verify/CapturePic-verify）屬於既有修復的驗證狀態記錄，不是新問題，disposition=accept，不需要程式碼修改。

    本輪未修改任何程式碼（`Nikke.py`／`libs/common.py` 皆未變動），故無 commit hash；`agent/PROJECT.md` 的程式碼修復索引表格這輪不需新增列（該表格只在有實際程式碼修復時更新）。因未改動 `libs/common.py`，`commands/game-shared-change-guard.md` §A 的通知流程不適用；`ListAgents` 已於稽核開始時查過，GF2／PokeCard 兩個 peer session 當時皆為 busy 狀態，僅供背景記錄。

    已完成的文件/記錄類產出：`items/todo-balalinkpostclick-f15-fix-triggered-still-failing-f17.md`、`items/todo-2026-09-29-2221-run-silent-termination-f18.md`（新建）；`items/done-balalinkpostclick-sec0-risk-f15.md`、`items/done-counter-threshold-time-conversion-f14.md`、`items/done-capturepic-permission-denied-fullpath.md`（各補一段「2026-09-29 驗證結果」）；`STATE.md`（近期 log 摘要表＋待辦索引表＋近期摘要文字）；`runtime/PROCESS_LOG.md`（本輪 session 紀錄）。

    **同日 QA 覆核（post-execution review）追加修正**：覆核時發現初版 F17 把「查看 `CapturePic` 自動截圖」列為未執行的下一步就直接 disposition=defer，但這個查證動作本身不需要連線遠端畫面，屬於覆核當下就能做、卻被跳過的步驟。覆核時實際找到並比對了 19 張失敗截圖中的 5 張＋樣板圖本身（281 bytes，2026-05-06 最後修改），發現「點擊偏移沒轉場」這個可能性已被推翻（5 張都成功轉場到不同真實貼文），診斷收斂為「確認圖示在畫面下方未捲動到」。F17 disposition 維持 defer（樣本數 5/19、未看過捲動後畫面確認圖示位置，直接猜捲動量仍是賭畫面結構），但「需要看畫面才能判斷」的範圍已從「三種可能性都要看」收斂成「補完剩餘 14 張截圖樣本＋測試捲動量」，且已更新 F17 item 檔案與此處的 finding 敘述反映修正後判讀。另外修正了 O1 enumeration 裡 09-29 hotspots 301s gap 的一處未經查證就下的「已知問題」標籤（見上方 enumeration 修正註記）。
