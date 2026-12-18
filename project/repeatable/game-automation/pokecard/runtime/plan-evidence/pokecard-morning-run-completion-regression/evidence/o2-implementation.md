# O2 實作 Evidence — pokecard-morning-run-completion-regression

執行日期：2026-10-06（QA 計畫審核 3 輪核准）。修改對象：`<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCard.sikuli\PokeCard.py`（folder mode，下次程序啟動才生效）。開工前驗證：HEAD `cbdda75`、工作區 sha256 `d3fde18258439f4923092c7cfc6587c1c8cc0c2435d1d41fe15c52657f0e0588`、1372 行，與 Contract 凍結值相符；已備份一份（session scratchpad `m2\PokeCard.pre.py`，sha256 相同）。

## 修改（工作區，修改後 1378 行，sha256 `e792dc76d2763afbf1c5c6fcf51bf7d7b50e11ef3b8558fe1a1b4349a6d2e6d4`）

`diff -U0` 修改前備份 → 修改後：1 個 hunk、6 個新增行、0 刪除行（`@@ -1208,0 +1209,6 @@`，`Game_run()` 內 `status = acc["status"]` 之後、`handler = …` 之前）：

```
+            # plans/pokecard-morning-run-completion-regression（2026-10-06）：region 為 None 時不進需 region 的 handler，轉 HOME 交給 BackTitle→EnterGame
+            if acc["region"] is None and status not in (STATUS_IDLE, STATUS_HOME, STATUS_EXIT):
+                common.write_log("{} region missing in {} -> STATUS_HOME".format(account_name, status))
+                acc["status"] = STATUS_HOME
+                acc["status_time"] = time.time()
+                continue
```

（第一次 Edit 工具順手去掉了鄰近兩行原有的行尾空白，造成 `-2/+…` 的非預期差異；已用 `sed` 還原，最終 `grep '^+[^+]'` 6、`'^-[^-]'` 0。）

## verification 逐項

- (a) 新增行僅限上述區塊；`^def ` 前後 43；CR 0；`grep -E "all\(|any\(|sum\(|len\(|max\(|min\("` 對新增行無輸出；新增行用到的呼叫僅 `common.write_log()`／`str.format()`／`time.time()`。
- (b) 規則 9a：`grep -n "plans/\|commit [0-9a-f]\{7\}"` 對新增行輸出 1 行（該註解），單行區塊。
- (c) 語法：Jython 2.7b3 `compile()`：工作區（`ws.py`）與隔離 blob（`iso.py`）皆 `compile OK`。
- (d) 離線 stub 測試（harness 沿用並審核過的 QA harness：stub `sikuli`／`common`／`utility`，**`detect_stage`／`run_flow` 逐字取自 `libs/common.py`**，exec 前注入 0 參數 `all`，假 `time` 固定值，`EnterGame` stub，`sleep` 計數超過 50 即丟 `LOOPCAP`（視為被抓到），`LOG` 超過 10 萬行丟 `LOGCAP`；假 handler 記錄進入當下 `(key, status, status_time, region_is_none, account)`）：
  - 測試 1（8 種受守衛 status × 兩帳號）、2（idle／home／exit × 兩帳號）、3（**11 種全跑**，region 非 None）、4（disabled）、5（雙向混合）：對**工作區**與**隔離 blob（HEAD＋同一組新增行）**皆 **ALL PASS**；對修改前備份與 HEAD 原版各 **FAIL（52 項）**，證明測試有鑑別力。
  - 測試 6（E3 重現與修復；真實 `handle_friend_click`＋真實 `detect_stage`／`run_flow`＋假 `home` handler，`region=None`、status `friend_click`，經 `Game_run`）：修改前備份、`6f132ef` blob、HEAD blob 皆丟 `AttributeError: 'NoneType' object has no attribute 'exists'`（**只證實崩潰存在，不作歸因**）；工作區＋守衛與隔離 blob 皆不丟例外、`home` 假 handler 進入時 status 為 `home`、有 `region missing` log。
  - 測試 7 變異（對工作區）：M1 移除檢查、M2 `is None`→`is not None`、M3 `not in`→`in`、M4a／M4b／M4c 各移除一個豁免、M4e 把 ENTER 加回豁免、M5 不重設 `status_time`、M6 轉 `STATUS_ENTER`、M7 移除 `continue`、M8 改看另一帳號 region（OR）、M9／M9b 只看 account1／account2 的 region：**13 個全部 caught，0 倖存**（M4b、M6 靠 `LOOPCAP` 上限被抓到）。
- (e) 隔離 blob 驗證：基底 HEAD `cbdda75` 快照（sha256 `8f5e24afcdf077e5738df6a62ebb30693390b69c055256888c7fad5ff3a1944b`）＋同一組 6 行新增行（插在 `Game_run` 的 `status = acc["status"] ` 之後）；對其重跑測試 1–6 **全 PASS，無 NameError／KeyError**（新增區塊在 HEAD 基準上不依賴 WIP 名稱）。
- (g1) 工作區刪去 6 個新增行後 sha256 ＝ `d3fde182…0588`（等於修改前備份）✔；(g2) 隔離 blob 刪去同一組 6 行後 sha256 ＝ `8f5e24af…944b`（等於 HEAD blob）✔；隔離 blob 對 HEAD 只有 6 個新增行、0 刪除、CR 0。

## 狀態

O2 除 (f)（QA 執行後審核）、(g) 實際隔離 commit（需使用者授權；commit 前重驗 HEAD `cbdda75` 與工作區 sha256）、(h) 文件、(i) 清除外，皆已完成。**未 commit。**

## 清除

一次性腳本與測試檔位於 session scratchpad（`m2\`、`qa2\`），不在專案內、不在遊戲 repo；commit 完成並經 QA 審核後一併清除並附 `ls`。

## 補充（執行後審核 D4）：指令與實際輸出、可重現性

```
$ diff -U0 PokeCard.pre.py PokeCard.py | grep '^@@'
@@ -1208,0 +1209,6 @@
$ grep -c '^def ' PokeCard.pre.py / PokeCard.py        →  43 / 43        (CR 數 0)
$ diff PokeCard.pre.py PokeCard.py | grep '^>' | grep -n "plans/\|commit [0-9a-f]\{7\}"
1:>             # plans/pokecard-morning-run-completion-regression（2026-10-06）：region 為 None 時…
$ diff PokeCard.pre.py PokeCard.py | grep '^>' | grep -E "all\(|any\(|sum\(|len\(|max\(|min\("   →  無輸出（rc=1）
```

- 修改後工作區 sha256 `e792dc76d2763afbf1c5c6fcf51bf7d7b50e11ef3b8558fe1a1b4349a6d2e6d4`；**隔離 blob（HEAD `cbdda75` 快照＋同一組 6 行，插在 HEAD 第 1205 行 `status = acc["status"] ` 之後）sha256 `9d9b8bb536f4eb2894e6c8d6b76249c90127d5d0259b1ebb62b36ba3cbf75303`**（QA 獨立重做得到相同值）。commit 時以此比對。
- 重現方式：`java -cp …\Sikulix-new\sikulix.jar org.python.util.jython <腳本>`；腳本以 `codecs` UTF-8 讀入被測檔，exec 最後一個 col-0 `try:` 之前的片段；stub：`sikuli`（`Pattern` 可鏈式 `similar`／`targetOffset`、no-op 原語）、`common`（`write_log`／`pic_click` 回 0／`CapturePic`／`CheckDailyFinish`…，**`detect_stage`／`run_flow` 逐字取自 `libs\common.py` 的 `def detect_stage` 至 `def slow_type` 之間**）、`utility`（`OpenRemote`／`RebootRemote`／`RunCMD` no-op），exec 前注入 0 參數 `all`，exec 後換成固定值假 `time`，`EnterGame` stub，`sleep` 計數超過 50 丟 `LOOPCAP`，`LOG` 超過 10 萬行丟 `LOGCAP`；`STATUS_HANDLER` 換成記錄 `(key, 進入時 status, 進入時 status_time, region 是否 None, 帳號)` 的假 handler，假 handler 把 status 設為 `idle` 終止迴圈。隔離 blob：`git cat-file blob HEAD:<path> | tr -d '\r'`，用 `awk` 在 `status = acc["status"] ` 行後插入工作區第 1209–1214 行。雜湊等式：依 `git diff -U0` 的 hunk 行號刪去新增行後取 sha256。
- 腳本清除時機：QA 要求 commit 驗證完成後才清（commit 前仍需用同一份 harness 驗隔離 blob）。

## (g) 隔離 commit（2026-10-06 使用者授權：commit 並 push origin+nas）

- commit 前重驗：HEAD `cbdda75`（＝origin/main）、HEAD 該檔 blob sha256 `8f5e24af…944b`、工作區 sha256 `e792dc76…e6d4`、`git diff --cached` 為空。
- 方法（HEAD 快照隔離，方法論 6）：臨時 index `read-tree HEAD` → `git hash-object -w --no-filters`（blob id `4c91f104…`）隔離 blob（`iso.py`）→ `update-index --cacheinfo` → `write-tree` → `commit-tree -p cbdda75 -F <訊息>` → `update-ref refs/heads/main <new> cbdda75` → `git reset -q -- <path>`。
- 結果：commit **`a3c16bc969526b07554a813efb7b69e2938f76a4`**（父 `cbdda75`）；`git diff-tree -r --stat` 僅 `PokeCard.py`、`6 insertions(+)`；commit 內該檔 blob sha256 `9d9b8bb536f4eb2894e6c8d6b76249c90127d5d0259b1ebb62b36ba3cbf75303`（＝隔離 blob，QA 獨立重做值相同）、CR 0；工作區 sha256 仍 `e792dc76…`；`git diff --cached` 為空；`git diff -U0 --ignore-cr-at-eol HEAD` 的 hunk 數 44（commit 前 HEAD 對 d3fde182 備份為 44，使用者 WIP 的 hunk 數未變）。
- push：`git push origin main`、`git push nas main` 皆成功（`cbdda75..a3c16bc`）。
- 授權前已向使用者說明：守衛只防崩潰不保證收完；region 為 None 時 `daily_get`／`daily_reward`／`mail_receive` 的逾時出口被繞過；`handle_battle` 出口與 `WaitWindows` 修復仍未 commit（另案）；四項待裁示不在本次範圍。

## known-good 處置（QA 執行後審核 D2）

規則 5（`sikulix-maintain-method/agent/AGENT.md`，尚未 commit 的其他 session 內容，Contract `inherits` 當時未列）要求動現役腳本前先留 known-good 快照；今天 daily_reward 未鎖上卻直接改了 live，且 `D:\GameKnownGood\` 無 PokeCard。使用者裁示：「昨天的版本也不足以當還原點，因為跑不完，還原點應該要放能夠跑完的版本」。補存 `D:\GameKnownGood\PokeCard\2026-10-06_1556\`：`PokeCard.py` ＝ 10-05 18:33 改 `handle_battle` 之前的工作區（sha256 `e3fc2360…607e`），依據 10-04 兩輪 `GREEN LIGHT`（11:31:22、17:11:15）；KNOWN-GOOD.txt 如實註明為「重建」（依本 session 編輯紀錄 10-04 09:52～10-05 18:33 無改動，無法排除他人改動）、未經實跑確認、不含 `handle_battle` 出口與本次守衛。此為事後補救，**規則 5 在動手當下沒有被遵守**。

## (i) 清除（2026-10-06，commit `a3c16bc` 與 QA 最終核准之後）

本 plan 的一次性腳本與 log 快照（`scratchpad\m2\`、`scratchpad\qa2\`、`scratchpad\a\`、`scratchpad\r4\`、`scratchpad\old.py`）已全部清除；專案目錄與遊戲 repo 內沒有新增暫存檔。清除後 `scratchpad` 內剩餘項目（皆屬另一個 plan `pokecard-battle-status-timeout-exit` 尚未 commit 的驗證材料，該 plan 完成後另行清除）：`bo\`、`t\`、`v\` 與根層的 `P.txt`／`Pm.txt`／`Ps.txt`／`QA.txt`／`QB.txt`／`QC.txt`／`Qs.txt`／`addblob.txt`／`addpost.txt`／`blob*.py`／`blob_minus.py`／`del.awk`／`dwin.txt`／`harness*.py`／`head.py`／`mk.py`／`mkpatch.sh`／`only1.py`／`p6f.py`／`pHEAD.py`／`patched.py`／`post*.py`／`pre.py`／`win.txt`。
