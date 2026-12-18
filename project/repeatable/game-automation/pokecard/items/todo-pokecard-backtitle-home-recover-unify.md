# pokecard-backtitle-home-recover-unify（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-backtitle-home-recover-unify`，2026-12-19 轉入；狀態判定：plan 內有 RED outcome，未完成。
- 證據檔：`runtime/plan-evidence/pokecard-backtitle-home-recover-unify/`（2 個文字檔）。
- 個資已換成佔位符。

---

# pokecard-backtitle-home-recover-unify

## Background（僅供閱讀脈絡，非 Contract 區塊，不受 doctrine #7 凍結）

使用者 2026-10-04 裁示（`/project-run`）：`BackTitle()` 和 `home` 的處理統一——有問題先關窗重開、過久才重開機、**不要跳 `STATUS_EXIT`**，且要**最小幅度**。待辦 item：[`todo-backtitle-home-unify-restart-window-then-reboot.md`](../../project/repeatable/game-automation/pokecard/items/todo-backtitle-home-unify-restart-window-then-reboot.md)。上一輪為此起草、被使用者叫停的 `plans/pokecard-home-close-window-restart/`（未 commit）含有「退回 `STATUS_EXIT`」、`home_restarts`、新增獨立復原函式等違背裁示的設計，**不是本 Contract 的依據**。

要解決的事件（各自獨立；共用的是「復原動作」，不是成因，方法論 5）：
1. [`todo-account2-stuck-on-profile-page-home-loop.md`](../../project/repeatable/game-automation/pokecard/items/todo-account2-stuck-on-profile-page-home-loop.md)：10-03 account2 停在對手個人檔案頁，`handle_home` 20 分鐘 `home timeout -> STATUS_EXIT` → `retry ENTER` → `ENTER timeout` → `home`，約 30 分鐘一輪循環約 5 小時。**本 Contract 涵蓋這一類**。
2. [`todo-mumu-store-window-covers-account2-startup-reboot.md`](../../project/repeatable/game-automation/pokecard/items/todo-mumu-store-window-covers-account2-startup-reboot.md)：MuMu 商店／Google Play 放大視窗蓋住遊戲視窗，`BackTitle()` 15 分鐘 escalation 判定 `RunningCheck()` 失敗而 `RebootRemote()`。**本 Contract 不涵蓋**：標準關閉鈕錨點 `1780566611497.png` 在放大視窗上比對不到（QA 實測 `003333_BackTitle_timeo.png`、`154942_BackTitle_timeo.png` 皆為 0），而「呼叫者視窗缺失時先關窗」的第一階對這類事件同樣無效（偵測錨點與關閉錨點在 7 張截圖中沒有任何一張是「偵測不到但關閉鈕找得到」）；這類事件維持現行的 `RebootRemote()`（`RunningCheck()` 失敗路徑只移除 `STATUS_EXIT`，其餘不變），不比現況差。已記為 defer（見 O1 findings）。

現況（`PokeCard.py`，工作區 2026-10-04，已含上一個 Contract `plans/pokecard-entergame-detect-per-account` 尚未 commit 的 `EnterGame(acc=None)`／`DetectWindows()`／`WaitWindows()` 改寫）：
- `handle_home()`：`home_since` 滿 `HOME_TIMEOUT`(20min) → `STATUS_EXIT`＋`secondary_timeout=True`；否則呼叫 `BackTitle(acc)`，True 才進 ENTER。
- `BackTitle()`：`not region` 分支呼叫無參 `EnterGame()`；HOME 專屬標記早退；`status_time` 超過 `BACKTITLE_TIMEOUT`(15min) 時截圖、重設 `status_time`，`RunningCheck()` 失敗才 `reboot_count++` → `reboot_count>3` 設 `STATUS_EXIT`，否則 `region=None`、`home_since=now`、`RebootRemote()`。
- `ExitAPP(acc)`：`while True` 反覆點 `1780566611497.png`+offset(264,0)；錨點找不到時零迭代也 `return True`；`region=None` 時 `pic_click` 退回全螢幕搜尋（`libs/common.py:278`）。
- F7 歷史（`CODE-COMMENT-ARCHIVE.md`）：`home_since` 是刻意獨立於 `BackTitle()` `status_time` 的外層計時，本次不改計時機制與常數。

設計（最小幅度，**不新增函式**）——兩個觸發點共用 `BackTitle()` 內既有的 escalation 區塊，`handle_home` 逾時時以 `force` 進入：
1. `BackTitle(acc, force=False)`：新增 `force`；`force` 為 True 時跳過 `status_time` 與 `RunningCheck()` 判斷直接進入 escalation，且**繞過 `not region` 分支**（`region` 為 None 時 `ExitAPP(strict=True)` 必回 False，自然落到整機重開）。HOME 標記早退仍排在 escalation 之前（`region` 非 None 才檢查）。
2. escalation 階梯（`acc["recover_count"]`，`accounts` 新增欄位，預設 0；`BackTitle()` 回 True 時歸零）：
   - **第一階只由 `force` 觸發**：`force` 且 `recover_count==0` 且 `ExitAPP(acc, strict=True)` 回 True → `acc["region"]=None`、`recover_count=1`、重設 `home_since`，`return False`（下一 tick `not region` → `EnterGame()` 只重啟缺窗者）。
   - 其餘一律走原本的 `RebootRemote()` 路徑（`reboot_count++`、log `BackTitle WhileForceBreak_Reboot #n`、`region=None`、`home_since` 重設、`RebootRemote()`），並使 `recover_count` 遞增：包含第二次以後、第一階關窗失敗、以及非 `force` 的 15 分鐘 `RunningCheck()` 失敗（維持現行行為）。
   - 刪除 `reboot_count>3 -> STATUS_EXIT` 分支（使用者裁示）。
3. `handle_home()`：刪除 `HOME_TIMEOUT` 分支內的 `STATUS_EXIT`＋`secondary_timeout=True`＋計時重設；改為 `timed_out = time.time() - acc["home_since"] > HOME_TIMEOUT`，`timed_out` 時寫 log 後以 `BackTitle(acc, force=timed_out)` 取代原本的 `BackTitle(acc)` 呼叫，其後既有成功處理不變。
4. `BackTitle()` 的 `not region` 分支（非 `force` 時）：`EnterGame()` 返回後，僅當 `acc["region"]` 已重新設定才重設 `home_since`（`status_time` 僅在 `acc["status"]==STATUS_HOME` 時重設）。`EnterGame` 一再失敗（`region` 仍 None）時不重設，`home_since` 逾時後下一次 `handle_home` 以 `force` 進入階梯，`region` 為 None 直接走整機重開，不會停在無限重試 `EnterGame`。
5. `ExitAPP(acc, strict=False)`：`strict=False`（`handle_exit` 既有呼叫）行為不變；`strict=True` 時標準錨點分支要求 `acc["region"]` 非 None、最多點擊 5 次、僅「迴圈內某次檢查找不到錨點而自然結束且至少點擊過 1 次」回 True（點滿 5 次即回 False）。

已知限制／風險（使用者已裁示的取捨，不在本 Contract 內重新討論）：不再有 `STATUS_EXIT` 終點，若復原一再失敗，帳號會停留在 `home` 並重複整機重開，期間持有 `RemoteRun_lock`；`handle_exit` 內 `reboot_count>3` 與 `retry ENTER` 兩個分支因此變成不可達（死碼，保留不動，見 O1）；第一階關窗與下一 tick 之間，另一帳號若剛好逾 15 分鐘，`RunningCheck()` 因窗數不足失敗可能打斷局部重開（機率低）；`RunCMD` 依賴遠端預先開好的 CMD 視窗；單一 MuMu 實例重啟後視窗位置無既有證據；`PokeCard.py` 位於 `game-automation` repo，工作區有使用者未 commit WIP，commit 採 HEAD 快照隔離；**依賴** `plans/pokecard-entergame-detect-per-account` 的 `EnterGame` 改寫已 commit（見 O2(g)）。

### QA 第 1 輪（不核准，D1-D7）的修訂摘要

D1 `force` 繞過 `not region` 分支，`EnterGame` 一再失敗時階梯才會前進；D2 刪除非 `force` 的第一階（關閉錨點在呼叫者視窗缺失時無法點到，三筆歷史 `WhileForceBreak_Reboot` 沒有一筆會被救到），因此不再需要 `DetectWindows` 判定；D3 scope 總量釘死為 116、log 來源釘死為 `PokeCard_2026-10-03_Log.txt`、Finder 相似度寫明預設 0.7；D4 stub 測試規格（spy、各帳號輪流作呼叫者、`ExitAPP` 邊界、新增 D1 情境與 HOME 標記早退測試）；D5 O3 的遊戲端證據條件改為可判定；D6 `handle_exit` 不可達分支與兩處失真註解的 disposition，並允許只改該兩處註解；D7 diff 基準時序與備份 sha256／行數。

## Contract        ← 執行前寫定，之後不得修改

objective: 把 `PokeCard.py` 的 `BackTitle()` 與 `handle_home()` 逾時處理統一為同一階梯：`home` 逾時先關閉該帳號遊戲視窗後重開，仍卡住（過久）才 `RebootRemote()`；移除所有「直接 `STATUS_EXIT`」路徑（`handle_home` 的 `HOME_TIMEOUT` 分支與 `BackTitle()` 的 `reboot_count>3` 分支）。

inherits: `project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md`（方法論 1、3、5、6）；`project/repeatable/game-automation/pokecard/agent/AGENT.md` 規則 4、6、8、9、9a。

targets:
  - plans/pokecard-backtitle-home-recover-unify/**
  - project/repeatable/game-automation/pokecard/**

> 註：實際修改的遊戲原始碼 `PokeCard.sikuli/PokeCard.py` 位於 `game-automation` repo，不受本 repo I-1 hook 保護，僅文字聲明、不列入 `targets`。

outcomes:
  - id: O1
    kind: audit
    statement: >
      (A) 窮盡列出修改前工作區 `PokeCard.py`（備份副本，記錄 sha256 與行數）中與本次改動相關的行，逐筆判定影響與 disposition，並列出新舊行為差異清單。
      (B) 以實測確認「標準關閉鈕錨點」的適用範圍：用 `Finder.findAll()`（預設相似度 0.7，與 `ExitAPP` 現行用法一致）回報 `1780566611497.png` 對指定截圖的匹配數。
      (C) 歷史 escalation／home 逾時事件分類：判定新階梯對各類事件是否涵蓋，未涵蓋者給 disposition。
    scope: >
      (A) 以 `grep -n -F` 對修改前工作區備份取下列 10 種字樣的所有行，計「(行, 字樣)」配對：`BackTitle(`(23)、`ExitAPP(`(3)、`RebootRemote(`(2)、`STATUS_EXIT`(17)、`reboot_count`(10)、
      `home_since`(10)、`HOME_TIMEOUT`(3)、`BACKTITLE_TIMEOUT`(3)、`secondary_timeout`(10)、`RunningCheck(`(2)，合計 **83** 條配對（2026-10-04 實測，不重複行數 78；計數單位固定為配對，
      Evidence 的 enumeration 須逐配對列出；執行時以實際 grep 為準，不符須如實回報）。
      (B) 截圖 7 張（均位於 `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\`）：`003333_BackTitle_timeo.png`、`173918_BackTitle_timeo.png`、`172845_pvp_s1_ready_wa.png`、`004450_pvp_s1_ready_wa.png`、
      `010243_BackTitle_timeo.png`、`013513_BackTitle_timeo.png`、`154942_BackTitle_timeo.png`；1 個樣板 × 7 張 = **7** 格。
      (C) `Detail\` 內全部 `*_BackTitle_timeo.png`（2026-10-04 為 **17** 張，以執行時 `ls` 為準）；事件來源釘死為 `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\PokeCard_2026-10-03_Log.txt`（及 `Detail\PokeCard_2026-10-03_Log.txt`）：
      `WhileForceBreak_Reboot` **3** 筆、`home timeout` **6** 筆（兩份檔案各自筆數相同，Evidence 須各自回報）。
      合計檢查單位：83 + 7 + 17 + 3 + 6 = **116**。
    verification: >
      (A) 83 條配對逐筆有「影響／無影響」與 disposition（fix／accept／defer）。行為差異清單必須逐項列出並給 disposition，至少含：
      (a) `handle_home` 的 `HOME_TIMEOUT` 由「`STATUS_EXIT`＋`secondary_timeout=True`」改為「以 `BackTitle(acc, force=timed_out)` 取代原本 `BackTitle(acc)` 呼叫」；
      (b) `BackTitle()` 刪除 `reboot_count>3 -> STATUS_EXIT`；`handle_exit` 內 `reboot_count>3` 分支與 `else` 的「retry ENTER、重置 `secondary_timeout`」分支因此不可達（self_pvp 的 `STATUS_EXIT` 只剩 `handle_enter` 達標與 secondary 逾時），
      記為 accept（死碼保留），並對 `handle_exit` 內提到「BackTitle 內部 `reboot_count>3` 直接設 `STATUS_EXIT`」的三行註解區塊（約 1152-1154 行）與 `reboot_count>3` 分支註解（約 1161 行）給 disposition；
      (c) 新增 `recover_count` 欄位與歸零時機（`BackTitle()` 回 True 的兩個回傳點）；
      (d) `ExitAPP(strict=True)`：`region` 為 None 不執行標準錨點分支、最多 5 次點擊、回傳語意；`strict=False`（`handle_exit` 呼叫）與零迭代回 True 的舊行為不變；
      (e) `not region` 分支 `EnterGame()` 返回後的計時重設條件，以及 `force` 時繞過該分支；
      (f) 非 `force` 的 `RunningCheck()` 失敗路徑：維持 `RebootRemote()`，只移除 `STATUS_EXIT`，並使 `recover_count` 遞增；
      (g) 無 `STATUS_EXIT` 終點後的循環風險（使用者已裁示接受，記為 accept）；
      (h) `handle_exit` 的 `ExitAPP(acc)` 在 `region` 為 None 時退回全螢幕搜尋的既有風險（`strict=False` 不改）：必須有明確 disposition 與理由；
      (i) 兩種觸發（15 分鐘 `status_time` 的 escalation 與 20 分鐘 `home_since`）的關係與先後；
      (j) `WhileForceBreak_Reboot #n` log 字樣由 `RunningCheck` 失敗與 `force` 兩條路徑共用，之後以該字樣稽核歷史事件會混在一起。
      (B) 7 格全部實測，預期值：`003333`＝0、`173918`＝2、`172845`＝2、`004450`＝2、`010243`＝2、`013513`＝2、`154942`＝0（QA 2026-10-04 先前審核測得此組值；本 Evidence 須自行重測並貼輸出）；
      任一格不符預期須列為 finding 並說明對設計的影響。一次性腳本與暫存檔執行後清除，附清除後 `ls` 輸出。
      (C) 17 張逐張分類表齊全（商店蓋窗／Google Play 放大／個人檔案頁／零視窗／其他），張數等於 `ls` 實際數；`WhileForceBreak_Reboot` 3 筆與 `home timeout` 6 筆逐筆列出（時間、帳號、對應截圖）；
      對每一類標示「新階梯是否涵蓋」：**三筆歷史 `WhileForceBreak_Reboot` 皆不涵蓋（維持 `RebootRemote()`），須如實記錄；商店蓋窗、Google Play 放大、零視窗記為 defer 並指向 todo item**；涵蓋者（個人檔案頁 `home timeout` 類）標明走第一階。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      O1 判定需要修的每一項均已落實於 `PokeCard.py`，且至少包含：
      (1) `accounts` 兩個帳號新增 `"recover_count": 0`。
      (2) `BackTitle(acc, force=False)`：`force` 為 True 時繞過 `not region` 分支、並跳過 `status_time` 與 `RunningCheck()` 條件直接進入 escalation（仍先截圖 `*_BackTitle_timeout`、重設 `status_time`）；
      HOME 專屬標記早退僅在 `region` 非 None 時檢查，且排在 escalation 之前。
      (3) escalation 階梯：`force` 且 `acc["recover_count"]==0` 時呼叫 `ExitAPP(acc, strict=True)`；回傳 True → `acc["region"]=None`、`acc["recover_count"]=1`、`acc["home_since"]=time.time()`、寫 log `BackTitle recover: close window`、`return False`，**不呼叫 `RebootRemote()`**。
      其餘情況（`recover_count>=1`、`ExitAPP` 回 False、非 `force` 的 `RunningCheck()` 失敗）執行原本的 `RebootRemote()` 路徑（`reboot_count` 遞增與 log `BackTitle WhileForceBreak_Reboot #n`、`region=None`、`home_since` 重設、`RebootRemote()`），並使 `recover_count` 遞增；
      非 `force` 且 `RunningCheck()` 通過時行為不變。`force` 進入 escalation 後一律 `return False`，不得繼續執行後面的 `region` 點擊流程（`region` 可能為 None）。**刪除** `reboot_count>3 -> STATUS_EXIT` 分支。
      (4) `BackTitle()` 回 True 的兩個回傳點（HOME 專屬標記早退與最後 10 秒重新驗證）皆將 `acc["recover_count"]` 歸零。
      (5) 非 `force` 的 `not region` 分支：`EnterGame()` 返回後，僅當 `acc["region"]` 非 None 才重設 `acc["home_since"]`；`acc["status_time"]` 僅在 `acc["status"]==STATUS_HOME` 時重設；`region` 仍為 None 時兩者都不重設。
      (6) `handle_home()`：刪除 `HOME_TIMEOUT` 分支內的 `STATUS_EXIT`／`secondary_timeout=True`／`status_time`／`home_since` 舊重設；改為 `timed_out = time.time() - acc["home_since"] > HOME_TIMEOUT`，`timed_out` 時寫 log `<name> home timeout -> recover`，
      並以 `BackTitle(acc, force=timed_out)` 取代原本的 `BackTitle(acc)` 呼叫；`BackTitle` 回 True 時的既有成功處理（`status_time` 重設、`home_since=None`、`status=STATUS_ENTER`）不變。
      (7) `ExitAPP(acc, strict=False)`：`strict=False` 行為與修改前逐字相同；`strict=True` 時標準錨點分支要求 `acc["region"]` 非 None，最多點擊 5 次；迴圈內某次檢查找不到錨點而結束且至少點擊過 1 次回 True，點滿 5 次或零點擊回 False。
      (8) 不改動：所有 `*_TIMEOUT` 常數數值、`find_games`、`RunningCheck`、`EnterGame`／`DetectWindows`／`WaitWindows`、`handle_exit` 的程式邏輯。允許只更新註解（不得改動程式邏輯）：`PokeCard.py` 的 `HOME_TIMEOUT` 常數行單行註解；`handle_exit` 開頭 `home_since` 重置處的三行註解區塊（提到「BackTitle 內部 `reboot_count>3` 直接設 `STATUS_EXIT`」）收斂為 ≤1 行；`handle_exit` 內 `reboot_count>3` 分支的單行註解視需要修正以免失真；所有新增／修改註解須通過規則 9a 的 ≤1 行檢查。
    verification: >
      (a) diff 基準：「修改前工作區備份」（記錄 sha256 與行數）對「修改後工作區」，變動 hunk 僅限 (1)-(8) 涉及的 `accounts` 欄位、`BackTitle`、`handle_home`、`ExitAPP` 與上述單行註解；`grep -c "^def "` 前後相同（43）。
      (b) `sed -n` 輸出 `BackTitle`、`handle_home`、`ExitAPP` 新版逐項對照 (2)-(7)；`STATUS_EXIT` 在 `handle_home` 與 `BackTitle` 內不再出現（`grep -n` 輸出附 Evidence）。
      (c) AGENT.md 規則 9a：`grep -n "plans/\|commit [0-9a-f]\{7\}"` 對本次新增／修改行的輸出，每個連續註解區塊 ≤1 行（新增指標註解格式 `# plans/pokecard-backtitle-home-recover-unify（2026-10-04）：<摘要>`）。
      (d) 語法檢查：`java -cp <Sikulix-new\sikulix.jar> org.python.util.jython <腳本>` 對修改後 `PokeCard.py` 做 `compile()`（只 compile，不載入執行，以 `codecs` UTF-8 讀檔），附輸出。
      (e) 離線 stub 測試：一次性 Jython 腳本，以 `codecs` UTF-8 讀入修改後 `PokeCard.py`，先以 `sys.modules` 放入 `sikuli`／`common`／`utility` stub，只 `exec` 最後一個 col-0 `try:`（主流程）之前的片段，exec 後把 `time` 換成假模組（含 `time()`、`strftime()`、`sleep()`，不得直接指派 `time.time`），
      stub 提供 `common.init_paths`、`LogPath`、`LogFile`、`write_log`、`pic_click`、`CapturePic`、`CheckDailyFinish`、`Semaphore`，`utility.RunCMD`／`OpenRemote`／`RebootRemote`，`Region`（含 `exists`）、可鏈式 `.similar()`／`.targetOffset()` 的 `Pattern`、`FindFailed`、`findAll`、`sleep`、`wait`；
      `RunningCheck`、`ExitAPP`、`EnterGame` 依各測試需要換成可記錄呼叫（參數、次數）的 spy／stub，`RebootRemote` 為記錄呼叫的 stub，**`BackTitle` 與 `handle_home` 一律使用真實程式碼**（需要「`BackTitle` 被以 `force=True` 呼叫」的斷言時，以 spy 包住真實 `BackTitle` 再轉呼叫）。不碰螢幕、不需 semaphore。
      凡涉及「呼叫者」的測試（1-4、7），account1 與 account2 各作一次呼叫者。涵蓋並回報輸出：
      1. `handle_home` 逾時（`home_since` 已過 `HOME_TIMEOUT`）＋`recover_count==0`＋`ExitAPP(strict=True)` stub 回 True：spy 確認 `BackTitle` 以 `force=True` 呼叫、`ExitAPP` 以 `strict=True` 且對呼叫者自己的 `acc` 呼叫；
      `acc["region"] is None`、`recover_count==1`（0→1）、`RebootRemote` 呼叫 0 次、`acc["status"]` 未被設為 `STATUS_EXIT`、`secondary_timeout` 仍為 False、`home_since` 與 `status_time` 已被重設為新的時間、`CapturePic` 被呼叫 1 次（檔名含 `_BackTitle_timeout`）、log 含 `home timeout -> recover` 與 `BackTitle recover: close window`。
      2. 同上但 `recover_count==1`：`ExitAPP` 呼叫 0 次、`RebootRemote` 呼叫 1 次、`region is None`、`recover_count==2`、`status` 未被設為 `STATUS_EXIT`、`reboot_count` 遞增 1。
      3. `recover_count==0`＋`ExitAPP(strict=True)` stub 回 False：`RebootRemote` 呼叫 1 次、`recover_count==1`（0→1，因走重開機路徑而遞增）、`region is None`、`CapturePic` 被呼叫 1 次、`status_time` 已被重設。
      4. 非 `force` escalation（`status_time` 已過 `BACKTITLE_TIMEOUT`）：(4a) `RunningCheck` stub 回 False → `ExitAPP` 呼叫 0 次、`RebootRemote` 呼叫 1 次、`recover_count` 遞增、`status` 未被設為 `STATUS_EXIT`（含 `reboot_count` 已為 4 以上的情境，舊版會設 `STATUS_EXIT`）；
      (4b) `RunningCheck` stub 回 True → `ExitAPP`／`RebootRemote` 皆 0 次，且繼續執行後續廣告處理流程（stub 下 `region.exists` 全回 False，故 `BackTitle` 回 False）。
      5. `force` 但 `region` 為 None（`EnterGame` 一再失敗的情境）：不呼叫 `EnterGame`，`ExitAPP`（真實版，strict=True，`region` 為 None）回 False，`RebootRemote` 呼叫 1 次，`recover_count` 遞增，`CapturePic` 被呼叫 1 次、`status_time` 已被重設。
      6. `force` 且 HOME 專屬標記存在：`BackTitle` 回 True、`recover_count` 歸零、`ExitAPP`／`RebootRemote` 皆 0 次；`handle_home` 隨後 `status==STATUS_ENTER`、`home_since is None`。
      7. `BackTitle()` 回 True 的兩條路徑（HOME 標記早退、最後 10 秒重新驗證）後 `recover_count` 皆為 0（先設為非 0 再驗證）；stub 的 `region.exists(img, wait)` 須依第二個參數區分：早退路徑為 `wait=0` 回 True，重新驗證路徑為 `wait=0` 回 False、`wait=10` 回 True。
      8. 非 `force` 的 `not region` 分支：(8a) `EnterGame` stub 讓 `region` 被設定 → `home_since` 被重設、`status==STATUS_HOME` 時 `status_time` 被重設、`status` 為其他值時 `status_time` 不變；(8b) `EnterGame` stub 讓 `region` 仍為 None → `home_since`、`status_time` 皆不變。
      9. `ExitAPP(strict=True)`（真實版）：(9a) `region is None` → 標準錨點分支不執行、回 False；(9b) 錨點永遠存在 → 恰好 5 次點擊後回 False；(9c) 前 4 次存在、第 5 次檢查找不到 → 4 次點擊後回 True；(9d) 錨點一開始就不存在 → 零點擊、回 False。
      `strict=False`：零迭代回 True、點擊後找不到回 True，與舊版逐字行為一致。
      10. `handle_home` 未逾時：`BackTitle` 以 `force=False` 呼叫；`BackTitle` stub 回 True 時進 `STATUS_ENTER` 且 `home_since is None`（既有行為不變）。
      一次性腳本清除後附 `ls`。
      (f) 獨立 QA subagent 重新讀取修改後原始碼，逐項核對 (1)-(8)，結果附 Evidence。
      (g) commit 採 HEAD 快照隔離：commit 前確認 HEAD 已含 `plans/pokecard-entergame-detect-per-account` 的 `EnterGame` 改寫（commit hash 記入 Evidence），否則停下來請使用者先處理，且 diff 基準「修改前工作區對 HEAD 的 `git diff -U0`」須在該 commit 之後取得；
      `git diff-tree -r --stat HEAD <commit>` 僅含 `PokeCard.py`；「commit 內該檔 blob 與工作區的 `git diff -U0`」其 `+`／`-` 內容行（忽略 `@@` 行號）逐行等於修改前工作區對 HEAD 的 `git diff -U0` 的 `+`／`-` 內容行（方法論 6 步驟 3，即使用者原有 WIP 逐字未變）；commit／push 前已向使用者確認。
      (h) 文件：`project/repeatable/game-automation/pokecard/agent/PROJECT.md`「Contract修復索引」補列本次修復；`items/` 新建 `done-backtitle-home-recover-unify.md`（Contract 連結＋濃縮摘要，並明寫「O3 真實驗證待觀察」與「商店／Google Play 放大視窗未涵蓋」）；
      `items/todo-backtitle-home-unify-restart-window-then-reboot.md` 補處置說明；`todo-account2-stuck-on-profile-page-home-loop.md`、`todo-mumu-store-window-covers-account2-startup-reboot.md` 補處置說明；`STATE.md` 已完成索引與待辦索引更新；`runtime/PROCESS_LOG.md` append。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: >
      下次排程實際出現 `home timeout`（account 在 `home` 狀態滿 `HOME_TIMEOUT`）時，log 顯示新階梯被執行且未跳 `STATUS_EXIT`：出現 `<name> home timeout -> recover` → `BackTitle recover: close window`（含 `ExitAPP closeMUMU`）→
      `EnterGame launching <僅缺窗的該帳號>` → `EnterGame OPEN`，之後該帳號狀態回到 `enter`／`battle`。
    verification: >
      以排程產生的 `PokeCard_<date>_Log.txt` 與 Detail log 為證據（AGENT.md 規則 8 例外：被驗證對象是腳本復原流程本身）。遊戲端恢復的佐證須至少一項：(i) 事件 `EnterGame OPEN` 之後、該帳號的任一張 `Detail\` 自動截圖（檔名時間戳晚於 `EnterGame OPEN`），開檔確認為遊戲畫面；
      或 (ii) 該時段沒有此類截圖時，事件之後 log 出現該帳號遊戲畫面比對成功的訊號（如 `[pic_click][find] Found: pvp_s1_ready_wanfa.png` 或 `Enter_battle OK`），並在 Evidence 明寫無截圖的原因。
      觀察項（觀察到才附記，不影響 GREEN 判定）：重啟單一實例後視窗是否落回原 X 位置（`[DetectWindows] Save Region`）；第二階（`RebootRemote`）是否被觸發及其結果；是否出現 `STATUS_EXIT`（不應再因 `home timeout`／`reboot_count>3` 出現）。
      結案規則：觀察到上述第一階流程且帳號恢復推進才可 GREEN；尚未觀察到時 Evidence 的 O3 條目以 `status: RED` 標示並附「靜態驗證完成，真實驗證待觀察」（前例：`plans/pokecard-enterbattle-stuck-tab-recovery` 的 O3），不得寫「已修復」。
completion: all outcomes GREEN

## Evidence        ← 執行中／後才填

- outcome: O1
  checked: 116
  enumeration: >
    83 條「(行, 字樣)」配對（`BackTitle(` 23、`ExitAPP(` 3、`RebootRemote(` 2、`STATUS_EXIT` 17、`reboot_count` 10、`home_since` 10、`HOME_TIMEOUT` 3、`BACKTITLE_TIMEOUT` 3、`secondary_timeout` 10、`RunningCheck(` 2）逐筆列於 `evidence/o1-audit.md`「(A)」表；
    7 格 `1780566611497.png` 對截圖的 `Finder.findAll` 匹配數（0／2／2／2／2／2／0）；17 張 `*_BackTitle_timeo.png` 逐張開檔分類；`PokeCard_2026-10-03_Log.txt` 的 `WhileForceBreak_Reboot` 3 筆（15:50:12 account1、15:56:33 account2、00:34:01 account2）與 `home timeout` 6 筆（皆 account2）。
    83 + 7 + 17 + 3 + 6 = 116。
  findings:
    - id: F1
      location: PokeCard.py `def BackTitle(acc)`（工作區修改前 328 行）
      issue: 無 `force`，escalation 無階梯，`not region` 分支會擋住 force 進入
      disposition: fix
    - id: F2
      location: PokeCard.py `handle_home`（修改前 974-982 行）
      issue: `home timeout -> STATUS_EXIT`＋`secondary_timeout=True`（使用者裁示不跳 `STATUS_EXIT`）
      disposition: fix
    - id: F3
      location: PokeCard.py `BackTitle`（修改前 345-347 行）
      issue: `reboot_count>3 -> STATUS_EXIT` 分支（使用者裁示移除）
      disposition: fix
    - id: F4
      location: PokeCard.py `def ExitAPP(acc)`（修改前 954 行）
      issue: 零迭代也回 True、`region=None` 時 `pic_click` 退回全螢幕搜尋、`while True` 無上限
      disposition: fix（新增 `strict` 模式；`strict=False` 行為不變）
    - id: F5
      location: PokeCard.py `BackTitle` 回 True 的兩個回傳點、`accounts` 初始化
      issue: 需新增 `recover_count` 欄位並歸零
      disposition: fix
    - id: F6
      location: PokeCard.py `HOME_TIMEOUT` 常數行註解（131）與 `handle_exit` 內 1152-1154、1161 行註解
      issue: 註解提到「home 超時直接 EXIT」「BackTitle 內部 reboot_count>3 直接設 STATUS_EXIT」，改動後失真
      disposition: fix（只改註解）
    - id: F7
      location: PokeCard.py `handle_exit` 內 `reboot_count>3` 與 `else`（retry ENTER）分支
      issue: 移除 EXIT 路徑後不可達（死碼）
      disposition: accept（保留不動）
    - id: F8
      location: 差異 (g)：無 `STATUS_EXIT` 終點後的循環風險
      issue: 復原一再失敗時帳號停在 home，重複整機重開，期間持有 RemoteRun_lock
      disposition: accept（使用者已裁示接受）
    - id: F9
      location: 差異 (h)：`handle_exit` 的 `ExitAPP(acc)` 非 strict 在 `region` 為 None 時全螢幕搜尋
      issue: 既有風險
      disposition: accept（本次不擴範圍）
    - id: F10
      location: 歷史事件 15:50:12（Google Play 放大）、15:56:33（零視窗／CRD 不在）、00:34:01（商店蓋窗）三筆 `WhileForceBreak_Reboot`
      issue: 標準關閉鈕錨點對放大視窗為 0、零視窗無窗可關；新階梯第一階不涵蓋，維持原 `RebootRemote()`
      disposition: defer（todo-mumu-store-window-covers-account2-startup-reboot.md）
    - id: F11
      location: 本機 mstsc 錯誤對話框蓋住遊戲視窗（#11-#14 截圖）
      issue: 與本 Contract 無關
      disposition: defer（todo-local-mstsc-error-dialog-covers-crd.md）
  status: GREEN
  note: (B) 7 格實測與預期逐格相符；(C) 6 筆 `home timeout` 皆為個人檔案頁，標準錨點對 173918 有 2 個匹配（x≈508／1118，分數 0.80），第一階涵蓋成立。

- outcome: O2
  evidence: >
    O2(1)-(8) 已落實於 `PokeCard.py`（`accounts` 新增 `recover_count`；`BackTitle(acc, force=False)` 階梯；`handle_home` 以 `BackTitle(acc, force=timed_out)` 取代舊逾時分支；`ExitAPP(acc, strict=False)`；`HOME_TIMEOUT` 與 `handle_exit` 註解更新）。
    verification (a) diff 8 個 hunk 皆在允許範圍、`def` 43→43；(b) `STATUS_EXIT` 於 `BackTitle`／`handle_home` 內為 0 次；(c) 規則 9a 的 `grep -n` 實際輸出已貼（新增註解皆 ≤1 行）；(d) `compile()` 語法檢查通過；
    (e) 離線 stub 測試 47 項 PASS／0 FAIL（account1／account2 輪流作呼叫者），並以 QA 的 `mut_driver.py` 做變異測試 32 個全數被抓到、0 個倖存；
    (f) 獨立 QA subagent 兩次核對（計畫審核 2 輪核准；執行後審核＋複審）：程式碼核准，D1-D5 全數關閉。
    (g) 已以 HEAD 快照隔離 commit 並 push（使用者於 2026-10-04 授權）：HEAD 已含 `plans/pokecard-entergame-detect-per-account` 的 `EnterGame` 改寫（commit `eb38844`）；本份為 game-automation repo commit `cbdda75`（父 `eb38844`），`git diff-tree -r --stat` 僅含 `PokeCard.py`（39 插入、23 刪除）；
    commit blob 與最終工作區的 `diff -U0` 的 `+`／`-` 內容行共 147 行，與 `eb38844` blob 對修改前工作區（`PokeCard_pre-edit2_workspace.py`）的 147 行逐行相同（`cmp` 輸出 `B IDENTICAL`），即使用者原有 WIP 逐字未變；commit blob `compile()` 通過；push 後 origin／nas／本機 HEAD 皆為 `cbdda75`。
    (h) 文件已補：`pokecard/agent/PROJECT.md` 修復索引、`done-backtitle-home-recover-unify.md`、四個相關 todo 的處置說明、`STATE.md` 索引、`runtime/PROCESS_LOG.md`。
    詳見 `evidence/o2-implementation.md`；修改後 md5 `db21a160a3f82396ae49f31162a9bebc`。
  status: GREEN
- outcome: O3
  status: RED
  evidence: 靜態驗證完成，真實驗證待觀察（需下次排程實際出現 `home timeout`，且 log 依序出現 `<name> home timeout -> recover` → `BackTitle recover: close window`（含 `ExitAPP closeMUMU`）→ `EnterGame launching <缺窗帳號>` → `EnterGame OPEN`，帳號狀態回到 `enter`／`battle`，並滿足遊戲端佐證條件 (i) 或 (ii) 後才可 GREEN；folder mode 須在下次程序重啟後生效）。
