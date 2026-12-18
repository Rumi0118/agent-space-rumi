# pokecard-morning-run-completion-regression（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-morning-run-completion-regression`，2026-12-19 轉入；狀態判定：plan 內有 RED outcome，未完成。
- 證據檔：`runtime/plan-evidence/pokecard-morning-run-completion-regression/`（2 個文字檔）。
- 個資已換成佔位符。

---

# pokecard-morning-run-completion-regression

## Background（僅供閱讀脈絡，非 Contract 區塊，不受 doctrine #7 凍結）

使用者 2026-10-06 指示：「早上這一輪是失敗的／所以本來前幾天都可以完整收完的現在又改壞了／幫我用 /project-run 處理」。沿用既有裁示：最小幅度、不新增函式、不改常數數值（memory `feedback_minimal_change_respect_explicit_rulings`）；先前被叫停的過度設計（RecoverAccount、home_restarts、fallback、store-window 模板）不得重現。

**「改壞了」是使用者的假設，不是已驗證的因果**（方法論 5）。本 Contract 的 O1 就是要用 log、diff 與逾時常數的可達性分析回答「哪些失敗事件由哪個改動／環境造成」，不預設答案。

**開工前已知事實（我實測，QA 第 1 輪核對過；結論留給 O1）**：
- 完整收完（`GREEN LIGHT complete run`）：10-01 ×2、10-02 ×1、10-03 檔（10-04 11:31）×1、10-04 檔（10-04 17:11）×1；10-05 檔（遊戲日 10-05，15:33 起至 10-06 09:38）0 次。
- 10-06 早上的 run（08:33:21 起）：08:49:51 `Reboot #1`（呼叫者 account2、status `home`；截圖 `084924`：account2 被放大的「MuMu商店」視窗蓋住）→ 09:31:42 `BackTitle_timeo` 截圖（`093142`：account1 被「MuMu商店」蓋住）、09:32:10 `Reboot #1`（呼叫者 account1、status `friend_click`）→ 09:38:48 `Exception Error: 'NoneType' object has no attribute 'exists'` 腳本終止（account1 `friend_click`，`check EnterOthersCollectionPage`）；account1 的 `friend_click` 自 08:41:56 起近 1 小時未完成。
- `expected 2 but got 1`（視窗被蓋住導致 `find_games` 只找到 1 窗→`RebootRemote`）：09-30／10-01／10-02 為 0；10-03 檔 2 筆（10-04 00:34:01、00:40:08，**不是** 10-03 15:49，那時是 `got -1`）；10-04 檔 1 筆（14:50:25）；10-05 檔 4 筆。`got 1` 型態自 10-04 00:34 才首見，早於 10-04 09:35 第一次實跑的 `EnterGame`／`BackTitle` 新碼。
- 共用 libs（`common.py` 09-28、`utility.py` 08-01）自 09-28 起無變動（git log）。
- 工作區 `PokeCard.py` 相對 HEAD 有使用者未 commit 的 WIP：含 `friend_click()` 重寫（移除 chunk 設計與 `FRIEND_CLICK_TIMEOUT`／`handle_friend_click` 的 13 分鐘逾時出口、新增 `ProcessFriendQueue` 步驟）、BackTitle 廣告模板更換、常數與 pool 模板等；以及我本 session 的 `handle_battle` 出口與 `WaitWindows` 修復。**WIP 的 `friend_click` 早於本 session 就在跑**：Detail log 09-30 檔最早的 `friend_click` 為 16:48:59，已是連續兩行 `check ProcessFriendQueue` 的四步 FLOW（HEAD 是三步版）；`PokeCard.html`（IDE 存檔）mtime 09-30 15:59，`PokeCard.py` mtime 10-05 18:33（本 session 修改）。
- 程式碼註解第 123 行的不變量：`SECONDARY_TIMEOUT`（14 分）必須嚴格小於 `BACKTITLE_TIMEOUT`（15 分），使 BackTitle 的重開機分支不會在 secondary phase 內觸發；HEAD／`6f132ef` 的 `handle_friend_click` 有 13 分鐘逾時出口（低於 15 分），工作區 WIP 刪除該出口後 `friend_click` 成為唯一可超過 15 分鐘的 phase。
- QA 第 1 輪以 stub 實測：`region=None` 時，`friend_click`／`daily_get`／`daily_reward`／`mail_receive`／`battle`／`battle_end`／`battle_self_ready` 以及 `handle_enter`（`limit`／`pool`／`random`／`self_pvp` 四種 target，除非 `win_count>=win_target` 或 ENTER 已逾時）全部丟出同一個 `'NoneType' … 'exists'`；`idle`／`home`／`exit` 不丟。→ 豁免清單**不含 ENTER**。

## Contract        ← 執行前寫定，之後不得修改

objective: 查明 10-06 早上 run 的失敗事件各自的歸因（本 session 的 commit／工作區 WIP／環境），並以最小幅度修掉「可歸因於程式碼缺陷、且有 log 證據」的 `region` 為 None 崩潰，使其不再中斷整輪；其餘事件只歸因與記錄，待使用者裁示。

inherits: `project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md`（方法論 1、3、5、6）；`project/repeatable/game-automation/pokecard/agent/AGENT.md` 規則 4、6、8、9、9a 與已知 bug pattern（`runsikulix -r` 全域命名空間覆蓋 builtin）。

targets:
  - plans/pokecard-morning-run-completion-regression/**
  - project/repeatable/game-automation/pokecard/**

> 註：實際修改的遊戲原始碼 `PokeCard.sikuli/PokeCard.py` 位於 `game-automation` repo，不受本 repo I-1 hook 保護，僅文字聲明、不列入 `targets`。

outcomes:
  - id: O1
    kind: audit
    statement: >
      (A) 16 個 run 的事件統計表；(B) 7 個版本指紋的各檔狀況；(C) 10-06 早上 run 的 4 個失敗事件逐一歸因；(D) 68 個程式碼 hunk 的相關性判定；
      (E) `friend_click` 階段耗時對照 6 列；(F) 「視窗被蓋住」事件 7 筆的前置動作；(G) 11 個 status 在 `region=None` 下的真實 handler 實測。
      每項歸因分類只能是：「現行程式碼缺陷」「由某改動引入（指出 commit／hunk）」「環境／來源未知」「無法判定」，且須附證據（log 行、開檔的截圖、或可重現的 stub 測試、或逾時常數的可達性推演），不得無證據歸因。
    scope: >
      **基準凍結**：HEAD ＝ `cbdda75`；工作區 `PokeCard.py` sha256 `d3fde18258439f4923092c7cfc6587c1c8cc0c2435d1d41fe15c52657f0e0588`、1372 行；執行開始時先驗證，不符則停止並重新送審，不得在 Evidence 內調整 scope 數字。
      log 範圍：NAS `<NAS-SMB>\OldData\00 Old Game Log\Record\PokeCard_2026-09-30…10-04_Log.txt`（5 檔）＋本機 `0AutoLog\PokeCard_2026-10-05_Log.txt`；log 為**最新在上**。**run 範圍定義**：run k 的內容＝其自身 `PokeCard start.` 行**之上**（往檔案第 1 行方向）至上一個較新 `PokeCard start.` 行之下為止；該檔最新的 run 從檔案第 1 行起。只計開工前已存在、`PokeCard start.` 時間 ≤ 2026-10-06 08:33:21 的 run，之後新啟動的 run 不計入。
      (A) **16** 列（各檔 `PokeCard start.` 行數：09-30 4、10-01 3、10-02 1、10-03 4、10-04 1、10-05 3）。每列 8 個指標（`grep -c -F`，範圍依上述定義）：`expected 2 but got 1`、`WhileForceBreak_Reboot`、`ENTER timeout`、`home timeout`、`battle timeout`、`unknown stage`、`ExceptionException`、`BackTitle ad found`；另記起訖時間與結束型態（`GREEN LIGHT`／`ExceptionException`／其他，其他不得與例外合併歸因）。
      (B) **7** 個指紋各檔次數：主 log 的 `EnterGame launching`、`home timeout -> recover`、`home timeout -> STATUS_EXIT`、`BackTitle recover: close window`、`battle timeout -> STATUS_HOME`、`friend_click timeout -> STATUS_EXIT`；以及 Detail log（NAS `Record\Detail\PokeCard_<date>_Log.txt` 與本機 `Detail\`）中「連續兩行 `check ProcessFriendQueue`」（WIP 四步 `friend_click` FLOW 的指紋）的各檔**時間上最早**的一次出現時間（log 最新在上，勿取檔案第一個匹配）。另記 `PokeCard.html` 與 `PokeCard.py` 的 mtime。**指紋缺席不得推論程式碼不存在**（低頻事件）；log 字樣無法判定版本者結論為「無法判定」。
      (C) **4** 個事件：E1 08:49:51 `Reboot #1`、E2 09:31:42 截圖→09:32:10 `Reboot #1`、E3 09:38:48 例外、E4 account1 `friend_click` 自 08:41:56 起至 09:38:48 未完成。
      (D) **68** 個 hunk ＝ `git diff -U0 --ignore-cr-at-eol 6f132ef cbdda75 -- PokeCard.py` 的 24 個 ＋ `git diff -U0 --ignore-cr-at-eol HEAD -- PokeCard.py`（對上述 sha256 的工作區）的 44 個；每個 hunk 判定是否涉及 `region`／`RebootRemote`／`friend_click`／`BackTitle`／`handle_*` 狀態轉換／逾時出口／視窗偵測，並給 disposition。**假設揭露**：比較基準為 `6f132ef`（09-30 18:32，`CloseRemote` 那個 commit 不在比較範圍內），因 10-01 起的完整 run 都在其後，將其視為「已知良好側」，Evidence 須明寫此假設。
      (E) **6** 列：10-04 11:30 前的 run（10-03 檔）account1 自 10:33:02、account2 自 10:36:32；10-04 檔 account2 自 16:04:21、account1 自 16:08:18；10-05 檔 account1 自 08:41:56、account2 自 09:08:39 的 `friend_click` 階段。結束＝同帳號下一次出現 `<name> daily_get` 狀態行；E4 那列結束＝例外時間 09:38:48。
      (F) **7** 筆：`expected 2 but got 1` 事件（10-03 檔 2、10-04 檔 1、10-05 檔 4）。每筆列出事件前 120 秒內的主 log 與 Detail log 動作（是否有 `BackTitle ad found`、`Close MUMUADV`、哪個帳號的哪個 handler），開檔對應截圖確認被蓋住的視窗類型。
      (G) **11** 列：`STATUS_HANDLER` 的 11 個 status（`idle`、`home`、`enter`、`battle`、`battle_end`、`battle_self_ready`、`friend_click`、`daily_get`、`daily_reward`、`mail_receive`、`exit`），以**真實 handler**在 `acc["region"]=None` 下的實測結果（丟例外／不丟）。**stub 邊界**：只允許 stub 螢幕原語（`pic_click`／`Region.exists`／`hover`／`wheel`／`wait`／`dragDrop`／`CapturePic`）與 `EnterGame`／`utility.*`／假 `time`；`BackTitle`、`ExitAPP`、`BattleResult`、`BattleSurrender` 等 `PokeCard.py` 內的函式**一律用真實碼**（QA 實測：stub 掉它們會使 `battle`／`home`／`exit` 的結果失真為「不丟」）。每列須寫明前置條件：`status_time` 為新鮮值、`win_count<win_target`、secondary 逾時分支未觸發；`battle` 一列須分列 `self_pvp`／非 `self_pvp`；`enter` 一列須含 `limit`／`pool`／`random`／`self_pvp` 四種 target，另補子案例 `enter`＋`self_pvp`＋`win_count>=win_target`（該分支 `handle_enter` 本身不丟、轉 `friend_click` 後下一輪才丟）。
      合計檢查單位：16 ＋ 7 ＋ 4 ＋ 68 ＋ 6 ＋ 7 ＋ 11 ＝ **119**，另加歸因結論清單。
    verification: >
      (A)–(G) 逐項有實測值與證據來源，數字以實際指令輸出為準，附指令。
      (C) 每個事件須列：重開機（或例外）當下的**呼叫帳號與其 status**、被清掉 `region` 的帳號、以及 `region` 之後的狀態。E1 須作為「HOME 狀態的帳號被清 region → `BackTitle`→`EnterGame` 重新設定 region 並回到 enter」的自然實驗引用（08:49:23 `account2 home` → 08:56:17 `BackTitle` `not region` 分支 → `EnterGame launching` → 09:02:32 `OPEN`）；E3 須說明為何同型態的 E1 沒有崩潰（被清 region 的帳號當時 status 是否為 `home`）。
      (C) E3：以 stub 測試重現 `region=None` 時真實 `handle_friend_click` 丟出 `'NoneType' object has no attribute 'exists'`，**此測試只用來證實「崩潰存在」，不得用來判斷「是否近期引入」**（QA 已確認工作區、HEAD、`6f132ef` 三者皆會丟）。「近期引入」與否一律以**可達性**判定：在 `6f132ef`／HEAD 的 `handle_friend_click`（13 分鐘出口，低於 `BACKTITLE_TIMEOUT` 15 分鐘）下，`friend_click` 狀態的帳號 `region` 能否變成 None；與工作區 WIP（無該出口）對照，並對照 `SECONDARY_TIMEOUT < BACKTITLE_TIMEOUT` 不變量。
      (C) E4：判定是「遊戲內流程本身耗時」「重開機打斷」或「逾時出口缺失」，與 (E) 對照。E1／E2：開檔 `084924`／`093142` 並與 (F) 對照。
      歸因結論清單每列註明分類與證據；**證據不足必須寫「無法判定／未知」，不得編因果**。須明確回答使用者的假設：「本 session 的 commit（`eb38844`／`cbdda75`／工作區的 `handle_battle` 出口與 `WaitWindows` 修復）是否導致 10-06 早上失敗」，每個失敗事件逐一給「是／否／無法判定」及證據。
      **disposition 規則（預先寫定）**：(D) 中使用者 WIP 擁有的 hunk（`friend_click` 重寫、`FRIEND_CLICK_TIMEOUT` 刪除、BackTitle 廣告模板、常數與 pool 模板等，即非本 session 產生者）以及 MuMu 商店／Google Play 視窗蓋住問題（E1／E2／(F)），disposition **只能是 accept 或 defer，並註明「待使用者裁示」**，不得判為 fix；O1 唯一可判為 fix 的項目是 E3 類（`region=None` 時 handler 崩潰，含 (G) 中丟例外的 status）。O1 若另發現必須修的缺陷，須暫停並向使用者確認、走 `contract-amend:`，不在本 Contract 內擴大。
      一次性腳本與暫存檔執行後清除，附清除後 `ls`。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      O1 判定為 fix 的項目（＝E3 類）已落實於 `PokeCard.py`，**無條件**包含：
      (1) `Game_run()` 的 `for account_name, acc in accounts.items():` 迴圈內，在取得 `status` 之後、呼叫 `handler` 之前，加入內嵌檢查（**不新增函式**）：`acc["region"] is None` 且 `status` 不在 `(STATUS_IDLE, STATUS_HOME, STATUS_EXIT)` 時，
      `common.write_log("{} region missing in {} -> STATUS_HOME".format(account_name, status))`、`acc["status"] = STATUS_HOME`、`acc["status_time"] = time.time()`，然後 `continue`（不呼叫 handler）。已在 `idle`／`home`／`exit` 者與 `region` 非 None 者行為不變。**ENTER 不豁免**（見 Background 實測與 O1(G)）；O1(G) 若實測某豁免 status 在真實 handler 下會丟例外，豁免清單須相應縮減，該調整須先暫停向使用者確認。
      (2) 不新增函式（`^def ` 數量前後相同）；不改任何 `*_TIMEOUT` 常數數值；不改 `BackTitle`、`EnterGame`、`friend_click`、`handle_*`（除 (1) 外）的程式邏輯；**刻意不重設 `home_since`**（維持既有行為，Evidence 須揭露：`home_since` 在重開機當下已設，轉 HOME 後 `HOME_TIMEOUT` 自重開機起算）；不恢復或新增 `FRIEND_CLICK_TIMEOUT`、不處理 MuMu 商店／Google Play 視窗問題（皆為 O1 預先寫定的 accept／defer，待使用者裁示）。
      (3) 新增註解至多 1 行，格式 `# plans/pokecard-morning-run-completion-regression（2026-10-06）：<摘要>`（AGENT 規則 9a）。
    verification: >
      (a) diff 基準＝「修改前工作區備份（sha256 見 O1 scope）」對「修改後工作區」，變動僅限 `Game_run` 內新增的區塊；`^def ` 前後相同（43）；CR 數 0；新增行不含 `all(`／`any(`／`sum(`／`len(`／`max(`／`min(`，僅允許 `common.write_log()`／`str.format()`／`time.time()`；附 `grep` 輸出。
      (b) AGENT 規則 9a：`grep -n "plans/\|commit [0-9a-f]\{7\}"` 對本次新增行的實際輸出附 Evidence，連續註解區塊 ≤1 行。
      (c) 語法：Jython 2.7b3（`java -cp …\Sikulix-new\sikulix.jar org.python.util.jython`，`codecs` UTF-8 讀檔 `compile()`）對修改後工作區與隔離 blob 皆 OK。
      (d) 離線 stub 測試（一次性 Jython 腳本；只 `exec` 最後一個 col-0 `try:` 之前的片段；`sikuli`／`common`／`utility` 以 `sys.modules` stub，但**真實 `detect_stage`／`run_flow` 原樣取自 `common.py`**，不得手寫；exec 前注入 0 參數 `all`；exec 後以固定值假 `time` 模組；`EnterGame` stub；`sleep` stub **計數，超過 50 次即丟例外，該例外視為「被抓到」**，防止變異讓迴圈永不終止）：
      **觀察點**：以假 handler 記錄「進入 handler 當下」的 `(account, 進入時 status, 進入時 status_time)`；假 handler 事後把 `status` 設為 `STATUS_IDLE` 以終止迴圈，最終 status 一律 `idle`，不得以最終 status 判斷。「status 變 home」「status 不被本區塊改動」以 `home` 假 handler 被呼叫時的進入狀態判定。
      1. `region=None` 且 `status` ∈ {`friend_click`,`daily_get`,`daily_reward`,`mail_receive`,`battle`,`battle_end`,`battle_self_ready`,`enter`}（8 種）× account1／account2：該 status 的 handler 0 次呼叫；`home` 的假 handler 被呼叫 1 次且進入時 `status_time` ＝ 當下假時間；log 含 `region missing in <status> -> STATUS_HOME`。
      2. `region=None` 且 `status` ∈ {`idle`,`home`,`exit`}（3 種）：對應 handler 照呼叫 1 次、進入時 `status` 不被本區塊改動、無 `region missing` log。
      3. `region` 非 None 且 `status` 為 11 種（8 種受守衛 status ＋ `idle`／`home`／`exit`，**全部 11 種都跑**）：handler 照呼叫 1 次、進入時 `status` 與 `status_time` 不被本區塊改動。
      4. `enable=False` 的帳號不受影響。
      5. **雙向**：account1 region None＋account2 正常，以及 account1 正常＋account2 region None，各依 1–3 處理，互不影響。
      6. **E3 重現與修復**：以**真實** `handle_friend_click`、真實 `detect_stage`／`run_flow`（取自 common.py）與假 `home` handler，`region=None`、status `friend_click`：對修改前備份與 `6f132ef` blob 經 `Game_run` 執行丟出 `'NoneType' object has no attribute 'exists'`（只證實崩潰存在、不作歸因）；對修改後工作區不丟例外、`home` 假 handler 被呼叫、有 `region missing` log。
      7. 變異測試：至少 10 個單點變異（移除檢查、`is None` 改 `is not None`、`not in` 改 `in`、分別移除 `STATUS_IDLE`／`STATUS_HOME`／`STATUS_EXIT` 豁免各一、不重設 `status_time`、改轉 `STATUS_ENTER`、移除 `continue`、改成只看另一帳號的 region），逐一重跑測試 1–5，全數被抓到；0 個倖存（與原版等價的恆等替換須程式驗證後不計）。
      (e) 隔離 blob 驗證：基底 HEAD `cbdda75` 的快照加同一組新增行；對其重跑測試 1–6，全 PASS，且過程無 `NameError`／`KeyError`（證明新增區塊在 HEAD 基準上不依賴 WIP 名稱）。
      (f) 獨立 QA subagent 重新讀取修改後原始碼與隔離 blob，自行重跑 harness，逐項核對 (1)–(3)。
      (g) commit 採 HEAD 快照隔離，commit／push 前向使用者確認（AGENT 規則 6）；commit 前重驗 HEAD 仍為 `cbdda75`、工作區 sha256 仍為（修改後）記錄值，任一變動即停止詢問使用者。雜湊等式：修改後工作區刪去本次新增行後 sha256 ＝ 修改前備份；隔離 blob 刪去同一組新增行後 sha256 ＝ commit 前 HEAD 的該檔 blob；blob 為 LF（`tr -cd '\r' | wc -c` 為 0）；`git diff-tree -r --stat HEAD <commit>` 僅含 `PokeCard.py`；與本 session 其他未 commit 項目（`handle_battle` 出口、`WaitWindows` 修復）互不依賴，commit 前逐一確認隔離範圍，不 `git add -A`。
      (h) 文件（依機制命名，不以「整體 regression」命名，方法論 5）：`pokecard/agent/PROJECT.md` 修復索引；`items/done-region-none-guard-in-game-run.md`（Contract 連結＋濃縮摘要＋歸因結論，並**明寫**：本修復只防止崩潰、不保證早上 run 完整收完；`FRIEND_CLICK_TIMEOUT` 與 MuMu 商店視窗為待使用者裁示；**行為變更**（`daily_get`／`daily_reward`／`mail_receive` 的逾時判斷在使用 region 之前，`region=None` 時原本是「逾時→`STATUS_EXIT`（`secondary_timeout=True`）」，守衛先攔截後變成 `home`→`enter`→`friend_click` 整個 secondary 鏈重跑，`SECONDARY_TIMEOUT` 出口在 `region=None` 期間被繞過）；`BackTitle` 在 CRD 未開時每輪的 `Failed`＋`CapturePic` 既有行為；`EnterGame` 不保證重設 region（錨點被蓋住時 region 仍為 None，靠 `HOME_TIMEOUT` 升級）；重開機後另一帳號的 stale region 與 `handle_exit` 在 `region=None` 時 `ExitAPP` 用 SCREEN 找圖的既有行為；`home_since` 刻意不動）；新建 `items/todo-friendclick-no-timeout-exit-breaks-secondary-invariant.md`（記錄 E4 與不變量，待使用者裁示，不與環境問題合併）；`todo-friendclick-region-none-exception-after-reboot.md`、`todo-mumu-store-window-covers-account2-startup-reboot.md` 補處置說明；`STATE.md`；`runtime/PROCESS_LOG.md`；`pokecard/USER-PROMPT.md` verbatim append（使用者本次指令）。
      (i) 一次性腳本與暫存檔（含 QA 與我的 harness）執行後清除，附清除後 `ls`。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: >
      下次排程實際出現「帳號 `region` 為 None 而狀態不在 idle／home／exit」時，log 出現 `<name> region missing in <status> -> STATUS_HOME`，且該輪腳本不因 `'NoneType' object has no attribute` 終止。
    verification: >
      以排程產生的 `PokeCard_<date>_Log.txt` 與 Detail log 為證據（AGENT 規則 8 例外：被驗證對象是腳本狀態機）。**GREEN 需同時滿足**：(i) 觀察到 `region missing in` log；(ii) 自該 log 起至**同一 run 結束**（**時間上之後**的第一個 `PokeCard start.` 或該 run 的 `lock deleted`；log 最新在上，勿以檔案位置判斷先後），主 log 不出現內含 `'NoneType' object has no attribute` 的 `ExceptionException`（其他無關例外不影響本條）。
      附記（觀察到才寫，**不影響 GREEN**）：該帳號之後是否 `home`→`enter`（或 `EnterGame launching`）並推進到非 home 的後續狀態；恢復情形受 MuMu 視窗是否被商店蓋住等環境因素影響，不得因恢復失敗而判守衛無效。事件頻率不可控，O3 可能長期 RED，屬已知；尚未觀察到時 Evidence 的 O3 條目以 `status: RED` 標示並附「靜態驗證完成，真實驗證待觀察」，不得寫「已修復」。
completion: all outcomes GREEN

## Evidence        ← 執行中／後才填

- outcome: O1
  checked: 119
  enumeration: >
    (A) 16 個 run 列（各檔 `PokeCard start.` 4/3/1/4/1/3）＋(B) 7 個指紋（6 主 log＋Detail 連續兩行 `check ProcessFriendQueue`）＋(C) 4 事件（E1–E4）＋(D) 68 個 hunk（24＋44，歸屬 `eb38844` 7、`cbdda75` 17、使用者 WIP 41、本 session 3）＋(E) 6 列＋(F) 7 筆＋(G) 11 個 status（展開 21 子案例）；逐項列於 `evidence/o1-audit.md`。16+7+4+68+6+7+11＝119。基準 HEAD `cbdda75`、工作區 sha256 `d3fde182…0588`／1372 行，開工前驗證相符。
  findings:
    - id: F1
      location: Game_run()（備份 1200–1233 行）／(G) 8 個 status
      issue: region 為 None 時 friend_click／daily_get／daily_reward／mail_receive／battle／battle_end／battle_self_ready／enter 的真實 handler 丟 'NoneType' … 'exists'；idle／home／exit 不丟
      disposition: fix（O2）
    - id: F2
      location: D2-07、D2-41（及相關 D2-21／22／29／30／33）
      issue: 使用者 WIP 刪除 FRIEND_CLICK_TIMEOUT 與 handle_friend_click 的 13 分鐘出口，SECONDARY_TIMEOUT < BACKTITLE_TIMEOUT 不變量對 friend_click 失效
      disposition: defer（待使用者裁示；已立 todo item）
    - id: F3
      location: E1／E2／(F) 共 7 筆
      issue: MuMu 商店（4）／Google Play（2）／無法判定（1）視窗蓋住，無可歸因的程式碼動作
      disposition: defer（待使用者裁示）
    - id: F4
      location: E3 09:38:14–09:38:44
      issue: 重開機後另一帳號 stale region 空轉約 30 秒
      disposition: accept
    - id: F5
      location: handle_exit／ExitAPP（region 為 None 時）
      issue: 非 strict ExitAPP 用 SCREEN 找圖可能點到另一帳號視窗
      disposition: accept
    - id: F6
      location: BackTitle `not region` 分支／EnterGame
      issue: CRD 未開時每輪 Failed＋CapturePic；EnterGame 不保證重設 region
      disposition: accept
    - id: F7
      location: D1-17
      issue: reboot_count>3 → STATUS_EXIT 出口被移除（重開機次數無上限，16 個 run 從未觸及）
      disposition: accept（待使用者裁示是否接受）
    - id: F8
      location: D1-04／D2-10
      issue: eb38844 的 all() 缺陷（10-04 09:35:54）已由 WaitWindows 修復
      disposition: accept
    - id: F9
      location: R14／R15
      issue: 18:00:11、21:09:46 無預警結束，原因無法由 log 判定，與 E1–E4 無關
      disposition: accept（已另立 item）
    - id: F10
      location: BackTitle 逾時基準（E1）
      issue: RunSelfPVP 啟動時設的 status_time 把 EnterGame 啟動窗口時間算進 15 分鐘（推論）
      disposition: accept
  status: GREEN
  note: 證據完備、QA 執行後審核核對通過；Contract O1 verification 末句「一次性腳本與暫存檔清除並附 ls」已於 commit `a3c16bc` 與 QA 最終核准後完成（清除後 ls 見 `evidence/o2-implementation.md` (i)）。 結論：E1–E4 對「本 session 的 commit 是否導致失敗」皆為「否」；失敗歸因＝環境（商店視窗蓋住；`got 1` 型態自 10-04 00:34 首見，放大視窗現象最早有證據為 10-03 15:49，兩者皆早於 eb38844/cbdda75 進入工作區）＋使用者 WIP 無 friend_click 逾時出口（自 09-30）＋既有 `region=None` 防呆缺漏。審計由 QA subagent 執行，我抽核了 GREEN 5、例外 2、重開機 14、battle timeout 2、hunk 歸屬等數字。

- outcome: O2
  evidence: >
    O2(1)(2)(3) 已落實於工作區 `PokeCard.py`（`Game_run` 內 6 個新增行、0 刪除；`^def ` 43→43；CR 0；無常數數值變動）。(a) hunk 僅限上述區塊；(b) 規則 9a 單行註解；(c) Jython `compile()` 工作區與隔離 blob 皆 OK；
    (d) 離線 stub 測試 1–5 對工作區與隔離 blob ALL PASS、對修改前版本 FAIL；測試 6（E3 重現與修復，真實 `handle_friend_click`＋真實 `detect_stage`／`run_flow`）修改前／`6f132ef`／HEAD 皆丟、守衛後不丟；測試 7 變異 13 個全部 caught；(e) 隔離 blob（HEAD＋同一組 6 行）測試 1–6 PASS 無 NameError；(g) 兩條 sha256 雜湊等式成立。詳見 `evidence/o2-implementation.md`。
    (g) 已隔離 commit `a3c16bc`（父 `cbdda75`，+6 行，隔離 blob sha256 `9d9b8bb5…5303`）並 push origin+nas（2026-10-06 使用者授權）；(f) QA 執行後審核已做（缺陷 D1–D4 已處理，D2＝known-good 事後補存，見 o2-implementation.md）。(i) 清除已完成（見 `evidence/o2-implementation.md` (i)）。 (h) 文件已補（PROJECT 索引、`items/done-region-none-guard-in-game-run.md`、`items/todo-friendclick-no-timeout-exit-breaks-secondary-invariant.md`、兩個 todo 處置補記、STATE、PROCESS_LOG、USER-PROMPT）。
  status: GREEN
  note: O2(a)–(i) 全部完成：隔離 commit `a3c16bc`（使用者授權、已 push origin+nas）、QA 執行後審核核准（D1–D4 已處理）、暫存檔已清除並附 ls。

- outcome: O3
  status: RED
  evidence: 靜態驗證完成，真實驗證待觀察。尚未有排程在守衛下觸發 `region missing in … -> STATUS_HOME` 的樣本；觀察條件見 O3 verification。不得寫「已修復」。
