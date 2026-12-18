# gf2-market-freeitem-flow-check-fix（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/gf2-market-freeitem-flow-check-fix`，2026-12-19 轉入；狀態判定：完成（plan 內 outcome 皆 GREEN 或原資料夾帶 (done)）。
- 個資已換成佔位符。

---

# gf2-market-freeitem-flow-check-fix

## Background（僅供閱讀脈絡，非 Contract 義務段落，不受 doctrine #7 凍結）

2026-09-18 依使用者要求，把 `GF2.py` `MarketEnterFree(Item)`（服務 `Market()` 的 Week free／Daily free 兩種免費項目領取）比照 `PokeCard.py` `PersonalEnterSelfPVP(acc)` 的 PAGE-based FLOW/STATE 設計（`common.run_flow()`+`common.detect_stage()`）改寫，範圍經使用者確認排除 `MarketEnter()` 內部導航（含兩張無法判斷差異的「品質甄選」樣板圖）。改寫後的 2-step FLOW：

```python
FLOW = [
    {"name": "Enter_ItemTab", "check": lambda: bool(exists(Item, 0)), "action": lambda: common.pic_click(Item, sec=14, method="wait", delay=3)},
    {"name": "ClaimFree", "check": lambda: False, "action": lambda: common.pic_click(...) and ... },
]
if common.run_flow(FLOW, lambda: MarketEnter()):
    common.savelog(1,'Market','Complete market daily buy')
else:
    common.savelog(1,'Market','No free items found.')
```

2026-09-19 06:03 起的第一輪真實排程（`Market()` 於 06:42:59~06:45:13 執行），是這次重構部署後的第一次真實驗證，使用者回報「今天的 daily buy free 看起來失敗了」。查證 `0AutoLog\Detail\GF2_2026-09-19_Log.txt`（**不是** `GF2_GF2_2026-09-19_Log.txt`，那份當天是空檔）逐行重建 `detect_stage`/`run_flow` 執行序列，並用 `Read` 工具直接開啟 `method="find"` 帶來的兩張失敗截圖（`Detail/064311_P(1753839451945.png`、`Detail/064512_P(1753839451945.png`），確認兩條呼叫路徑（Week free 用 `Item="1783304109419.png"`／Daily free 用 `Item="1753839431793.png"`）都因為 `Enter_ItemTab` 的 `check` 誤判「已完成」而跳過該做的點擊，最終都以「找不到免費項目」收場：

- **Week free**：`check: exists(Item,0)` 在 `run_flow` 呼叫 `recover()`（`MarketEnter()`）**之前**就判定 True，`MarketEnter()` 完全沒被呼叫。截圖證實當下畫面是 `PeakWeekly()` 的「極限峰值」畫面，與 Market 完全無關——2 字裁圖（臻品）在無關畫面上發生視覺誤判。
- **Daily free**：`recover()` 有正常執行（108 秒，navigate 時間合理），但截圖證實 Market 的分頁列（新手禮包／臻品禮包／重逢禮遇／週期禮包／常駐禮包）**全部分頁按鈕標籤同時常駐顯示，不因選中哪個分頁而消失**，當下實際停在「新手禮包」分頁，`check` 卻誤判「週期禮包」分頁已到達，跳過了點擊。

根因收斂為一句話：`check: exists(Item, 0)` 的設計前提（check 圖只在真的抵達該 PAGE 才會出現）在 GF2 Market 這種「分頁列按鈕全部常駐顯示」的 UI 型態下不成立，跟 PokeCard `PersonalEnterSelfPVP()` 的 PAGE 型態（內容真的切換才出現對應標記）本質不同，不能照搬同一套 check 設計。`ClaimFree` step 在設計當下已經用 `check: lambda: False` 迴避了同一類「沒有可靠正向標記」的情境（PokeCard 對 `ProcessFriendRequests` 負向 check 陷阱的既有教訓也指向同一個解法方向：沒有安全的正向 check 時，寫死 `False` 讓 action 每次都真的執行，不要用會誤判的圖硬湊一個 check）。

完整原始調查記錄（含逐行 Detail log、兩張截圖出處、使用者與 PokeCard session 的問答往來）已存於 `project/repeatable/game-automation/gf2/items/todo-market-weekfree-not-found-mon-thu.md`「09-19 O3 驗證」節與 `runtime/PROCESS_LOG.md` session 14/15，本 Contract 不重複貼原文，只在 O1 逐項核對後濃縮列出。

## Contract        ← 執行前寫定，之後不得修改

objective: 修復 `GF2.py` `MarketEnterFree()` 的 `Enter_ItemTab` step `check` 設計缺陷（2026-09-18 部署、2026-09-19 O3 真實驗證確認回歸，兩條呼叫路徑當天皆未能正確領取免費項目）——把 `Enter_ItemTab` 的 `check` 比照 `ClaimFree` 改成 `lambda: False`（沒有安全可用的正向到達標記時，讓 action 每次都真的執行，不用會誤判的圖硬湊一個 check），保留 FLOW/`run_flow` 骨架不變。**本 Contract 明確不做**：不重寫 `MarketEnter()` 內部導航（沿用 2026-09-18 已確認的排除範圍）；不嘗試即時連遠端截圖抓「分頁內容區域專屬」的新標記圖（那是使用者列出的替代方案之一，需要即時連線違反 `agent/AGENT.md` 規則4，留待之後有機會抓到真實截圖時另開 Contract 評估是否升級）；不修復 `BackTitle()`／`GetRewardClick()` 缺少 `return` 這兩個既有缺陷本身（09-18 執行時已發現並記錄，跨函式影響面較大，不在本次範圍）。

inherits: `project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md`（Pattern 1 負向/不可靠 check 陷阱教訓、方法論4 失敗自動截圖）、`project/repeatable/game-automation/gf2/agent/AGENT.md`（規則4 不即時連遠端測試、規則6 commit/push 先問使用者、規則7 驗證標準需畫面證據、規則8 wait-Failed 是真問題）

targets:
  - project/repeatable/game-automation/gf2/**
  - plans/gf2-market-freeitem-flow-check-fix/**

> 註：實際修改的遊戲原始碼 `GF2.sikuli/GF2.py` 位於另一個 git repo（`<DROPBOX-ROOT>\Game`），不受本 repo I-1 hook 保護，僅文字聲明、不列入 `targets`（比照 `pokecard-capturepic-battle-not-found-overwrite` 先例）。

outcomes:
  - id: O1
    kind: audit
    statement: 窮舉核對 2026-09-19 06:03 這輪真實排程裡，`MarketEnterFree()` 兩條呼叫路徑（Week free／Daily free）各自的 `detect_stage`/`run_flow` 執行序列與對應失敗截圖，確認 `Enter_ItemTab` check 失效的具體機制，且需獨立重新核對（不得沿用 Background 已列內容）。
    scope: >
      共 4 個子項，全數逐項核對：
      (1) 用 `grep` 對 `0AutoLog\Detail\GF2_2026-09-19_Log.txt` 重新獨立抓出 `Market`/`Enter_ItemTab`/`ClaimFree`/`1783304109419`/`1753839431793`/`1753839451945` 相關行，依時間戳記重建 Week free（06:42:59~06:43:12）與 Daily free（06:43:12~06:45:13）兩段各自完整的 `check`/`detect`/`run`/`fail` 序列；
      (2) 用 `Read` 工具重新開啟兩張截圖（`Detail/064311_P(1753839451945.png`、`Detail/064512_P(1753839451945.png`），獨立描述畫面內容，核對是否分別對應「未導航／已導航但分頁不對」兩種不同失效機制；
      (3) 核對 `GF2.py:294-316`（`MarketEnterFree` 現行版本）與 Market 分頁列的 UI 假設（分頁按鈕是否為常駐顯示，不因選中哪個分頁而消失）——不能只憑截圖印象判斷，需明確指出截圖中「新手禮包／臻品禮包／重逢禮遇／週期禮包／常駐禮包」是否同時可見；
      (4) 核對 `ClaimFree` step 既有的 `check: lambda: False` 設計是否已被本次事故牽連（是否也需要修改），或維持原判斷不受影響。
    verification: (1)(2)(3)(4) 均需列出實際指令輸出/畫面描述作為依據，不得只憑印象或沿用 Background 陳述；若與 Background 記載有出入需明確指出差異。checked 需回報「4/4 子項全數核對」。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      **前置狀況（執行前已查證，寫入本次修訂）**：game-automation repo 工作區 `GF2.py` 目前對 HEAD 的 diff 同時混雜三種不同來源的變更：(a) 本 session 2026-09-18 完成、尚未 commit 的 `MarketEnterFree()` FLOW 重構；(b) 本次要修的 `Enter_ItemTab` check 一行；(c) **非本 session** 造成的 `SpecialEndDate1`／`SpecialEnter2`／`SpecialRepeatPage`／`SpecialRepeatEnter` 變更（`SpecialEndDate1` 從 `2026-09-17` 改到 `2026-10-07`，疑似使用者或另一 session 直接改的限時活動續期，與本 Contract 無關）。`GF2.html` 也是 dirty 狀態（SikuliX IDE 產物，非本 session 改動）。

      **執行方式**：用 git-isolation 手法（比照 `pokecard-capturepic-battle-not-found-overwrite` 先例，`git hash-object`+`update-index --cacheinfo`，不用 `git add`）分兩個獨立 commit 落地，且都不得夾帶 (c) 與 `GF2.html`：
      1. **Commit A**：只含 (a)——2026-09-18 的 `MarketEnterFree()` FLOW 重構（`Enter_ItemTab` 的 check 維持當時原樣 `lambda: bool(exists(Item, 0))`，即本次修復前的版本），commit 訊息說明這是 09-18 完成、之前忘記送出的改動。
      2. **Commit B**：在 Commit A 之上，只含 (b)——`Enter_ItemTab` 的 `"check"` 從 `lambda: bool(exists(Item, 0))` 改為 `lambda: False`，不改動 `action`、不改動 `ClaimFree` step、不改動 `run_flow`/`MarketEnter()` 呼叫方式，commit 訊息連結本 Contract 說明修復的事故背景。
      3. (c) 與 `GF2.html` 維持 dirty、不觸碰、不 commit——不是本次任務範圍，也不是本 session 造成的變更。

      commit 前用 `Get-CimInstance Win32_Process` 重新核對 GF2 P1（是否正在跑）。兩個 commit 都 push 到 origin + nas（若有）並核對 HEAD 一致。同步更新 `project/repeatable/game-automation/gf2/STATE.md`（現況快照＋已完成/待辦索引表）、`items/todo-market-weekfree-not-found-mon-thu.md`（追加本次修復記錄，不得刪除既有內容）、`runtime/PROCESS_LOG.md`（新增本次 session 記錄）。
    verification: >
      Commit A 的 `git show --stat` 只含 `GF2.py`，且其 diff 內容等於本 Contract Background 描述的 09-18 FLOW 重構（不含 check=False 這一行）；Commit B 的 `git diff Commit_A..Commit_B` 只含 `Enter_ItemTab` 的 `check` 這一行變更；兩個 commit 合計後的 `git diff <上一個真正 HEAD>..Commit_B -- GF2.py` 不得包含 `SpecialEndDate1`／`SpecialEnter2`／`SpecialRepeatPage`／`SpecialRepeatEnter` 字樣；`git status` 核對 (c) 與 `GF2.html` 執行後仍是 dirty（證明沒有被誤 commit）；commit 已 push（若有 nas remote 一併核對三方 HEAD 一致，若 nas push 被既有無關 blocker 擋下則如實記錄、不擴大範圍處理）；workflow-backup repo 的 `git diff` 只含上述三份 gf2 專案文件；`STATE.md`/`items/todo-market-weekfree-not-found-mon-thu.md`/`runtime/PROCESS_LOG.md` 三份文件逐一核對確實已更新。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: >
      下一次 GF2 真實排程跑到 `Market()` 時，Week free／Daily free 兩條路徑的 log／Detail log 需顯示 `Enter_ItemTab` 的 action（點擊 Item）每次都真的執行（不再出現「還沒點擊就 detect 到已完成」的假陽性序列），且 `ClaimFree` 的判定結果（找到/找不到免費項目）要能反映真實畫面狀態，不再因為分頁點錯而誤判。依賴下次真實觸發，尚未發生前本 outcome 維持 RED，誠實記錄，不得用本次 Contract 已經看過的 09-19 截圖代替。
    verification: 下次真實排程的主 log／Detail log／（若再次找不到免費項目）對應截圖，逐項核對上述行為。

completion: all outcomes GREEN

## Evidence        ← 執行中／後才填

- outcome: O1
  status: GREEN
  checked: "4/4 子項全數核對"
  enumeration: >
    (1) `grep -n` 對 `0AutoLog\Detail\GF2_2026-09-19_Log.txt` 抓 `Market`/`Enter_ItemTab`/`ClaimFree`/`1783304109419`/`1753839431793`/`1753839451945`，依時間戳記手動重排（Detail log 新entry prepend在最上方，時間升冪＝行號降冪）；
    (2) `Read` 工具開啟 `Detail/064311_P(1753839451945.png`、`Detail/064512_P(1753839451945.png` 兩張截圖；
    (3) 對照 `GF2.py:294-316` 現行版本 + 兩張截圖畫面內容；
    (4) 讀 `GF2.py` `ClaimFree` step 定義（`check: lambda: False`）確認其設計不受本次事故影響。
  findings:
    - id: F1
      location: "Week free 呼叫路徑（06:42:59~06:43:12）"
      issue: >
        `check ClaimFree`（06:42:59）→`check Enter_ItemTab`（06:42:59）**立即判定 True**（`detect Enter_ItemTab`/`current stage = Enter_ItemTab`，06:43:00）——`recover()`（`MarketEnter()`）從未被呼叫。`run ClaimFree`（06:43:00）→`[pic_click][find] Not Found: P(1753839451945.png) S: 0.9`（06:43:11）→`ClaimFree fail`（06:43:12）→`Market_No free items found.`。截圖 `064311_P(...)` 畫面是「極限峰值」（`PeakWeekly()` 畫面），與 Market 無關——`Item="1783304109419.png"`（臻品，2字裁圖）在完全無關的畫面上視覺誤判為 True。
      disposition: fix（O2 處理）
    - id: F2
      location: "Daily free 呼叫路徑（06:43:12~06:45:13）"
      issue: >
        `check ClaimFree`（06:43:12）→`check Enter_ItemTab`（06:43:12）判定 **False**（`idx=-1`）→`recover()` 執行（06:43:13~06:45:01，約108秒，navigate 時間合理）→重新 `check Enter_ItemTab`（06:45:01）這次判定 **True**（`detect Enter_ItemTab`）→`run ClaimFree`（06:45:01）→`Not Found`（06:45:12）→`ClaimFree fail`（06:45:13）。截圖 `064512_P(...)` 畫面確實是 Market「品質甄選」，分頁列「新手禮包／臻品禮包／重逢禮遇／週期禮包／常駐禮包」**五個分頁按鈕同時可見**，目前選中「新手禮包」，不是「週期禮包」——`Enter_ItemTab` 的 action（點週期分頁）被誤判已完成而跳過。
      disposition: fix（O2 處理）
    - id: F3
      location: "`ClaimFree` step 既有設計"
      issue: "`check: lambda: False` 本身沒有依賴任何畫面標記，不受本次事故的「check 誤判」機制牽連，F1/F2 兩者的 `ClaimFree fail` 都是它自己內部的 `pic_click(method=\"find\")` 正確判定找不到免費標籤（因為畫面根本不對），不是 `ClaimFree` 的 check 設計有問題。"
      disposition: accept（維持原樣，不修改）
  与 Background 差異: 無——與 Background 描述完全一致，逐項獨立核對後未發現新差異。
- outcome: O2
  status: GREEN
  evidence: >
    **前置查證**：`git diff HEAD -- GF2.py`（執行前）確認工作區混雜 (a)09-18 FLOW 重構未commit／(b)本次 check 修復未寫入／(c) `SpecialEndDate1`(09-17→10-07)/`SpecialEnter2`/`SpecialRepeatPage`/`SpecialRepeatEnter`（非本session）。`GF2.html` 亦 dirty（IDE 產物）。

    **P1 檢查**：`Get-CimInstance Win32_Process -Filter "Name='java.exe' or Name='javaw.exe'"` 只有一個無 `-r` 的空白 IDE（`javaw.exe -jar sikulix.jar`），GF2 未執行。

    **Commit A**（`423913c018ca74d1c0cd4df9b720c5c56426194c`）：`git show HEAD:GF2.py`（此時 HEAD 為 `7af41ac` 之後的最新祖先，即修復前真正的 repo HEAD）取乾淨 base 存 scratchpad，疊加 09-18 FLOW 重構（check 仍 `exists(Item,0)`），`diff -u` 核對只差 `MarketEnterFree()` 這個區塊（13行刪、25行增，跟 09-18 完成時展示給使用者的 diff 逐字一致）。`git hash-object -w`→`git update-index --cacheinfo 100644 <blob> <path>`→`git commit`。`git show --stat` 核對只有 `GF2.py` 一個檔案、19 insertions/6 deletions。

    **Commit B**（`efe3be4e903a3eb5a49a283dfdc0d5b1172094c4`）：在 Commit A 的乾淨副本上疊加 `Enter_ItemTab` 的 `check` 從 `exists(Item,0)` 改 `False`（+1行指標註解，符合 `sikulix-maintain-method` 方法論1 的一行格式規範）。同樣手法 `hash-object`+`update-index --cacheinfo`+`commit`。`git diff Commit_A..Commit_B` 核對只差這 2 行（1行 check + 1行註解）。

    **組合驗證**：`git diff <Commit_A的parent>..efe3be4 -- GF2.py | grep -c Special` = 0（確認兩個 commit 合計不含任何 `Special*` 內容）。`git status --short` 核對 `SpecialEndDate1` 等變更與 `GF2.html` 執行後依然顯示為 dirty（未被誤 commit）。

    **Push**：`git push origin main` + `git push nas main` 均成功（`26cccc6..efe3be4`）。`git rev-parse HEAD` / `origin/main` / `nas/main` 三者核對一致，均為 `efe3be4e903a3eb5a49a283dfdc0d5b1172094c4`。

    **工作區同步**：用 Edit 工具對實際工作區檔案（`D:\...\GF2.sikuli\GF2.py`）套用同一行 `check=False` 修復（先前只在 scratchpad 副本上做，需要同步到真正會被 folder mode 讀取的檔案）。`git diff -- GF2.py`（工作區 vs 新HEAD）核對此刻差異只剩 `SpecialEndDate1` 等（c）那組不相關變更，FLOW 重構與 check 修復都已正確反映在磁碟檔案裡。

    **project docs**：`items/todo-market-weekfree-not-found-mon-thu.md` 已追加「修復記錄」節（含 commit hash、Contract 連結、O1/O2/O3 狀態）；`STATE.md` 現況快照與待辦索引均已更新反映修復完成/O3待驗證狀態；`runtime/PROCESS_LOG.md` 已新增本次 session 記錄。三份文件逐一核對存在且內容符合要求。
  checked: "N/A（fix outcome，非audit）"
  findings: []
- outcome: O3
  status: GREEN
  evidence: >
    2026-09-27 補充驗證：查證 09-20~09-27 一週份真實排程 log（NAS 封存 09-20~09-25 + 本機 09-26~09-27），每一次 `MarketEnterFree()` 呼叫皆固定出現一次 `unknown stage`（兩個 check 皆 `False`，`detect_stage` 必為 -1），完全沒有再出現 09-19 那種「還沒導航就 detect 到已完成」的假陽性序列，回歸確認不再發生。抽查 3 個完整樣本（09-26 01:21/07:11、09-27 12:12）行為正確；`ClaimFree` 的 `method="find"` 也在 09-26/09-27 的失敗案例上正確留下截圖（`Detail/012417_P(...)`／`Detail/121429_P(...)`），畫面確認 `Enter_ItemTab` 的 action 有確實導航到正確分頁。完整分析見 `project/repeatable/game-automation/gf2/items/done-market-weekfree-flow-check-regression-fix.md`「2026-09-27：O3 真實排程驗證 GREEN」節。O3 GREEN，本 Contract 三個 outcome 全數完成，`completion: all outcomes GREEN` 達成。

## 完成狀態（2026-09-19）

`/project-run` 步驟1（Contract 起草＋QA 審核，兩輪：CHANGES REQUIRED→APPROVED）、步驟2（執行）、步驟4（執行後審核）均已完成。**執行後審核 APPROVED**——QA subagent（`ae1b0fb3dab7a06ac`）獨立重新核對 game-automation repo 兩個 commit 的內容與 diff 範圍、workflow-backup repo 的 Contract/Evidence commit 順序（核對 I-1 規則1、規則5：Contract 區塊在兩個 commit 間逐位元組相同，未被事後修改）、O1 的 log 序列重建（獨立重新從 Detail log 原始檔案推導，非採信 Evidence 文字）、兩張截圖內容、O3 現況，全數獨立驗證通過，無新增 finding。唯一附帶觀察（非 blocking）：`ef5fe17` 順便把先前遺漏的 session 13-15 補進 `PROCESS_LOG.md`，超出 O2 字面「新增本次 session 記錄」的範圍，但內容經核對準確、無夾帶其他 session 內容，QA 判定不需重做。

O1 GREEN／O2 GREEN／O3 RED（誠實記錄，待下次真實排程）。依 CONTRACT.md 三條完成規則，本 Contract 的 O1／O2 已逐條列出 outcome→verification→evidence 且經獨立審核通過；O3 依其自身性質（依賴未來真實事件）維持 RED 是預期狀態，不影響本次 `/project-run` 執行本身的完成判定——`/project-run` 的完成判定繫於步驟4 執行後審核核准，此條件已達成。
