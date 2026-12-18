# TODO — account2 卡在 `daily_get()`，逾時當下畫面整個空白（疑似app重新載入中，2026-09-20發現）

## 現況

2026-09-20 17:35:33 啟動的第3輪`RunSelfPVP`（今天當輪），account2 於 18:03:22 觸發`daily_get timeout -> STATUS_EXIT`（`SECONDARY_TIMEOUT`840秒）。即時診斷截圖（`180322_account2DGStuck.png`）顯示：**account2那個視窗完全空白（純白畫面）**，account1同時停在PokeCard標題/開場畫面（「點擊畫面開始遊戲」）。

## 待查證（尚未確認，不是結論）

1. 空白畫面比較像是**app正在重新載入/剛重啟、還沒渲染出內容**的過渡狀態，而不是卡在某個具體的遊戲畫面按不下去——但沒有查證這個空白窗口實際持續了多久（`daily_get()`從進入狀態到逾時全程840秒，不確定空白畫面佔了多少比例，還是只是這次截圖剛好拍到過渡瞬間）。
2. 為什麼account2會需要重新載入/重啟——是否跟稍早（14:54觸發的reboot）或本輪稍早的其他事件有關，**沒有證據前不假設有因果關係**（比照`sikulix-maintain-method`方法論5）。
3. `daily_get()`目前沒有任何機制能分辨「app正在載入中，多等一下就好」跟「真的卡住了」，只能被動等滿840秒——如果這確實是單純的載入延遲，代表`SECONDARY_TIMEOUT`可能不是這裡的正確解法方向（比照使用者一路強調的「精準度優先於延長timeout」原則，應該先查證能不能用畫面辨識分辨這兩種情況，而不是直接想到調整秒數）。

## 待裁示

這是今天第3次獨立觀察到的卡點型態，跟同一天稍早的「長按卡牌看看吧」畫面（見[todo-remote-screen-frozen-card-detail-view.md](todo-remote-screen-frozen-card-detail-view.md)）與account1這次的「正確站在頁面但佇列沒處理完」（見[todo-friendclick-stuck-on-correct-page.md](todo-friendclick-stuck-on-correct-page.md)）是三個獨立問題，不合併討論。本項純記錄，未修復，未評估優先順序。

## 2026-09-23 15:44:50 第2次重演（account1，畫面內容跟09-20不同——新的視覺變體）

`RunSelfPVP`的`RunPool`階段，account1於15:31:16進入`daily_get`，持續13分34秒完全沒有進展（每35-75秒重試一次`ClaimFreeDailyGift`都Not Found `1780569059301.png`），15:44:50觸發`SECONDARY_TIMEOUT`(14分鐘)判定`daily_get timeout -> STATUS_EXIT`，這輪`daily_reward NOT locked`。

即時截圖(`154450_account1DGStuck.png`)顯示：**account1畫面不是09-20那次的完全空白/純白**，而是商店面板已經打開、但內容區塊停在**loading骨架佔位（灰色矩形佔位條+中央轉圈圈spinner）**，底部有「全部領取」「領取」「領取紀錄」分頁按鈕與「購買寶可金塊」按鈕都可見、正常渲染，唯獨中間應該顯示禮物/獎勵項目的區域卡在loading skeleton狀態，從未真正載入出內容。detail log核對：`EnterShopRedeemPanel`的check(`1778643797854.png`商店圖示)每輪都正常Found，`ClaimFreeDailyGift`的免費禮物按鈕(`1780569059301.png`)則每輪都Not Found——不是導覽失敗，是進了對的面板、但面板內容本身沒有渲染完成。

**這是第3種視覺症狀**，跟既有兩種都不同：
- 跟09-20那次（`180322_account2DGStuck.png`，整個視窗純白）不同——這次面板框架、按鈕都有渲染，只有核心內容區卡loading。
- 跟09-19已經修過的「商店卡在購買頁」（`1789823221157.png`「購買寶可金塊」偵測+主動回收，見[pokecard/agent/PROJECT.md](../agent/PROJECT.md)索引表格`plans/pokecard-friendclick-dailyget-state-precision-redesign`那列）也不同——那次是整個主要畫面被購買金塊的促購頁蓋掉；這次購買金塊只是底部一個小按鈕，不是蓋版，商店面板本身有開對，只是內容loading卡住。

**待查證（跟既有兩點一樣，不重複展開）**：這是不是單純的loading延遲（多等幾秒就好，840秒timeout太保守）還是真的卡死不會自己好——這次截圖只是逾時瞬間單張，沒有間隔對照，無法判斷loading skeleton持續了多久。跟account1本身今天先前的其他事件（`RunSelfPVP`跨多次重啟）有沒有關聯，沒有證據前不假設。

## 09-23重演的程式碼層級細節（直接讀當下on-disk code，非推測）

`daily_get()`目前結構（`PokeCard.py:789-828`）：

```python
def daily_get(account_name, acc):
    region = acc["region"]

    def _enter_shop_redeem_panel():
        # 2026-09-19：商店卡錯誤分頁主動偵測+回收
        if region.exists(Pattern("1789823221157.png").similar(0.85), 0):
            common.write_log("{} daily_get shop stuck at wrong panel -> recover".format(account_name))
            common.CapturePic("{}_{}DGWrongPanel".format(time.strftime('%H%M%S'), account_name))
            BackTitle(acc)
            return False
        return common.pic_click("1778643797854.png", region=region)

    def _claim_free_gift():
        if not common.pic_click(Pattern("1780569059301.png").similar(0.80), sec=10, delay=3, region=region):
            return False
        step2 = common.pic_click("1780563002355.png", method="wait", sec=10, delay=3, region=region)
        step3 = common.pic_click("1780563024597.png", method="wait", sec=10, delay=3, region=region)
        BackTitle(acc)
        common.write_log('daily_get done')
        return True

    FLOW = [
        {"name": "EnterShopRedeemPanel", "check": lambda: bool(region.exists("1780569123868.png", 0)), "action": _enter_shop_redeem_panel},
        {"name": "ClaimFreeDailyGift", "check": lambda: bool(region.exists(Pattern("1780563047420.png").similar(0.80), 0)), "action": _claim_free_gift},
    ]
    common.run_flow(FLOW, lambda: BackTitle(acc))
    ...
```

**卡住當下實際發生的呼叫序列**（對照detail log 15:31:20起，每輪重複）：
1. `run EnterShopRedeemPanel` → `_enter_shop_redeem_panel()` → `region.exists("1789823221157.png", similar=0.85, wait=0)` 判定False（**這次真的不是這張圖代表的錯誤畫面，09-19的偵測機制正確判斷「這不是它要抓的那種卡住」**）→ 落到`else`分支 → `common.pic_click("1778643797854.png", region=region)`（商店圖示，無`sec`參數=預設0秒等待）→ log顯示每輪都`Found`，代表商店圖示確實存在、可點。
2. 緊接`run ClaimFreeDailyGift` → `_claim_free_gift()` → `common.pic_click(Pattern("1780569059301.png").similar(0.80), sec=10, delay=3, region=region)`（免費禮物按鈕，等待10秒）→ log顯示每輪都`Not Found`，10秒等待窗口內從未出現過。
3. `ClaimFreeDailyGift fail` → `run_flow()`回傳False → `daily_get()`整體回傳False → `handle_daily_get()`不轉換狀態、原地等下一輪round-robin → 重複步驟1-3。

**這證實了兩件事**：
- (a) 09-19修的「商店卡在購買頁」偵測**這次沒有誤觸發也沒有漏抓**——它本來就不是為這個症狀設計的，正確地判定「不是它要防的那種」，不影響這次分析，不需要懷疑那個既有修復本身壞掉。
- (b) 真正的缺口在於：**FLOW的兩個check（`1780569123868.png`／`Pattern("1780563047420.png")`）跟實際會卡住的畫面內容（loading skeleton）完全沒有對應關係**——目前FLOW只知道「有沒有進入商店」「免費禮物按鈕在不在」這兩個二元狀態，中間「商店已經打開但內容還在loading」這個過渡態沒有任何偵測點，只能被動等`_claim_free_gift()`的10秒`sec`視窗反覆撲空、直到外層840秒`SECONDARY_TIMEOUT`才放棄。

**跟existing todo待查證第3點的呼應**：如果這真的是單純loading延遲（多等幾秒會自己好），現在的迴圈設計（每輪10秒`sec`+`delay=3`+外層重跑`EnterShopRedeemPanel`）理論上本來就會反覆重試、有機會撞上loading結束的時間點——但13分34秒、約13輪重試都沒撞上，比較不像「差一點點」的單純延遲，更像是這次loading真的卡死了、不會自己恢復。這點跟09-20那次「空白畫面」的待查證同一個問題，但因為這次有更完整的loop次數證據（13輪 vs 09-20只有單張截圖無法算次數），**傾向認為「純等待不會好」的可能性比09-20那次更高**，但仍然不是定論——沒有下一次即時截圖間隔對照（例如卡住當下每2分鐘連續截一張），無法100%排除是loading真的偶爾需要超過13分鐘這種極端情況。

## 跟account2對照，發現一個疊加的既有bug（獨立於loading skeleton這個異常）

09-23同一天account2的daily_get（15:09:41-15:15:39，最終有收完）逐輪核對：

| 輪次 | account2 | account1 |
|---|---|---|
| 第1輪 | 按鈕真的找不到，正常失敗重試 | （這次事故13輪全都是這種失敗） |
| 第2輪 | **成功領取**（15:11:33 `daily_get done`），但外層確認check 10秒後Not Found（15:11:43） | 同款：**成功領取**（15:33:03 `daily_get done`），外層確認check 11秒後Not Found（15:33:14） |
| 第3輪 | 重新進商店，按鈕Not Found（已經領過，正常） | 從此之後每一輪都停在同一個失敗點：商店圖示Found，但免費禮物按鈕/已兌換標記兩個都Not Found |
| 第4輪 | `detect_stage()`直接偵測到「已兌換」標記為True，不需重進商店，直接完成、轉入daily_reward（15:14:23） | 一直到15:44:50逾時，從未再出現過「已兌換」標記 |

**兩帳號都踩到同一個既有邏輯缺陷**：`_claim_free_gift()`（`PokeCard.py:801-808`）在真正領取成功後，最後一步先呼叫`BackTitle(acc)`才`return True`；但`daily_get()`外層（`PokeCard.py:822-828`）自己另外做的最終確認check，是緊接著再檢查同一張「已兌換」標記圖——這時候`BackTitle()`已經把畫面帶離商店頁面，這張圖幾乎必然Not Found。這是**兩帳號共通的既有設計時序缺陷**，不是account1這次事故專屬；account2單純運氣好、下一輪重試時畫面剛好重新渲染正確才撞上「已兌換」標記，account1則額外疊加了「畫面卡在loading、不會自己重新渲染」的真正異常，兩層疊加才卡死到逾時。

## 已修復（1）：外層確認check的時序缺陷

改用`run_flow()`本身的回傳值（`_claim_free_gift()`真的成功時`run_flow()`已經回傳True，不需要在BackTitle()之後再驗證一次同一張、此刻必然看不到的圖）：

```python
    flow_done = common.run_flow(FLOW, lambda: BackTitle(acc))
    # plans/pokecard-completion-screenshot-reliability（2026-09-14）：DGDone拍照點用零等待被動核對，涵蓋兩種完成路徑
    if region.exists(Pattern("1780563047420.png").similar(0.80), 0):
        common.CapturePic("{}_{}DGDone".format(time.strftime('%H%M%S'), account_name))
    # 2026-09-23：_claim_free_gift()成功後自己呼叫BackTitle()才return True，商店畫面已經離開，
    # 下面這行原本的再次核對常態性撲空——改採信flow_done（run_flow()本身已經確認過這輪真的成功）。
    if flow_done or common.pic_click(Pattern("1780563047420.png").similar(0.80), sec=10, delay=3, region=region):
        return True
    return False
```

只改了`daily_get()`收尾這5行，`_claim_free_gift()`/`_enter_shop_redeem_panel()`/FLOW本身、09-19商店卡錯誤分頁偵測都沒動。**這個修復能解決兩帳號都會踩的「明明領到了但外層誤判失敗、多重試1輪」這個既有缺陷**，但**不能保證解決account1這次的loading skeleton卡死**——如果畫面真的卡在loading不會自己渲染，`_claim_free_gift()`第一步`pic_click(Pattern("1780569059301.png")...)`本身就會持續Not Found，根本進不到`BackTitle()`那一步，這個修復對這種情況無效。loading skeleton卡死本身的根因（是不是真的會自己恢復、多久、會不會需要主動偵測+回收）依然是open question，需要下次重演時連續截圖間隔對照才能推進。

**尚未commit**（跟這支檔案裡其他還在進行中的異動一起，待整批處理）。

## ✅ 已真實驗證（2026-09-24 16:35-16:57）：修復確實生效

09-24某輪`RunSelfPVP`裡，兩帳號都真正執行了`_claim_free_gift()`的完整動作（不是「已經領過」的捷徑）：
- account2：16:35:58`run ClaimFreeDailyGift`→找到禮物按鈕→確認對話框→`BackTitle()`→16:36:21`daily_get done`→**下一輪(16:37:32)立刻進`daily_reward`，沒有多重試一輪**。
- account1：16:57:02同樣真實執行成功→16:57:25`daily_get done`→**16:57:27立刻進`daily_reward`**。

兩次都是「動作真的執行且成功」而不是「check本來就True的捷徑」，這正是修復要解決的確切情境，兩次都乾淨過關。**`flow_done`短路判斷確認有效，這個bug本身已修復並驗證。**

loading skeleton卡死（account1那次真正卡到逾時的根因）依然是open question，這個修復對那種情況無效，需要另外現場截圖查證，見上方章節。


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。

## 重新判定（2026-12-05，`/game-fix --all pokecard`）→ 結案

- 「外層確認時序」缺陷已修，09-24 兩帳號 live 通過（上節）。
- 卡住不會再放棄該帳號：`handle_daily_get` 逾時走 `RecoverAndRetry(…, "DG")`（`PokeCard.py:1607-1608`），回 `home` 重開後重試。`RecoverAndRetry` 是 `daily_get`／`daily_reward`／`mail_receive` 共用函式，`mail_receive` 路徑 11-12～12-04 多次 live 走到。
- 本機＋NAS 主 log：`daily_get timeout` 最後一次是 11-07 17:29:40（舊版出口 `STATUS_EXIT`）；改成復原重試後沒有出現過。
- 不能說：商店 loading 骨架的成因已查明；`daily_get` 這一條的復原路徑還沒有 live 走到；重開 app 一定能解 loading 卡住。

## 已搬至（2026-12-05 領域規則掃描）

- agent/PROJECT.md §10
