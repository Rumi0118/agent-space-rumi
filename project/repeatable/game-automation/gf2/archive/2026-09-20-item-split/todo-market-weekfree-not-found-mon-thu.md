# Market「Week free」每周免費項目 09-14~09-17 連續 7 次「No free items found.」，09-18 才成功

**狀態**：待辦（open——09-19 已用 `/project-run` Contract 流程修復回歸並部署，commit `efe3be4`，O3 真實排程驗證仍待下一輪；原始 09-14~09-17 那個「週一該成功卻沒成功」的遊戲端邏輯謎團本身也仍未解，見上方「待使用者決定」）
**發現日期**：2026-09-18

## 使用者原話

> 檢查一下這幾天跑的LOG
> 有一個 week free buy 今天禮拜五了都還沒有成功
> 應該禮拜一就可以成功的

## 內容

`GF2.py:357-360` `Market()` 函式：
```python
common.savelog(1,'Market','Week free') # 每周獎勵
#    MarketEnterFree("1754298782335.png")
MarketEnterFree("1783304109419.png")
```
`MarketEnterFree(Item)`（`GF2.py:293-300`）先用 `method="wait"` 點擊 `Item`（週免費項目所在的市場分頁/入口），再用 `exists()` 檢查是否有可領取的免費項目（`1753839451945.png`），有就點擊領取並記 `Market_Complete market daily buy`，沒有就記 `Market_No free items found.`——兩種結果的 savelog 訊息在「Week free」跟「Daily free」兩段共用（同一句字面訊息），只能靠緊接在哪個 tag 後面判斷是哪一段的結果。

**查證範圍**：2026-09-14（一）~2026-09-18（五，今天），共 8 輪 GF2 run（NAS 封存 09-14~09-16 + 本機 09-17~09-18），每輪 `GF2_Start`/`GF2_End` 皆正常成對，逐輪核對 Market 區塊：

| 日期 | 星期 | 該日輪數 | Week free 結果 |
|---|---|---|---|
| 09-14 | 一 | 2 | 06:57:01 No free items found. ／ 23:40:43 No free items found. |
| 09-15 | 二 | 2 | 06:58:24 No free items found. ／ 22:03:39 No free items found. |
| 09-16 | 三 | 1 | 07:05:43 No free items found. |
| 09-17 | 四 | 2 | 06:51:29 No free items found. ／ 23:52:03 No free items found. |
| 09-18 | 五（今天） | 1（目前為止） | **06:43:04 Complete market daily buy（成功）** |

**連續 7 次「No free items found.」（09-14 二輪 + 09-15 二輪 + 09-16 一輪 + 09-17 二輪），今天 09-18 06:43 第 8 次才第一次成功**。

**已排除的可能性**：
- 不是 `pic_click` 硬失敗——`1783304109419.png`（Item 本身，市場分頁入口）這 5 天內完全沒有出現 `[pic_click][wait] Failed`，代表分頁點得進去，是進去之後的 `exists()` 免費項目檢查連續 7 次判定「沒有」
- 不是整輪腳本卡死或漏跑——8 輪 `GF2_Start`/`GF2_End` 全部正常成對，Market 區塊每輪都有執行到

**未能確認的部分**（依 `agent/AGENT.md` §硬性規則7，log 文字不能當畫面證據）：
- `MarketEnterFree()` 的「No free items found.」分支沒有呼叫 `common.CapturePic()` 存證（不像 `BossWeekly()` 失敗時會存截圖），這 7 次都沒有對應的畫面截圖可回頭比對，無法從既有證據判斷當下畫面到底是「真的沒有免費項目可領」還是「有項目但樣板圖 `1783304109419.png` 比對不到」
- 不確定「每周免費」在遊戲端的實際重置/開放時間是不是使用者認知的「週一」；也不確定今天成功領到的，是不是本週應得的同一份獎勵（有沒有因為 09-14~09-17 沒領到而永久錯過，或只是延後幾天才出現可領取窗口）

## 待使用者決定

- 這個「Week free」項目在遊戲裡實際的重置/開放邏輯是什麼？是否真的應該週一起就能持續領到，還是有其他前置條件（例如要先完成某個每周任務才會解鎖免費項目）？
- 09-18 今天已經成功領到，09-14~09-17 這幾天有沒有實際損失（獎勵是否已經補領到，還是那幾天的份已經錯過）？

## 重構為 PAGE-based FLOW/STATE 設計（2026-09-18，使用者裁示的正式方向，尚未部署驗證）

使用者澄清「把步驟改成用 STATE」是指比照 `PokeCard.py` `PersonalEnterSelfPVP(acc)` 的 PAGE-based FLOW/STATE 設計（`common.run_flow()`+`common.detect_stage()`，每個 step 一個 `{name, check, action}`），不是前一版只加自動截圖的小改動（前一版已被這次取代，不再單獨存在）。

**先問過 PokeCard 那個 session 的實戰經驗**（cross-session 訊息，2026-09-18）再動手，三個重點：
1. **check 圖怎麼選**：借用 action 自己已經在用的「到達確認」判準，不要另選語意相近的圖
2. **負向/不存在當 check 是已知的坑**（`pokecard-daily-chain-state-refactor` Contract 踩過）：「找不到某個東西」不能直接當「已完成」，因為在完全不相干的畫面也會是 true——沒有正向完成標記時，check 直接寫死 `False`，完成判斷邏輯下放到 action 內部自己處理
3. `detect_stage()`/`run_flow()` 的既有修復（check-fallback、idx==-1 restart-from-0）已經是 `common.py` 現行版本內容，直接呼叫既有函式不用重新處理

**核對後發現兩個既有的「函式沒有 return」缺陷**（都是這次動手前逐行讀原始碼查出來的，不是猜的）：
- GF2 `BackTitle()`（`GF2.py:141-169`）整個 `while(1>0)` 迴圈**沒有任何 `return`**，恆回傳 `None`——如果要比照 PokeCard `friend_click()` 的 `backtitle_ok` guard 模式，需要先補 `BackTitle()` 的 True/False 回傳，但單純當 `run_flow()` 的 `recover` 參數不需要（`run_flow()` 不檢查 `recover()` 的回傳值），這次沒有用到 guard 模式，不受影響
- GF2 `GetRewardClick()`（`GF2.py:105-109`）同樣沒有 `return`，恆回傳 `None`——若照抄 PokeCard 用 `and` 串接寫進 action lambda 會讓整個 action 恆回傳 falsy，`run_flow()` 永遠判定失敗。已用 `and (GetRewardClick() or True)` 迴避（強制視為成功但仍執行副作用），沒有回頭改 `GetRewardClick()` 本身（跨函式影響面較大，這次不在範圍內）

**先看過實際樣板圖再設計**（不是憑檔名猜），確認的畫面文字：`1783304109419.png`=臻品（Item，Week free 用）／`1753839431793.png`=週期（Item，Daily free 用）／`1753839451945.png`=免費／`1753839474180.png`=購買——都是分頁/按鈕標籤，符合「點擊後仍持續顯示在畫面上」的假設，用來當 check 合理。`MarketEnter()` 內部導航（`1753839324111.png`／`1753839349276.png` 兩張幾乎相同的「品質甄選」樣板圖，無法從裁切內容判斷差異）**維持原樣未動**——這段沒有被這次失敗牽連，且缺乏足夠把握重寫，使用者已確認這次範圍不含它。

**改動**（`GF2.py:294-316`，`MarketEnterFree(Item)`）：
```python
def MarketEnterFree(Item):
    FLOW = [
        {
            "name": "Enter_ItemTab",
            "check": lambda: bool(exists(Item, 0)),
            "action": lambda: common.pic_click(Item, sec=14, method="wait", delay=3),
        },
        {
            "name": "ClaimFree",
            "check": lambda: False,
            "action": lambda:
                common.pic_click(Pattern("1753839451945.png").similar(0.90), sec=10, method="find")
                and common.pic_click(Pattern("1753839451945.png").similar(0.90), sec=10, method="wait", delay=3)
                and common.pic_click("1753839474180.png", sec=10, method="wait", delay=3)
                and (GetRewardClick() or True),
        },
    ]
    if common.run_flow(FLOW, lambda: MarketEnter()):
        common.savelog(1,'Market','Complete market daily buy')
    else:
        common.savelog(1,'Market','No free items found.')
```

**行為變化**（誠實記錄，非全部無感）：
- `ClaimFree` action 用 `and` 串接後，`Market_Complete market daily buy` 現在只在**全部**子步驟（免費 tag find + 點免費 + 點購買）都成功時才會記；原本的寫法是「找到免費 tag 就先記 Complete，不管後面的 wait click 有沒有真的成功」——這正是 `wait-click-fails.md` 已記錄的「Failed 之後仍宣稱 Complete」系統性問題的其中一處，這次算是順手修正，但**沒有全面盤點 GF2 其他函式是否有同樣模式**（那是 `todo-wait-click-fail-reduction-pointer.md` 的既有待辦範圍，不在這次動手範圍）
- `ClaimFree` 中任一 `wait` click 真的失敗時，log 會記成 `No free items found.`（原本的字面意思是「沒有免費項目」，現在也可能代表「有免費項目但點擊失敗」）——沒有拆成第三種訊息，是接受的取捨，不是遺漏
- 新增 `common.run_flow()` 自己的 log 輸出：每次呼叫固定會多一行 main log `unknown stage`（因為 `Enter_ItemTab` 的 check 在還沒點過 Item 前必然是 False，`detect_stage` 找不到已完成的 stage）——不影響 `game-log-query.ps1` 的 real-error 計數（不符合 `Exception|Traceback|no attribute|Error:` pattern），純粹多一行資訊性 log

**狀態**：已改 `GF2.sikuli/GF2.py`（folder mode 直接生效，不用打包 `.skl`），**尚未 commit**（依 `agent/AGENT.md` 規則6 待使用者確認，且改動在 game-automation repo，跟 workflow-backup repo 的文件更新是兩個獨立 repo 要分開問），**尚未經過真實排程驗證**（依規則4 不即時連遠端測試，被動等下次排程跑到 `MarketEnterFree()` 再查 log/截圖）。

**下次驗證方式**：等下次 GF2 排程跑過 `Market()`（一天約 1-2 輪）後查：
1. 主 log 是否正常出現兩次 `unknown stage`（Week free + Daily free 各一次，預期行為，非異常）
2. 若再度找不到免費項目：`Ankulua\0AutoLog\Detail\` 應該出現一張新截圖（`method="find"` 帶來的），可以判斷是畫面真的沒有免費項目、還是樣板圖比對不到
3. 若找到了：跟原本一樣正常領取，`Market_Complete market daily buy` 出現
4. 若 `Enter_ItemTab` 本身的 `wait` click 失敗：會是 `[pic_click][wait] Failed: <Item>`，這代表連分頁都點不進去，跟「免費項目找不到」是不同層級的問題，要分開判讀

## 09-19 O3 驗證：撞到真正的回歸，根因已用截圖確認（使用者回報「今天 daily buy free 看起來失敗了」）

**這是新的、由 09-18 那次 FLOW 重構自己造成的回歸，不是延續 09-14~09-17 那個原始謎團**——但同樣造成 Week free／Daily free 今天雙雙沒領到，實際影響是疊加的。

09-19 06:03 那輪，Detail log（`GF2_2026-09-19_Log.txt`）精確重建兩段的執行序列：

**Week free（06:42:59~06:43:12）**：
```
06:42:59 check ClaimFree（永遠 False）
06:42:59 check Enter_ItemTab → 立刻判定 True（尚未呼叫過 MarketEnter()！）
06:43:00 detect Enter_ItemTab / current stage = Enter_ItemTab
06:43:00 run ClaimFree
06:43:11 [pic_click][find] Not Found: P(1753839451945.png) S: 0.9
06:43:12 ClaimFree fail → Market_No free items found.
```
`recover()`（`MarketEnter()`）**完全沒有被呼叫**——`exists(Item, 0)`（`Item`="1783304109419.png"／臻品）在還沒做任何導航前就判定為 True。截圖 `Detail/064311_P(1753839451945.png` 證實：當下畫面根本不是 Market，是**極限峰值（PeakWeekly）**的畫面（緊接在前一行 log `06:42:59_PeakWeekly_skip` 之後，`PeakWeekly()` 收尾畫面還沒切換掉，`Market()` 就緊接著呼叫了）——「臻品」這個 2 字裁圖在毫無關聯的畫面上發生了視覺誤判（false positive）。

**Daily free（06:43:12~06:45:13）**：
```
06:43:12 check ClaimFree（False）→ check Enter_ItemTab → 判定 False（idx=-1, unknown stage）
（06:43:13~06:45:01，recover()=MarketEnter() 執行約108秒，正常導航）
06:45:01 check Enter_ItemTab → 這次判定 True（detect Enter_ItemTab）
06:45:01 run ClaimFree
06:45:12 [pic_click][find] Not Found: P(1753839451945.png) S: 0.9
06:45:13 ClaimFree fail → Market_No free items found.
```
這次 `MarketEnter()` 有正常執行（108秒符合預期導航耗時），但截圖 `Detail/064512_P(1753839451945.png` 顯示：畫面確實在 Market 的「品質甄選」分頁，**分頁列（新手禮包／臻品禮包／重逢禮遇／週期禮包／常駐禮包）同時並排顯示**，目前作用中的分頁是「新手禮包」，不是「週期禮包」——`Enter_ItemTab` 這個 step 的 action（點擊週期分頁）被 `detect_stage` 誤判成「已完成」而跳過，實際上根本沒點進週期分頁，`ClaimFree` 在錯的分頁（新手禮包）找免費標籤，當然找不到。

**根因（兩張截圖都對得上，非推測）**：`check: lambda: bool(exists(Item, 0))` 這個設計本身有誤——`Item`（臻品／週期）的樣板圖是**分頁列上的分頁「按鈕標籤文字」**，這種分頁 UI 不論目前選中哪個分頁，**全部分頁的標籤文字永遠同時顯示在畫面上**，不會因為切換分頁而消失。這跟 PokeCard `PersonalEnterSelfPVP()` 的 check 設計前提（check 圖只在真的抵達該 PAGE 後才會出現）不成立——GF2 的 Market 分頁列本來就是「所有分頁按鈕同時常駐」的 UI 型態，不是「單一 PAGE 內容互斥出現」的型態，不能直接套用同一套 check 判準。Week free 那次還疊加了第二個問題：短小的 2 字裁圖（臻品）在完全無關的畫面（PeakWeekly）上發生視覺誤判，比對閾值/裁切範圍可能也需要重新檢視。

**影響**：跟 09-14~09-17 一樣，今天 Week free／Daily free 都沒領到（是我的重構造成的新回歸，不是原本的謎團重演），但腳本沒有卡死，`Market()` 後續的 `MarketListBuy()` 系列都正常繼續執行（`Furniturebuy`/`Guildbuy`/`Schedulingbuy`/`Mindbuy`/`Proplebuy` 都有跑，只是這些本身也都 `not found`，屬於另一個獨立現象待查，不在本項範圍）。

**待使用者決定**（09-19 已用 `/project-run` 走完 Contract 流程結案，選項1）：
1. ~~`Enter_ItemTab` 這個 step 沒有安全可用的正向 check...是否比照 `ClaimFree` 同樣改成 `check: lambda: False`~~ → **已採用**，見下方修復記錄
2. 重新抓「分頁內容區域的獨特標記」當 check——**未執行**（需要即時連遠端截圖，違反 `agent/AGENT.md` 規則4，留待之後真的有機會抓截圖時另開 Contract 評估）
3. ~~是否分兩個 commit~~ → **已採用分兩個 commit**，見下方

## 修復記錄（2026-09-19，`/project-run` + Contract 流程，QA 兩輪核准）

使用者要求「先把狀況都記錄到專案，然後用 /project-run 利用 state 方式處理，統一作法」——完整 Contract 見 `plans/gf2-market-freeitem-flow-check-fix/gf2-market-freeitem-flow-check-fix.md`（O1 audit + O2 fix + O3 待真實驗證，QA subagent 兩輪審核：第一輪 CHANGES REQUIRED 抓到「git diff 驗證宣稱與實際工作區狀態不符」，第二輪 APPROVED）。

**執行中意外發現**：game-automation repo 工作區當時混了三種變更——(a) 本專案 09-18 已完成但忘記 commit 的 FLOW 重構、(b) 這次要修的 `check` 一行、(c) **不是本 session 改的** `SpecialEndDate1`（限時活動從 09-17 延到 10-07）／`SpecialEnter2`／`SpecialRepeatPage`／`SpecialRepeatEnter`——疑似使用者或另一個 session 直接改的活動續期，跟本次任務無關，**刻意不動、維持 dirty 狀態**，也沒有 commit。

**修法**：`GF2.py` `MarketEnterFree()` 的 `Enter_ItemTab` step，`"check"` 從 `lambda: bool(exists(Item, 0))` 改成 `lambda: False`（比照 `ClaimFree` 既有的同款迴避手法），並加一行指標註解 `# plans/gf2-market-freeitem-flow-check-fix（2026-09-19）：分頁列常駐，check 會誤判`。

**用 git-isolation 手法（`git hash-object`+`update-index --cacheinfo`）分兩個乾淨 commit**（game-automation repo）：
- Commit A `423913c`：只含 09-18 的 FLOW 重構（`check` 仍是 `exists(Item,0)`），補記 09-18 忘記送出的那次改動
- Commit B `efe3be4`：只含這次的 `check=False` 一行修復
- 兩個 commit 的組合 diff 已核對不含任何 `Special` 字樣；`git status` 核對 (c) 與 `GF2.html` 執行後依然 dirty，沒有被誤 commit
- 兩個 commit 都已 push origin + nas，三方 HEAD 核對一致（`efe3be4e903a3eb5a49a283dfdc0d5b1172094c4`）
- 工作區實際檔案（folder mode 下次會讀到的版本）已同步套用 `check=False` 這行修復，`git diff` 核對此刻工作區跟新 HEAD 的差異只剩 (c) 那些不相關的 Special* 變更

**P1 檢查**：`Get-CimInstance Win32_Process` 確認 GF2 當時未執行才動手（只有無 `-r` 的空白 IDE）。

**狀態**：O1（audit）GREEN、O2（fix）GREEN，**O3（下次真實排程驗證）維持 RED**——依 `agent/AGENT.md` 規則4/7，不即時連遠端測試，需等下一輪 GF2 真實跑到 `Market()` 才能確認行為正確。
