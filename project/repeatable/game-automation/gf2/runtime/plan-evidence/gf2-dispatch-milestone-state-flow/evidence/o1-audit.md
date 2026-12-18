# O1 稽核明細（plans/gf2-dispatch-milestone-state-flow）

執行日：2026-10-17 夜～2026-10-18 00:xx。原始輸出在同目錄各檔；本檔寫「結果＋對應檔案」。

## checked 總計

| 項 | 數量 | 來源 |
|---|---|---|
| (a) 副作用 | 10 | 本檔 §a |
| (b) 證據畫面 | 13 | 本檔 §b |
| (c1) run_flow／detect_stage 列 | 20 | `o1-greps.txt` |
| (c2) `FLOW = [` 列 | 11 | `o1-greps.txt` |
| (c3) `"check": lambda: False` 列 | 3 | `o1-greps.txt` |
| (d) 名稱 | 7 | `o1-d-names.txt` |
| (e) 讀碼 | 7 | 本檔 §e |
| (f1) 裁切規格 | 1 | 本檔 §f1 |
| (f2) 離線比對 | 13 | `o1-f2-match.txt` |
| (f2b) 負樣本 | 6 | `o1-f2b-match.txt` |
| (f3) 凍結清單 | 432 | `o1-f3-sha256.txt`（433 列＝1 列日期＋432 個 sha256）、`o1-f3-match.txt`（432 列） |
| (g) 規則 | 11 | 本檔 §g |
| (h) 檢查清單 | 11 | 本檔 §h |
| (i) 其他 | 5 | 本檔 §i |
| **checked** | **550** | 10+13+20+11+3+7+7+1+13+6+432+11+11+5 ＝ 550 |

核對：Contract 起草時預期 417 張 → 535；實測凍結清單 432 張（Contract 已註明 (f3) 張數隨時間變動、不為此登記 finding）→ 535＋15＝550。（先前口頭心算寫成 549 是算錯，以本表加總為準。）(f4)(f5) 是 (f3) 內既有檔案的額外判斷，不重複計入。

## §a 現行片段 10 項副作用（改寫前 `GF2.py:245-256`）與對照

改寫前行號（`GF2.py.before`）：`for dx` 在 245、`pic_click` 里程碑 246-247、`_DispatchM%d` 248、確認鍵 `exist` 249、`dx == 355` 區塊 250-254、`GetRewardClick()` 255、迴圈後 `_DispatchClaimed` 256。

| # | 副作用 | 對應到新流程 | 是否逐字保留 |
|---|---|---|---|
| a1 | `for dx in (31, 139, 247, 355)` | 迴圈本身不動（FLOW 在迴圈內重建） | 逐字保留，四個值不變 |
| a2 | 里程碑 `pic_click(Pattern("1764309017387.png").targetOffset(dx,49), sec=10, method="wait", random_click=False)`；失敗 `break` | FLOW 步驟 `OpenMilestone`；`run_flow` 回傳 False → `break` | 呼叫參數逐字保留；`break` 改由 `if not common.run_flow(...)` 觸發，語意相同 |
| a3 | `_DispatchM%d` 存證 | `OpenMilestone` 動作內，緊接 a2 成功之後 | 呼叫逐字保留 |
| a4 | 確認鍵 `exist`（`sec=10, delay=3`，找不到不中斷） | FLOW 步驟 `Claim`，`… or True` | 呼叫參數逐字保留；`or True` 保證找不到不中斷 |
| a5 | `hover(Location(960, 560))` | 模組函式 `DispatchScrollDiag()` | 逐字保留（非點擊） |
| a6 | `wheel(WHEEL_DOWN, 3)` | `DispatchScrollDiag()` | 逐字保留 |
| a7 | `sleep(1)` | `DispatchScrollDiag()` | 逐字保留 |
| a8 | `_DispatchScroll` 存證（僅 `dx == 355`） | `DispatchScrollDiag()`，步驟 `ScrollDiag` 用 `dx != 355 or DispatchScrollDiag()` 限定 | 呼叫逐字保留，條件等價 |
| a9 | `GetRewardClick()`（4 個 `exist` 點擊） | FLOW 步驟 `GetReward`，`(GetRewardClick() or True)` | 呼叫逐字保留（函式本體 `GF2.py:105-109` 不動） |
| a10 | 迴圈後 `_DispatchClaimed` 存證 | 迴圈外，完全不動 | 逐字保留 |

迴圈前的 `entered` 取得、`_DispatchPageIn` 存證、else 分支、`BackTitle()` 不在改寫範圍，不動。

### 改寫前／改寫後順序（每個里程碑；`[新]`＝新增）

| 步 | 改寫前 | 改寫後 |
|---|---|---|
| 1 | a2 里程碑點擊 | a2 里程碑點擊（FLOW: OpenMilestone） |
| 2 | a3 `_DispatchM%d` | a3 `_DispatchM%d`（同一步驟內） |
| 3 | — | `[新]` 彈窗探測＋關閉（`open`） |
| 4 | a4 確認鍵 `exist` | a4 確認鍵 `exist`（FLOW: Claim） |
| 5 | — | `[新]` 彈窗探測，只記 log＋存幀、不點（`after-claim`） |
| 6 | a5 hover（僅 dx==355） | a5 hover（僅 dx==355） |
| 7 | a6 wheel（僅 dx==355） | a6 wheel |
| 8 | a7 sleep(1) | a7 sleep(1) |
| 9 | a8 `_DispatchScroll` | a8 `_DispatchScroll` |
| 10 | — | `[新]` 彈窗探測＋關閉（`after-scroll`；非 dx==355 緊接 after-claim） |
| 11 | a9 `GetRewardClick()` | a9 `GetRewardClick()` |
| 12 | — | `[新]` 彈窗探測＋關閉（`after-reward`） |
| 迴圈後 | a10 `_DispatchClaimed` | a10 `_DispatchClaimed`（不動） |

差異只有 4 個新增探測步驟。

## §b 13 張證據畫面（逐張用 `Read` 開圖判斷）

| 檔 | 對話框 | 物品詳情彈窗 |
|---|---|---|
| obs-20261016-1859/185951_DispatchM355 | 有 | 無 |
| obs-20261016-1859/190003_DispatchScroll | 有 | **有**（蓋在對話框上） |
| obs-20261016-1859/190022_DispatchClaimed | 有 | **有** |
| obs-20261016-1859/prev-1015-2327_DispatchClaimed | 有 | **有** |
| obs-20261016-1859/prev-1016-0629_DispatchClaimed | 有 | **有** |
| obs-20261016-1859/user-screenshot-after-run（2560x1600） | 有 | 無（使用者的另一次截圖，畫面尺寸不同） |
| obs-20261017/062553_DispatchM31 | **無**（主畫面） | 無 |
| obs-20261017/062727_DispatchM355 | 有 | 無 |
| obs-20261017/062740_DispatchScroll | 有 | **有** |
| obs-20261017/062802_DispatchClaimed | 有 | **有** |
| obs-20261017/205324_DispatchM355 | 有 | 無 |
| obs-20261017/205336_DispatchScroll | 有 | **有** |
| obs-20261017/205355_DispatchClaimed | 有 | **有** |

另 f4 的 14 張 `_Dispatch*`（同樣逐張開圖）：062551／205143 PageIn＝主畫面無彈窗；062553／205145 M31＝主畫面（沒有對話框）；062625／062655／205217／205253 M139／M247＝對話框、無彈窗；062727／205324 M355＝對話框、無彈窗；062740／062802／205336／205355＝有彈窗。

## §c grep 原文

見 `o1-greps.txt`：c1 20 列、c2 11 列、c3 3 列，與 Contract 預期值逐項相符。c3 的 3 列：`GF2.py:323`、`GF2.py:332`（`MarketEnterFree`）、`PokeCard.py:848`——「check 一律 False」是既有先例，不是新發明。F-15：`ls GF2.sikuli/gf2-*.png` 無輸出（`o1-greps.txt` 末段），符合預期。

## §d 名稱

見 `o1-d-names.txt`（2026-10-18 00:04:20 重跑，每個名稱一列定義／匯入＋既有用法）：`Pattern`、`exists`、`sleep` 來自 `GF2.py:14` `from sikuli import *`；`time` 來自 `GF2.py:4` `import os,time`；`common` 來自 `GF2.py:11`；`common.write_log`＝`common.py:92`；`common.CapturePic`＝`common.py:199`；`common.run_flow`＝`common.py:748`（`detect_stage`＝`:733`）。附帶：`hover`／`wheel`／`Location`／`WHEEL_DOWN` 同樣來自 `from sikuli import *`（既有用法 `GF2.py:251-252`）。

## §e 讀碼 7 項（`libs/common.py`，本次工作階段逐段 `Read`）

- e1 `pic_click` 接受 `Pattern(...).targetOffset(...)`：`has_offset = "T:" in str(pic)`（`common.py:298`）；有偏移時 `_do_click` 走 `click(match)`、並寫 detail「Click ignoe random cause offset」（`:319-340`）。
- e2 `method="wait"` 找不到：`FindFailed` → 寫普通等級 `[pic_click][wait][time] Failed`、呼叫 `CapturePic`、回傳 `None`（`:389-408`）；成功回傳 match。
- e3 `method="exist"` 找不到：回傳 `reg.exists(...)` 的假值，只寫 detail「Not Found」；成功時 `_do_click` ＋ detail「Found」；例外回傳 `None`（`:370-383`）。
- e4 `random_click=False`：`if random_click and not has_offset` 才點隨機點，否則（含有偏移）走 `click(match)`，之後 `sleep(delay)`（`:319-340`；預設 delay 0.5 在 `:307-313`）。
- e5 `run_flow` 所有 `check` 為假：`detect_stage`（`:733-746`）回 -1 → 普通等級 `unknown stage`、呼叫 `recover()`、再偵測一次；仍 -1 → detail「unknown after recover, start from step 0」並從步驟 0 全跑（`:748-775`）。
- e6 `action` 回傳假值：寫 detail「<name> fail」並 `return False`（`:748-775`）；全部成功回傳 True。
- e7 `write_log`（`:92-111`）：`normal` 寫 `LogFile` 與 `LogDetailFile`、`detail` 只寫 `LogDetailFile`；例外只 print 不拋。`unknown stage` 為普通等級，會進主 log。

## §f 離線樣板比對

### f1 裁切規格
來源 `plans/gf2-dispatch-scroll-diagnostic-frame/evidence/obs-20261017/205336_DispatchScroll.png`（Java ImageIO＋像素掃描，不連遠端）。標題列外接框 x482–486／y309–338（標題文字 x500–612／y310–335）。實際裁切 x478,y306，142x36，中心 (549,324)，存為 `o1-template-candidate.png`（12492 bytes）。彈窗 X 圖形外接框 x1416–1447／y308–339；對話框 X 圖形外接框 x1373–1403／y247–278。`targetOffset(883,0)` 落點 (549+883, 324) ＝ (1432, 324)，在彈窗 X 外接框內。

### 比對工具（偏離 Contract 字面的地方登記為 F-20）
`java -cp …\SKL\sikulix.jar org.python.util.jython o1-match.py <樣板> <清單> <輸出>`（SikuliX 1.1.0），`Finder` 以路徑字串建構、`find(Pattern(tpl).similar(0.50))` 取最高分。正向對照：樣板對 `205336_DispatchScroll.png` 得 1.0000＠478,306＝裁切原點。

### f2（13 列）見 `o1-f2-match.txt`
有彈窗者：190003／190022／prev-1015-2327／prev-1016-0629／062740／062802＝0.9996＠478,306；205336／205355＝1.0000＠478,306。無彈窗者：185951＝0.5431、062727＝0.5376、205324＝0.5535、user-screenshot＝0.6064＠886,404（2560x1600，不同解析度）、062553＜0.50。皆 < 0.90。

### f2b（6 列）見 `o1-f2b-match.txt`
crop-milestones＜0.50、pre-0928＝0.5012、pre-0929-065112＝0.5023、pre-0929-211247＝0.5000、1791303854742＜0.50、template_selected_crop＜0.50。逐張開圖判斷皆無彈窗；皆 < 0.90。

### f3（432 列）見 `o1-f3-match.txt`
凍結清單 432 張（`o1-f3-sha256.txt`，2026-10-17 23:46:29）。結果列數：數值 219、`<0.50` 212、`VANISHED` 1、`UNREADABLE` 0、`SKIP-SMALL` 0（219＋212＋1＝432）。

≥ 0.90 的列共 4：`062740_DispatchScroll` 0.9996、`062802_DispatchClaimed` 0.9996、`205336_DispatchScroll` 1.0000、`205355_DispatchClaimed` 1.0000，位置皆 478,306；逐張 `Read` 開圖皆為真彈窗（物品詳情／複合建材），無誤配。

最高分前 10 名：
1. 1.0000 205336_DispatchScroll（真彈窗）
2. 1.0000 205355_DispatchClaimed（真彈窗）
3. 0.9996 062740_DispatchScroll（真彈窗）
4. 0.9996 062802_DispatchClaimed（真彈窗）
5. 0.6596 210647_BossWeeklyFail
6. 0.6592 064304_BossWeeklyFail
7. 0.6294 GirlsFrontlineCombatMoniFailCombatMoni
8. 0.6294 GirlsFrontlineCombatMoniFailMoniCombine
9. 0.6186 GirlsFrontlineWait_GetRewardPage.png_0728
10. 0.6186 GirlsFrontlineWait_GetRewardPage.png_0845

第 5 名以下與第 4 名的差距：0.9996 → 0.6596（0.34）；非彈窗最高分 0.6596，低於 0.90 門檻 0.24。

### f4 `_Dispatch*` 14 張（逐張開圖後對照分數）
f4 的 14 張＝凍結清單內 Detail 的 `_Dispatch*`，逐張開圖：4 張有彈窗（062740 0.9996、062802 0.9996、205336 1.0000、205355 1.0000，位置皆 478,306）、10 張無彈窗。判斷為「有」者分數皆 ≥ 0.95、位置與 f1 預期相差 0 px（≤ 2 px），**f4 滿足**。無彈窗者：062551＜0.50、062553＜0.50、062625／062655／062727＝0.5376＠664,437、205143＜0.50、205145＜0.50、205217／205253／205324＝0.5535＠1624,833（都是對話框內其他位置的低分偶然最佳匹配，< 0.90）。（obs-20261016-1859 內的 190003／190022 等 4 張有彈窗畫面不在 Detail，已在 f2 列出，不算入 f4。）

### f5
`062727_DispatchM355` ＝0.5376（對話框、無彈窗）、`062553_DispatchM31` ＜0.50，皆 < 0.90，逐張開圖確認無彈窗。**前提與 Contract 敘述有出入**：M31 兩張（062553、205145）是主畫面、沒有對話框，不是「同對話框」的對照（登記 F-19）。

### f6
工具與正向對照見上；全部 432＋13＋6 張皆以同一工具跑。`UNREADABLE` 0 筆；`SKIP-SMALL` 0 筆；`VANISHED` 1 筆（F-22）。

## §g `agent/AGENT.md` §2 P1–P3、§3 規則 1–8（共 11 項）

| 項 | 適用？ | 判斷 |
|---|---|---|
| P1 GF2 執行中不得編輯 | 適用 | 編輯前後各量一次 java/javaw CommandLine；目前（00:04:50）無 `-r ..\GF2` 行程（§i3） |
| P2 空白 IDE | 適用 | PID 11052（自 10-16 13:57 起，無 `-r`）存在；不終止、不碰 |
| P3 他人未 commit 修改 | 適用 | `git status`（§i5）有 GF2.html、utility$py.class 等他人／既有修改；本案只動 GF2.py 與新 PNG，且不 commit 它們 |
| 規則 1 禁 `git add -A`／`.` | 適用 | 只用 pathspec |
| 規則 2 不「修」檔尾工作切換註解區 | 適用 | 編輯範圍在 `GF2.py:246-255`＋模組函式插入點，不碰檔尾 |
| 規則 3 `pic_click` 是唯一點擊入口、禁硬編碼 `click(Location)` | 適用 | 新流程不新增寫死座標的點擊；彈窗 X 用 `pic_click(Pattern(...).targetOffset(883,0))`；既有 `hover(Location(960,560))` 非點擊、逐字保留（F-4 沿用） |
| 規則 4 不做遠端探測 | 適用 | 全程離線（讀碼、離線比對、stub、Jython 編譯） |
| 規則 5 `common.py` 唯讀 | 適用 | 不改 |
| 規則 6 commit／push 先問 | 適用 | `GF2.py`、新 PNG 不 commit、不 push，回報時問使用者 |
| 規則 7 無遊戲內證據不宣稱修復／驗證 | 適用 | Evidence 與 STATE 不寫「已修復」「已領取」 |
| 規則 8 `method="wait"` Failed 是真問題，不改成 exist | 適用 | 里程碑點擊、彈窗 X 都用 wait；確認鍵維持原本的 exist，不改動 |

## §h `sikulix-maintain-checklist.md` 11 組

| 組 | 適用？ | 一句理由 |
|---|---|---|
| 1 Contract 修復的程式碼註解紀律 | 適用 | 新程式碼用單行 plan 指標註解（plans/gf2-dispatch-milestone-state-flow）；GF2 `agent/PROJECT.md` 無修復索引表＝前案 F-6 沿用，defer |
| 2 detect_stage check-fallback 導致步驟被呼叫兩次 | 適用 | 每個步驟都有明確 `"check": lambda: False`，不省略 check，所以不會 fallback 到 action；參數只放在 action |
| 3 精準度優先於延長 timeout | 適用 | 樣板精準度用 f2～f4 離線驗證；未延長任何 timeout |
| 4 `find` 與裸 `exists` | 適用 | 彈窗探測是「條件探測」不是預期出現，用裸 `exists`；預期出現的點擊維持 `wait` |
| 5 多個症狀分開記錄 | 適用 | M31 主畫面事實（F-19）、彈窗來源未知（F-1）、領取鈕可見性未知（F-5）各自一筆，不合併 |
| 6 HEAD 快照隔離 | 不適用 | 本案不 commit `GF2.py` |
| 7 使用者範例碼的出處 | 不適用 | 使用者未提供程式碼範例 |
| 8 簡化≠減少 FLOW state | 適用 | 8 個步驟各自獨立，不合併 |
| 9 Pattern 1 成功後單次確認閘 | 不適用 | 無此型態 |
| 10 跨帳號長呼叫佔用主迴圈 | 不適用 | 單帳號 GF2 |
| 11 Pattern 2 `find` 誤套進多 click | 適用 | Claim 步驟維持真的會點擊的 `exist`；沒有把 `find` 套進多 click 情境 |

## §i 其他 5 項

- i1：已 `Skill("game-sikulix-index")`（本工作階段稍早載入）。
- i2：`ListAgents`（2026-10-18 00:04）同儕 5 個：Nikke 日誌檢查與失敗記錄 [2595e1]、game-scheduler.ps1 版本分岔同步 [c1850d]、Pokecard 遊戲自動化確認 [d92f54]、Ankulua-gf 專案新增 [33278c]（皆 idle）、Pokecard 遊戲自動化確認 [df867f]（Remote Control，offline）。沒有 GF2 專案的同儕。佐證：`GF2.py` mtime `2026-10-16 11:09:01`、sha256 仍等於基線 `a072bfe9…3f5ac`（`o1-i5.txt`），沒有他人改動。
- i3：閘門快照 `o1-i3-i5.txt`（00:04:50）：java/javaw 只有空白 SikuliX IDE PID 11052（無 `-r`）；含 `-r ..\GF2` 的行程 0 個；`RemoteRun_lock.txt` 不存在。對照基線時快照（`o1-gate-baseline.txt` 23:41，有 Nikke、Ankulua 的 run 與鎖檔 `lock`）——當時也沒有 GF2。
- i4：基線 `o1-gate-baseline.txt`、`GF2.py.before`（33644 bytes）、`GF2.diff-U0.before`（12 hunk）、CR=0／LF=785／TAB=0、sha256 `a072bfe9566385cab910c3ef1fa7851259f62817934cd94db7819651dcd3f5ac`，與起草值相符。
- i5：`git status --short -- GF2.sikuli libs` 輸出 `o1-i5.txt`：M GF2.html、M GF2.py、M libs/utility.sikuli/utility$py.class、13 個未追蹤 PNG（含 SpecialEnter1.png）；與基線相同。

## Findings 與 disposition

| # | 內容 | disposition |
|---|---|---|
| F-1 | 彈窗在診斷部署前（10-15 23:27、10-16 06:29）已出現，來源步驟未知；本案以分階段偵測＋存幀取得證據，不編因果 | accept |
| F-2 | `check` 一律 `lambda: False`，行為上是「順序步驟＋依畫面條件動作的彈窗步驟」，是 `MarketEnterFree` 先例的弱型態 | accept |
| F-3 | 只新增 1 張標題樣板、關閉鈕用 `targetOffset` 相對定位 | accept |
| F-4 | 離線比對不等於實機，無法證明零誤配（f3 432＋f2 13＋f2b 6 張內，≥ 0.90 者皆為真彈窗；最高非彈窗 0.6596） | accept |
| F-5 | 彈窗關閉後領取鈕是否可見未知，本案不點捲動後的領取鈕 | accept |
| F-6 | 滾輪經遠端桌面是否有效沒有證據、steps=3 為估計值（沿用） | accept |
| F-7 | `GF2.py` 有 12 個既有未 commit hunk、新 PNG 為未追蹤檔，本案都不 commit | accept |
| F-8 | 需新增 2 個模組層函式（`DispatchPopupClose`、`DispatchScrollDiag`） | accept |
| F-9 | `unknown stage` 每個里程碑 1 行進主 log（每輪 4 行）；後續 log review 視為預期輸出 | accept |
| F-10 | 每個里程碑多 4 次 `exists(…, 1)`，每輪約多 16 秒 | accept |
| F-11 | `agent/PROJECT.md` CODE INDEX 行號過時（沿用前案 F-5） | defer（不在 targets） |
| F-12 | 新增「點彈窗自己的 X」這個新點擊，授權範圍依 Contract 開頭裁示：使用者回答「能夠確實把遊戲任務完成就可以了」，未逐字選選項，採「偵測並關閉」是推論；退路 `do_close=False`；folder mode 下次啟動即生效 | accept（回報明確告知並問一次） |
| F-13 | `_DispatchScroll`／`_DispatchClaimed` 畫面因彈窗提早關閉而改變，不可與前 3 輪等同比較 | accept（item 追加節寫明） |
| F-14 | 同 F-2 的弱型態是刻意取捨（沒有可靠的「已完成」正向標記） | accept |
| F-15 | PNG 命名 `gf2-itemdetail-title.png`；`GF2.sikuli/gf2-*.png` 目前無檔，本檔是第一個 | accept |
| F-16 | 其他物品彈窗的寬度與 X 位置沒有證據，`targetOffset(883,0)` 只用複合建材彈窗驗證 | accept |
| F-17 | `_DispatchPopup` 存幀檔名不含階段，同一秒兩次存幀會被覆蓋；以 log 行為準 | accept |
| F-18 | **Contract 缺陷**：O2 (4)「落點距對話框 X > 100 px」在幾何上不可能滿足（落點距對話框 X 中心約 75 px、距其外接框約 54 px）。以 `contract-amend:` commit 加「修訂記錄」，改為「落在彈窗 X 外接框內且在對話框 X 外接框外，並記實測距離」 | fix（contract-amend） |
| F-19 | (f5) 前提有誤：M31 兩張（062553、205145）是主畫面、沒有對話框；與 M355「同對話框」的描述不符。不編因果，只登記事實 | accept |
| F-20 | 比對工具 `Finder` 以路徑字串建構，不是 Contract 寫的 `BufferedImage`；結果等價（正向對照 1.0000） | accept |
| F-21 | (f3) 首次執行因 `IIOException` 未被 `except Exception` 接住而提前結束（差 1 張）；補跑剩餘檔案後 432 列完整 | accept |
| F-22 | 凍結清單中 `GirlsFrontlineWait_Team9.png_2347.png`（GF1 Nox 1280x720，Ankulua 檔）在凍結後消失，記為 `VANISHED`，仍計入 checked；與 GF2 無關 | accept |
| F-23 | 工具備註：`D:\Tools\sikulixide-2.0.5.jar` 的 `Finder` 報「System must be 64-Bit」，改用 `SKL\sikulix.jar`（1.1.0）；2.0.5 只用於純 Jython 編譯測試與 ImageIO 裁切 | accept |
| F-24 | `o1-gate-baseline.txt` 第一次 `git diff` 用錯相對路徑（hunks=0），已從工作樹根目錄重跑得 hunks=12；檔內兩次嘗試都保留 | accept |
| F-25 | （O2 時發現）凍結清單中 `GirlsFrontlineWait_Team1.png_0002.png`（GF1 Nox 1280x720）在 O1 與 O2 之間被 `push-log.ps1` 歸檔到 NAS `Record\Detail\`，O2 重跑時原路徑記為 `VANISHED`（f3 現為 2 筆 VANISHED）；O1 當時分數 0.6049 @ (1059,151)，改比對 NAS 副本得 0.6049 @ (1059,151)（`o2-f3-nas-team1-match.txt`），與 GF2 無關 | accept |

所有 findings（F-1～F-25）皆有 disposition；F-18 為 fix（走 `contract-amend:`），其餘 accept／defer。
