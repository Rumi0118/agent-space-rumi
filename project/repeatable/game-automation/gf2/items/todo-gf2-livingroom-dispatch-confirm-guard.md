# gf2-livingroom-dispatch-confirm-guard（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/gf2-livingroom-dispatch-confirm-guard`，2026-12-19 轉入；狀態判定：plan 內有 RED outcome，未完成。
- 個資已換成佔位符。

---

# gf2-livingroom-dispatch-confirm-guard

## Background（僅供閱讀脈絡，非 Contract 義務段落，不受 doctrine #7 凍結）

2026-09-29 使用者以 `/project-run` 觸發「再次讀取今天 GF2 跑過的 log 並做下一輪效率優化」（延續 09-27/09-28 跟 PokeCard 討論過的效率優化方向，`LivingRoom()` 兩處多餘 `BackTitle()` 已透過 `plans/gf2-livingroom-redundant-backtitle-removal/` 結案，該 Contract 的 O3 已於本次讀 log 時補上真實驗證證據轉 GREEN）。

讀取 09-28／09-29 兩天 log（`game-log-query.ps1 -Action search -Pattern 1764309017387`，Detail log 交叉核對）時，發現 `LivingRoom()` 另一個獨立機制的效率問題：

`GF2.py:229-234`（收派遣次數獎勵區塊）：
```python
    if not exists(Pattern("1764308797771.png"), 0):
        BackTitle()
    EnterRewardPage()
    common.pic_click(Pattern("1764308797771.png").targetOffset(141,266), sec=10, method="wait", random_click=False)
    common.pic_click(Pattern("1764309017387.png").targetOffset(357,52), sec=10, method="wait", random_click=False)
```

`1764309017387.png`（用 Read 工具開圖確認內容為「本週派遣次數」標題文字）在 234 行被當錨點、`targetOffset(357,52)` 點擊一個確認/領取鍵，`method="wait"`、`sec=10`。

**5 次真實排程樣本，這個確認鍵只出現 2 次**（`game-log-query.ps1 search` 交叉 09-28/09-29 兩天 Detail log 全數核對）：

| 日期 | 時間 | 結果 | 距前一步（233行點擊）秒數 |
|---|---|---|---|
| 09-28 | 06:38:24 | Found | 3秒 |
| 09-28 | 07:48:45 | Found | 2~3秒 |
| 09-28 | 23:02:39 | Failed（白等滿10秒） | — |
| 09-29 | 21:12:47 | Failed（白等滿10秒） | — |
| 09-29 | 06:51:12 | Failed（白等滿10秒） | — |

三次 Failed 之後，下一步（235行 `1764694778770.png`，`method="exist"`）均在數秒內正常 Found，`LivingRoom()` 整體正常跑完（主 log `Operations room end`／`Room end`／`Break room end` 或 `not enter` 訊號齊全，無 `WhileForceBreak`／`RunCMD Fail`）——證實這 3 次不是卡住或走錯畫面，是這個確認鍵那次真的不存在。推測（未證實）：本週派遣次數的里程碑獎勵已達當次上限、沒有新獎勵可領時，UI 不會跳出這個確認鍵，是遊戲正常狀態；不排除跟遊戲內週期性重置時機有關（同性質的不確定性見 `items/todo-market-weekfree-mon-thu-reset-logic-unknown.md`，兩者互相獨立、不合併，方法論5）。完整發現記錄見 `project/repeatable/game-automation/gf2/items/todo-livingroom-dispatch-confirm-optional-wait.md`，wait-click-Fail 逐筆記錄見 `runtime/wait-click-fails.md`「2026-09-28 ~ 2026-09-29」段落。

**根因分類（方法論3／方法論4）**：不是 timing 問題（Found 時穩定 2~3 秒完成，延長 timeout 對「真的不存在」的情況無意義）、不是 template 精準度問題（Found 時 similarity 穩定 S:0.7，同一張圖同一個 offset）。是把一個條件性/選用的 UI 元素當成必然出現來設計流程。

**關鍵限制：`agent/AGENT.md` 硬性規則8（2026-09-09 使用者定調）明文禁止把 `[pic_click][wait] Failed` 的 `method="wait"` 直接改成 `method="exist"` 迴避**——`wait` 是流程作者認定「一定會發生」的確定連續步驟才用的方法，直接改 `exist` 只是讓「找不到」不再被記成失敗，問題還在只是不報，是自欺欺人。本 Contract 的證據恰好說明「這個呼叫的『必然發生』前提本身是錯的」，但修法必須遵照規則8「補判斷邏輯讓 Failed 趨零」的真正要求，不能只是換 method 名稱。

**採用方案**：比照 `plans/gf2-livingroom-redundant-backtitle-removal/` Tier 2（`GF2.py:230`）已用過的 guard 手法，在 234 行前加一個裸 `exists()` 探測，`method="wait"` 呼叫本身完全不動、只在探測確認存在後才呼叫；否定分支補一行 `write_log` 留痕（QA 第一輪指出：Tier2 guard 誤判有 `EnterPage()` 自癒重試接住，本次新 guard 極性相反、誤判會靜默漏領且無等效安全網，需要至少留下可統計的訊號）：
```python
if exists(Pattern("1764309017387.png"), 5):
    common.pic_click(Pattern("1764309017387.png").targetOffset(357,52), sec=10, method="wait", random_click=False)
else:
    common.write_log("[LivingRoom] dispatch confirm guard: not found within 5s, skip", "detail")
```
`sec=5` 取兩次 Found 樣本觀測到的 2~3 秒渲染時間的約 2 倍安全邊際。探測為真時，`wait` 呼叫符合規則8「已確認存在才等」的前提，不會 Failed；探測為假時，直接跳過 `wait` 呼叫（不產生 Failed log、不觸發 `CapturePic`），只留一行 detail 級 log，最多花 5 秒而非 10 秒。

使用者已於前一輪（`gf2-livingroom-redundant-backtitle-removal`）明確授權本效率優化系列「QA 核准後直接執行，不需要再停下來等使用者確認」，本 Contract 延用同一授權範圍（同一組使用者裁示：F6／`MissionPVP()` 需畫面驗證的候選繼續擱置；不需要看畫面就能確定安全的部分直接處理）。

## Contract        ← 執行前寫定，之後不得修改

objective: 修正 `GF2.py:234`（`LivingRoom()` 收派遣次數獎勵區塊）誤將條件性 UI 元素當成必然出現的 `method="wait"` 呼叫，加上裸 `exists()` guard 使其只在確認存在時才等待點擊，減少每輪執行中約 60% 機率白等滿 10 秒的無謂耗時，且不違反 `agent/AGENT.md` 規則8（不得直接把 `wait` 改成 `exist` 迴避失敗）。

inherits: `project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md`（方法論3：precision-over-timing，本案已排除精準度/純時機問題；方法論4：探測用途維持裸 `exists()`，不換點擊呼叫本身的 method；方法論6：跨程式碼庫 commit 時工作區有其他人未 commit WIP，用 HEAD 快照隔離手法）、`project/repeatable/game-automation/gf2/agent/AGENT.md`（規則4 不即時連遠端測試、規則6 commit/push 先問使用者——本次沿用前一輪同系列授權，QA 核准後直接執行不需再問、規則7 驗證標準需畫面證據、規則8 **本 Contract 的核心約束**：不得將 `method="wait"` 直接改為 `method="exist"`，採 guard 包裝手法而非 method 置換）

targets:
  - project/repeatable/game-automation/gf2/**
  - plans/gf2-livingroom-dispatch-confirm-guard/**

> 註：實際修改的遊戲原始碼 `GF2.sikuli/GF2.py` 位於另一個 git repo（`<DROPBOX-ROOT>\Game`），不受本 repo I-1 hook 保護，僅文字聲明、不列入 `targets`。

outcomes:
  - id: O1
    kind: audit
    statement: 重新獨立核對 `GF2.py:229-235` 現行程式碼與 Background 描述一致，重新核對 09-28/09-29 兩天 log 的 5 筆樣本證據，重新核對 `agent/AGENT.md` 規則8 原文與 `common.py` 的 `pic_click` `exist`/`wait` 兩種 method 實作差異，並核對建議修法（guard 包裝）不違反規則8。
    scope: >
      共 6 個子項，全數逐項核對：
      (1) 重新 `Read GF2.py:219-240`，逐行核對 Background 描述的 229-234 行程式碼現況（含 230 行既有的 Tier2 guard 是否仍是 `plans/gf2-livingroom-redundant-backtitle-removal/` 修復後的樣子）是否有出入；
      (2) 重新用 `game-log-query.ps1 -Action search -Pattern 1764309017387` 或直接 `Grep` 09-28/09-29 兩天 Detail log，逐筆核對 Background 列出的 5 筆樣本（2 Found／3 Failed）時間戳、與前一步驟（233行點擊）的秒數間隔；且需核對這 5 筆是否為這兩天 `LivingRoom()` 全部執行次數——**枚舉錨點必須用主 log（非 Detail log）的 `LivingRoom_Start` 配對 `Get dispatch revenue reawrd`（該 savelog 每次執行唯一出現一次、緊鄰 234 行區塊之前）**，**不可用 `1764308797771.png`+`targetOffset(141,266)` 的出現次數當 proxy**——這組 pattern+offset 同時被 `GF2.py:189`（`EnterOperationsRoomPage()`）、`206`（`LivingRoom()` 收資源任務 `while` 重試迴圈，單次執行最多跑 4 次）、`233`（本 Contract 相關的那次）三處呼叫，直接數出現次數會嚴重高估、對不上真正的執行次數（QA 第一輪審核發現的陷阱，若用這個 proxy 會導致 `checked` 與實際總量不符，違反 `CONTRACT.md` doctrine 6）；
      (3) 重新 `Read agent/AGENT.md` 規則8原文，逐字核對 Background 對規則8的引用與解讀是否準確；重新 `Read common.py` 的 `pic_click` 定義（`exist`／`wait` 兩個 method 分支），核對兩者在「找到時」的行為是否真的相同（`_do_click`）、「找不到時」的行為差異（`FindFailed`/`CapturePic`/`log`級別）；
      (4) 核對建議的 guard 寫法（`if exists(Pattern(...), 5): common.pic_click(..., method="wait", ...)`）是否真的沒有把 `method="wait"` 改掉，且探測用的裸 `exists()` 呼叫本身是否符合方法論4「找不到是常態」的分類，不會反過來又被規則8的精神抓到（規則8約束的是「把已經在用、代表必然步驟的 wait 呼叫本身降級」，guard 是新增一層前置判斷，不是把既有 wait 降級——需要明確論證這個區分成立，不能只是宣稱）；
      (5) 核對 230 行既有 Tier2 guard（`if not exists(Pattern("1764308797771.png"), 0): BackTitle()`）跟本次新 guard 的設計差異（Tier2 guard 是「探測到就跳過某個動作」，本次是「探測到才執行某個動作」，方向相反，且 Tier2 誤判有 `EnterPage()` 自癒重試機制接住、本次新 guard 誤判為假陰性時沒有等效安全網——這個風險差異需明確記錄，不能只類比正面）是否會造成後續 231-233 行既有邏輯被本次改動意外影響（234 行是否為獨立的最後一步，改動不會波及 229-233 行既有程式碼）；
      (6) **（QA 第一輪要求新增）**重新 `Read common.py` 的 `write_log(message=None, level="normal")` 定義（約92行起），核對 `level="detail"` 分支確實只寫 `LogDetailFile`、不寫主 log，且確認 `common.write_log("...", "detail")` 這個呼叫方式（位置參數）合法可用——O2 guard 的否定分支需要用它留下可追蹤的訊號（見下方 O2）。
    verification: (1)-(6) 均需列出實際指令輸出作為依據，不得只憑印象或沿用 Background 陳述；若與 Background 記載有出入需明確指出差異。checked 需回報「6/6 子項全數核對」。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      `GF2.py:234` 改為：
      ```python
      if exists(Pattern("1764309017387.png"), 5):
          common.pic_click(Pattern("1764309017387.png").targetOffset(357,52), sec=10, method="wait", random_click=False)
      else:
          common.write_log("[LivingRoom] dispatch confirm guard: not found within 5s, skip", "detail")
      ```
      （原本無條件呼叫的一行，改成 guard 包裝的四行；`method="wait"` 呼叫本身的參數、targetOffset 不變）。**（QA 第一輪要求新增）`else` 分支的 `write_log` 是必要部分，不是可有可無的裝飾**——guard 探測到「假」時完全靜默會讓「guard 正確判斷不存在」跟「guard 誤判漏掉真正存在的獎勵」在 log 層面永遠無法區分（探測本身用裸 `exists()`，不經過 `common.pic_click`，預設不會留下任何訊號）；補這行 detail 級 log 後，未來可統計「guard 為假的次數 vs 歷史 Failed 比例（約60%）是否吻合」作為間接品質訊號，且不影響效能（`write_log` 只是檔案寫入，不觸發 `CapturePic`）、不產生 `[pic_click][wait] Failed`（不違反規則8）。不改動 229-233 行、235 行以後、`LivingRoom()` 以外的任何程式碼。

      **執行方式**：commit 前用 `Get-CimInstance Win32_Process` 核對 GF2 P1（是否正在跑）；`game-automation` repo 工作區若有其他未 commit 的 WIP，用方法論6「HEAD快照隔離」手法（`git show HEAD:<path>` 取乾淨base，Edit工具重放這次修改，`diff` 核對隔離正確性，`git hash-object`+`update-index --cacheinfo`，commit 時**不加**trailing pathspec，commit前最後一步再跑一次`git status`復查TOCTOU）確保只 commit 這次的一處修改，不夾帶其他人的WIP；若工作區乾淨則直接 `git add` 該檔案 `git commit -- <path>`。commit 訊息需連結本 Contract。push 到 origin + nas 並核對 HEAD 一致。同步更新 `project/repeatable/game-automation/gf2/STATE.md`、`items/todo-livingroom-dispatch-confirm-optional-wait.md`（記錄修復結果）、`runtime/wait-click-fails.md`（3 筆既有記錄的狀態欄從 `open` 改為 `fixed`）、`runtime/PROCESS_LOG.md`。
    verification: >
      `git diff`（game-automation repo）只含 `GF2.py` 這一個檔案，且 diff 內容恰好是 234 行改寫成 `if exists(...): pic_click(...) / else: write_log(...)` 的 guard 包裝（1 行變 4 行，縮排調整），不含任何其他行；若使用 HEAD 快照隔離手法，需核對隔離後 commit 前的 diff 恰好等於工作區既有 WIP（不多不少）；commit 已 push（若 nas push 被既有無關 blocker 擋下則如實記錄，不擴大範圍）；workflow-backup repo 的 `git diff` 只含上述四份 gf2 專案文件；四份文件逐一核對確實已更新，且 `wait-click-fails.md` 三筆記錄狀態確實已改。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: >
      下一次 GF2 真實排程跑到 `LivingRoom()` 收派遣次數獎勵區塊時，主 log／Detail log 需顯示：(a) 若 guard 探測到 `1764309017387.png` 存在，該次應正常 Found 並點擊，不出現 Failed；(b) 若 guard 探測不到，`write_log` 需留下 `[LivingRoom] dispatch confirm guard: not found within 5s, skip` 的 detail log 訊號、且不再產生 `[pic_click][wait][...] Failed: P(1764309017387.png)`；(c) 231-233 行既有邏輯（Tier2 guard／`EnterRewardPage()`／派遣次數獎勵點擊）不受本次改動影響，行為與 09-28/09-29 觀察一致；(d) `LivingRoom()` 整體仍正常跑完，無新增 `WhileForceBreak`／`RunCMD Fail`／其他非預期 `[pic_click][wait] Failed`。依賴下次真實觸發，尚未發生前本 outcome 維持 RED，誠實記錄。
    verification: >
      下次真實排程的主 log／Detail log，逐項核對上述四點；統計 guard 為真／為假的次數比例，跟 Background 記錄的歷史比例（5 次中 2 真 3 假，約 40%/60%）是否同一量級（大幅偏離需另開調查，不代表本 outcome 自動 RED，但需如實記錄偏離）；需特別核對「該次派遣次數獎勵是否有被實際領到」（若遊戲端有可查的畫面/數值訊號）以排除 guard 誤判「存在」為「不存在」導致靜默漏領的風險——若暫無法從 log 判斷遊戲端實際領取結果，需如實記錄「log 層面正常，遊戲端結果未確認」，不得升級為「已驗證」（`agent/AGENT.md` 規則7）。

completion: all outcomes GREEN

## Evidence        ← 執行中／後才填

- outcome: O1
  status: GREEN
  checked: "6/6 子項全數核對"
  enumeration: >
    (1) `Read GF2.py:219-240`；(2) `Grep "LivingRoom_Start|Get dispatch revenue reawrd"` 於 09-28 NAS 封存主 log（`<NAS-SMB>\OldData\00 Old Game Log\Record\GF2_2026-09-28_Log.txt`）與 09-29 本機主 log；(3) 已於本次 session 稍早 `Read agent/AGENT.md`（規則8全文）與 `Read common.py`（`pic_click` 219-408行，`exist`/`wait` 兩分支）；(4)(5) 邏輯論證，依(1)(3)結果推導；(6) 已於本次 session 稍早 `Read common.py:92-111`（`write_log` 定義），QA 第二輪審核時亦獨立重讀同一段落確認。
  findings:
    - id: F1
      location: "GF2.py:219-240"
      issue: "現行程式碼與 Contract Background 描述完全一致：230行既有 Tier2 guard（`gf2-livingroom-redundant-backtitle-removal` 修復後樣式）未變，229-233行未變，234行仍是待修的無條件 `method=\"wait\"` 呼叫。"
      disposition: fix（O2 處理）
    - id: F2
      location: "主 log 枚舉：09-28（3次）+ 09-29（2次）= 5次"
      issue: "`Grep \"LivingRoom_Start|Get dispatch revenue reawrd\"`：09-28 NAS 封存主log第71/77/245/253/331/342行，確認3組`LivingRoom_Start`（22:58:10/07:41:09/06:25:30）各配對一次`Get dispatch revenue reawrd`；09-29本機主log第60/68/152/160行，確認2組`LivingRoom_Start`（21:06:18/06:43:15）各配對一次`Get dispatch revenue reawrd`。合計5次，與 Background 列出的5筆樣本（2 Found/3 Failed）數量完全吻合，證實這5筆是完整集合，非篩選後的子集——QA第一輪指出的proxy陷阱（`1764308797771.png`+`targetOffset(141,266)`同時被189/206/233三處呼叫，206行在最多4次重試迴圈內）已避開，改用本次驗證的可靠錨點。"
      disposition: N/A（audit-only確認，是O1的核心枚舉證據）
    - id: F3
      location: "agent/AGENT.md 規則8、common.py pic_click exist/wait分支"
      issue: "規則8原文確認明文禁止把`method=\"wait\"`的Failed直接改`method=\"exist\"`迴避。`common.py:370-408`確認`exist`與`wait`兩分支「找到時」都呼叫同一個`_do_click(m)`，行為相同；「找不到時」`exist`只是detail級log後return，`wait`則`reg.wait()`拋`FindFailed`、非detail級log、觸發`CapturePic`。Background/O1對此差異的描述準確。"
      disposition: N/A（audit-only確認，是O2修法合規性的關鍵佐證）
    - id: F4
      location: "guard設計是否真的沒有把method=\"wait\"降級"
      issue: "確認新guard只是在234行前新增一層裸`exists()`前置判斷，234行本身的`method=\"wait\"`呼叫參數完全不變；規則8約束的是「把已在用、代表必然步驟的wait呼叫本身降級」，本次是新增判斷分支後才讓wait呼叫在語意上真正符合「已確認存在才等」的前提，兩者性質不同，論證成立。"
      disposition: N/A（audit-only確認）
    - id: F5
      location: "230行Tier2 guard vs 234行新guard的極性與安全網差異"
      issue: "確認兩者方向相反（Tier2「探測到就跳過」／新guard「探測到才執行」），且Tier2誤判有`EnterPage()`自癒重試機制接住（`gf2-livingroom-redundant-backtitle-removal`已用真實log證實），新guard若誤判（假陰性）沒有等效安全網、會靜默漏領——這正是QA第一輪Finding B指出、已透過O2的`write_log`否定分支緩解（留可追蹤訊號，非阻止誤判本身）的風險。229-233行程式碼本身不受234行改動影響（234行是該區塊最後一步）。"
      disposition: fix（O2處理，採write_log留痕而非阻止guard本身可能的誤判——後者需要更長的sec或畫面驗證，已於Background/O3誠實記錄為殘留風險）
    - id: F6
      location: "common.py:92-111 write_log(message=None, level=\"normal\")"
      issue: "確認`level=\"detail\"`分支只寫`LogDetailFile`、不寫主log；`common.write_log(\"...\", \"detail\")`位置參數呼叫合法，且是`common.py`既有慣例寫法（如331行`write_log(\"[pic_click] Click ignoe random cause offset\", \"detail\")`），非本Contract發明的新用法，風險更低。"
      disposition: N/A（audit-only確認，是O2 else分支設計的技術可行性佐證）
  与 Background 差異: 無——Background 內容（含 QA 兩輪要求補強的部分）與獨立核對結果完全一致，未發現新差異。
- outcome: O2
  status: GREEN
  evidence: >
    **P1 初次阻塞、後續解除**：2026-09-30 09:42 執行前 P1 check 確認 GF2 正在執行中（PID 13816 樹，`-r ..\GF2.sikuli`，05:00:59 啟動），O2 暫緩，另記 F11（`items/todo-f11-0930-4hr-silent-hang.md`，異常卡住近4.7小時，不屬本 Contract 範圍，方法論5）。09-30 09:55:57 該 process 自行結束，10:0x 重新 `Get-CimInstance` 確認僅剩無關的閒置 PID 6052（無 `-r`），P1 通過。

    **依方法論6 HEAD快照隔離手法執行**：`git status`（game-automation repo）確認 `GF2.py` 有既有未 commit 的 `SpecialEndDate1`/`SpecialEnter2`/`SpecialRepeatPage`/`SpecialRepeatEnter` WIP（非本 session 改動）。`git show HEAD:GF2.py` 取乾淨 base 存 scratchpad；用 Edit 工具在隔離副本套用 234 行改寫（`if exists(Pattern("1764309017387.png"), 5): common.pic_click(...) else: common.write_log(...)`）；`diff` 核對隔離版本 vs 原始 HEAD **恰好**只有這一處變更（4 insertions/1 deletion），符合 O1 F1 的 audit 範圍，未夾帶其他改動。`git hash-object -w` → `git update-index --cacheinfo` → 提交前重新 `git status` 復查（TOCTOU防護）確認沒有新 WIP 插入 → `git commit`（不加 trailing pathspec）。commit `8d5378553a3e2fdbb604ffaca5f50d544c066224`。

    **驗證隔離正確性**：commit 後 `git diff`（工作區 vs 新 HEAD）核對只剩 `SpecialEndDate1` 等既有 WIP，234 行改動沒有殘留在 working-tree-vs-HEAD 的 diff 裡（已正確進 commit）。

    **工作區同步**：用 Edit 工具對實際工作區檔案套用同一組修改，`git diff` 再次核對此刻工作區跟新 HEAD 的差異只剩不相關 WIP。

    **Push**：`git push origin main` + `git push nas main` 均成功（`2544641..8d53785`）。`git rev-parse HEAD`/`origin/main`/`nas/main` 三者核對一致，均為 `8d5378553a3e2fdbb604ffaca5f50d544c066224`。

    **project docs**：`STATE.md`（現況快照＋已完成/待辦索引表移動）、`items/todo-livingroom-dispatch-confirm-optional-wait.md`（記錄修復結果）、`runtime/wait-click-fails.md`（3 筆既有記錄 `open`→`fixed`）、`runtime/PROCESS_LOG.md`（session 23 完整記錄）均已更新，workflow-backup repo 對應 commit 見下方。
  checked: "N/A（fix outcome，非audit）"
  findings: []
- outcome: O3
  status: RED
  evidence: >
    **仍誠實記錄 RED，已累積 2 筆正面真實樣本**（2026-09-30、2026-10-01 補查）：commit `8d53785` 部署於 09-30 10:47。

    樣本1（09-30 12:05:48 啟動）：主 log 12:13:23 `Get dispatch revenue reawrd` → 12:14:55 `Operations room end`，整段正常跑完；Detail log 12:13:30 出現 guard 留痕，距前一步 7 秒。

    樣本2（10-01 10:29:32 啟動）：主 log 10:40:57 `Room end` → 10:42:54 `Get dispatch revenue reawrd` → 10:44:30 `Operations room end` → 10:45:56 `Break room end`，整段正常跑完；Detail log 10:43:02 出現 guard 留痕，距前一步 8 秒。

    兩筆樣本皆證實 (b)（guard 探測為假時正確留痕、不再產生 Failed）與 (c)（231-233 行既有邏輯不受影響）與 (d)（整體正常跑完，無新增異常，10-01 當輪主/Detail log 零筆 `[pic_click][wait] Failed`）成立。

    **2026-10-06 使用者回報（遊戲端實際結果，覆蓋下面的 log 判讀）**：使用者說「# 收派遣次數獎勵」「在遊戲裡面用結果看是失敗的，連續兩天都失敗沒有收取」。O3 verification 本來就要求「不得只靠 log 正常就升級為已驗證（規則 7）」，這個回報正是遊戲端證據：guard 這一段**目前不能視為 GREEN，且 12/12 guard=false 很可能包含漏領**（QA 第 1 輪 Finding B 的假陰性風險實際發生的徵兆；但沒有任何一張當下畫面，也可能是更前一步 `GF2.py:233` 沒有進到該頁）。O3 維持 RED，後續做法（A 加 `CapturePic` 存證／B 回退 guard／C 請使用者提供該頁畫面）待使用者裁示，見 `items/todo-livingroom-dispatch-confirm-optional-wait.md` 2026-10-06 追加。

    **2026-10-06 補查（累計 12 筆）**：再加 10-04 21:32:09、10-05 07:34:00（週一早上）、10-05 21:23:49、10-06 06:28:33 四筆（皆 guard=false，12 輪皆正常結束、皆無 `1764309017387.png` Failed）。累計 12/12 guard=false、0 次 guard=true，O3 維持 RED。10-05（週一）早上的對照點結果是 guard=false（但該筆樣本的 13 秒前截圖有 Windows「遠端桌面連線」錯誤對話框蓋住畫面中央，畫面是否乾淨沒有證據）。**現有證據分不出「確認鍵這陣子沒再出現」還是「guard 漏判」**（Contract QA 第 1 輪 Finding B 指出的風險），詳見 `items/todo-livingroom-dispatch-confirm-optional-wait.md` 2026-10-06 追加；可行的留證做法（else 分支加 `CapturePic`）只是規劃，尚未動手，需使用者裁示。

    **2026-10-04 補查（累計 8 筆）**：再加 10-02 21:16:08、10-03 07:34:21、10-04 06:46:19 三筆（皆 guard=false，8 輪皆正常結束、皆無 `1764309017387.png` Failed）。累計 8/8 guard=false、0 次 guard=true，O3 維持 RED。下一個可對照的週一是 2026-10-05（修復前 2 筆 Found 都在週一早上，純日曆事實）。逐筆見 `items/todo-livingroom-dispatch-confirm-optional-wait.md`。

    **2026-10-02 補查（累計 5 筆）**：另有 10-01 21:14:40、10-02 06:07:58、10-02 07:05:00 三筆 Detail log 留痕（皆 guard=false，距 `Get dispatch revenue reawrd` 6~8 秒），5 輪 `LivingRoom()` 皆正常結束，5 輪皆無 `[pic_click][wait][...] Failed: P(1764309017387.png)`。累計 5/5 guard=false、0 次 guard=true。逐筆表格與日曆事實見 `items/todo-livingroom-dispatch-confirm-optional-wait.md`「修復後真實排程驗證記錄」。同期的 `GF2.py:226` Fail 與 10-02 收資源任務 force break 是不同機制，不計入本 outcome。

    維持 RED 的原因：(a)（guard 探測為真、實際點擊成功）這個分支累計 2 次真實排程仍未被觸發過（2/2 皆 guard=false），樣本數仍太少、也還不足以判斷是否吻合 Background 記錄的歷史比例（5次中2真3假，約40%/60%——目前2/2假，比例上限尚未矛盾但也還沒有正面比對基礎），更還沒有遊戲端「派遣次數獎勵是否被實際領到」的驗證（規則7，log 正常不等於已驗證）。需要更多真實排程樣本（含至少一次 guard=true）才能轉 GREEN。詳見 `runtime/wait-click-fails.md`「2026-09-30」「2026-10-01」兩段落。
