# pokecard-daily-reward-taskpage-nav-fix（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-daily-reward-taskpage-nav-fix`，2026-12-19 轉入；狀態判定：完成（plan 內 outcome 皆 GREEN 或原資料夾帶 (done)）。
- 個資已換成佔位符。

---

## Contract

objective: 修復 PokeCard `daily_reward()`（`PokeCard.py:865-917`）的確認缺陷：領取步驟完全沒有「不管在哪個分頁，有『全部領取』就先點」這個使用者權威操作步驟第4步（見 `project/repeatable/game-automation/pokecard/runtime/RESUME.md`「遊戲實際操作邏輯（使用者權威說明，2026-09-12）」章節）——這是舊邏輯（改寫前）就漏掉、`plans/pokecard-daily-chain-state-refactor/` 改寫時也沒補上的既有缺口，且該 Contract 跟 `plans/pokecard-backtitle-no-reverify/` 都已明確排除此項、記錄留待另開處理（見兩份 Contract 的「明確排除範圍」/objective 段落）。

**本 Contract 修訂記錄（重要）**：本檔案第一版曾誤判「開場導覽點擊（`Pattern("1778643797854.png").targetOffset(90,128)`）也失效」，該版證據來自一次性偵察腳本 `PokeCardCap.sikuli` 的即時連線測試，經 QA subagent 計畫審核第一輪抓到「證據截圖從連線後第一張起就已經是每日任務面板、log 裡查無對應點擊記錄」這個矛盾（CHANGES REQUIRED）。後續 6 輪即時偵察（run7-run12）想透過裁圖/文字錨點/座標偏移/視窗焦點等各種假設修正這個「導覽點擊」問題，全部失敗——但同一時間查到 **2026-09-12 當天真實排程**的 `PokeCard_2026-09-12_Log.txt`（`account1`，15:38-15:50 區間）與其截圖 `Detail/155041_account1DRStuck.png`，證實：**導覽點擊在真實環境中其實正常運作**（account1 從 `daily_get done`（15:39:49）到進入 `daily_reward` 後，`detect_stage()` 立刻且持續判定 `OpenRewardTrackPanel` 已滿足，代表已經成功站上每日任務頁面），真正卡住的是 `ClaimAllRewardTracks` 步驟——**連續 10 分鐘、約 20 次重試，每次都重新進到 `_claim_all_reward_tracks()`，但完成訊號 `1780843837230.png` 從未出現，最終被 `SECONDARY_TIMEOUT` 攔下（`15:50:41_account1 daily_reward timeout -> STATUS_EXIT`）**，跟即時偵察摸索出的「全部領取按鈕沒被點到」機制完全吻合。**故本次 Contract 範圍縮小為只修 `_claim_all_reward_tracks()`（新增「全部領取」點擊），不再變動開場導覽點擊**——真實證據顯示它沒有壞，之前的懷疑是即時偵察腳本自身情境（見下方「即時偵察的角色定位」）造成的偽陽性，不代表生產環境的真實行為。

**真實情境證據（2026-09-12，優先於即時偵察，直接來自當天生產 log／截圖）**：
1. `PokeCard_2026-09-12_Log.txt` 第 403-397 行附近：`15:39:49_daily_get done` → 緊接著 `account1 daily_reward` 開始（`15:40:38` 起）。
2. 同檔案 `15:40:38`～`15:50:40`：`account1 daily_reward` / `Status: daily_reward` 每 20-40 秒重複一次，其中 `15:49:01`、`15:49:21`、`15:49:41`、`15:50:01`、`15:50:21` 五次明確記錄 `detect OpenRewardTrackPanel`——證明 `detect_stage()` 每次都判定「已經在任務面板」（第一步 check 滿足），只重跑第二步 `ClaimAllRewardTracks` 的 action，從未重新執行導覽點擊，也沒有卡在導覽這一步。
3. `15:50:41_account1 daily_reward timeout -> STATUS_EXIT`，緊接 `15:50:43_RunSelfPVP: secondary phase timed out for ['account2', 'account1'] -> daily_reward NOT locked`——10 分鐘 `SECONDARY_TIMEOUT` 到期，當天 `daily_reward` 未鎖定（下次會重試），今天最終仍未成功收取（該次之後轉入 `RunSelfPVP` 下一輪，`friend_click` 又逾時，最終 `16:57:58` 再次 `daily_reward NOT locked`）。
4. `Detail/155041_account1DRStuck.png`（`account1 daily_reward timeout` 當下拍的既有截圖機制，非本次新增）：畫面確認站在「每日任務」頁面（標題「每日任務」＋「?」說明圖示、任務清單、「已達成的任務：0」、倒數計時、浮動白色「全部領取」藥丸按鈕蓋在清單上、底部分頁籤可見「一覽」/「每日」（選取態）/「牌組」），跟即時偵察（`cap_03_task_panel_settled.png`）看到的頁面結構一致，確認：(a) 導覽本身沒問題；(b) 底部分頁籤是可橫向捲動的，即時偵察截圖看到的「牌組/火箭隊/掉落」跟這次看到的「一覽/每日/牌組」是同一條分頁籤捲動到不同位置，不是兩套不同介面，過去懷疑「動章/社群週/牌組/每日」四個舊分頁模板已經過時，證據不足，不宜貿然認定，本次不動这部分。

**即時偵察的角色定位（誠實記錄，供之後參考）**：本次即時偵察腳本 `PokeCardCap.sikuli` 花了 6 輪測試「首頁點任務圖示」這個導覽動作，全部失敗，且成因始終未查明（嘗試過裁圖範圍、文字錨點、座標偏移、視窗焦點等假設，均未解決），但這 6 輪失敗**在真實生產環境的當天 log 裡沒有對應的症狀**——生產環境的導覽從未卡住過。合理推測即時偵察腳本本身的連線/操作方式（每次重新 `OpenRemote()`、可能的視窗焦點狀態、或者「每日」按鈕呼吸燈動畫時序恰好跟偵察腳本的短時間窗口沒對上）引入了某種偵察腳本特有的干擾，不代表正式排程的實際行為。這個「即時偵察結論跟真實情境衝突時，以真實情境為準」的教訓，已記錄進 `RESUME.md`。

**使用者對本次完成訊號不確定性的裁示（沿用）**：「先用保守寫法，等真實排程驗證」——本次修復只新增一個確認可行的動作（全部領取點擊），不變動既有完成訊號判斷（`1780843837230.png`）與既有安全把關（必須真的點到完成訊號才 `return True`/設 `daily_reward_claimed`）。

inherits: `project/repeatable/game-automation/pokecard/agent/AGENT.md`（規則 4「不要用即時探測腳本連遠端驗證」——本次的真實情境轉折正是這條規則精神的活案例：即時偵察本身的結論跟真實情境衝突時，真實情境為準，本 Contract 的 O3 繼續遵守此規則，被動等待真實排程；規則 8 人工核對遊戲畫面等效證據）、`commands/game-shared-change-guard.md`（0 節「動手前必讀 game-sikulix-index」、C 節驗證標準、D 節「診斷收斂紀律」）

**明確排除範圍（依 D 節診斷收斂紀律，先記錄不當場處理）**：
- 開場導覽點擊（`Pattern("1778643797854.png").targetOffset(90,128)`）——真實情境證據顯示沒有壞，本次不動。即時偵察 6 輪失敗的成因未查明，留在 `RESUME.md` 記錄，不在本 Contract 範圍內繼續追查。
- 完成訊號模板 `1780843837230.png`（「已獲得所有報酬。」）與「兩階段」領取流程的畫面細節是否已因遊戲改版過時——`155041_account1DRStuck.png` 顯示的分頁籤（一覽/每日/牌組，可橫向捲動）跟舊碼假設的（動章/社群週/牌組/每日）無法排除是同一組捲動後的結果，證據不足以判定過時，依使用者裁示採保守寫法，留給 O3 真實情境驗證；若 O3 觀察到完成訊號判斷確實失效，另開新 Contract 處理。
- `daily_reward()`／`mail_receive()` 的 `check` 語意架構問題（`OpenRewardTrackPanel`／`OpenMailPanel` 兩步的 `check` 目前用的是通用「面板關閉鍵」樣板 `1778061107345.png`，不是頁面專屬標記）——不在本次範圍，本次不動這部分邏輯，只在既有 action 序列最前面插入一個新點擊。
- `mail_receive()` 整體不在本 Contract 範圍。
- `RunSelfPVP(5)` 結束後視窗未關閉、拖垮遠端筆電——已記錄於 `TODO.md`，不在本 Contract 範圍。

targets:
  - project/repeatable/game-automation/pokecard/**
  - plans/pokecard-daily-reward-taskpage-nav-fix/**

outcomes:
  - id: O1
    kind: audit
    statement: 核對 `daily_reward()` 現行程式碼（`PokeCard.py:865-917`）「缺少全部領取點擊」這個缺陷的具體位置與修法，並確認修法不會破壞既有安全把關（「必須真的點到完成訊號才算數」）與既有呼叫端行為。
    scope: 4 項全部核對：(1) 逐行重讀現行 `daily_reward()` 全函式，確認 886-894 行 `_claim_all_reward_tracks()` 領取序列（四分頁備援點擊＋完成訊號判斷）、902-913 行 FLOW 定義（`OpenRewardTrackPanel`/`ClaimAllRewardTracks` 兩步 check/action）的現行行為，特別是 902-905 行 `OpenRewardTrackPanel` 的 check（`region.exists("1778061107345.png", 0)) or acc.get("daily_reward_claimed")`）為什麼會在帳號已經站上每日任務頁面時持續判定為「已滿足」（跳過 action，只重跑 `ClaimAllRewardTracks`）；(2) 核對真實情境證據（`PokeCard_2026-09-12_Log.txt` 15:38-15:50 區間、`Detail/155041_account1DRStuck.png`）是否確實支持「導覽正常、領取步驟缺全部領取點擊」這個結論，需逐行引用 log 時間戳與訊息文字；(3) 設計具體修法：`ClaimAllRewardTracks` 步驟的 action（`_claim_all_reward_tracks()`）在既有邏輯（四分頁備援點擊＋完成訊號判斷）最前面插入新樣板圖 `1789211972755.png`（「全部領取」純文字樣板，`PokeCard.sikuli` 資料夾內，已用 `Read` 工具視覺核對無鄰近元素混入）的點擊（對應使用者權威步驟4），既有四分頁備援點擊與完成訊號判斷完全不動、位置維持在新點擊之後；(4) 確認 `daily_reward()` 目前唯二被呼叫的位置（`handle_daily_reward()` 與其在 `RunSelfPVP()` 內的狀態機掛載點）在修法後行為是否仍然正確——新增的點擊只影響「能不能真的走到完成訊號那一步」，不改變 `daily_reward()` 的回傳值語意（仍是「必須真的點到完成訊號＋`BackTitle()` 成功」才 `return True`），評估這個新增是否只有正面影響、有沒有引入把「沒真的完成」誤判成「完成」的風險（例如新點擊的樣板圖萬一誤命中不相關畫面元素）。
    verification: 4 項每項都有明確判定結果，引用具體行號/log 時間戳與訊息文字/截圖檔名；item 3 需明確列出修改前後的 diff 意圖（新點擊插入的確切位置、樣板圖檔名）；item 4 需明確回答「這個修法會不會讓『沒真的完成』被誤判成『完成』」「新樣板圖有沒有誤命中其他畫面的風險」。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 依 O1 item 3 設計的修法，在 `PokeCard.py` 實作修復，新樣板圖 `1789211972755.png` 一併加入 commit，commit、push 到 `game-automation` repo 的 origin+nas，且經獨立 subagent 審核通過（審核基準需要核對修法是否真的只在 O1 item 3 指定的位置新增一個點擊，其餘既有邏輯——導覽點擊、四分頁備援點擊、完成訊號判斷、`daily_reward_claimed` 旗標、結尾 `BackTitle()` 回傳值語意——是否維持逐字不動）。
    verification: commit hash + push 記錄（origin+nas 均核對 remote HEAD 等於本地）；獨立審核逐項核對 O1 item 3 指定的修改點是否精確落地、且未動到「明確排除範圍」列出的導覽點擊/完成訊號/兩階段流程/`mail_receive()`；審核需明確回答「這次修改有沒有讓『沒真的完成』被誤判成『完成』的新風險」「一次性偵察腳本 `PokeCardCap.sikuli` 與相關 scratchpad 截圖/log 是否已依 `game-sikulix-template-recapture` SOP 清理」。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: O2 部署後，PokeCard 有一次真實情境執行，至少一個帳號的 `daily_reward()` 能觀察到真的點擊到完成訊號（`DRClaim` 截圖或等效訊號），不再像 2026-09-12 15:40-15:50 那樣卡在 `ClaimAllRewardTracks` 直到逾時。若觀察到完成訊號判斷本身已過時（例如全部領取點了但完成訊號始終抓不到、`daily_reward()` 持續逾時），視為新發現、另開 Contract 處理，不算本 Contract 失敗但需誠實記錄現象。
    verification: 下次真實排程執行的 detail log 與 `DRClaim` 截圖；依賴下一次真實排程/手動觸發，尚未發生前本 outcome 維持 RED，誠實記錄，不勉強關閉。
completion: all outcomes GREEN

## Evidence

- outcome: O1
  status: GREEN
  checked: "4/4 項全部核對，QA subagent 第二輪計畫審核已獨立覆核過真實情境證據（grep 全文找到 detect OpenRewardTrackPanel 實際重複約24次、時序核對、開圖核對 DRStuck 截圖），本節在其基礎上補齊修法設計與呼叫端影響評估"
  findings:
    - id: F1
      location: "daily_reward()（PokeCard.py 865-917 行，HEAD `3525416` 版本）"
      issue: >
        逐行核對確認：`_claim_all_reward_tracks()`（882-901行）guard
        `if not region.exists("1778061107345.png", 0): return False` 之後，
        直接依序點擊四個舊分頁模板（動章/社群週/牌組/每日，884-887行），
        從未點擊「全部領取」；`OpenRewardTrackPanel` 的 check（905行）用
        `region.exists("1778061107345.png", 0)) or acc.get("daily_reward_claimed")`
        ——這是通用「面板關閉鍵」樣板，只要站在任何帶關閉鍵的面板上就會判定
        「已滿足」，不特定於任務面板本身。這解釋了為什麼帳號一旦到達每日
        任務頁面，`detect_stage()` 之後每輪都會判定 step0 已滿足、只重跑
        step1（`ClaimAllRewardTracks`），不會重新執行導覽 action——跟真實
        log 觀察到的現象（`detect OpenRewardTrackPanel` 反覆出現而非重新
        導覽）完全吻合。
      disposition: fix
    - id: F2
      location: "PokeCard_2026-09-12_Log.txt 15:38:00-15:50:43（account1）+ Detail/155041_account1DRStuck.png"
      issue: >
        真實情境時序：`15:39:49_daily_get done` → `15:40:38` 起
        `account1 daily_reward` → `15:40:52`~`15:50:21` 間反覆
        `detect OpenRewardTrackPanel`（QA 第二輪覆核 grep 全文得約24次，
        比本 Contract 引用的5個時間戳更密集）→ `15:50:41_account1
        daily_reward timeout -> STATUS_EXIT` → `15:50:43_RunSelfPVP:
        secondary phase timed out for ['account2', 'account1'] ->
        daily_reward NOT locked`。`155041_account1DRStuck.png` 開圖核對：
        畫面確認站在「每日任務」頁面、「已達成的任務：0」、浮動白色
        「全部領取」按鈕清楚可見但從未被點擊（跟程式碼 F1 的缺陷完全對應）、
        底部分頁「一覽/每日(選取)/牌組」。假說（導覽正常、缺全部領取點擊、
        10分鐘後逾時）成立，時序精確對應。
      disposition: fix（與 F1 同一機制，共同指向 O2 的修復）
    - id: F3
      location: "修法設計"
      issue: >
        在 `_claim_all_reward_tracks()` 既有 guard（`region.exists(
        "1778061107345.png", 0)`）之後、既有四分頁備援點擊（動章/社群週/
        牌組/每日）之前，插入一行 `common.pic_click("1789211972755.png",
        delay=3, region=region)`——樣板圖為「全部領取」純文字裁圖，已用
        `Read` 工具視覺核對乾淨、無鄰近元素混入（比對來源：2026-09-12
        即時偵察截圖與真實情境 `155041_account1DRStuck.png` 兩處畫面皆
        可見同一顆浮動按鈕，樣式一致）。既有四分頁備援點擊與完成訊號判斷
        （888-894行）完全不動、位置維持在新點擊之後。`OpenRewardTrackPanel`
        的 check（通用面板關閉鍵語意）本次不動——F1 指出的架構問題已記錄
        於「明確排除範圍」，非本次修復範圍。
      disposition: fix（納入 O2）
    - id: F4
      location: "呼叫端影響評估：daily_reward() 回傳值語意是否受影響"
      issue: >
        `daily_reward()` 目前唯二呼叫點：`handle_daily_reward()`（`if
        daily_reward(acc): 推進狀態`）與 `RunSelfPVP()` 內的狀態機掛載點
        （均為忽略回傳值的清理呼叫或直接讀取判斷）。新增的點擊只發生在
        既有 guard 通過之後，不改變 `_claim_all_reward_tracks()` 的
        `return False`/`return True` 觸發條件——完成訊號判斷（893-894行，
        `if not common.pic_click("1780843837230.png", sec=10,...): return
        False`）維持不動，`daily_reward_claimed` 仍然只有真的點到完成訊號
        才會被設為 True。**明確判定：不會**讓「沒真的完成」被誤判成
        「完成」——新點擊若誤命中不相關畫面元素，最壞情況是多一次無效
        點擊、不影響後續完成訊號判斷這道既有把關；新樣板圖裁圖乾淨（純
        文字「全部領取」四字，字型/顏色在遊戲 UI 中具辨識度），誤命中
        其他畫面元素的風險低。
      disposition: N/A（audit 完成項，風險可接受，非缺陷）
- outcome: O2
  status: GREEN
  covers: "依 O1 F3 設計的修法，在 _claim_all_reward_tracks() 插入全部領取點擊"
  fixes:
    - item: "_claim_all_reward_tracks() 新增「全部領取」點擊（使用者權威步驟4）"
      commit: "95e5ed98a1360836a3f7d729fa5161b3b243b6df"
      pushed: >
        origin（github.com:<GITHUB-ACCOUNT>/game-automation.git）+ nas
        （<NAS-WORK-SHARE>/claude-game-automation.git），均以
        `git ls-remote origin main`/`git ls-remote nas main` 核對 remote
        HEAD 等於本地 `git rev-parse HEAD`（95e5ed9...），推送成功確認。
      what: >
        `PokeCard.py` 的 `_claim_all_reward_tracks()`，既有 guard 之後、
        既有四分頁備援點擊之前，新增一行
        `common.pic_click("1789211972755.png", delay=3, region=region)`；
        新增樣板圖 `1789211972755.png`（PokeCard.sikuli 資料夾，4442
        bytes）隨同一個 commit 加入。`git show --stat HEAD` 核對：
        僅 2 檔異動、PokeCard.py 5 行新增（含註解與空行）、新增1張圖片，
        無其他檔案異動。
      isolation: >
        採用既有 session 慣例的 git hash-object 隔離技術：`git show
        HEAD:<path>` 取出乾淨 base → 在 scratchpad 對 base 做一致編輯
        （只加這一行＋註解）→ `git hash-object -w` 產生新 blob → `git
        read-tree HEAD` 重置 index → `git update-index --cacheinfo`
        只更新這一個檔案的 blob ＋ `--add --cacheinfo` 加入新圖片 →
        `git commit`。過程中發現工作區裡 `_claim_all_reward_tracks()`
        實際比 git HEAD 多一層未提交的 WIP（`if not common.pic_click(
        "1780563265646.png", region=region):` 包住四分頁點擊，來源未知，
        風格與既有程式碼一致，疑似另一個 session 的獨立小修，未 commit），
        跟本次修復完全無關、不衝突（我方修復加在 guard 之後、四分頁點擊
        之前，這份 WIP 包在四分頁點擊外層，兩者不重疊），依既有慣例
        （比照 `pool_target`/`self_pvp_win`/`BackTitle()` 彈窗判斷等既有
        WIP 的隔離處理方式）原樣保留、不納入本次 commit，僅在此記錄留痕。
        commit 完成後對實際工作區檔案套用完全相同的單行編輯，`git diff
        HEAD` 核對工作區與新 commit 在 `_claim_all_reward_tracks()` 這段
        的唯一差異只剩上述已知、未變動的 WIP 包裝層，確認部署內容與
        commit 逐字一致（扣掉 WIP）。
      cleanup: >
        一次性偵察腳本 `PokeCardCap.sikuli` 資料夾與兩張未使用的孤兒
        樣板圖（`1789211600003.png`、`1789213708650.png`，均為 run7-12
        導覽點擊偵察失敗嘗試的殘留、未被任何程式碼引用、從未進入任何
        commit）**目前為 NO，未能穩定清除**——誠實更正上一版本的錯誤
        樂觀結論。實際狀況：本機刪除這三個路徑總共嘗試 3 次，每次刪除
        後數分鐘至數十分鐘內都會原樣重新出現在磁碟上（檔案內容、
        位元組數、時間戳都跟刪除前完全一致，非重新產生的新檔案），
        第二輪執行後審核時（獨立 subagent 直接核對磁碟）再次確認第 3 次
        也已回來。上一版 Evidence 曾寫「第3次刪除後4分鐘核對持續維持
        刪除狀態」，這句話本身是那次核對當下的真實觀察，但後續證明只是
        還沒到下一次復原週期，不是問題已解決——已依 QA 執行後審核意見
        撤回那句誤導性結論。**研判成因**：這三個路徑的內容/時間戳每次
        復原都完全相同，比較像是某個仍持有舊版檔案的裝置（懷疑是遠端
        筆電 ASUS-BX303U 自己的 Dropbox 用戶端，因為這個 `Dropbox\Game`
        資料夾本來就是靠 Dropbox 同步供遠端 MUMU 模擬器讀取樣板圖）
        週期性把本機的刪除操作覆蓋回去，而不是本機端有什麼程序在復原
        檔案——但這只是研判，未經確認（沒有直接查證遠端筆電當下的
        Dropbox 狀態），不排除其他成因。**這個現象跟本次程式碼修復
        本身的正確性無關**：這三個路徑從未被 git 追蹤，`git show --stat
        95e5ed9` 已核對 commit 只含 2 個檔案（`PokeCard.py` + 新樣板圖
        `1789211972755.png`），不受這個清理問題影響。**處置**：依「診斷
        收斂紀律」不在本 Contract 內繼續反覆嘗試刪除（已證明單靠本機
        重複刪除無法解決），改列為已知未解決的環境層待辦，記錄於
        `RESUME.md`，需要使用者決定是否要在遠端筆電端一併處理，或接受
        這幾個不受版控追蹤的孤兒檔案暫時留存（除了佔用少量磁碟空間、
        造成資料夾雜訊外，沒有任何程式碼會讀取或執行到它們，不影響
        `daily_reward()` 的正式行為）。
  independent_review: >
    第一輪已收到（general-purpose subagent，同一個審過計畫的 subagent
    resume）：程式碼修復本身（O1 item3 修改點精確落地、未動到排除範圍、
    未引入「沒完成被誤判完成」的新風險、O3 誠實維持RED）全部核實通過。
    唯一問題是上一版 Evidence 的 cleanup 段落宣稱「持續維持刪除狀態」，
    但獨立複查磁碟後發現孤兒檔案其實又回來了，要求更正陳述、不能讓
    已經寫下的樂觀結論誤導後續讀者——已依此意見重寫 cleanup 段落（見
    上方），如實記錄清理未能穩定成功這件事，不再宣稱已解決。
- outcome: O3
  status: GREEN
  verification: >
    2026-09-13 19:40:44 account2 real-run 截圖
    `Detail/194044_account2DRClaim.png` 直接確認：畫面顯示「每日任務」
    面板，主要提示文字「已獲得所有報酬。」，倒數計時「18小時19分」
    （代表剛完成、進入下一次可領取的冷卻），下方清單顯示「已達成今天
    的每日任務」——`_claim_all_reward_tracks()`新增的「不管分頁先點
    全部領取」這一步在真實情境下確實生效，不再像 2026-09-12
    15:40-15:50 那樣卡在 ClaimAllRewardTracks 直到逾時。同一天主 log
    確認 account2 緊接著正常推進到 `mail_receive`→`exit`，完整走完
    整條每日任務鏈路。詳細時間軸見
    `project/repeatable/game-automation/pokecard/runtime/PROCESS_LOG.md`
    「2026-09-13（三續）」節。
