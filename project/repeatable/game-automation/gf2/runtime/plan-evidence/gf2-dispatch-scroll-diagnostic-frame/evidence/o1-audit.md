# O1 稽核（2026-10-16 執行）

原始指令輸出：`o1-greps.txt`（a1/a2/g1–g4/b/c 原文）、`o1-gate-baseline.txt`（閘門、基線、status）、`GF2.py.before`（整檔複本）、`GF2.diff-U0.before`（基線 diff，12 個 hunk）。grep 一律在 `<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new` 下以 Git Bash 執行。

## 計數（checked）

| 項 | 預期 | 實際 | 備註 |
|---|---|---|---|
| a1 `wheel(` | 6 | 6 | 與預期同一組列；`GF2.py` 0 列 |
| a2 `hover(` | 8 | 8 | 與預期同一組列 |
| g1 import | 2 | 2 | `:4 import os,time`、`:14 from sikuli import *` |
| g2 `sleep(` GF2.py | 22 | 22 | 見 o1-greps.txt |
| g3 `Location(` common.py | 4 | 4 | `:327 :335 :530 :536` |
| g4 `WHEEL_DOWN` | 5 | 5 | 與 a1 的 WHEEL_DOWN 列相同 |
| b 迴圈全文 | 1 | 1 | o1-greps.txt `### b` |
| c | 6 | 6 | 見下 |
| d | 11 | 11 | 見下 |
| e | 5 | 5 | 見下 |
| f | 11 | 11 | 見下 |
| **合計** | 81 | **81** | 6+8+2+22+4+5+1+6+11+5+11 |

預期值與實際輸出全部相符，沒有因為預期不符而新增的 finding。

## (a1) 分類（6 列，皆為參考用／accept）
1. `Nikke.py:1171` `wheel(WHEEL_DOWN, SCROLL_STEP)` — 參考用（Nikke 的捲動清單）
2. `Nikke.py:1227` 同上 — 參考用
3. `PokeCard.py:570` `wheel(WHEEL_DOWN, SCROLL_STEP)`（前面 `:566 hover(m)`）— 參考用
4. `PokeCard.py:798` `wheel(WHEEL_UP, 40)`（前面 `:797 hover(m)`）— 參考用
5. `PokeCard.py:800` `wheel(WHEEL_DOWN, 30)` — 參考用
6. `PokeCard.py:813` `wheel(WHEEL_DOWN, 10)`（前面 `:812 hover(m)`）— 參考用
結論：「先 hover 再 wheel」是 PokeCard 既有慣例（566→570、797→798/800、812→813）；Nikke 兩處用 `wheel` 前的移動方式不同，不影響結論。`GF2.py` 0 列 `wheel(`，符合預期（本案是首次在 GF2 使用）。

## (a2) 8 列逐列
`ClaudeAllowOnce.py:7`、`:14`（`hover(Location(10, 10))`，既有 `hover(Location(...))` 寫法）；`GF2.py:374`、`:383`、`:738`（`hover("<png>")`，GF2 已使用 hover）；`PokeCard.py:566`、`:797`、`:812`（`hover(m)`）。

## (g) 名稱可用性
- g1：`import os,time`（`GF2.py:4`，提供 `time`）與 `from sikuli import *`（`GF2.py:14`，提供 `wheel`、`WHEEL_DOWN`、`hover`、`Location`、`sleep`）。2 列。
- g2：`sleep(` 在 GF2.py 已用 22 處（如 `:87`、`:93`、`:145`、`:181`）。
- g3：`Location(` 在 `common.py` 已用 4 處（`click(Location(...))`、`start = Location(`）。
- g4：`WHEEL_DOWN` 在 Nikke／PokeCard 已用 5 處。
注意：`:4` 的 import 縮排為 4 空格（在 try 區塊內），`:14` 同為 4 空格；模組層級用法與本案的函式內用法同一作用域規則，不構成問題。

## (b) 迴圈全文
見 o1-greps.txt `### b`（檔案第 229–256 行）。迴圈體縮排 12 空格；`:249` 為確認鍵 `common.pic_click("1764694778770.png", sec=10, method="exist", delay=3)`，`:250` 為 `GetRewardClick()`，`:251` 為 `_DispatchClaimed`，`:255` 為 `BackTitle()`，`:256` 為 `savelog 'Operations room end'`（用 grep -n 另行核對，sed 229-256 的末行即 `:256`）。插入點確認：`:249` 之後、`:250` 之前。確認鍵樣板 `1764694778770.png` 實際開圖＝文字「領取」（55x27）。

## (c) 6 項：捲動對話框後行為是否改變
開圖確認 4 張 GetRewardClick 樣板皆為提示文字：
- c1 `1753837175128.png`（170x36）＝「點擊空白處關閉」：對話框內列表捲動不影響此提示文字的位置；行為不變。
- c2 `1753840890885.png`（184x27）＝「點擊任意位置繼續」：不是列表內容；行為不變。
- c3 `1754361946024.png`（235x29）＝「點擊螢幕任意位置繼續」：同上。
- c4 `1765280699141.png`（203x28）＝「點擊螢幕任意位置繼續」（另一版）：同上。
- c5 `_DispatchClaimed`（迴圈後存證）：僅拍畫面；對話框若仍開著，畫面會與既有輪次不同（拍到的是捲動後的對話框或被 BackTitle 前的畫面），屬可預期的證據差異，不是流程變化。
- c6 `BackTitle()`（`:141-169`）11 個 png 樣板逐一開圖：`1758791257304.png`（三角形圖示 36x42，BackTitle 開頭先 exist 點擊）、`1763977167769.png`（84x15 的小字文字裁切，內容在縮圖上無法辨識，similar 0.90）、`1753837251289.png`（「戰役推進」255x65，title check）、`1753847651417.png`（齒輪圖示 31x33，title check）、`1764217243900.png`（「活動層」105x36，title check）、`1753837333869.png`（「<」返回箭頭 31x41）、`1753947942083.png`（「<」返回箭頭 40x45）、`1755150371864.png`（「<」返回箭頭 31x41，similar 0.85）、`1753837222969.png`（「X」36x42，活動公告 X）、`1753839090102.png`（「X」40x38，每日要務 X）、`1766018300684.png`（「開啟遠航巡航」159x30 橫幅）；另含 `EnterGame()`／`LoginCheck()`／`GetRewardClick()`／`FinishMission()` 呼叫。判斷：全部是 UI 外框／標題／返回／關閉元素，不是「本週派遣收益」對話框列表內容；捲動只改變列表內列的位置，不會讓這些樣板新增或消失匹配。「<」箭頭與「X」若匹配到對話框自己的關閉元件，其效果是關閉對話框，與 BackTitle 的既有目的一致。無法在不實機的情況下證明零誤配，登記為殘餘風險（見 F-1 同類，accept）。

## (d) sikulix-maintain-checklist 11 組
1. Contract 修復註解紀律：適用。新行註解為單行指標 `# plans/gf2-dispatch-scroll-diagnostic-frame（2026-10-16）：捲動後存證`；子點 3（PROJECT.md 的「Contract 修復索引」表）GF2 的 `agent/PROJECT.md` 沒有這張表（grep `修復索引` 0 列），登記 F-6。
2. detect_stage check-fallback：不適用（GF2 沒有 FLOW 的 check/action 結構，且本案不改函式）。
3. 精準度優先於延長 timeout：不適用（本案沒有 pic_click 失敗修法，也沒延長 timeout）；只是存證。
4. 預期出現用 find：不適用（沒有新增檢查點／探測）。
5. 多症狀分開記錄：適用。本案只對應「25 領取失敗」一個症狀，且假說明確標示未驗證，沒有與其他症狀合併敘述。
6. HEAD 快照隔離：不適用（本案不 commit `GF2.py`，工作區 12 個既有 hunk 原樣保留）。
7. 使用者範例先查出處：不適用（沒有使用者提供的程式碼範例；寫法依據是 codebase 既有 hover＋wheel 慣例，已 grep 確認）。
8. 簡化≠減少 state：不適用（沒有簡化或合併 FLOW）。
9. Pattern 1 成功後單次確認閘：不適用（沒有改 BackTitle 或確認閘）。
10. 跨帳號長呼叫佔用主迴圈：不適用（GF2 單帳號；新增只有 hover＋wheel＋sleep(1)＋存圖，約 1–2 秒）。
11. Pattern 2 find 誤套多 click：不適用（沒有新增 click）。

## (e) 5 項
- e1：本 session 已載入 `game-sikulix-index` skill（context 內有其內容）。
- e2：`ListAgents` 輸出：本 session＝GF2 日誌失敗記錄 [b07a7e]；同儕＝Nikke 日誌檢查與失敗記錄 [2595e1]（idle）、Ankulua-gf 專案新增 [33278c]（idle）、Pokecard 遊戲自動化確認 [df867f]（Remote Control，offline）。沒有其他 GF2 session；`git status` 顯示 `GF2.sikuli/GF2.py` 為 `M`（即基線 12 個 hunk，起草至今未變，sha256 見 o1-gate-baseline.txt）。
- e3：閘門快照（`o1-gate-baseline.txt`）：java／javaw 行程 5 個——空白 SikuliX IDE PID 16184（無 `-r`，依 AGENT P2 不擅自終止）、`-r ..\Nikke.sikuli`（PID 16732、14960）、`-r ..\Ankulua.sikuli`（PID 20688、18544）；**沒有任何 `-r ..\GF2`**。`RemoteRun_lock.txt` 存在，內容 `lock`（持有者由行程判斷＝Nikke／Ankulua 其一，非 GF2）。
- e4：基線：`GF2.py.before` 整檔複本；`GF2.diff-U0.before` 12 個 hunk（`@@ -36`、`-38`、`-40,3`、`-44`、`-46`、`-48,3`、`-233,3 +233,19`、`-237,3 +253,2`、`-297`、`-304`、`-376`、`-405`）；CR=0、LF=780、TAB=0；sha256 `9a7c5aace6abb91f4886d1f35985f0817f2a622be5a2fa0e95800871a62c0df5`。
- e5：`git status --short -- GF2.sikuli libs`：`M GF2.sikuli/GF2.html`、`M GF2.sikuli/GF2.py`、`M libs/utility.sikuli/utility$py.class`，以及 13 個未追蹤的 png（`?? GF2.sikuli/*.png`）。都是既有項目，本案不碰。
註：第一次執行 `git status` 時用了錯誤的 pathspec（`Sikulix.dota.v1.4/Sikulix-new/...` 與 cwd 重疊）而報 `could not open directory`，已改用相對 cwd 的 pathspec 重跑（輸出如上，也寫入 `o1-gate-baseline.txt` 尾端）。

## (f) AGENT.md §2 P1–P3 與 §3 規則 1–8（11 項）
- P1 GF2 是否在跑：適用。已查（e3）沒有 `-r ..\GF2`；編輯後會再查一次（O2 (6)）。
- P2 空白 SikuliX IDE：適用。PID 16184 存在；不是 GF2 run，不終止、不詢問（本案不需要終止它）。
- P3 工作區他人未 commit 變更：適用。`GF2.py` 有 12 個既有 hunk 與 GF2.html 等；本案不 add／commit GF2.py，只動 workflow-backup 文件，pathspec。
- 規則 1 禁止 `git add -A`／`.`：適用，一律 pathspec。
- 規則 2 檔尾任務切換註解不要修正：適用，本案不動檔尾（只在 `:249` 與 `:250` 之間插入）。
- 規則 3 `pic_click` 是唯一點擊入口、禁止寫死 `click(Location)`：判斷＝不違反字面（`hover` 與 `wheel` 不是 click，且沒有新增任何點擊），但新行 `hover(Location(960, 560))` 是寫死座標；登記 F-4（accept，診斷用途，沒有樣板圖可當錨點）。
- 規則 4 不要用即時探測腳本連遠端：適用。本案是部署到排程的被動存證，不連遠端、不跑探測。
- 規則 5 `common.py` 共用：適用。不改 `common.py`（只讀其 `CapturePic` 截斷行為）。
- 規則 6 commit／push 前先問使用者：適用於 `GF2.py`（不 commit、不 push，結尾問使用者）；workflow-backup 文件 commit 依使用者既有「commit 是備份、不要問」指示。
- 規則 7 修復宣稱要有畫面證據：適用。所有新增文件不寫肯定句的「已修復／已領取」，O3 (3) 逐命中檢查。
- 規則 8 `method="wait"` Failed 不改 exist：不適用（本案沒有動 `method=`）。

## Findings 與 disposition
- F-1 滾輪經 Chrome 遠端桌面是否有效沒有證據 → accept（若沒捲動，`_DispatchScroll` 會與 `_DispatchM355` 相同，另案換拖曳）。
- F-2 捲動 steps=3 是估計值 → accept。
- F-3 `GF2.py` 有 12 個既有未 commit hunk、本案不 commit → accept。
- F-4 `hover(Location(960, 560))` 用絕對座標而不是樣板圖錨點 → accept（對話框沒有樣板圖；診斷用途；非點擊）。
- F-5 `agent/PROJECT.md` CODE INDEX 行號過時（例如 LivingRoom 標 190、實際 191）→ defer（不在本案 targets）。
- F-6 GF2 的 `agent/PROJECT.md` 沒有「Contract 修復索引」表（checklist 群組 1 子點 3）→ defer（不在本案 targets；前一次存幀案同樣沒有）。
- F-7 BackTitle 的「<」「X」樣板在捲動後的對話框是否可能誤配，無法在不實機下證明 → accept（效果即使匹配也是關閉對話框，與 BackTitle 目的一致；且下一輪真實輪次的 log 與 `_DispatchClaimed` 可觀察）。
