# O1 稽核報告（2026-10-07）

執行環境：offline（SikuliX Finder 只讀截圖檔），P1 檢查（無任何 java/javaw 程序）於開始前與全掃前各做一次，皆為空。所有腳本與複本在 scratchpad `o1/`（中性檔名），腳本副本存本資料夾 `o1-tool-*.py.txt`。

**checked：11/11 子項全數核對；(2) 21/21 組（15 對照＋6 新基準）；(4)(5)(6)(8) 7/7 張；(7) 242/242 張；(11) 11/11 組清單＋11/11 項 AGENT.md。**

## (1) 程式與出現處
`git --git-dir=<GIT-DATA-ROOT>/game-automation.git --work-tree=… grep -n MarketEnterFree`：共 14 處／4 檔 — `GF2.sikuli/GF2.py`（活碼）4 處（297 定義、375 註解、376 Week、378 Daily）；`GF2.sikuli/GF2.html` 4（IDE 產物）；`_archived/residual-copies/` 的 `.py` 3＋`.html` 3。`1783304109419`：`GF2.py:376`、`GF2.html:445` 共 2 處。活碼 `.py` 中 `MarketEnterFree` 只被 `Market()` 呼叫（與預期 4 處完全一致），Week free 圖檔只出現 376 一處。重讀 `GF2.py:286-321, 366-387`，與 Background 逐行一致（`check: lambda: False`、`action: pic_click(Item, sec=14, method="wait", delay=3)`、`Market()` 372-378）。無差異。

## (2) 21 組離線比對（`o1-2-match21-result.txt`）
7 張截圖 × 3 既有樣板全重跑（similar 0.45、前 4 名、3 位小數、座標）。標籤對照（以 7 張 sha256 前綴＋檔名確認）：s_1001_tier→1001_113018_tier-selected、s_1004_tier→1004_072349_tier-selected、s_1005_landing→1005_222239_landing、s_1005_period→1005_222300_period-tier-has-dot、s_1006_landing→1006_070408_landing；新增 s_1004_landing→1004_221004_landing、s_1005_rdp→1005_081926_landing-with-rdp-dialog。
- 15 組對 `offline-match-result.txt`：`sort|comm` 逐行比對，**15/15 完全相同，無差異**。
- 6 組新基準：s_1004_landing 與 s_1005_rdp 各 3 組，最佳「臻品」分 0.739@(140,177)／0.740@(140,177)，與其他 landing 畫面同型。
- 活檔樣板 sha256：`GF2.sikuli/1783304109419.png` = `DAF60F3B…368E` = 證據資料夾 `template_1783304109419_tier.png`（同一檔）；週期 `1753839431793.png` 6DE63B5C…、品質 `1753839324111.png` 69CD282F…。

## (3) 12/12 基準重算（`o1-3-weekfree-recount.txt`）
09-30～10-06 主 log（09-30～10-05 取 NAS `OldData\00 Old Game Log\Record\`，10-06 取本機）逐筆列出：N＝**13**（09-30:1、10-01:2、10-02:3、10-03:1、10-04:2、10-05:2、10-06:2），`No free items found.`＝**13/13**，`Complete`＝0。**與 item 記載的 12 次不符（差 1）**：item 少算一筆，最可能是 10-02 三輪（06:42/07:32/21:41）漏了一輪；結論（全數失敗）不變。依 O1(3) 規則：在 evidence 更正，item 記載於寫回時一併更正，**不影響 O2**。

## (4) 新樣板裁切與判別力
來源 `1001_113018_tier-selected.png`，裁 x=620,y=140,w=210,h=43（臻品禮包分頁文字＋淺灰底＋底部橘色底線；排除右上角驚嘆號，badge 像素範圍 x840-858,y133-152）。已用 `Read` 開放大圖確認內容為「臻品禮包」四字＋橘線，無驚嘆號。樣板檔 `1791303854742.png`（11623 bytes，sha256 `e9f17373…bf95`）。
7 張整張比對最佳分（`o1-4`/`o1-5`）：1001 = 1.00000@(620,140)（裁切來源，自比）；1004_072349 = **0.99907**@(620,140)（獨立已選中）；1005_222300（週期選中、臻品未選）= **0.91534**@(1120,140)（是「週期禮包」分頁，另一個選中分頁，非臻品格）；1004_221004 landing 0.406、1005_081926 rdp 0.580、1005_222239 landing 0.581、1006_070408 landing 0.494。
**已知限制（如實）**：已選中獨立樣本僅 1004 一張；兩張已選中都是點擊後才拍；難負樣本（臻品未選＋另一分頁選中）獨立數 =1（1005_222300），其餘為易負樣本（精品推薦首頁）。

## (5) 樣板相似度判定
規則：S ≥ 最高非選中分＋0.05 且 S ≤ 1004 分－0.03。5 位小數：最高非選中 = 0.91534（1005_222300 的週期分頁，**全螢幕**比對所得）→ S ≥ 0.96534；1004 = 0.99907 → S ≤ 0.96907。**窗口存在但只有約 0.0037 寬**：S ∈ [0.966, 0.969]，選 **S = 0.967**。重裁次數 0／3（未使用）。
補充（不改變選定）：該 0.915 命中在 x=1120（週期分頁），在 O2 實際探測的 Region 內並不存在；Region 內非選中畫面對此樣板 floor 0.20 無任何命中（`o1-8b`），已選中 1001/1004 均 ≥0.999，所以實際探測的分離度遠大於全螢幕規則算出的窗口。窗口窄是這條規則採全螢幕算分的結果，**仍列為風險**：若日後樣板圖或遊戲 UI 微調使已選中分數降到 0.967 以下，探測會假陰性並退回 Region 內 `wait`（如實 Failed），不會誤點。

## (6) 驚嘆號合成測試（`o1-6`）
把 1005_222300 臻品分頁右上角橘色驚嘆號（x836-862,y129-157 矩形，範圍經 `Read` 放大圖確認）貼到 1004_072349 同位置：分數 **0.99907 ≥ S**（通過）。額外壓力測試（超出 Contract）：矩形擴到 x822-862，覆蓋樣板右側 8 欄、貼入未選中暗色像素：0.91767 < S。此壓力情境是人為把暗色分頁像素蓋進選中分頁灰底，真實畫面不會發生（驚嘆號在 x840 以右），僅記錄樣板邊緣靈敏度。

## (7) 非 Market 負樣本全掃（`o1-7-detail-png-list.txt`、`o1-7-scan-v1.txt`）
`Ankulua\0AutoLog\Detail\*.png` 實際枚舉 **242** 張（勘查時 243，差 1 為檔案輪替）；用新樣板整張比對（floor 0.80）：**掃了 242/242 張，分數 ≥ S(0.967) 的命中 0 張**。floor 0.80 以上僅 1 張：`214615_P(1753839451945.png` 0.91528@(1120,140)＝一張 Market ClaimFree find 失敗截圖，週期分頁選中，與 (4) 的 0.915 同型、低於 S，不是誤判。ERR 0。

## (8) Region 決定
分頁格：已選中樣板位置 (620,140)＋210×43；未選中「臻品」樣板（49×29）位置 (691,144)；左鄰「新手禮包」格止於 x≈607、右鄰「重逢禮遇」格起於 x≈867。決定 **`Region(612,130,250,60)`**（x612-862, y130-190），兩種狀態都完整落在內。
舊「臻品」樣板（`1783304109419.png`）限制在該 region（裁 region 影像後比對，`o1-8`）：未選中 1005_222300 = **0.99913** ≥0.95 ✓（region 相對座標 (79,14)＝螢幕 (691,144)）；已選中 1001/1004 = 0.534/0.534（<0.7 ✓，舊樣板在選中分頁上比不到，這正是需要探測樣板的原因）；4 張精品推薦首頁（1004_221004、1005_081926 含 RDP、1005_222239、1006_070408）floor 0.30 **無任何命中（<0.7 ✓）**。（1005_222300 region 內另有次佳 0.712@(125,15)＝同一分頁文字內的別位置，`wait` 取最佳匹配 0.999，無影響。）

## (9) `pic_click`／`run_flow` 狀態矩陣
讀 `common.py`：`pic_click` 219-408（`reg = SCREEN if region is None else region` @278；wait 走 `reg.wait(target, sec)` @391；只 catch `FindFailed` @397；失敗 `write_log("[pic_click][wait][t] Failed: …")` + `CapturePic` + `return None` @399-408；成功 `_do_click(m)` 後回傳 `m`）；`detect_stage` 733-746（逆序呼叫 `step.get("check", step["action"])`）、`run_flow` 748-775（`if not step["action"](): return False` @772）。
因兩個 `check` 恆 False：兩次 `detect_stage` 都回 -1 → `recover()=MarketEnter()` 必跑 → 從步驟 0 全跑。故 `recover()` **前**的畫面不影響 `Enter_ItemTab`（只影響 `MarketEnter()` 本身，未改動）。探測在 `action` 內，一定在 `recover()` 之後；**不在 `check` 內**，不重蹈 09-19 教訓。`recover()` 後狀態矩陣：

| recover() 後畫面 | 探測 `Region.exists(sel,3)` | `Enter_ItemTab` action 結果 | 後續 | 預期 log |
|---|---|---|---|---|
| 臻品已選中、分頁列已渲染 | 命中（≥0.999） | 回傳 Match（真值），**不點** | ClaimFree 跑 | `Complete market daily buy` 或 `No free items found.`（截圖＝臻品頁） |
| 臻品未選中（如預設別的分頁）、已渲染 | 3 秒未命中 | Region 內 `wait` 找到真分頁 0.999 → 點 → 回傳 Match | ClaimFree 跑 | 同上 |
| 分頁列未渲染，3 秒內渲染成已選中 | 渲染後命中 | 同第 1 列 | 同 | 同 |
| 分頁列未渲染，3 秒內渲染成未選中 | 3 秒未命中 | `wait` 最長 14 秒等渲染完，Region 內只有真分頁 → 點 | 同 | 同 |
| 分頁列延遲 >3 秒且渲染成已選中 | 探測錯過 | Region 內 `wait` 比不到（已選中分數 0.534）→ 14 秒 FindFailed → `[pic_click][wait] Failed`＋`CapturePic` → 回 None → run_flow False | ClaimFree 不跑 | `No free items found.`＋Failed 行（**如實 RED，O3 規則**；已列為接受邊角）|
| 精品推薦首頁（無分頁列）持續 | 未命中 | Region 內 `wait` 14 秒 FindFailed（Region 內無命中）→ Failed＋截圖 → None | 同上 | 同上；**不會再點到左側「精品推薦」** |
| 其他畫面／彈窗 | 未命中 | 同上 | 同上 | 同上 |

接受邊角：(a) 渲染 >3 秒且已選中 → Failed（可見）；(b) 未選中路徑多花 3 秒；(c) Region 內 `wait` 命中真分頁時 `_do_click` 已點，之後 ClaimFree 自己再驗證。

## (10) 成因假說
H1（點擊當下臻品已選中，真分頁比不到，`wait` 命中左側「精品推薦」0.74~0.75）、H2（分頁列未渲染，`wait` 先命中左側選單 0.74 後才渲染）。反證：10-01、10-04 早上 Fail 截圖是 Week free 結束後才拍、畫面為臻品已選中且精品推薦沒高亮，顯示該兩天點擊命中真分頁（0.999）、預設分頁當時不是臻品；10-04 晚上起畫面狀態為何改變無證據。**「點擊當下已選中」沒有直接證據，本修法對 H1/H2 兩個假說都有效（Region 排除左側選單；探測吸收已選中；`exists(…,3)`/`wait 14` 吸收渲染延遲），不宣稱成因已證實。**

## (11) 規則與清單核對
**`sikulix-maintain-checklist` 11 組：**
1. 註解紀律 — 適用：O2 只留一行 `# plans/gf2-market-weekfree-tier-selected-check（2026-10-07）：…`；`gf2/agent/PROJECT.md` 的 Contract 修復索引於寫回時補（commit hash 待日後 commit）。
2. check-fallback — 適用：`check` 維持 `lambda: False`，新參數只進 `action`。
3. 精準度優先 — 適用：修法本身就是樣板精準度（Region＋探測樣板），不延長 timeout。
4. 裸 `exists` 探測／`region=` — 適用：探測是常態性探測，用 `Region(...).exists`（Region 物件），`region=` 傳 Region 物件而非 tuple。
5. 症狀分開記 — 適用：派遣獎勵另案、不併入。
6. HEAD 快照隔離 — 適用但延後到日後 commit `GF2.py`（本次不 commit，工作區有使用者 WIP）。
7. 範例找真實出處 — 不適用：本次沒有使用者提供程式碼範例（修法來自 item 診斷與既有 `MarketEnterFree`）。
8. 簡化≠合併 state — 不適用：沒有簡化或合併 FLOW 步驟，step 數維持 2。
9. Pattern 1 確認閘 — 不適用：非 `BackTitle` 型成功後確認閘。
10. 跨帳號長呼叫 — 不適用：GF2 單帳號。
11. Pattern 2 `method="find"` 誤套多 click — 不適用：未新增鏈式 find；ClaimFree 鏈原封不動。

**`agent/AGENT.md` P1-P3＋規則 1-8＝11 項：**
- P1 — 適用：O1 兩次檢查無 java/javaw；O2 改檔前同命令序列再檢。
- P2 — 適用：同一指令（java|javaw）輸出為空＝無空白 IDE。
- P3 — 適用：工作區有他人未 commit 變更（見下）；本次只動 `GF2.py` 指定區段＋新增一張 png，不碰其他。
- 規則 1（禁 `git add -A`）— 適用：本次不 add 遊戲 repo；workflow-backup 側用明確 pathspec。
- 規則 2（檔尾註解不修）— 適用：不動檔尾任務切換註解區塊。
- 規則 3（`pic_click` 唯一入口）— 適用：點擊仍走 `common.pic_click`，探測為非點擊的 `Region.exists`。
- 規則 4（不連遠端）— 適用：全程離線截圖／stub，驗證靠被動等排程。
- 規則 5（`common.py` 唯讀）— 適用：改動前 sha256 `fd26317e…0fec`，O2 驗證改動後不變。
- 規則 6（commit/push 先問）— 適用：本次不 commit／push `GF2.py`，結案後詢問。
- 規則 7（畫面證據）— 適用：O3 要求截圖證據，不預先宣稱修復。
- 規則 8（不降 wait→exist）— 適用：`method="wait"` 保留，沒有任何 wait 被改。

**`git status`（`--git-dir=<GIT-DATA-ROOT>/game-automation.git --work-tree=<DROPBOX-ROOT>/Game`）**：`GF2.py` 為 M（使用者 WIP），另有 GF2.html、Nikke/PokeCard、game-scheduler、`utility$py.class` 等他人未 commit 變更與多張未追蹤 png。`GF2.py` WIP diff（`o1-11-wip-diff-vs-HEAD.txt`）：第 36 行 `SpecialEndDate1`、第 40-42 行 `SpecialEnter2`/`SpecialRepeatPage`/`SpecialRepeatEnter`；本次要動的 297-319（`MarketEnterFree`）與 376（Week 呼叫行）**與 WIP 不重疊**。
**改動前存檔**：`GF2.py.pre-edit`（整檔複本，761 行；**更正（O2 階段實測）：原寫「CRLF 761/761」有誤，檔案實為 LF-only、CR 位元組 0、無 BOM**，改動前後皆同）sha256 `352817083083eab7dfb5e79266042561ce7ce4d56dc8ce8bb8ccf00242b0b9e4`；`common.py` sha256 `fd26317ef65f665b148d23a00e73e0c232e562b13a138b5636ffe2eb54050fec`（`o1-11-sha256-pre-edit.txt`）。

## Findings / 處置
- F-1：item 記載「12 次」應為 13 → 寫回時更正（不影響修法）。
- F-2：S 窗口窄（0.0037，全螢幕規則下）、樣板獨立已選中樣本=1、難負樣本=1 → 風險已明記；實際探測在 Region 內分離度大（選中≥0.999／非選中無命中）；接受，O3 真實排程驗證。
- F-3：渲染延遲 >3 秒且已選中時會 Failed（可見、不誤點）→ 接受，O3 判 RED 規則已涵蓋。
- F-4：O2 `action` 在 `Selected` 有值時需 `TabRegion` 同時有值 → 目前唯一呼叫端同時傳兩者；Daily 兩者皆 None。
