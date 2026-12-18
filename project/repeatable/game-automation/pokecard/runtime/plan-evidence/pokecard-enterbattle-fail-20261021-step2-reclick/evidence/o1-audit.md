# O1 Evidence：2026-10-21 PokeCard `Enter_battle FAIL` 窮盡 audit

產生日期 2026-10-22。資料來源皆為本機（未用 NAS）：主 log `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\PokeCard_2026-10-21_Log.txt`、Detail log `...\0AutoLog\Detail\PokeCard_2026-10-21_Log.txt`、截圖 `...\0AutoLog\Detail\*EBStuck.png`／`*EBSP.png`。
本檔與同目錄 `o1-enum.ps1`（R1–R4 枚舉）、`o1-table.md`（原始枚舉輸出）、`o1-join.ps1`（加畫面類別與 home verify）、`o1-table-full.md`（**40 列正式表**）、`o1-finder.py`＋`o1-finder-output.txt`（離線樣板比對）、`o1-callsites.txt`（`grep -n` 輸出）為同一份 Evidence。

## 1. 計數與規則

| 項目 | 數值 | 依據 |
|---|---|---|
| 主 log `Enter_battle FAIL`（區分大小寫） | **40** | `grep -c 'Enter_battle FAIL'` ＝ 40（權威） |
| 主 log `Enter_battle OK` | 14 | `grep -c` ＝ 14 |
| Detail log `Enter_battle FAIL`（區分大小寫） | 39 | 缺 19:35:16 那一筆：主 log 第 4191 行有 `19:35:16_PersonalEnterLimit: Enter_battle FAIL -> BackTitle`，Detail 同秒前後只有 19:35:15／17／18 的 Not Found 行，沒有 FAIL 行 |
| Detail log 小寫 `Enter_battle fail` | 12 | `run_flow` 自己寫的行，數量與 12 張 EBSP 相同，**不是**本表的 40 |
| `*EBStuck.png`（LastWriteTime＝10-21） | 40 | R2 一對一配對 40/40，未配對 FAIL 0、未配對截圖 0 |
| `*EBSP.png` | 12 | 另表（§5），不併入 40 |
| `*BTpre.png`／`*BTpost.png` | 22／22 | 與 `home verify` 行數 22 吻合（見 F5） |

計數規則：**一律以主 log 為準**；Detail 只用來判步驟（Not Found 行）。主 40 vs Detail 39 的差額來源＝19:35:16 該筆 Detail 缺行（上表）。

判定規則 R1–R4 照 Contract 原文套用（`o1-enum.ps1`），結果：

- 步驟①＝22、步驟②＝18、步驟③＝0、無法判定＝0；合計 40。
- 帳號：account1＝#1–20（19:02:29–19:55:02）、account2＝#21–40（20:00:15–21:00:51）；主 log `accountN enter` 與截圖後綴不一致＝0。
- 「下一筆是否同帳號」40/40 皆可判定且皆同帳號；下一次結果：OK 14、又 FAIL 26。
- 畫面類別（原解析度逐類開圖＋縮圖總覽，見 §4）：首頁 18、AI 牌組列表／活動詳情頁 18、對戰規則確認頁 4、其他 0；合計 40。

**步驟 × 畫面類別 交叉表**

| | 首頁 | AI 牌組列表／活動詳情頁 | 對戰規則確認頁 | 其他 | 小計 |
|---|---|---|---|---|---|
| 步驟① | 0 | 18 | 4（#5、#10、#14、#26） | 0 | 22 |
| 步驟② | 18（載入中 5：#7、#8、#23、#31、#39；完整載入 13） | 0 | 0 | 0 | 18 |
| 步驟③ | 0 | 0 | 0 | 0 | 0 |
| 無法判定 | 0 | 0 | 0 | 0 | 0 |
| 小計 | 18 | 18 | 4 | 0 | **40** |

**40 列正式表**：`o1-table-full.md`（欄位：FAIL 時間、步驟、畫面類別、EBStuck 檔名、帳號、Not Found 行時間戳、下一次 Enter_battle 與時間戳、同帳號旗標、到下一個 OK 的秒數、BackTitle home verify）。`checked`＝40＝EBStuck 張數。

**進場循環結構（由表直接讀出）**：14 個 OK 對應 14 條連續 FAIL 鏈，每條鏈的最後一筆 FAIL 都是步驟②、之後下一次 `Enter_battle` 都 OK；鏈內前面的 FAIL 都是步驟①。鏈：[#1②]、[#2①#3②]、[#4–6①#7–8②]、[#9–11①#12②]、[#13–15①#16②]、[#17①#18②]、[#19①#20②]、[#21②]、[#22①#23–24②]、[#25–27①#28②]、[#29–30①#31–32②]、[#33–34①#35②]、[#36①#37②]、[#38①#39–40②]。步驟② FAIL 之後 14/18 下一次就 OK（16–18 秒內）、4/18 又一次步驟②（#7→8、#23→24、#31→32、#39→40）後 OK，**沒有任何步驟② FAIL 之後接步驟①**。

## 2. 離線 Finder 比對（F4）

- 指令：`java -cp ...\Sikulix-new\sikulix.jar org.python.util.jython o1-finder.py`（Java 1.8 32-bit＋舊版 SikuliX 內 Jython 2.7b3），exit＝0，輸出全文 `o1-finder-output.txt`，Finder 可在本機無頭執行。
- 搜尋範圍＝該筆 FAIL 帳號的遊戲視窗 region。`PokeCard.py:273` 為 `Region(m.getX()-3, m.getY()-3, 516, 965)`（執行時偵測，不是常數）；本日 Detail log 實際值：account1 `(292,26,516,965)`（17:37:37、19:00:59）、account2 `(1114,26,516,965)`（17:37:37、19:58:55、`find_games` 19:59:02）。另附整張 1920x1080 全桌面比對作對照。
- 結果：18 張（#1、3、7、8、12、16、18、20、21、23、24、28、31、32、35、37、39、40）**18/18 在 0.80 命中、18/18 在 0.60 命中、18/18 命中位置在底部導覽第 4 個（對戰）圖示 ±40px 內**；最佳分數 0.975–0.996（account1 0.993–0.996、account2 0.975–0.994），命中中心（視窗座標）(358–359, 932–933)；全桌面比對最高分與 region 比對相同、命中點落在 region 內（x 差 651−292＝359、1472−1114＝358），沒有命中視窗外。樣板大小 51x39。
- 解讀限制：截圖拍在 FAIL 當下（步驟①點擊後約 10 秒）。這只說明「步驟② FAIL 當下首頁畫面上的未選取導覽圖示用 0.80 就找得到」；**不能**據此說步驟①那次點擊有沒有點到圖示、為什麼畫面沒切走。樣板本身沒有問題（無需「修樣板／threshold」候選）。

## 3. `Enter_battle(` 呼叫點（`o1-callsites.txt`，現檔實測行號）

```
521:def Enter_battle(acc, sec=0, clear_ad=False, stuck_capture_label=None):
617:                Enter_battle(acc),
654:    if not Enter_battle(acc, sec=15, clear_ad=True, stuck_capture_label="{}EBStuck".format(account_name or "unknown")):
710:                Enter_battle(acc),
765:            "action": lambda: Enter_battle(acc, stuck_capture_label="{}EBSP".format(account_name or "unknown")),  # 純診斷截圖（...）
```

| 行 | 所在 | 參數 | `detect_stage` 探測路徑？ | 截圖證據 | 步驟②（首頁）子案例 |
|---|---|---|---|---|---|
| 617 | `PersonalEnterPool` FLOW | 無 sec／label／check | 是（無 check，被當探測呼叫） | 無（不產生 EBStuck／EBSP） | **無截圖，無法判定** |
| 654 | `PersonalEnterLimit` | sec=15、clear_ad=True、`*EBStuck` | 否（直接呼叫） | 40 張 EBStuck | **出現 18 次**（見 §1 交叉表） |
| 710 | `PersonalEnterRandom` FLOW | 無 sec／label／check | 是 | 無 | **無截圖，無法判定** |
| 765 | `PersonalEnterSelfPVP` | label `*EBSP`、有 `check` | 否 | 12 張 EBSP | **出現 2 次**（#1、#3，首頁；見 §5），另 2 次是對戰 splash、8 次是步驟① |

## 4. 開圖紀錄

- 原解析度各類至少 1 張：首頁 `210050_account2EBStuck`（完整載入）、`191638_account1EBStuck`、`200729_account2EBStuck`（載入中）；牌組列表／活動頁 `201727_account2EBStuck`、`191456_account1EBStuck`；規則頁 `201807_account2EBStuck`；EBSP 12 張全部以 region 裁切（原解析度 516x965）逐張開啟。其餘 EBStuck 以兩張 20 格縮圖總覽（`sheet0.png`、`sheet1.png`，scratchpad）分類。
- 「其他」類：0 張；縮圖無法確定者：0 張（規則頁版面由 `201807` 原圖確認，其餘 3 張規則頁依縮圖總覽判定）。
- 注意：規則頁判定另一個旁證是 BackTitle 診斷 `home verify=0`（#5、#10、#14、#26 皆為 0），但這是旁證，不是判定依據。

## 5. 12 張 EBSP（`:765`，不併入 40）

判讀＝region 裁切原解析度；步驟＝同時段 Detail log 的 Not Found 行（`Enter_battle fail` 前 ≤20 秒）。

| # | 檔名 | 畫面 | 步驟 | 依據 |
|---|---|---|---|---|
| 1 | 173943_account1EBSP | 首頁（完整，底部第 1 圖示選取） | ② | 17:39:42 Not Found `pvp_s1_ready_wanfa.png` |
| 2 | 174019_account1EBSP | 對戰 splash（「對戰」插圖＋轉圈，第 4 圖示選取） | ② | 17:40:18 同上 |
| 3 | 174207_account2EBSP | 首頁（完整） | ② | 17:42:06 同上 |
| 4 | 174225_account2EBSP | 對戰 splash（無轉圈） | ② | 17:42:24 同上 |
| 5 | 174918_account2EBSP | PVP 分頁空白（無內容，第 4 圖示選取） | ① | 17:49:18 Not Found `P(1778119210457.png) S: 0.8` |
| 6 | 174956_account1EBSP | PVP 分頁空白 | ① | 17:49:56 同上 |
| 7 | 175331_account2EBSP | PVP 分頁空白 | ① | 17:53:31 同上 |
| 8 | 175406_account1EBSP | PVP 分頁空白 | ① | 17:54:06 同上 |
| 9 | 175725_account2EBSP | PVP 分頁空白 | ① | 17:57:25 同上 |
| 10 | 175825_account1EBSP | PVP 分頁空白 | ① | 17:58:25 同上 |
| 11 | 180151_account2EBSP | PVP 分頁空白＋粉紅轉圈 | ① | 18:01:51 同上 |
| 12 | 180250_account1EBSP | PVP 分頁空白＋綠色轉圈 | ① | 18:02:50 同上 |

分布：首頁 2、對戰 splash 2、PVP 分頁空白 8（含轉圈 2）。步驟②＝4（#1–4）、步驟①＝8（#5–12）。

## 6. Findings

### F1 步驟②（首頁）— disposition: **fix（→O2）**
- 事實：18 次（#1、3、7、8、12、16、18、20、21、23、24、28、31、32、35、37、39、40），EBStuck 18/18 為首頁；Finder 18/18 在導覽「對戰」圖示位置找到樣板（0.975–0.996）。這 18 筆在主 log 皆找不到 `BackTitle diag: home verify` 行，也沒有對應 BTpre／BTpost 截圖，與 `PokeCard.py:345`（`BackTitle` 進來時首頁圖示 `1778643797854.png` 已存在就提早 return True）的路徑一致——log 無法直接證明走了該分支。下一次進場 14/18 為 OK，4/18 為再一次步驟② FAIL 後 OK；從這筆 FAIL 到下一個 OK 為 16–33 秒。
- 不能說：不知道步驟①那次點擊有沒有點中；不知道首頁本來就在、還是 FAIL 前才跳回首頁；不知道「函式內再點一次」比「回 BackTitle 再進一次」成功率高——現行機制本來就在 ~17 秒後 14/18 成功，修法的利益是縮短最多一圈且減少 FAIL 次數，**不是**一定提高最終成功率。H1 未證實（見 F7）。

### F2 步驟①（AI 牌組列表／活動詳情頁）— disposition: **defer**
- 事實：18 次（#2、4、6、9、11、13、15、17、19、22、25、27、29、30、33、34、36、38），EBStuck 為牌組列表／活動頁；BackTitle 走診斷：`home verify=1` 12 次、`=0` 6 次（#4、9、13、25、29、33）。22 次步驟① FAIL（含 F3）下一次全是 FAIL（22/22），其後最終 OK 前一定先出現步驟②。
- 不能說：不知道導覽圖示在這些畫面的外觀為何不匹配（Contract 起草時的「選取外觀」說法是縮圖層級推測，未用 Finder 驗證）；不知道點擊是否有效；不知道為什麼會先停在牌組列表。本 Contract 不處理。

### F3 步驟①（對戰規則確認頁）— disposition: **defer**
- 事實：4 次（#5、10、14、26），`home verify` 皆 `=0`；每次出現在連續步驟① FAIL 鏈的第 2 筆（#4→#5、#9→#10、#13→#14、#25→#26）。
- 不能說：不知道規則頁怎麼出現；不知道是否為 BackTitle 後留下；本 Contract 不處理規則頁。

### F4 離線 Finder 比對 — disposition: **accept**
- 事實：見 §2；樣板於 18/18 首頁截圖 0.80／0.60 皆命中且位置正確，樣板與 threshold 本身無問題。
- 不能說：不能說步驟①的點擊「一定點到」；沒有在步驟①畫面（F2／F3）上驗證樣板（不在本 Contract 範圍）。

### F5 `home verify=0/1` 與畫面類別 — disposition: **accept（只記事實）**
- 事實：主 log `BackTitle diag: home verify` 共 22 行（`=1` 12、`=0` 10），與 22 張 BTpre／22 張 BTpost 相符，並與 22 次步驟① FAIL 一對一（`o1-table-full.md` 最後一欄）；18 次步驟② FAIL 沒有這行。`=0` 10 次＝規則頁 4＋牌組列表 6；`=1` 12 次皆為牌組列表。
- 不能說：不做因果推論；不知道 `=0` 的畫面為何沒回首頁（只有 10 秒窗）。

### F6 10-20（9 次）→ 10-21（40 次）增幅 — disposition: **defer（未查明）**
- 事實：主 log 該日 FAIL 40、OK 14；`PokeCard.py` 自 10-19 無異動（Contract 起草前盤點）；本檔只對 10-21 做枚舉，沒有對 10-20 做同樣分類，無法比較。
- 不能說：不知道增幅原因；不能歸因於遊戲更新、帳號數、排程負載或任何單一因素。

### F7 H1（首頁載入中點導覽圖示被忽略）— disposition: **accept（部分支持）**
- 事實：18 張步驟②首頁中 5 張仍有載入中樣貌（#7 `191638_account1EBStuck`、#8 `191652_account1EBStuck`、#23 `200729_account2EBStuck`、#31 `202844_account2EBStuck`、#39 `210035_account2EBStuck`），13 張完整載入（#1 `190228_account1`、#3 `190911_account1`、#12 `192758_account1`、#16 `193620_account1`、#18 `194604_account1`、#20 `195501_account1`、#21 `200014_account2`、#24 `200744_account2`、#28 `201911_account2`、#32 `202859_account2`、#35 `203818_account2`、#37 `205130_account2`、#40 `210050_account2`，皆 `*EBStuck.png`）。
- 不能說：完整載入仍 FAIL 的 13 張不能用 H1 解釋；H1 不是成因，O2 不依賴它。

### F8 `:617`／`:710` 探測路徑 — disposition: **defer**
- 事實：兩處為 `detect_stage` 探測呼叫（無 check／sec／label），不產生 EBStuck／EBSP 截圖，本日 log 無法把它們的 FAIL 與畫面對起來。
- 不能說：不能說步驟②子案例在這兩處「出現」或「不出現」；O2 的修改會影響這兩處（最壞延遲見 O2(h)）。

### F9 12 張 EBSP — disposition: **defer**
- 事實：見 §5：步驟②（首頁 2、對戰 splash 2）、步驟①（PVP 分頁空白 8，其中 2 張帶轉圈）。步驟① 8 張是**已在 PVP 分頁但內容空白**（導覽「對戰」圖示呈選取外觀，樣板為未選取外觀所以 Not Found），與 F2／F3 的畫面類別不同。
- 不能說：不知道空白的成因；O2 的重點不改善步驟①（重點只在步驟②失敗時觸發）；對戰 splash 的 2 張，重點會找不到未選取圖示而立即 False（C7 路徑），結果與修改前相同。

### F10 `EBFixTest.sikuli` 殘留 — disposition: **accept（out-of-scope）**
- 事實：`<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\EBFixTest.sikuli` 現存（`ls` 可見）。
- 不能說：不知道建立者與用途；與本 Contract 無關，不清理。
