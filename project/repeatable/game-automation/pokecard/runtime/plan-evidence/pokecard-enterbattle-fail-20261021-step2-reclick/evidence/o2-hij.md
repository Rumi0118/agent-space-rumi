# O2(h)(i)(j) 證據（2026-10-22）

## (j) after-o2 快照
```
$ cp PokeCard.py evidence/PokeCard.after-o2.py; sha256sum PokeCard.after-o2.py PokeCard.before.py <遊戲 repo 的 PokeCard.py>
1b0b3c97cff364dde175ccd13b12b68d4d2bcfda5bda3b18fa683c69845a0369 *PokeCard.after-o2.py
cacc38004185f2eedd8d09cbbbd2d048f1e27683aac18ba58122e98bef53f865 *PokeCard.before.py
1b0b3c97cff364dde175ccd13b12b68d4d2bcfda5bda3b18fa683c69845a0369 *<DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py
```
after-o2 與當下遊戲 repo 工作副本 sha256 相同；before 與 `D:\GameKnownGood\PokeCard\2026-10-22_0125` 快照內的 PokeCard.py 位元組相同。

## (h) 呼叫點與逾時判定行號
```
$ grep -n "Enter_battle(\|_TIMEOUT" PokeCard.py（節錄）
124:ENTER_TIMEOUT = 10 * 60
125:SECONDARY_TIMEOUT = 14 * 60
127:BACKTITLE_TIMEOUT = 15 * 60
333:    timeout = BACKTITLE_TIMEOUT            （BackTitle 內部）
521:def Enter_battle(acc, sec=0, clear_ad=False, stuck_capture_label=None):
626:                Enter_battle(acc),                                  （PersonalEnterPool FLOW，無 check）
663:    if not Enter_battle(acc, sec=15, clear_ad=True, stuck_capture_label=...EBStuck...)   （PersonalEnterLimit）
719:                Enter_battle(acc),                                  （PersonalEnterRandom FLOW，無 check）
774:            "action": lambda: Enter_battle(acc, stuck_capture_label=...EBSP...)          （PersonalEnterSelfPVP，有 check）
1067:    if time.time() - acc["status_time"] > ENTER_TIMEOUT:           （handle_enter）

$ grep -n "^def " PokeCard.py（範圍）
332:def BackTitle(acc, force=False, diag_label=None)    → 範圍 332–406（下一個 def 為 407 BattleSurrender）
521:def Enter_battle(...)    546:def Enter_personal(acc)
620:def PersonalEnterPool    660:def PersonalEnterLimit    713:def PersonalEnterRandom
750:def Self_pvp_password   768:def PersonalEnterSelfPVP
```
`Enter_battle` 呼叫點 626／663／719／774 分屬 PersonalEnterPool(620)／PersonalEnterLimit(660)／PersonalEnterRandom(713)／PersonalEnterSelfPVP(768)，**不在 BackTitle（332–406）內**。

### 最壞延遲（步驟②失敗路徑；其餘步驟不變）
修改前：步驟② 1×10 s 失敗即 return False。修改後：步驟② 10 s ＋ 最多 2 輪［重點 `pic_click`（找到即點、不另等；找不到最壞等 `sec` 秒後 break）＋步驟② 10 s］。

- sec=0：最壞＝兩輪重點皆找到、兩次步驟②等滿＝10＋10＋10＝30 s（+20 s）；重點找不到＝等 0 s 立即 break（增量 0）。
- sec=15（`:663`）：最壞＝第 1 輪重點找到、步驟②等滿 10 s、第 2 輪重點找不到等 15 s 後 break＝10＋10＋15＝35 s（+25 s）；其餘分支（第 1 輪重點找不到＝10＋15＝25 s；兩輪皆找到＝30 s）較小。

| 呼叫點 | sec | 修改前最壞（步驟②段） | 修改後最壞（步驟②段） | 最壞增量 | 說明 |
|---|---|---|---|---|---|
| `:626` PersonalEnterPool（無 check，探測呼叫） | 0 | 10 s | 30 s | +20 s | 兩輪重點皆找到＋兩次步驟② 10 s |
| `:663` PersonalEnterLimit | 15 | 10 s | 35 s | +25 s | 第 2 輪重點找不到等 15 s 後 break；Contract 安全上界 50 s，實際最壞 25 s（與 Contract 預估一致） |
| `:719` PersonalEnterRandom（無 check，探測呼叫） | 0 | 10 s | 30 s | +20 s | 同 `:626` |
| `:774` PersonalEnterSelfPVP（有 check） | 0 | 10 s | 30 s | +20 s | 同 `:626`；已有 `check`，不當探測呼叫 |

重點的 `pic_click` 若點擊本身另耗數秒，增量再加 ≤2 次點擊耗時；以 Contract 的安全上界（`:663` 50 s、其餘 ≤20 s＋2 次點擊）涵蓋。

與逾時常數比較（常數行號 124／125／127，ENTER_TIMEOUT 判定處 `:1067`，`BACKTITLE_TIMEOUT` 用於 `:333` BackTitle 內部）：

| 最壞增量 | ENTER_TIMEOUT 600 s | SECONDARY_TIMEOUT 840 s | BACKTITLE_TIMEOUT 900 s |
|---|---|---|---|
| 25 s（`:663`，最大） | 4.2% | 3.0% | 2.8% |
| 20 s（其餘三處） | 3.3% | 2.4% | 2.2% |

結論：單次增量遠小於各逾時門檻（≤ 1/24）；`Enter_battle` 呼叫點不在 `BackTitle` 內，故不加進 `BACKTITLE_TIMEOUT` 的內部計時；**未改變單執行緒佔用結構，只增加有界量**。

Checklist 群組核對：
- 群組 2（`:626`／`:719` 探測路徑）：不補 check（會動呼叫點）；修改後探測路徑在首頁遇到步驟② FAIL 時最壞多 2 次點擊＋2×10 s 等待，已於上表核對不撞逾時。
- 群組 9：3a 最壞增量如上表；3b 不撞三個逾時常數；3c 重試只增加確認機會，仍須 `pvp_s1_ready_wanfa` 與 `pvp_others_battle_btn` 都 Found 才回 True（程式碼 `if (ready and common.pic_click("pvp_others_battle_btn.png", ...))`），重點後步驟②仍失敗則回 False。
- 群組 10（跨帳號長呼叫佔用單執行緒主迴圈）：一次 FAIL 循環最壞多佔 20–25 s，與另一帳號 `SECONDARY_TIMEOUT`（840 s）量級差 33 倍以上；O1 觀察到 FAIL 後下一次進場約 16–17 s，只在重點仍失敗時才延長。
- 其餘群組（1、3–8、11）：本修改不新增樣板、不改 threshold／timeout／region、不改呼叫點、不碰 BackTitle，無新增風險面；逐組適用性結論見 Contract 的「Checklist 11 組適用性」表。

## (i) 已揭露取捨 (1)(2)(3) 在專案文件中的位置
取捨：(1) 盲重點（重點時不先確認畫面）；(2) H1 未證實；(3) Detail Not Found 計數與 10-21 基準不可直接比較。
```
$ grep -on "盲重點\|H1[^；]\{0,12\}未證實\|不可直接比較\|步驟① 22 次未處理\|有效性待後續真實排程" agent/PROJECT.md STATE.md items/todo-enterbattle-fail-step-classification-20261017.md runtime/PROCESS_LOG.md   （只列本 Contract 新增行：PROJECT.md:121、STATE.md:150、todo:103 以後、PROCESS_LOG:2352 以後）
agent/PROJECT.md:121:盲重點
agent/PROJECT.md:121:步驟① 22 次未處理
agent/PROJECT.md:121:有效性待後續真實排程
agent/PROJECT.md:121:盲重點
agent/PROJECT.md:121:不可直接比較
STATE.md:150:盲重點
STATE.md:150:步驟① 22 次未處理
STATE.md:150:有效性待後續真實排程
STATE.md:150:不可直接比較
items/todo-enterbattle-fail-step-classification-20261017.md:103:盲重點
items/todo-enterbattle-fail-step-classification-20261017.md:110:盲重點
items/todo-enterbattle-fail-step-classification-20261017.md:110:H1 未證實
items/todo-enterbattle-fail-step-classification-20261017.md:110:不可直接比較
items/todo-enterbattle-fail-step-classification-20261017.md:111:步驟① 22 次未處理
runtime/PROCESS_LOG.md:2354:盲重點
runtime/PROCESS_LOG.md:2356:有效性待後續真實排程
runtime/PROCESS_LOG.md:2356:步驟① 22 次未處理
runtime/PROCESS_LOG.md:2356:不可直接比較
```

對照：(1) 盲重點＝PROJECT.md:121、STATE.md:150、todo:110、PROCESS_LOG 項；(2) H1 未證實＝todo:109（不能說段）、todo:110；(3) Detail Not Found 計數不可直接比較＝PROJECT.md:121、STATE.md:150、todo:110、PROCESS_LOG 項。步驟① 22 次未處理／有效性待後續真實排程 log 亦在上列各處。

禁用詞檢查：
```
$ grep -n "已修復\|已解決\|已驗證" 上述四份本 Contract 新增段落
(無輸出＝0 筆)
```
