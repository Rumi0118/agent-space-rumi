# todo — Market 每周免費（`MarketEnterFree("1783304109419.png")`）走不到臻品禮包頁：「臻品」樣板在已選中時比不到自己，改比到左側「精品推薦」

狀態：使用者 2026-10-06 回報「每周免費連續兩天在遊戲裡看結果是失敗、沒有收取」；已定位到導航那一步的畫面與樣板比對事實（有截圖＋離線比對），**為什麼 10-04 晚上之後畫面進入這個狀態、臻品禮包頁現在有沒有免費項目可領，仍待確認**；**2026-10-07 已改碼部署（見文末「處理結果」），待真實排程驗證（O3 PENDING），尚未驗證修復**
記錄日期：2026-10-06
證據：`runtime/evidence/2026-10-06-market-weekfree/`（7 張截圖＋離線比對腳本與結果＋MANIFEST）

## 使用者回報（遊戲端實際結果）

`每周免費購買 MarketEnterFree("1783304109419.png")` 與 `# 收派遣次數獎勵`（後者見 [[todo-livingroom-dispatch-confirm-optional-wait]]）兩個「剛剛在遊戲裡面用結果看是失敗的，連續兩天都失敗沒有收取」。

## 程式碼

`GF2.py:297-319` `MarketEnterFree(Item)`（FLOW）：`Enter_ItemTab`（`check` 固定 `False`，`action`＝`pic_click(Item, sec=14, method="wait", delay=3)`）→ `ClaimFree`（`pic_click(Pattern("1753839451945.png").similar(0.90), method="find")` 找到才點「免費」＋確認）；整個 FLOW 前面的 `recover()` ＝ `MarketEnter()`（`GF2.py:290-295`，內部點左側選單「品質甄選」）。`Market()`（`GF2.py:372-385`）先 Week free（`Item="1783304109419.png"`＝「臻品」）再 Daily free（`Item="1753839431793.png"`＝「週期」）。

## 事實 1：每次 Week free 都以「No free items found」結束，Daily free 第一輪成功、之後各輪（已領）找不到

09-30～10-06 共 13 次 Market 區塊（2026-10-07 重算更正：原記 12 少算一筆，最可能漏 10-02 三輪中的一輪；結論不變），Week free 13/13 都是 `No free items found.`（Week free 每次耗時約 2~3.5 分鐘，Daily free 約 20~30 秒）；Daily free 每天第一輪是 `Complete market daily buy`，之後同一天的輪次是 `No free items found.`（已領過）。

## 事實 2：Week free 結束時的畫面，10-04 晚上起從「臻品禮包頁」變成「精品推薦首頁」

`ClaimFree` 的 `find` 失敗時自動截圖，Week free 那一張：

| 時間 | 畫面 |
|---|---|
| 10-01 11:30、10-04 07:23（早上第 1 輪） | 品質甄選頁，**臻品禮包分頁已選中**（下面是付費商品、沒有免費項目）；「週期禮包」分頁右上有橘色驚嘆號（當時每日免費還沒領） |
| **10-04 22:10**（晚上） | **精品推薦首頁**（沒有分頁列）；左側沒有任何驚嘆號 |
| 10-05 08:19 | 精品推薦首頁（另有 Windows 遠端桌面連線錯誤對話框，見 [[todo-remote-desktop-error-dialog-covers-screen-1005]]）；左側「品質甄選」有驚嘆號 |
| 10-05 22:22 | 精品推薦首頁；左側「品質甄選」有驚嘆號 |
| 10-06 07:04 | 精品推薦首頁；左側「品質甄選」有驚嘆號 |

另一個畫面事實：10-05 22:23 的 Daily free 截圖（週期禮包已被選中，當天早上已領過每日）上，**橘色驚嘆號出現在「臻品禮包」分頁、週期禮包上已經沒有**——10-01、10-04 的驚嘆號是在週期禮包，這一張換到臻品禮包。這跟使用者說「每周免費有東西可領」方向一致，但該分頁裡面實際有沒有免費項目沒有截圖（沒有任何一次畫面真的停在有驚嘆號的臻品禮包頁）。

## 事實 3：離線比對（`offline-match.py`，只讀截圖檔）——「臻品」樣板在臻品禮包「已選中」時比不到自己

`1783304109419.png`（49×29）對各截圖最佳比對（分數@左上座標）：

| 截圖畫面 | 最佳比對 | 說明 |
|---|---|---|
| 臻品禮包**已選中**（10-01、10-04 早上） | **0.754 @(140,177)** | = 左側選單「精品推薦」；真正的臻品禮包分頁（約 (691,144)）不在前 4（< 0.719） |
| 臻品禮包**未選中**、週期禮包選中（10-05 22:23） | **0.999 @(691,144)** | = 真正的臻品禮包分頁 |
| 精品推薦首頁（10-05 22:22、10-06 07:04） | 0.740~0.741 @(140,177) | = 左側選單「精品推薦」，沒有其他 ≥0.7 的位置 |

`pic_click` 預設相似度是 0.7，所以「臻品」樣板在**臻品禮包分頁沒被看到的狀態**（分頁已選中，或畫面是沒有分頁列的首頁）下，會命中左側選單的「精品推薦」（0.74~0.75，剛好高過 0.7），點下去就是精品推薦首頁——跟事實 2 的 10-04 晚上之後的截圖吻合。對照「週期」樣板（Daily free）在臻品禮包已選中的頁面是 0.972 @(1188,144)（真正的週期禮包分頁），所以 Daily free 不受影響。

## 沒有直接證據的部分

- 10-04 晚上到 10-06，點「臻品」樣板那一刻畫面到底是哪一種：(a) 品質甄選頁已開、但臻品禮包分頁已被選中；(b) 品質甄選頁還沒切過來／沒有分頁列。兩種都會落到同一個 0.74~0.75 的誤命中，**哪一種沒有被拍下來**（點擊前沒有截圖）。
- 為什麼 10-04 早上還是臻品禮包頁、10-04 晚上起變成首頁——遊戲端進入品質甄選頁時預設選中哪個分頁，有沒有被遊戲更新改過，沒有證據；10-04 晚上那張截圖當時沒有任何驚嘆號，所以也不能單用「驚嘆號」解釋。
- 臻品禮包頁現在到底有沒有每周免費項目：只有「驚嘆號出現在臻品禮包分頁」這一個間接訊號。

## 可行做法（規劃，尚未動手；改碼前要完整過 `sikulix-maintain-checklist` 11 組）

這是**樣板精準度問題**（checklist 群組 3：先修精準度，不是延長 timeout），三個方向，可以組合：

1. **把搜尋範圍限制在分頁列**：`pic_click(Item, region=Region(...分頁列...), ...)`，左側選單就不會被誤命中（`common.pic_click` 已支援 `region=`；`region` 要原樣保留是群組 4 子點 5 的提醒）。風險：臻品禮包已選中時分頁列內沒有任何 ≥0.7 的比對，流程會因 `wait` 失敗而記 Failed（這是真失敗，不是雜訊——符合規則 8），但仍然沒領到，所以要搭配第 2 點。
2. **補一張「臻品禮包已選中」的樣板當 check**：用 `Enter_ItemTab` 的 `check`（目前固定 `False`）改成「已選中樣板存在」，已經在這個分頁就不點；「已選中」是正向畫面標記，不是 09-19 那次失敗（分頁列常駐）的同一類 check。樣板可以從現成的截圖（10-01 11:30、10-04 07:23 兩張都是臻品禮包已選中）裁切。風險：要新增樣板圖。
3. **提高 `similar()`**（例如 0.85）：能擋掉 0.74~0.75 的左側選單誤命中，但已選中時一樣找不到，只是變成 Failed。單獨用不能解決領不到。

另外任何動 `GF2.py` 的做法都要走 P1（確認 GF2 沒在跑）＋HEAD 快照隔離（工作區仍有使用者的 `SpecialEndDate1` 等 WIP）。

## 與既有項目的關係

- [[todo-market-weekfree-mon-thu-reset-logic-unknown]]（09-14~09-17 重置邏輯謎團）：那份記錄的是「畫面對了但沒免費項目」，現在是另一個機制（導航落到首頁），不合併；已在該檔案追加一行指向本項。
- [[done-market-weekfree-flow-check-regression-fix]]：09-19 修的是 `check` 誤判，本項是 `action` 點錯地方，兩者機制不同。

## 處理結果（2026-10-07，plans/gf2-market-weekfree-tier-selected-check）

- 做法：組合了「可行做法」的 1+2，但**不動 `check`**（維持 `lambda: False`，不重蹈 09-19）：新樣板 `1791303854742.png`（臻品禮包「已選中」，裁自 1001 截圖 x620,y140,210×43，排除驚嘆號）；`MarketEnterFree(Item, Selected=None, TabRegion=None)`，`Enter_ItemTab` 的 `action` 先 `TabRegion.exists(Pattern(Selected).similar(0.967), 3)`，已選中就不點，否則 `pic_click(..., region=TabRegion)`；Week free 呼叫傳 `Region(612,130,250,60)`；Daily free 不傳參數、行為逐字不變。
- O1 稽核 11/11 子項（21 組離線比對 15/15 與舊結果相同；242/242 張非 Market 截圖掃描 ≥S 命中 0；Region 內舊樣板：未選中 0.999、已選中 0.534、4 張首頁無命中）；O2 stub 測試 24/24、`compile()` 通過、`common.py` sha256 不變；QA 執行後審核核准 O1／O2。
- **尚未驗證修復（規則 7）**：O3 需部署後（`GF2.py` mtime 2026-10-07 00:29）第一個含 Market 區塊的真實排程輪次；未 commit／push。判讀要點：探測命中時 Detail log 沒有 `pic_click` 行，以 `run Enter_ItemTab` 與 `run ClaimFree` 之間無 pic_click 行判斷；若出現 `Enter_ItemTab` 的 `[pic_click][wait] Failed` 判 RED，並記入 `runtime/wait-click-fails.md`。
- 已接受的風險：已選中樣本只有 1 張獨立、且皆點擊後拍（hover 差異無證據）；S=0.967 在全螢幕計分下窗口僅約 0.0037 寬；分頁列延遲渲染 >3 秒且已選中會如實 Failed（不誤點）。
- 成因（H1 點擊當下已選中／H2 分頁列未渲染）仍無直接證據，不宣稱已證實；修法對兩者都有效。
- 派遣次數獎勵（[[todo-livingroom-dispatch-confirm-optional-wait]]）另開下一輪，未併入。

## 第一個部署後真實輪次（2026-10-07 06:44，`/game-log-review gf2`）

- 這一輪 Week free 區塊（06:44:11 起）主 log 出現 `Market_Complete market daily buy`（成功分支）；修復前 13/13 都是 `No free items found.`。Detail log：`run Enter_ItemTab` 與 `run ClaimFree` 之間沒有 `pic_click` 行（探測命中、跳過點擊），隨後 `ClaimFree` 的 `find` 找到免費鈕（06:45:59，修復前每次 Not Found）、`wait` 點免費鈕＋確認鍵（06:46:03、06:46:07）都成功；整輪 0 筆 wait-Failed。
- **畫面證據缺**：成功路徑沒有截圖，不能確認遊戲內真的收到每周免費；需要使用者遊戲端確認，並看下一個含 Market 的輪次（預期 10-07 晚上）。另一條路徑（探測失敗後點真分頁）這輪沒被覆蓋。
- 10-06 晚上 21:45:55 的修復前樣本截圖（`214555_P(1753839451945.png`）已開圖：精品推薦首頁、左側「品質甄選」有驚嘆號、沒有分頁列，與事實 2 的模式一致。
- O3 判讀與 Evidence 寫在 [Contract](../../../../../plans/gf2-market-weekfree-tier-selected-check/gf2-market-weekfree-tier-selected-check.md)；仍不宣稱「已修復」。
## 第二個部署後真實輪次（2026-10-07 13:32～13:35，`/game-log-review gf2` 14:2x）

- 主 log：`13:35:06 Market_No free items found.`（Week free）、`13:35:26 Market_No free items found.`（Daily free）。Detail：`13:34:53 run Enter_ItemTab` 與 `run ClaimFree` 之間仍無 `pic_click`（探測命中），0 筆 `Enter_ItemTab` wait-Failed。
- 已開圖：`133505_P(1753839451945.png`＝「臻品禮包」分頁被選中、第一屏可見項目皆有標價、沒有可見免費項目；`133525_P(1753839451945.png`＝週期禮包頁、每日補給箱已售罄。→ 導航正確、當下沒有免費項目，**不是 RED**（早上已領過）。
- 探測失敗後點真分頁那條路徑仍沒有真實輪次覆蓋。詳細與 O3 現況見 [Contract](../../../../../plans/gf2-market-weekfree-tier-selected-check/gf2-market-weekfree-tier-selected-check.md)；仍不宣稱「已修復」，等 QA 執行後審核。

## 第三個部署後真實輪次（2026-10-07 22:18～22:21，`/game-log-review gf2` 22:5x）

- 主 log：`22:18:46 Market_Week free` → `22:21:03` Week 的 `ClaimFree fail` → `22:21:04 Daily free` → `22:21:25 Market_No free items found.`；兩段各有 `unknown stage → run Enter_ItemTab → run ClaimFree → [find] Not Found P(1753839451945.png) S:0.9 → ClaimFree fail`。同第二個樣本型態。
- 已開圖：`222103_P(1753839451945.png`＝「臻品禮包」分頁被選中（橘底線）、階梯禮包「好運禮袋·一 NT$165」、主題精選皆標價、第一屏沒有可見的免費項目；畫面下半截斷，看不到更下面的項目。
- 判讀：沒有免費項目可領時的路徑，導覽停在正確分頁。**不是 RED，也不能宣稱 GREEN**：本日第一個樣本（06:xx）成功（使用者回報 weekly buy 有成功），「探測失敗後點真分頁」那條 fallback 路徑到現在仍沒有真實輪次覆蓋。

## 第四個部署後真實輪次（2026-10-08 06:5x，`/game-log-review gf2` 18:5x）

- 主 log：Week free 段 `No free items found`（06:55:33 附近的截圖 `065533_P(1753839451945.png`）；Daily free 段 Found `P(1753839451945.png)`、`06:55:57 Market_Complete market daily buy`。0 筆 `[wait] Failed`。
- 已開圖 `065533_P(1753839451945.png`：「臻品禮包」分頁被選中（橘底線）、階梯禮包／主題精選皆標價、第一屏沒有可見免費項目，左側「品質甄選」被選中；與前三個樣本同型。
- 判讀不變：沒有免費項目時導覽停在正確分頁，不是 RED、不宣稱 GREEN；探測失敗後點真分頁的 fallback 路徑仍沒有真實輪次覆蓋。O3 QA 執行後審核仍未送。

## 第五個部署後真實輪次（2026-10-09 06:45～06:47，`/game-log-review gf2` 13:2x）
- 主 log：`06:45:13 Market_Week free` → `06:45:14 unknown stage` → `06:47:25 Market_No free items found.`；`06:47:25 Daily free` → `06:47:34 Found P(1753839451945.png)` → `06:47:49 Market_Complete market daily buy`。0 筆 `[wait] Failed`。型態與第四樣本相同。
- 已開圖 `064724_P(1753839451945.png`：「臻品禮包」分頁被選中（橘底線）、左側「品質甄選」被選中、階梯禮包／主題精選皆標價、第一屏沒有可見免費項目。**這張圖的「週期禮包」分頁右上角有橘色驚嘆號**（前四個樣本的描述沒有提到這個標記，我沒有回頭逐張重看，所以不知道它是不是一直都在）。驚嘆號的意義、對應項目是否為每周免費，沒有證據，不推論。
- 判讀不變：不是 RED、不宣稱 GREEN；fallback 路徑仍未覆蓋。若使用者遊戲內回報每周免費沒領到，這個驚嘆號是第一個要看的位置。
## 裁示結果（2026-11-11（/game-fix --all 階段 B））
使用者選「全部改成 done，並把舊證據封存到 OldData (Recommended)」：本 item 改名 done-、舊證據依規則 9 封存；再現則重新開案。
