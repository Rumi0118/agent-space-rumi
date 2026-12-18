# pokecard-backtitle-no-reverify（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-backtitle-no-reverify`，2026-12-19 轉入；狀態判定：plan 內有 RED outcome，未完成。
- 個資已換成佔位符。

---

## Contract

objective: 修復 PokeCard `BackTitle()`（`PokeCard.py:320-370`）「動作後不重新驗證是否真的回到標題」的既有設計限制——目前除了進入時的零等待檢查（329-330 行，`region.exists("1778643797854.png",0)` 為真才 `return True`）之外，其餘所有動作（廣告關閉、home 圖示點擊、8 個已知彈窗判斷、`PassClick`）執行完畢後一律 `return False`（370 行），完全不管這些動作是否真的讓畫面回到標題。這個限制早在 `plans/pokecard-daily-collection-verified/` Contract 的 O1 F1 就稽核過並存在，當時判定 `disposition=defer`（理由：「單次嘗試浪費一次 tick 而非永久卡死，下一輪 tick 大概率能正確抓到已回標題的事實」）。

**本次重新開 Contract 的理由（新證據，推翻原本 defer 的假設）**：2026-09-12 真實情境驗證（`plans/pokecard-friendclick-queue-drain-timeout` 與 `plans/pokecard-daily-chain-state-refactor` 兩輪修復部署後）具體追出：account1 的 `friend_click()` 在 10:39:06 已經真的成功處理完 40 張好友請求卡片（`103906_account1FCDone.png` 為證），`handle_friend_click()` 緊接著呼叫 `BackTitle(acc)`（10:39:09 log 顯示確實有偵測到並關閉一個廣告、點擊了 home 圖示），但因為 `BackTitle()` 動作完就無條件回傳 False、不重新驗證，`if BackTitle(acc):` 判定為 False，狀態沒有推進到 `STATUS_DAILY_GET`。account1 因此停留在 `STATUS_FRIEND_CLICK`，且因為兩帳號共用單一主迴圈、account2 當時也卡在自己的長時間 `friend_click()` 嘗試裡，account1 要等對方那輪結束才輪得到重新嘗試——實測多次重試都落在「佇列已清空、`m` 30 秒等不到、快速 `ProcessFriendRequests fail`」與「BackTitle 又是動作完就 False」的循環裡，最終在 22 分鐘後才被 `FRIEND_CLICK_TIMEOUT`（13 分鐘）攔下，即使實際上早在 10:39:02（最後一次 click_all）～10:39:06（FCDone 截圖時間戳）就已經真正完成收取。「下一輪 tick 大概率能正確抓到已回標題」這個原本的假設不成立——因為「下一輪」對 `friend_click()` 而言不是低成本的重新檢查，而是重跑一次可能長達 10+ 分鐘的完整 FLOW（含 40-loop），或至少一次 30 秒的清單等待逾時，不是原本設想的「浪費一次 tick」這種低代價情境。

inherits: `project/repeatable/game-automation/pokecard/agent/AGENT.md`（規則 8）、`commands/game-shared-change-guard.md`（0 節「動手前必讀 game-sikulix-index」、C 節驗證標準、D 節「診斷收斂紀律」——本 Contract 明確只處理這一個根因，不在執行過程中一併處理已知的其他旁支問題，見下方「明確排除範圍」）

**明確排除範圍（依 D 節診斷收斂紀律，先記錄不當場處理）**：
- `daily_reward()` 的步驟落差（原邏輯漏了「不管分頁先點全部領取」、分頁自動跳轉邏輯）——已記錄於 `project/repeatable/game-automation/pokecard/runtime/RESUME.md`「遊戲實際操作邏輯」章節，另外處理，不在本 Contract 範圍。
- `RunSelfPVP(5)` 結束後視窗未關閉、拖垮遠端筆電——已記錄於 `TODO.md` `[遊戲點擊]` 分類，另外處理，不在本 Contract 範圍。

targets:
  - project/repeatable/game-automation/pokecard/**
  - plans/pokecard-backtitle-no-reverify/**

outcomes:
  - id: O1
    kind: audit
    statement: 核對「BackTitle() 動作後不重新驗證」這個機制在真實案例中的具體影響範圍與可行修法，並窮舉所有呼叫 BackTitle() 的既有位置，確認修法不會破壞既有呼叫端的預期行為。
    scope: 5 項全部核對：(1) 逐行重讀現行 `BackTitle()`（`PokeCard.py:320-370`）確認 329-330 行「進入時零等待檢查」與 370 行「動作後固定 return False」的現行行為，與上方 objective 描述的機制假說是否成立；(2) 重新核對 2026-09-12 10:39:06-10:50:07 account1 的 detail log 原始行與 `103906_account1FCDone.png` 截圖，確認「`friend_click()` 已真的成功、`BackTitle()` 有偵測到廣告並嘗試點 home 圖示、但最終回傳 False 導致狀態未推進」這個具體時序是否成立；(3) 全檔案 `grep -n "BackTitle(acc)"` 窮舉所有呼叫點（含 `friend_click`/`daily_get`/`daily_reward`/`mail_receive`/`handle_friend_click`/`handle_daily_get`/`handle_home` 等），逐一列出每個呼叫端目前如何處理 `BackTitle()` 的回傳值（例如 `if BackTitle(acc):` 才推進 vs 忽略回傳值），評估新增「動作後重新驗證」這個行為對每個呼叫端是否只有正面影響（更快正確判定成功）、有沒有任何呼叫端依賴「這次一定回傳 False」這個現行行為的地方；(4) 設計具體修法：`BackTitle()` 在既有動作序列（廣告關閉/home 點擊/8 個彈窗判斷/`PassClick`）執行完畢後，加一次帶時間的重新驗證（例如 `region.exists("1778643797854.png", N)`，N 需要有明確依據，不是憑感覺選數字——可參考 home 圖示點擊後畫面轉場通常需要的時間），驗證通過才 `return True`，沒通過才維持現行 `return False`；(5) 確認這個修法跟 15 分鐘 timeout escalation 邏輯（331-347 行）、`daily_reward_claimed`/`secondary_timeout` 等既有旗標沒有交互作用風險（例如重新驗證等待期間會不會讓 `BackTitle()` 單次呼叫耗時暴增、進而重演 `friend_click` 那種「單次呼叫耗時過長、外層逾時來不及攔」的模式——若有這個風險，等待秒數必須刻意選得夠短，不能為了驗證確實性犧牲既有的呼叫頻率假設）。
    verification: 5 項每項都有明確判定結果，引用具體行號/log 原始行/截圖檔名；item 3 的呼叫點清單需完整列出每一個 `BackTitle(acc)` 呼叫點與其呼叫端處理方式，不能只舉例；item 4 的等待秒數需附選定理由；item 5 需明確回答「新驗證等待會不會讓 `BackTitle()` 本身變成新的耗時風險來源」。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 依 O1 item 4 設計的修法，在 `PokeCard.py` 實作修復，commit、push 到 `game-automation` repo 的 origin+nas，且經獨立 subagent 審核通過（審核基準需要拿 O1 item 3 列出的全部呼叫點逐一核對修復後行為，不能只看「新程式碼看起來合理」，必須明確回答「有沒有任何一個既有呼叫點的行為被這個改動破壞」）。
    verification: commit hash + push 記錄；獨立審核逐項核對 O1 item 3 清單裡的每個呼叫點在修復後的行為是否仍然正確（原本能推進的仍能推進，原本会維持 False 等下一輪重試的情境不會被誤判成 True）；審核需明確回答「這次修改是否解決了 O1 指認的具體機制（BackTitle 動作後不重新驗證）、有沒有引入新問題（例如驗證等待讓單次呼叫耗時暴增）」。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: O2 部署後，PokeCard 有一次真實情境執行，account1/account2 至少其中一次 `friend_click()` 成功完成 40-loop 後，能觀察到 `BackTitle()` 在同一次呼叫內就正確回傳 True、狀態即時推進到 `STATUS_DAILY_GET`，不必等下一輪重試。
    verification: 下次真實排程執行的 detail log，`friend_click()` 成功（`FCDone` 截圖或等效訊號）之後緊接著的 `BackTitle()` 呼叫在同一個時間點附近就讓狀態推進（log 出現 `daily_get` 相關訊息，而不是又卡回 `friend_click` 重試或逾時退出）。依賴下一次真實排程/手動觸發，尚未發生前本 outcome 維持 RED，誠實記錄，不勉強關閉。
completion: all outcomes GREEN

## Evidence

- outcome: O1
  status: GREEN
  checked: "5/5 項全部核對，均直接讀取本次執行當下的 PokeCard.py 現行原始碼與 2026-09-11 game-day detail log 原始行"
  enumeration: >
    (1) `BackTitle()` 全函式逐行讀取（`PokeCard.py:320-370`）；
    (2) `PokeCard_2026-09-11_Log.txt` 10:27:39-10:50:19 window 逐行核對，
    含 `103906_account1FCDone.png` 截圖開圖核對；
    (3) 全檔案 `grep -n "BackTitle("` 排除註解命中，得 19 個真實呼叫點
    （579/587/593/600/623/664/723/749/769/783/829/845/900/903/950/980/
    1128/1149/1310），逐一開檔核對呼叫端如何處理回傳值；
    (4)(5) 綜合前三項設計修法與風險評估。
  findings:
    - id: F1
      location: "BackTitle()（PokeCard.py:320-370）"
      issue: >
        逐行核對確認：329-330 行「進入時檢查 `1778643797854.png` 存在即
        `return True`」是唯一會回傳 True 的路徑；331-347 行是 15 分鐘逾時
        升級邏輯（跟本次修復無關，維持不動）；348-369 行依序執行廣告偵測+
        關閉（346-348）、home 圖示點擊（349，350 是已註解掉的死碼）、
        7 個已知彈窗判斷（351/353/355/357/359/361/363，git HEAD 版本，
        逐一開 `git show 3525416:<path>` 核對過行號與數量）、
        `PassClick(acc)`（369）；
        370 行固定 `return False`，動作序列執行完後**沒有任何一處重新檢查
        是否真的回到標題**。假說成立。

        **額外發現（跟本次修復無關的既有 WIP）**：實際工作區檔案（非 git
        HEAD）在這段區域另外多出一個未 commit 的差異——多一個
        `1789178531343.png` 已知彈窗判斷、`1787822134780.png` 那行改用
        `.similar(0.80)` 且跟 home 圖示點擊順序互換。來源未知（風格與既有
        8 個判斷一致，疑似另一個 session 對 `BackTitle()` 彈窗覆蓋率的
        獨立小修，未 commit）。這份 WIP 跟本次「動作後補重新驗證」的修復
        內容互不相關、不衝突（我方修復是加在 `PassClick(acc)` 之後、
        `return False` 之前，這份 WIP 在更前面），依「診斷收斂紀律」與
        既有的 WIP 隔離慣例（比照 `pool_target`/`self_pvp_win` 處理方式）
        原樣保留、不納入本次 commit，僅在此記錄留痕，供之後有人要處理
        common.py/PokeCard.py 累積的未知 WIP 時參考。
      disposition: fix
    - id: F2
      location: "PokeCard_2026-09-11_Log.txt 10:39:02-10:50:07（account1）+ 103906_account1FCDone.png"
      issue: >
        逐行核對原始 log（非引用先前 session 摘要）：10:39:02 最後一次
        `[pic_click][click_all] Clicked 4 of 4`；10:39:06 存檔
        `103906_account1FCDone.png`（開圖核對：畫面停在「他人的收藏」，
        底部導覽列可見 home 圖示，證實 40-loop 已經成功跳出、
        `friend_click()` 已真的完成，但畫面仍未離開這個子頁面）；
        10:39:09 log 出現 `BackTitle ad found`（`PokeCard.py:348-349`
        廣告判斷命中）；10:39:11 `Found: 1778643843124.png`（350 行 home
        圖示點擊命中）；10:39:11-19 依序 8 個已知彈窗全部 `Not Found`
        （均不適用這個畫面，符合預期）；緊接著主迴圈轉去處理 account2，
        account1 直到 10:50:06 才再次被排到（`account1 friend_click`），
        10:50:07 立即 `friend_click timeout -> STATUS_EXIT`（此時
        `acc["status_time"]` 仍是 10:27:39 那次 WIN TARGET 設的值，從未
        因為狀態推進而重設，代表 10:39:09 那次 `BackTitle(acc)` 確實回傳
        了 False，`handle_friend_click()` 869行`if BackTitle(acc):`
        判斷不成立）。假說（friend_click 已真成功、BackTitle 卻回傳
        False 導致狀態未推進）成立，時序精確對應。
      disposition: fix（與 F1 同一機制，共同指向 O2 的修復）
    - id: F3
      location: "全檔 19 個 BackTitle( 真實呼叫點（grep 排除註解命中）"
      issue: >
        逐一開檔核對每個呼叫點的回傳值處理方式，分兩類：
        (a) **回傳值被忽略**（12 處）：579/623/664/723/845/900（皆為
        `run_flow(FLOW, lambda: BackTitle(acc))` 的 recover 參數，
        `common.py` 的 `run_flow()` 呼叫 `recover()` 後不讀取其回傳值，
        只用來決定要不要重新 `detect_stage()`）；587/593/600（
        `PersonalEnterLimit()` 三個提前失敗分支，`BackTitle(acc)` 純粹當
        清理動作，緊接 `return False` 不看它）；769/783（`friend_click()`
        內部兩個失敗出口，同樣是清理動作）；829（`daily_get()` 的
        `_claim_free_gift()` 收尾，純清理動作）。這 12 處讓 `BackTitle()`
        變得更準確（True 判定更快命中）**不會**改變呼叫端行為，因為呼叫端
        根本沒讀這個值。
        (b) **回傳值被消費、直接決定後續行為**（7 處）：749（`friend_click()`
        的 `_recover()` closure，`backtitle_ok[0] = BackTitle(acc)`，
        供 `_enter_friend_list_entry()` 判斷這輪要不要放棄——變得更準確
        只會減少「明明成功卻被判定失敗而多等一輪」的情況，不會反過來把
        真失敗誤判成功）；903（`daily_reward()` 結尾 `return
        BackTitle(acc)`，同時要求「真的領到」+「真的回標題」兩條件，
        變得更準確是純粹改善）；980/1128/1149（`handle_home`/
        `handle_friend_click`/`handle_daily_get` 三個 handler 的
        `if BackTitle(acc): ... 推進狀態`，變得更準確代表能更快推進，
        跟本次事故驗證的 `handle_friend_click` 那次完全同構）；1310
        （`MaintainAccount()` 的 `while not BackTitle(acc): sleep(2)`，
        本身就是外層重試迴圈，變得更準確只會讓迴圈更快收斂，不影響
        最終結果）。
        **沒有任何一個呼叫點依賴「這次一定要回傳 False」這個現行行為**——
        全部 19 處要嘛忽略回傳值、要嘛把 True 解讀為「該推進了」，沒有
        相反語意。
      disposition: N/A（audit 完成項，確認安全，非缺陷）
    - id: F4
      location: "修法設計"
      issue: >
        在 370 行 `return False` 之前，加一次有界重新驗證：
        `if region.exists("1778643797854.png", 10): return True`，
        驗證不通過才維持原本 `return False`。等待秒數選 10 秒：
        (a) 比照同檔案其他「確認動作已生效」情境（`daily_get`/
        `daily_reward` 內部多處 `sec=10` 的既有慣例，例如 821/823/824/
        848/879/930 行），跟同檔案「跨畫面完整轉場」用的 30 秒
        （`friend_click()` 726/740 行）刻意區分——這裡驗證的是「點擊
        home 圖示後有沒有跳轉」，屬於同一類「確認單一動作生效」的情境，
        不是跨畫面大轉場；(b) 10 秒遠小於 `friend_click()` 40-loop那種
        長時間迴圈規模，不會讓 `BackTitle()` 本身變成新的「單次呼叫耗時
        暴增」風險來源（詳見 F5）。
      disposition: fix（納入 O2）
    - id: F5
      location: "風險評估：新驗證等待是否讓 BackTitle() 變成新的耗時風險"
      issue: >
        `BackTitle()` 目前最壞情況（8 個已知彈窗全部命中，每個各
        `method="wait", delay=10` 執行）理論上限已經逼近 80 秒（且這是
        既有行為，不是本次修改引入）；新增的 10 秒重新驗證只會在動作序列
        執行完後加一次、不會疊加進既有的彈窗判斷迴圈裡，對 `BackTitle()`
        單次呼叫的總耗時增量上限是固定的 +10 秒，遠低於本 session 已知
        會觸發「單次呼叫耗時暴增」問題的規模（`friend_click()` 40-loop
        單次可達 10+ 分鐘那種等級）。**明確判定：不會**讓 `BackTitle()`
        變成新的耗時風險來源。
      disposition: N/A（audit 完成項，風險可接受，非缺陷）
- outcome: O2
  status: GREEN——獨立審核兩輪，第一輪 CHANGES REQUIRED（O1/F1 行號引用矛盾，文件層面），修正後第二輪 APPROVED
  covers: "依 O1 F4 設計的修法，在 BackTitle() 加一次有界重新驗證"
  fixes:
    - item: "BackTitle() 動作序列後補上 10 秒有界重新驗證"
      commit: "352541608e635695133bde9b5c41469a89d7b96f"
      pushed: "origin（github.com:<GITHUB-ACCOUNT>/game-automation.git）+ nas（<NAS-WORK-SHARE>/claude-game-automation.git），
      均以 `git ls-remote origin main`/`git ls-remote nas main` 核對 remote HEAD 等於本地
      `git rev-parse HEAD`（3525416...），推送成功確認。"
      what: >
        `PassClick(acc)` 之後、原本固定 `return False` 之前，加入
        `if region.exists("1778643797854.png", 10): return True`。10 秒
        理由見 O1 F4；全檔 19 個呼叫點的安全性核對見 O1 F3。
      note: >
        工作區另外存在一份跟本次無關、未 commit 的 `BackTitle()` WIP
        （多一個 `1789178531343.png` 彈窗判斷 + 一處 `.similar(0.80)` 調整
        + 兩行順序互換，來源未知），已在 O1 F1 記錄留痕，原樣保留未動、
        未納入本次 commit（連同既有的 `pool_target`/`self_pvp_win`/
        `RunPool()` WIP 一併隔離）。採用 `git show HEAD:<path>` 取出乾淨
        base → scratchpad 對 base 做一致編輯 → `git hash-object -w` +
        `git update-index --cacheinfo` 直接產生只含本次修復的 commit；
        `git show 3525416` 核對 diff 只有這一段新增，跟上述兩份 WIP 零
        重疊。commit 完成後對實際工作區檔案套用完全相同編輯，`git diff
        HEAD` 核對工作區與新 commit 的唯一差異只剩上述兩份已知、未變動
        的 WIP，確認部署內容與 commit 逐字一致（扣掉 WIP）。
  independent_review: >
    已收到（general-purpose subagent，同一個先審過計畫的 subagent resume，
    兩輪審核）。**第一輪 CHANGES REQUIRED**，唯一一項：O1 F1 的行號引用
    內部矛盾——列了 8 個行號卻說「7 個」，且那組行號其實是工作區（含未
    commit 的 WIP）的行號，不是 git HEAD 的行號，不符合 O1 item 1 自己
    要求的「引用具體行號」判準（讀者無法判斷引用的是哪個檔案狀態）。
    已修正為 git HEAD 實際的 7 個行號（351/353/355/357/359/361/363，
    逐一用 `git show 3525416:<path>` 核對過）。

    其餘全部逐項獨立核對通過，包含主動往下多追一層：修復程式碼位置/
    語法正確（`PassClick(acc)` 之後、既有 `return False` 之前）；
    `git show 3525416` 確認只動 `BackTitle()` 一處、13 行新增；
    remote 同步（local/origin/nas 三方 `3525416...` 一致）；獨立
    `git diff HEAD` 核對出的 WIP（彈窗重排序+新增 1789178531343.png
    判斷）跟本次修復零重疊、位置上（`PassClick` 之前 vs 之後）不可能
    互相影響；19 個呼叫點逐一核對行號位移（全部 +13 行，無新增/刪除/
    遺漏），並額外直接讀 `common.py` 的 `run_flow()` 原始碼確認
    `recover()` 回傳值確實被丟棄（不是只採信 F3 的自述），以及重新
    讀取 `749`/`903`（現行 762/916）兩個高風險呼叫點原始碼，確認沒有
    「畫面真的到家也要維持 False」這種反向邏輯；F2 的時間軸更進一步
    追蹤 `acc["status_time"]` 實際設定點（`PokeCard.py:1028`，對應
    `WIN TARGET REACHED` log 時間戳 10:27:39），精算 10:27:39→10:39:06
    ≈11分27秒、10:27:39→10:50:07≈22分28秒，跟 F2 原文數字吻合；
    確認跟 `pokecard-friendclick-queue-drain-timeout`／
    `pokecard-daily-chain-state-refactor` 兩份姊妹 Contract 的既有結論
    無矛盾（兩者都只把 `BackTitle()` 回傳值當「是否到家」的訊號，
    更準確只有正面影響，不影響各自 Contract 自己的正確性論證）。

    **第二輪 APPROVED**：獨立重新用 `git show 3525416:<path>` 核對修正後
    的行號與數量（7=7，351/353/355/357/359/361/363 逐一比對），確認正確。
    審核額外指出同一段落另一處小瑕疵（「348-349 廣告關閉/350 home 圖示
    點擊」也混用了工作區行號，git HEAD 實際是 346-348 廣告偵測+關閉、
    349 才是 home 圖示點擊、350 是已註解死碼）——判定非阻擋性（純背景
    描述，不影響任何 outcome 的判定或 O2 的程式碼/commit），已順手一併
    修正。至此 O1、O2 均無殘留缺陷。

- outcome: O3
  status: RED（誠實維持未完成，尚待下次真實情境）
  verification: 尚未發生——依賴下一次真實排程/手動觸發，本 outcome 維持 RED，不得宣稱完成。
