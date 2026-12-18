# O2 實作 Evidence — pokecard-battle-status-timeout-exit

執行日期：2026-10-05（QA 計畫審核 4 輪後核准：D1–D8、N1–N5 皆已處理）。修改對象：`<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCard.sikuli\PokeCard.py`（folder mode，下次程序啟動才生效；開工前確認無 `runsikulix -r` 執行中——唯一的 java 程序是不帶 `-r` 的空白 SikuliX IDE（`javaw -jar …\SKL\sikulix.jar`），未動；semaphore free）。

## 修改（工作區，修改後 1372 行）

`diff -U0` 修改前備份 → 修改後：僅兩個 hunk、9 個新增行、0 刪除行：

```
@@ -1047,0 +1048,6 @@  handle_battle（write_log 與 if self_pvp 之間；原空行保留在註解之前）
+    # plans/pokecard-battle-status-timeout-exit（2026-10-05）：battle 逾時轉 HOME，畫面離開對戰時不再空轉
+    if time.time() - acc["status_time"] > BATTLE_FORCE_TIMEOUT:
+        common.write_log("{} battle timeout -> STATUS_HOME".format(account_name))
+        acc["status"] = STATUS_HOME
+        acc["status_time"] = time.time()
+        return
@@ -1095,0 +1102,3 @@  handle_battle_self_ready 開戰分支
+        # plans/pokecard-battle-status-timeout-exit（2026-10-05）：開戰重設 status_time，避免等夥伴的時間算進 battle 逾時
+        accounts["account1"]["status_time"] = time.time()
+        accounts["account2"]["status_time"] = time.time()
```

（`grep '^+[^+]'` 計 9、`'^-[^-]'` 計 0。第一版曾多一個空行，已移除，使新增行只含 Contract 列出的種類。）

## verification 逐項

- (a) hunk 僅限 `handle_battle` 與 `handle_battle_self_ready`；`grep -c "^def "` 修改前 43、修改後 43；CR 數 0（`tr -cd '\r' | wc -c`）。
- (b) 規則 9a：`grep -n "plans/\|commit [0-9a-f]\{7\}"` 對新增行輸出 2 行（兩個註解），各自為單行區塊（連續註解區塊 ≤1 行）。
- (c) builtin 檢查：新增行使用的呼叫僅 `time.time()`、`common.write_log()`、`str.format()`；`grep -E "all\(|any\(|sum\(|len\(|max\(|min\("` 對新增行 rc=1（無輸出）。
- (d) 語法：Jython 2.7b3（`java -cp …\Sikulix-new\sikulix.jar org.python.util.jython`，`codecs` UTF-8 讀檔後 `compile()`）：`compile OK` 對修改後工作區 `PokeCard.py` 與隔離 blob（`iso.py`）。
- (e) 離線 stub 測試（沿用並審核過的 QA harness，stub `sikuli`／`common`／`utility`，只 exec 最後一個 col-0 `try:` 之前的片段，exec 前注入 0 參數 `all`，`time()` 回傳固定值 1000000.0，`BattleSurrender`／`BattleResult`／`BackTitle` 為記錄呼叫次數的 stub）：
  - 測試 1–7（account1／account2 輪流）對「修改後工作區」：**ALL PASS**。
  - 測試 9：對隔離 blob（`iso.py`＝HEAD 快照＋常數 1 行＋新區塊＋2 行重設）：**ALL PASS**，無 NameError／KeyError。
  - 測試 8a：對 HEAD 原版（補常數或不補都一樣，HEAD 的 `handle_battle` 不引用該常數）：**FAIL**（`T1/2 account1 win=True`、`T3 1801`、`T5 timeout limit/pool` 等，皆因行為：`status` 仍為 `STATUS_BATTLE`、`BattleSurrender` 被呼叫）。
  - 測試 8b：對只有 (1)、沒有 (2)（`only1.py`）：**FAIL**（`T7 reset account1`、`T7 not killed account1/2`），證明測試 7 能鑑別 (2)。
  - 測試 10 變異測試（對修改後工作區）：M1 移除分支、M2 `>`→`>=`、M3 改用 `BATTLE_RESULT_TIMEOUT`、M4→`STATUS_IDLE`、M5→`STATUS_BATTLE_END`、M6 不 `return`、M7 不重設 `status_time`、M8 只對 self_pvp、M9 移除 account1 重設行、M10 移除 account2 重設行（Contract 列的 10 個）＋額外 X2 重設放錯分支、X3 log 文字、X4 閾值 ×2、X5 重設成舊值＋1：**14 個全部 caught，0 倖存**；X1 為恆等替換（與原檔等價，程式驗證 `m == base`），不計入。
- (g) 隔離 blob 驗證（尚未 commit；blob 以 HEAD `cbdda75` 快照 `head.py` 為基底，sha256 `8f5e24afcdf077e5738df6a62ebb30693390b69c055256888c7fad5ff3a1944b`）：
  - (g1) 工作區刪去 2 個 hunk（9 行）後 sha256 ＝ `e3fc2360c1de8b145962af1381628d6d2758d840f86f2c3169b2ed32c6fd607e`（等於備份）✔。
  - (g2) `iso.py` 刪去 hunk（常數 1 行＋同 9 行，共 10 行；位置 `BACKTITLE_TIMEOUT` 後第 124 行）後 sha256 ＝ `8f5e24af…944b`（等於 HEAD blob）✔。
  - 輔助 P/Q：`git diff --no-index -U0 --ignore-cr-at-eol` 取 `+`／`-` 內容行各自排序：P 140 行、Q 139 行（計法：`grep '^[+-][^+-]'` 後排序，內容行以 `+`／`-` 開頭者不計；QA 另以不同計法得 149／148，差同為 1）；`diff P Q` 唯一差異為 `< +BATTLE_FORCE_TIMEOUT = 30 * 60  # 30 分鐘（秒數）` ✔。
  - `iso.py` 的 CR 數 0（LF）。

## 狀態

O2 除 (f)（QA 執行後審核）、(g) 的實際 commit（待使用者授權，commit 前須向使用者明列「隔離 blob 另帶入 `BATTLE_FORCE_TIMEOUT` 宣告 1 行」與「開戰處 2 行 `status_time` 重設及對 `BattleResult` 20 分鐘基準的連帶改變」）及 (h) 文件外，皆已完成。**未 commit**。

## 清除

一次性腳本與測試檔位於 session scratchpad（`scratchpad\t\`、`scratchpad\bo\`），不在專案內、不在遊戲 repo；專案目錄與遊戲 repo 內沒有新增暫存檔。
