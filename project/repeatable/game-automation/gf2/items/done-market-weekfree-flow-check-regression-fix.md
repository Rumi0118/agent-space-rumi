# MarketEnterFree() PAGE-based FLOW/STATE 重構 + 09-19 回歸修復

**狀態**：已完成（O1/O2/O3 全部 GREEN，見下方 09-27 O3 驗證補記）
**發現日期**：2026-09-18（重構）／2026-09-19（回歸+修復）／2026-09-27（O3 確認）

> **與另一份 [[todo-market-weekfree-mon-thu-reset-logic-unknown]] 的關係**：兩者都跟 Market Week free 有關，但是**兩個獨立問題**——那份是 09-14~09-17（重構前）就已經存在、成因未知的現象；這份是 09-18 把 `MarketEnterFree()` 重構成 FLOW 設計之後，**自己造成**的新回歸，已經修復。**這份修復完成，不代表那份原始謎團也一併解決了。**

## 09-18：重構為 PAGE-based FLOW/STATE 設計

使用者要求「把步驟改成用 STATE」，澄清是指比照 `PokeCard.py` `PersonalEnterSelfPVP(acc)` 的 PAGE-based FLOW/STATE 設計（`common.run_flow()`+`common.detect_stage()`，每個 step 一個 `{name, check, action}`）。

**先問過 PokeCard 那個 session 的實戰經驗**（cross-session 訊息）再動手，三個重點：
1. **check 圖怎麼選**：借用 action 自己已經在用的「到達確認」判準，不要另選語意相近的圖
2. **負向/不存在當 check 是已知的坑**（`pokecard-daily-chain-state-refactor` Contract 踩過）：「找不到某個東西」不能直接當「已完成」，因為在完全不相干的畫面也會是 true——沒有正向完成標記時，check 直接寫死 `False`，完成判斷邏輯下放到 action 內部自己處理
3. `detect_stage()`/`run_flow()` 的既有修復（check-fallback、idx==-1 restart-from-0）已經是 `common.py` 現行版本內容，直接呼叫既有函式不用重新處理

**核對後發現兩個既有的「函式沒有 return」缺陷**（逐行讀原始碼查出來的，不是猜的）：
- GF2 `BackTitle()`（`GF2.py:141-169`）整個 `while(1>0)` 迴圈**沒有任何 `return`**，恆回傳 `None`——單純當 `run_flow()` 的 `recover` 參數不受影響（`run_flow()` 不檢查 `recover()` 的回傳值）
- GF2 `GetRewardClick()`（`GF2.py:105-109`）同樣沒有 `return`，恆回傳 `None`——若照抄 PokeCard 用 `and` 串接寫進 action lambda 會讓整個 action 恆回傳 falsy，`run_flow()` 永遠判定失敗。已用 `and (GetRewardClick() or True)` 迴避，沒有回頭改 `GetRewardClick()` 本身（跨函式影響面較大，不在範圍內）

**先看過實際樣板圖再設計**：`1783304109419.png`=臻品（Item，Week free 用）／`1753839431793.png`=週期（Item，Daily free 用）／`1753839451945.png`=免費／`1753839474180.png`=購買——都是分頁/按鈕標籤。`MarketEnter()` 內部導航（含兩張無法判斷差異的「品質甄選」樣板圖）**維持原樣未動**——使用者已確認這次範圍不含它。

**改動**（`GF2.py:294-316`）：把 `MarketEnterFree(Item)` 改成 2-step FLOW（`Enter_ItemTab` + `ClaimFree`），`if common.run_flow(FLOW, lambda: MarketEnter()): ... else: ...`。

**已知的行為變化**：`ClaimFree` action 用 `and` 串接後，`Market_Complete market daily buy` 現在只在全部子步驟都成功時才會記，順手修正了 `wait-click-fails.md` 已記錄的「Failed 之後仍宣稱 Complete」問題的其中一處（但沒有全面盤點）。新增 `common.run_flow()` 自己的 log 輸出：每次呼叫固定多一行 main log `unknown stage`（正常，非異常）。

## 09-19：O3 真實驗證撞到回歸，根因已用截圖確認

09-19 06:03 這輪是重構部署後第一次真實驗證，使用者回報「今天的 daily buy free 看起來失敗了」。Week free／Daily free 當天都沒領到——**這是 09-18 重構自己造成的新回歸，不是 09-14~09-17 那個原始謎團重演**（兩者是不同機制：原始謎團發生在重構前的舊程式碼，這次回歸發生在重構後的新程式碼；這次剛好也是連續多輪失敗，容易誤以為是同一件事，特此註明不是）。

`Detail/GF2_2026-09-19_Log.txt` 精確重建兩段執行序列：

**Week free（06:42:59~06:43:12）**：`check Enter_ItemTab` 在還沒呼叫 `MarketEnter()` 前就立刻判定 True，`recover()` 完全沒被呼叫。截圖 `Detail/064311_P(1753839451945.png` 證實當下畫面是「極限峰值」（`PeakWeekly()` 畫面），與 Market 無關——「臻品」2字裁圖在無關畫面上視覺誤判。

**Daily free（06:43:12~06:45:13）**：`recover()` 有正常執行（108秒），但截圖 `Detail/064512_P(1753839451945.png` 顯示 Market 分頁列（新手禮包／臻品禮包／重逢禮遇／週期禮包／常駐禮包）**全部分頁按鈕標籤同時常駐顯示**，目前選中「新手禮包」，`check` 誤判「週期禮包」已到達，跳過點擊。

**根因**：`check: lambda: bool(exists(Item, 0))` 假設 check 圖只在真的抵達該 PAGE 才出現，但 Market 分頁列是「所有分頁按鈕同時常駐」型態，這個前提不成立，跟 PokeCard `PersonalEnterSelfPVP()` 的 PAGE 型態本質不同。

**影響**：跟原始謎團一樣是「沒領到」，腳本沒有卡死，`Market()` 後續的 `MarketListBuy()` 系列正常繼續執行。

## 修復（`/project-run` + Contract 流程，QA 兩輪核准）

完整 Contract：`plans/gf2-market-freeitem-flow-check-fix/gf2-market-freeitem-flow-check-fix.md`（O1 audit + O2 fix + O3 待真實驗證，QA subagent 兩輪審核：第一輪 CHANGES REQUIRED 抓到「git diff 驗證宣稱與實際工作區狀態不符」，第二輪 APPROVED；執行後審核同樣 APPROVED，無新增 finding）。

**執行中意外發現**：game-automation repo 工作區當時混了三種變更——(a) 09-18 已完成但忘記 commit 的 FLOW 重構、(b) 這次要修的 `check` 一行、(c) **不是本 session 改的** `SpecialEndDate1`（限時活動從 09-17 延到 10-07）／`SpecialEnter2`／`SpecialRepeatPage`／`SpecialRepeatEnter`——刻意不動、維持 dirty 狀態。

**修法**：`Enter_ItemTab` 的 `"check"` 從 `lambda: bool(exists(Item, 0))` 改成 `lambda: False`（比照 `ClaimFree` 既有的同款迴避手法）。

**用 git-isolation 手法分兩個乾淨 commit**（game-automation repo）：
- Commit A `423913c`：只含 09-18 的 FLOW 重構
- Commit B `efe3be4`：只含這次的 `check=False` 一行修復
- 兩個 commit 都已 push origin + nas，三方 HEAD 核對一致（`efe3be4e903a3eb5a49a283dfdc0d5b1172094c4`）
- 工作區實際檔案已同步套用修復，folder mode 下次執行會讀到新版本

**狀態**：O1（audit）GREEN、O2（fix）GREEN，**O3（下次真實排程驗證）維持 RED**——依 `agent/AGENT.md` 規則4/7，不即時連遠端測試，需等下一輪 GF2 真實跑到 `Market()` 才能確認行為正確。

**下次驗證方式**：查下一輪主 log／Detail log，確認 `Enter_ItemTab` 的 action 每次都真的執行（不再出現「還沒點擊就 detect 到已完成」的假陽性序列），`ClaimFree` 的判定結果反映真實畫面狀態。

## 2026-09-27：O3 真實排程驗證 GREEN

查證 09-20~09-27 一週份 log（NAS 封存 09-20~09-25 + 本機 09-26~09-27），逐輪核對 `MarketEnterFree()` 的行為：

- **機制面確認修復生效**：每一次 Week free／Daily free 呼叫，主 log 都固定出現一次 `unknown stage`（`Enter_ItemTab`／`ClaimFree` 兩個 check 皆為 `False`，`detect_stage` 必然判定 -1），**完全沒有再出現 09-19 那種「還沒導航就 `detect Enter_ItemTab`」的假陽性序列**——回歸已確認不再發生。
- 抽查 3 個完整樣本（09-26 01:21/07:11、09-27 12:12）：Week free 這 3 次都以 `No free items found.` 收尾，Daily free 2 次 `Complete market daily buy`、1 次 `No free items found.`——結果分布跟修復前（09-14~09-18）的模式類似，符合預期（修復的是「check 誤判」這個機制問題，不是「決定免費項目結果」的邏輯，兩者本來就是獨立問題，見 [[todo-market-weekfree-mon-thu-reset-logic-unknown]]）。
- 額外驗證：`ClaimFree` 的 `method="find"` 這次真的留下了失敗截圖（`Detail/012417_P(...)`、`Detail/121429_P(...)`），畫面確認導航到了正確分頁（`Enter_ItemTab` 的 action 有確實執行），只是分頁內容本身沒有免費項目可領——這正是修復要達成的效果（下次失敗至少有畫面可查），完整分析見 [[todo-market-weekfree-mon-thu-reset-logic-unknown]]。

**O3 GREEN，本 Contract 三個 outcome 全數完成。**

已搬至 `agent/AGENT.md` 硬性規則 13（2026-11-22 領域規則掃描）。
