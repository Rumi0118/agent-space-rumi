# gf2-livingroom-redundant-backtitle-removal（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/gf2-livingroom-redundant-backtitle-removal`，2026-12-19 轉入；狀態判定：完成（plan 內 outcome 皆 GREEN 或原資料夾帶 (done)）。
- 個資已換成佔位符。

---

# gf2-livingroom-redundant-backtitle-removal

## Background（僅供閱讀脈絡，非 Contract 義務段落，不受 doctrine #7 凍結）

2026-09-27~28 使用者要求跟 PokeCard 討論 GF2 單輪執行效率優化方向（完整討論記錄見 `project/repeatable/game-automation/gf2/items/todo-runtime-efficiency-redundant-navigation.md`）。PokeCard 的核心建議：不要直接刪呼叫，要用真實畫面 check 讓程式自然跳過；GF2 09-19 Market FLOW 重構的回歸（`plans/gf2-market-freeitem-flow-check-fix/`）已經證明「假設某個呼叫安全可以直接刪」這件事本身有風險。2026-09-28 使用者進一步裁示：F6（`RebootRemoteByChrome` sec=0／帳號登出）跟需要畫面驗證的候選（`MissionPVP()` 背靠背 `MissionPVPEnter()`）先擱置，只處理「不需要看畫面就能確定安全」的部分。

重新檢視 `GF2.py` `LivingRoom()`（`GF2.py:191-260`），找到兩處分級候選：

**Tier 1（零風險，可直接刪除）**：`GF2.py:236-239`
```python
    common.pic_click("1764694778770.png", sec=10, method="exist", delay=3)
    GetRewardClick()
    BackTitle()                                      # 第一次
    common.savelog(1,'LivingRoom','Operations room end')
    # 收休息室好感度
    BackTitle()                                       # 第二次——中間只隔一行 savelog，不碰畫面
    common.pic_click("1767585021413.png", sec=10, method="wait", delay=3)
```
`BackTitle()` 的函式契約是「執行完保證回到標題畫面」（`GF2.py:141-169`，`while` 迴圈直到偵測到標題畫面標記才 `break`）。第一次呼叫已經達成這個保證，第二次呼叫的前置條件（是否已在標題畫面）**必然為真**，不管畫面上實際是什麼都是同一個結論——這不是機率性的「大概率安全」，是函式自身契約保證的邏輯結論，不需要畫面驗證。全檔案 `awk` 掃描確認這是唯一一處「BackTitle() 呼叫之間只隔 savelog/comment」的模式。

**Tier 2（高信心但非邏輯必然，用 check 包一層而非直接刪）**：`GF2.py:219-232`
```python
    # 收生產資源
    EnterRewardPage()
    common.pic_click(Pattern("1764308797771.png").targetOffset(243,126), sec=10, method="wait", random_click=False)
    GetRewardClick()
    # 收過剩點數
    EnterRewardPage()                                                          # 220→224 之間沒有 BackTitle()
    common.pic_click(Pattern("1764308797771.png").targetOffset(242,68), sec=10, method="wait", random_click=False)
    common.pic_click("1764433355552.png", sec=10, method="wait", delay=3)
    common.pic_click("1764433372881.png", sec=10, method="wait", delay=3)
    common.savelog(1,'LivingRoom','Get dispatch revenue reawrd')
    # 收派遣次數獎勵
    BackTitle()                                                                # 230 行——這次要處理的目標
    EnterRewardPage()
    common.pic_click(Pattern("1764308797771.png").targetOffset(141,266), sec=10, method="wait", random_click=False)
```
三次呼叫都是「`EnterRewardPage()` + 點同一張錨點圖（`1764308797771.png`／調度室圖示）不同 `targetOffset`」的同一種模式。第 1→2 次（220→224 行）**中間完全沒有 `BackTitle()`，而且是現在正式運作中的版本**，已經證明這樣銜接沒問題。第 3 次（230-232 行）用類比推論高機率同樣多餘，但這是推論不是邏輯必然（跟 Tier 1 性質不同）。

**（QA 第一輪審核要求補強）224→230 行之間比 220→224 多了兩個步驟，類比不能只看頭尾**：225 行點擊 `1764308797771.png`（同錨點不同offset）之後，226/227 行分別點擊 `1764433355552.png`（畫面內容像是收過剩點數觸發的獎勵物品圖示）跟 `1764433372881.png`（「確認」按鈕）——這兩步的存在代表「收過剩點數」會跳出一個**物品/確認彈窗**，220→222（收生產資源）沒有這個彈窗步驟。點確認關掉彈窗後是否確實回到跟 220→224 銜接時同一種「錨點圖可見」畫面狀態，**沒有畫面證據能證實，只能合理推測**（彈窗通常疊加在底層畫面上，關閉後應該回到底層，但跟 Market 分頁列常駐的教訓一樣，「應該」不等於「確認過」）。

**（QA 指出、原本遺漏的關鍵緩解因子）`EnterRewardPage()` 自己有自癒安全網**：`EnterRewardPage()` = `EnterPage("1754359550951.png", "1754359428680.png")`，`EnterPage()`（`GF2.py:171-182`）的 `while` 迴圈本體正是「偵測不到 `checkIcon` 就 `BackTitle()`+點`enterPic`」——也就是說，就算 Tier 2 的 `exists()` guard 誤判「還在對的區域」而跳過顯式 `BackTitle()`，**緊接著的 231 行 `EnterRewardPage()` 會用自己的 `checkIcon`（跟 guard 用的錨點圖不是同一張）獨立再驗證一次**，驗證不過會自動補呼叫 `BackTitle()`——最壞情況是多等一次 `EnterPage()` 的重試迴圈（幾秒等級），不是靜默略過導航錯誤。這是比照 `Guild()` precedent 更關鍵的安全網，原始論證只提到「不會比無條件呼叫更危險」但沒講清楚為什麼，這裡補上。

**跟 `Guild()` precedent 的差異（QA 指出，如實記錄）**：`Guild()`（commit `df35731`）的 check image 用的是跟 guard 後**緊接著要點的同一張目標圖**（`1753838567117.png`），自洽性強；Tier 2 這裡的 check image（`1764308797771.png`）是**同一張圖的不同 offset**，判斷邏輯不完全等價，類比強度比 `Guild()` precedent 弱，是本次執行風險的主要來源，已用上述自癒安全網分析佐證風險可控，但不是同等強度的直接證據。

使用者裁示：F6 與 `MissionPVP()` 候選（需要畫面驗證）先擱置；Tier 1+2 確定可處理，走 `/project-run` 執行，**QA 核准後直接執行，不需要再停下來等使用者確認**（跟前一份 Market Contract 不同，那份使用者要求先看討論結果才執行，這份使用者已經明確授權「確定的部分直接處理」）。

## Contract        ← 執行前寫定，之後不得修改

objective: 移除 `GF2.py` `LivingRoom()` 的兩處多餘 `BackTitle()` 呼叫，縮短單輪執行時間，不改變任何導航正確性。Tier 1（`GF2.py:239`）直接刪除——函式契約保證前一次 `BackTitle()`（236行）已達成「回到標題」的後置條件，第二次呼叫的前置條件邏輯必然為真。Tier 2（`GF2.py:230`）比照 `Guild()`（commit `df35731`）的既有手法，改成 `if not exists(Pattern("1764308797771.png"), 0): BackTitle()`——選用 `1764308797771.png`（同一序列前兩次呼叫（220/224行）已經證明可以不經 `BackTitle()` 直接使用的同一張錨點圖）當 check 依據，不發明新的、未經驗證的標記圖。**本 Contract 明確不做**：不處理 `MissionPVP()` 背靠背 `MissionPVPEnter()`（需要畫面驗證 `GetRewardClick()` 是否產生殘留 UI，使用者已裁示擱置）；不處理 F6（`RebootRemoteByChrome()` sec=0／帳號登出，使用者已裁示擱置）；不修改 `EnterRewardPage()`/`EnterPage()` 本身的邏輯。

inherits: `project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md`（方法論2：FLOW/check 設計若改用 `run_flow` 需要獨立 check 鍵，本次不使用 FLOW，維持既有 `if/exists` 慣用手法，不適用；方法論4：check 屬於「不確定會不會出現」的探測用途，維持裸 `exists()`，不換 `method="find"`；方法論6：跨程式碼庫 commit 時工作區有其他人的未 commit WIP，用 HEAD 快照隔離手法）、`project/repeatable/game-automation/gf2/agent/AGENT.md`（規則4 不即時連遠端測試、規則6 commit/push 先問使用者——**本次例外**：使用者已明確授權 QA 核准後直接執行不需再問、規則7 驗證標準需畫面證據、規則8 wait-Failed 是真問題）

targets:
  - project/repeatable/game-automation/gf2/**
  - plans/gf2-livingroom-redundant-backtitle-removal/**

> 註：實際修改的遊戲原始碼 `GF2.sikuli/GF2.py` 位於另一個 git repo（`<DROPBOX-ROOT>\Game`），不受本 repo I-1 hook 保護，僅文字聲明、不列入 `targets`。

outcomes:
  - id: O1
    kind: audit
    statement: 重新獨立核對 `LivingRoom()` 現行程式碼是否仍與 Background 描述一致（不得沿用 Background 已列內容），確認 Tier 1/Tier 2 兩處候選的行號、前後文、`BackTitle()` 函式契約，並窮舉全檔案是否有遺漏的同類模式。
    scope: >
      共 5 個子項，全數逐項核對：
      (1) 重新 `Read` `GF2.py:184-260`（`EnterRewardPage`/`LivingRoom` 完整定義），逐行核對 Background 描述的 Tier 1（236-239行）與 Tier 2（219-232行）程式碼現況是否有出入；
      (2) 重新 `Read` `GF2.py:141-169`（`BackTitle()` 定義），確認其「執行完保證回到標題畫面」的契約描述準確，且需明確核對 15 分鐘逾時的 `WhileForceBreak_Reboot` 分支是否會繞過 title 確認直接返回（不能只看有沒有 `return`，要確認該分支本身不脫離外層 `while` 迴圈）；
      (3) 重新用 `awk`／`grep` 掃描全檔案，確認除了 236-239 行以外沒有遺漏其他「`BackTitle()` 呼叫之間只隔 comment/savelog」的模式，且確認 `1764308797771.png` 在 `LivingRoom()` 內確實被使用了 3 次（220/224/231行）、targetOffset 確實三次不同；
      (4) **（QA 第一輪要求新增）**逐行核對 224-230 行完整流程實際做了什麼導覽動作（含 226/227 行點擊的 `1764433355552.png`/`1764433372881.png` 分別代表什麼），說明這兩行相較於 220→224 的銜接多出了什麼步驟，如何影響 230 行 `BackTitle()` 前的畫面狀態假設；
      (5) **（QA 第一輪要求新增）**重新 `Read` `GF2.py:171-182`（`EnterPage()` 定義），確認 `EnterRewardPage()` 呼叫它時，`checkIcon` 偵測不到會不會自動呼叫 `BackTitle()`（自癒安全網），並記錄這個安全網跟 Tier 2 guard 用的 check image 是否為同一張圖（判斷兩者是否為獨立驗證，還是同一個判斷被檢查兩次）。
    verification: (1)-(5) 均需列出實際指令輸出作為依據，不得只憑印象或沿用 Background 陳述；若與 Background 記載有出入需明確指出差異。checked 需回報「5/5 子項全數核對」。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      **Tier 1**：刪除 `GF2.py:239` 的 `BackTitle()`（保留 236 行的第一次呼叫與 237 行的 savelog、238 行的 comment 不動）。
      **Tier 2**：`GF2.py:230` 的 `BackTitle()` 改為 `if not exists(Pattern("1764308797771.png"), 0):` 包住的條件呼叫，縮排調整但不改動其餘任何行。
      不改動 `MissionPVP()`、`EnterRewardPage()`、`EnterPage()`、Tier 1/2 以外的任何 `LivingRoom()` 程式碼。

      **執行方式**：commit 前用 `Get-CimInstance Win32_Process` 核對 GF2 P1（是否正在跑）；`game-automation` repo 工作區若有其他未 commit 的 WIP（比照上次 `SpecialEndDate1` 續期那種情況），用方法論6「HEAD快照隔離」手法（`git show HEAD:<path>` 取乾淨base，Edit工具重放這次修改，`diff` 核對隔離正確性，`git hash-object`+`update-index --cacheinfo`，commit 時**不加**trailing pathspec）確保只 commit這次的兩處修改，不夾帶其他人的WIP；若工作區乾淨（無其他WIP）則直接 `git add` 這一個檔案 `git commit -- <path>` 即可，兩種情境依實際 `git status` 結果擇一，不得兩種手法混用。**（QA 第一輪建議）commit 前最後一步再跑一次 `git status` 復查**，確認隔離操作過程中沒有其他 session 插入新的變更（TOCTOU 防護）。commit 訊息需連結本 Contract。push 到 origin + nas 並核對 HEAD 一致。同步更新 `project/repeatable/game-automation/gf2/STATE.md`、`items/todo-runtime-efficiency-redundant-navigation.md`（記錄修復結果，不得刪除既有討論內容）、`runtime/PROCESS_LOG.md`。
    verification: >
      `git diff`（game-automation repo）只含 `GF2.py` 這一個檔案，且 diff 內容恰好是 Tier 1 的 1 行刪除 + Tier 2 的 1 行改寫成 `if` 包裹（含縮排調整），不含任何其他行；若使用 HEAD 快照隔離手法，需核對「隔離後 commit 前」的 `diff scratchpad版本 vs 工作區版本` 恰好等於工作區既有 WIP（不多不少）；commit 已 push（若 nas push 被既有無關 blocker 擋下則如實記錄，不擴大範圍）；workflow-backup repo 的 `git diff` 只含上述三份 gf2 專案文件；三份文件逐一核對確實已更新。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: >
      下一次 GF2 真實排程跑到 `LivingRoom()` 時，主 log／Detail log 需顯示：(a) 「收休息室好感度」前不再出現連續兩次 `BackTitle` 相關的 log 訊號（例如兩次 `EnterGame`/`LoginCheck`/`GetRewardClick` 訊號群組緊鄰出現）；(b) 「收派遣次數獎勵」區塊（`Get dispatch revenue reawrd` 之後）不因為跳過 `BackTitle()` 而出現任何新的錯誤/卡住訊號（`WhileForceBreak`、`RunCMD Fail`、或該區塊原本沒有的 `[pic_click][wait] Failed`）；(c) `LivingRoom` 整體仍然正常跑完（`Room end`／`Operations room end`／`Break room end` 或 `not enter` 訊號齊全）。依賴下次真實觸發，尚未發生前本 outcome 維持 RED，誠實記錄。
    verification: >
      下次真實排程的主 log／Detail log，逐項核對上述三點；若 Tier 2 的 exists 誤判導致跳過必要的 BackTitle，預期會在該次真實排程留下可辨識的異常訊號（見上方 a/b/c），需特別留意。**（QA 第一輪要求新增）(d) 不能只靠「沒出錯」倒推「guard 判斷正確」**——需額外核對該次真實 log 裡 `EnterRewardPage()`（231行）是否觸發了 `EnterPage()` 自己的 `BackTitle()`+重試分支（即方法論2/O1子項(5)找到的自癒安全網是否被觸發）：若 231 行的 `EnterRewardPage()` 順利一次通過（沒有額外的 `BackTitle`/`EnterPage`重試訊號），代表 guard 判斷「還在對的區域」當下是對的；若觸發了自癒重試，代表 guard 誤判但安全網接住了——這本身不算修復失敗，但要如實記錄「guard 目前的準確率」而不是只看最終有沒有出錯。

completion: all outcomes GREEN

## Evidence        ← 執行中／後才填

- outcome: O1
  status: GREEN
  checked: "5/5 子項全數核對"
  enumeration: >
    (1) `Read GF2.py:184-260`；(2) `Read GF2.py:141-169`（`BackTitle()`）；(3) `awk` 全檔掃描 BackTitle() 相鄰模式 + `grep -n "1764308797771"`；(4) `Read GF2.py:219-232` 逐行 + `Read` 開啟 `1764433355552.png`／`1764433372881.png` 兩張圖；(5) `Read GF2.py:171-182`（`EnterPage()`）+ `Read` 開啟 `1754359550951.png`。
  findings:
    - id: F1
      location: "GF2.py:236-239（Tier 1）"
      issue: "現行程式碼與 Background 描述一致：236行 BackTitle()、237行 savelog、238行 comment、239行 BackTitle()，中間無任何畫面互動。"
      disposition: fix（O2 處理）
    - id: F2
      location: "GF2.py:141-169（BackTitle() 契約）"
      issue: "15分鐘逾時的 WhileForceBreak_Reboot 分支（150-153行）只呼叫 RebootRemoteByChrome() 並重設 start_time，留在外層 while(1>0) 迴圈內繼續嘗試，沒有 break/return——函式唯一的出口是146-148行 exists(title標記) 判定為真時的 break。確認 BackTitle() 沒有「假裝完成但沒真的到title」的旁路，Tier 1 的邏輯必然性論證成立。"
      disposition: N/A（audit-only確認）
    - id: F3
      location: "全檔案 BackTitle() 相鄰模式掃描"
      issue: "`awk` 掃描確認 236-239 行是全檔案唯一一處「BackTitle()呼叫之間只隔comment/savelog」的模式；`grep -c \"1764308797771\"` 確認在 LivingRoom() 內出現3次（220/224/232行，224加232共232一次因為是Tier2 guard新增的檢查，原始碼是220/224/232三個targetOffset呼叫）。"
      disposition: N/A（audit-only確認）
    - id: F4
      location: "GF2.py:225-229（Tier 2 銜接分析）"
      issue: "225行點擊 `1764308797771.png`（同錨點不同offset）之後，226/227行分別點擊 `1764433355552.png`（開圖確認：藍底道具/晶片圖示，符合「過剩點數」獎勵物品彈窗的描述）與 `1764433372881.png`（開圖確認：「確認」二字按鈕）——證實220→222（收生產資源）沒有的額外彈窗關閉步驟存在於224→230之間。彈窗關閉後是否回到跟220→224銜接時同樣的畫面狀態沒有直接畫面證據，只能合理推測（彈窗覆蓋底層畫面、關閉後回底層是標準UI行為），已在Background如實標記為推測而非確定。"
      disposition: fix（O2 處理，採 QA 建議的保守 check 設計而非直接刪除）
    - id: F5
      location: "GF2.py:171-182（EnterPage 自癒機制）"
      issue: "確認 EnterPage() 的 while 迴圈本體正是「偵測不到 checkIcon 就 BackTitle()+點enterPic」。開圖確認 EnterRewardPage() 用的 checkIcon（`1754359550951.png`）內容是「日活躍度報酬」文字，跟 Tier 2 guard 用的 `1764308797771.png`（「調度室」圖示）是不同圖——證實自癒安全網是獨立於 guard 的第二層驗證，不是同一個判斷被檢查兩次。"
      disposition: N/A（audit-only確認，是O2設計安全性的關鍵佐證）
  与 Background 差異: 無——Background 內容（含 QA 第一輪要求補強的部分）與獨立核對結果完全一致，未發現新差異。
- outcome: O2
  status: GREEN
  evidence: >
    **前置查證**：`git status`（game-automation repo）確認 `GF2.py` 有既有未 commit 的 `SpecialEndDate1`/`SpecialEnter2`/`SpecialRepeatPage`/`SpecialRepeatEnter` WIP（非本 session 改動，跟上次 `gf2-market-freeitem-flow-check-fix` 執行時是同一批殘留 WIP，尚未被任何人 commit）。**P1 檢查**：`Get-CimInstance Win32_Process` 確認 GF2 未執行（-r ..\PokeCard.sikuli 與 -r ..\Ankulua.sikuli 在跑，無 GF2）。

    **依方法論6「HEAD快照隔離」手法執行**：`git show HEAD:GF2.py` 取乾淨base存scratchpad；用 Edit 工具重放 Tier 1（刪除239行 BackTitle()）與 Tier 2（230行 BackTitle() 包 `if not exists(Pattern("1764308797771.png"), 0):`）兩處修改；`diff` 核對隔離版本 vs 原始HEAD**恰好**只有這兩處變更（2 insertions/2 deletions），符合O1 F1/F4的audit範圍，未夾帶其他改動。`git hash-object -w`→`git update-index --cacheinfo`→**commit前重新`git status`復查**（TOCTOU防護，QA第一輪建議）確認沒有新的WIP插入→`git commit`（不加trailing pathspec）。commit `db5c140454274b3cd06a42b2aaef452e139ee2dc`。

    **驗證隔離正確性**：commit後 `git diff -- GF2.py`（工作區 vs 新HEAD）核對只剩 `SpecialEndDate1` 等既有WIP，Tier 1/2 修改沒有殘留在working-tree-vs-HEAD的diff裡（代表已正確進commit，不是還停在working tree未commit狀態）。

    **工作區同步**：用 Edit 工具對實際工作區檔案套用同一組 Tier 1/2 修改（先前只在scratchpad隔離副本上做），確保 folder mode 下次執行會讀到新版本；`git diff -- GF2.py` 再次核對此刻工作區跟新HEAD的差異只剩 `SpecialEndDate1` 等不相關WIP。

    **Push**：`git push origin main` + `git push nas main` 均成功（`69a2443..db5c140`）。`git rev-parse HEAD`/`origin/main`/`nas/main` 三者核對一致，均為 `db5c140454274b3cd06a42b2aaef452e139ee2dc`。

    **project docs**：`STATE.md`／`items/todo-runtime-efficiency-redundant-navigation.md`／`runtime/PROCESS_LOG.md` 待本次 Evidence commit 一併更新（見對應 workflow-backup commit）。
  checked: "N/A（fix outcome，非audit）"
  findings: []
- outcome: O3
  status: GREEN
  evidence: >
    2026-09-29 兩次真實排程（主 log `GF2_2026-09-29_Log.txt` 行58-63、150-155；Detail log `Detail/GF2_2026-09-29_Log.txt` 行910-999）逐項核對：

    **(a) Tier 1 無連續兩次 BackTitle 訊號**：Detail log 950行 `21:14:14 Found: 1767585021413.png`（240行「收休息室好感度」wait目標）與其前的單一次 BackTitle 標題偵測序列（970-999行區間的 title-marker 探測群組）之間只有一組完整週期，未見第二組重複的 title-detection 序列。主 log 58行 `21:14:10 Operations room end` 到下一階段之間乾淨銜接，無異常重試訊號。06:xx 那次排程（主 log 150-155行）同樣模式。

    **(b) Tier 2 區塊（收派遣次數獎勵）無新增錯誤/卡住訊號**：兩次排程的 `Get dispatch revenue reawrd`→`Operations room end` 區間內，唯一的 `[pic_click][wait] Failed` 只有本輪新發現的 `1764309017387.png`（GF2.py:234，與本 Contract 的 Tier1/Tier2 範圍無關，屬另一個獨立機制，見 `todo-livingroom-dispatch-confirm-optional-wait.md`），沒有 `WhileForceBreak`、`RunCMD Fail`，也沒有 Tier 1/2 相關的異常訊號。主 log 31行的 `BackTitle_WhileForceBreak_Reboot`（22:00:03）確認屬於同日稍後、與本次 LivingRoom 執行視窗（21:11-21:16）無時間重疊的另一段落，不構成污染。

    **(c) LivingRoom 整體正常跑完**：兩次排程均有完整訊號鏈：`Room end`（21:11:45／06:49:17）→`Get dispatch revenue reawrd`（21:12:35／06:50:59）→`Operations room end`（21:14:10／06:52:36）→`Break room not enter`／`Break room end`（21:16:16／06:54:07），訊號齊全。

    **(d) Tier 2 guard 準確率的直接證據（非倒推）**：Detail log 982行 `21:12:35 Found: 1764433372881.png`（227行「確認」按鈕，關閉收過剩點數彈窗）與 980行 `21:12:37 Found: P(1764308797771.png) T:141,266`（233行，230行 guard 之後的下一個目標）之間只間隔 2 秒，且這 2 秒內沒有任何 title-marker Found 訊號、也沒有 `1754359428680.png`（`EnterRewardPage()` 的 checkIcon 對應 enterPic）的額外 Found 事件——代表 230 行 `if not exists(Pattern("1764308797771.png"), 0): BackTitle()` 的 guard 判斷「還在對的區域」為真、正確跳過了 `BackTitle()`，且 231 行 `EnterRewardPage()` 一次通過、未觸發 `EnterPage()` 自己的自癒重試分支。這是 guard 判斷正確的直接訊號證據，不是「沒出錯就倒推正確」。

    綜合 (a)(b)(c)(d) 四項皆有直接 log 證據支持，O3 轉 GREEN。

## 完成狀態（2026-09-28）

`/project-run` 步驟1（Contract 起草＋QA 審核，兩輪：CHANGES REQUIRED→APPROVED）、步驟2（執行）、步驟4（執行後審核）均已完成。**執行後審核 APPROVED**——QA subagent（`a9b419d4a6ce196c6`）獨立重新核對 game-automation repo commit `db5c140` 的內容與 diff 範圍（確認父提交為並發但不重疊檔案的 `69a2443`，歷史線性無衝突）、workflow-backup repo 的 Contract/Evidence commit 順序（I-1 規則1、規則5：Contract 區塊逐位元組相同）、O1 五項 findings 逐一重新查證（含自行額外跑一次全檔案 BackTitle() 掃描，確認 236-239 行是唯一同類模式，另外兩組近距離 pair 屬跨函式邊界、非同類），全數獨立驗證通過，無新增 finding，無需 redo。

O1 GREEN／O2 GREEN／O3 RED（誠實記錄，待下次真實排程）。`/project-run` 的完成判定繫於步驟4執行後審核核准，此條件已達成。

## O3 補充驗證（2026-09-29）

2026-09-29 讀取當日 log 時，找到兩次真實排程（21:11-21:16、06:49-06:54）完整覆蓋 `LivingRoom()` 執行路徑，(a)(b)(c)(d) 四項驗證點均有直接 log 訊號支持，O3 由 RED 轉 GREEN（詳見上方 Evidence 段落 O3 條目）。全部三個 outcome 現況：**O1 GREEN／O2 GREEN／O3 GREEN**。本 Contract 完全結案。

同一次 log 讀取過程中，發現一個與本 Contract 範圍無關的新機制（`GF2.py:234`，`1764309017387.png` 用 `method="wait"` 等待一個實際上是「條件性才出現」的確認按鈕，3/5 次真實排程中該按鈕未出現、白等滿 10 秒才 Fail）——這不是本 Contract Tier1/Tier2 的回歸，是獨立的新效率優化候選，另立 Contract 處理，不在此補充範圍內。
