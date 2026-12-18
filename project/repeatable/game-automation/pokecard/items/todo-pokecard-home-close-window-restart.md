# pokecard-home-close-window-restart（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-home-close-window-restart`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 個資已換成佔位符。

---

# pokecard-home-close-window-restart

## Background（僅供閱讀脈絡，非 Contract 區塊，不受 doctrine #7 凍結）

使用者在 2026-10-04 查看 10-03 遊戲日兩個卡點後裁示：`home timeout -> STATUS_EXIT` 要改成「關閉遊戲視窗之後重開」，MuMu 內建廣告蓋窗那個卡點用同一個辦法處理；要求**最小幅度**修正，不新增復原函式；`EnterGame()` 要能偵測 account1／account2，並支援 `EnterGame(acc)` 操作特定帳號；遠端整機重開保留作 fallback；不要直接跳 `STATUS_EXIT`。使用者並確認：MuMu 商店視窗與標準視窗大小不同，現有 `ExitAPP` 的標準錨點「幾乎可以肯定」比對不到。

兩個卡點的事實與機制（均已對照 log、截圖、程式碼，詳見各 item）：

1. [`todo-account2-stuck-on-profile-page-home-loop.md`](../../project/repeatable/game-automation/pokecard/items/todo-account2-stuck-on-profile-page-home-loop.md)：account2 停在對手個人檔案頁（10-03 17:28 起），`PassClick()` 的 × 樣板 `1778061107345.png` 比對不到（detail log 17:38:41/17:39:01/17:39:33 `Not Found`），`home` 滿 `HOME_TIMEOUT`(20min) → `STATUS_EXIT` → `handle_exit` self_pvp 分支 `retry ENTER` → `ENTER_TIMEOUT`(10min) → `home`，約30分鐘一輪，6 組 `home timeout`／`retry ENTER` 一一對應，直到 20:52:59 人工 `Stop-GameScripts`。
2. [`todo-mumu-store-window-covers-account2-startup-reboot.md`](../../project/repeatable/game-automation/pokecard/items/todo-mumu-store-window-covers-account2-startup-reboot.md)：10-04 00:24–00:34 account2 的 MuMu 視窗被「MuMu商店」放大視窗蓋住（`003333_BackTitle_timeo.png`），`find_games` 只找到 1 個視窗，00:34:01 `BackTitle()` 15 分鐘 escalation → `RebootRemote()`。

**本 Contract 共用的是「復原動作」，不是兩者的成因**（方法論 5）。個人檔案頁怎麼進去的、商店視窗為何出現，均未查明，不在範圍內。個人檔案頁的 × 樣板 `1778061107345.png` 比對失敗屬精準度問題（方法論 3），本次以「重開」作復原手段而不修樣板，該精準度問題維持 defer（見 O1 findings 與 todo item）。

### QA 審核修訂記錄

**第 1 輪（不核准，16 項）** 的修訂：

| 缺陷 | 修訂 |
|---|---|
| D1 `pic_click(region=None)` 退回全螢幕（`common.py:278`，已核對） | `ExitAPP(acc, strict=False)` 新增 `strict` 模式；strict 下標準錨點分支**要求 `acc["region"]` 非 None**；`DetectWindows()` 不清任何 `region`；順序固定「先 ExitAPP、後 `region=None`」。 |
| D2 home 逾時永不終止 | 見第 2 輪 R2-2：`home_restarts` 計數、第 3 次起退回原 `STATUS_EXIT` 分支。 |
| D3 對別的帳號設 `region=None` | escalation **只對呼叫者 `acc` 本身**動作。 |
| D4 放大視窗不只一種 | `154942_BackTitle_timeo.png`（兩視窗皆被 Google Play 放大）已核對；`DetectWindows()` 找到 0 個視窗維持 `RebootRemote()`；Google Play 放大類**不在本次修復範圍**。 |
| D5 引用檔案不存在 | 已改用逐檔 `ls` 確認存在的截圖。 |
| D6 TARGET 全螢幕可能誤命中 | 只新增 1 張 MARKER，以 `targetOffset(dx,dy)` 偏移到 ×。 |
| D7 ExitAPP 無上限／零迭代回 True | strict 模式上限 5 次；`strict=False` 行為完全不變。 |
| D8-D16 | 計數歸屬、`EnterGame(acc=None)` 簽章、O3 結案規則、樣板裁切納入 O1、O1(B) 擴大、離線 stub 測試、`PokeCard.py:129` 註解、阻塞估算、commit 前先問使用者。 |

**第 2 輪（不核准，R2-1 至 R2-10）** 的修訂：

| 缺陷 | 修訂 |
|---|---|
| R2-1 載入 PokeCard.py 會執行主流程 | 語法檢查只用 `compile()`；stub 測試只 `exec` 主流程 `try:`（約 1268 行，col 0）之前的原始碼片段；已用 `java -cp sikulix.jar org.python.util.jython <script>` 實測可行（`compile()` 對現行 `PokeCard.py` 回 `COMPILE_OK`，Jython 2.7b3，不開螢幕）；stub 清單寫入 O2(d)。 |
| R2-2 `home_restarts` 歸零過寬 | **不歸零**（run 內每帳號最多 2 次局部重開，與 `reboot_count` 一樣），第 3 次起退回原 `STATUS_EXIT` 分支；補離線測試。 |
| R2-3 strict ExitAPP 回傳語意、偏移容差 | strict 只有「迴圈因找不到任何錨點／MARKER 而自然結束，且至少點擊過 1 次」才回 True，達上限回 False；偏移點擊座標容差明訂於 O1。 |
| R2-4 O1(A) 預期值不全 | 21 格預期值逐格寫入 O1。 |
| R2-5 HEAD 與工作區計數不同 | O1(B) 以 **HEAD 版本**為主（實作在 HEAD 快照上重放），同時回報工作區數字並說明差異來源。 |
| R2-6 `handle_exit` 的 `ExitAPP(acc)` 在 `region=None` 下全螢幕關窗 | 列為 O1(B) 必須逐行給 disposition 的行（`PokeCard.py:1149`、`1314`）。 |
| R2-7 重開預算被 `EnterGame` 消耗 | `BackTitle()` 的 `not region` 分支在 `EnterGame(acc)` 返回後重設 `home_since` 與 `status_time`；O1(D) 同時對照 `HOME_TIMEOUT`、`BACKTITLE_TIMEOUT`。 |
| R2-8 `reboot_count` 使用範圍 | 三種不涵蓋情況列入 O1(C) 涵蓋表（accept）。 |
| R2-9 O3 defer 語意與 hook | 見 O3 結案規則；O3 evidence 待觀察佔位有前例（`plans/pokecard-enterbattle-stuck-tab-recovery` 於 O3 GREEN 前已提交 O1/O2 Evidence，通過 NAS hook）。 |
| R2-10 MARKER 未綁定呼叫者視窗 | 列為 O1(C) 的 accept 與 O3 觀察項。 |

另依 QA 提醒與使用者原意對齊的事項：strict `ExitAPP` 回 False（關不掉）時，home 逾時**不直接跳 `STATUS_EXIT`**，改走 `RebootRemote()`（與 `BackTitle()` escalation 的 fallback 一致）；只有 `home_restarts` 用完（第 3 次）才退回原 EXIT 分支。

已知限制：商店蓋窗類 MARKER 目前只有 `003333` 一張素材；局部重開期間單執行緒阻塞；單一 MuMu 實例重啟後視窗位置無既有證據；`RunCMD` 依賴遠端預先開好的 CMD 視窗；`PokeCard.py` 位於 `game-automation` repo 且工作區有使用者未 commit WIP，commit 採「HEAD 快照隔離」。

## Contract        ← 執行前寫定，之後不得修改

objective: 把 `PokeCard.py` 的 `home` 逾時復原從「直接 `STATUS_EXIT`」改成「關閉該帳號遊戲視窗後重開」（關不掉改走整機重開，局部重開用完才退回原 EXIT），讓 `BackTitle()` 15 分鐘 escalation 在「只有呼叫者自己缺視窗」時改為局部重開（其餘情況維持原 `RebootRemote()`），並讓 `EnterGame(acc)` 能偵測並只重啟指定／缺少的帳號視窗、`ExitAPP(acc, strict=True)` 能安全關掉 MuMu 商店放大視窗。

inherits: `project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md`（方法論 1、3、5、6）；`project/repeatable/game-automation/pokecard/agent/AGENT.md` 規則 4、6、8、9、9a。

targets:
  - plans/pokecard-home-close-window-restart/**
  - project/repeatable/game-automation/pokecard/**

> 註：實際修改的遊戲原始碼 `PokeCard.sikuli/PokeCard.py`（含新增 1 張樣板圖）位於 `game-automation` repo，不受本 repo I-1 hook 保護，僅文字聲明、不列入 `targets`。

outcomes:
  - id: O1
    kind: audit
    statement: >
      以實測輸出（不憑推論）核對修復的前提並窮盡列出受影響範圍：
      (A) 樣板比對矩陣：依 SOP 先裁切新 MARKER（「MuMu商店」tab 文字，素材 `003333_BackTitle_timeo.png`），量出 MARKER 中心到同視窗右上 × 的偏移 (dx,dy)，
      用 `Finder.findAll()` 一次性腳本回報各樣板對各截圖的匹配數。
      (B) 呼叫點與狀態欄位稽核：對下列字樣的每一行逐行判定本次改動對該行語意是否有影響，並給 disposition。
      (C) 歷史 escalation 分類與涵蓋表：列舉全部 `*_BackTitle_timeo.png` 與當日 `WhileForceBreak_Reboot` log，逐筆分類並判定新設計是否涵蓋。
      (D) 阻塞時間估算與預算比較。
    scope: >
      (A) 3 個樣板（標準錨點 `1780566611497.png`、find_games 錨點 `1783245393016.png`、新 MARKER）× 7 張截圖（均位於
      `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\`）= 21 格匹配數，另加「偏移點擊座標」1 項，合計 22 項。7 張截圖：
      `003333_BackTitle_timeo`（account2 被 MuMu商店放大視窗覆蓋）、`173918_BackTitle_timeo`、`172845_pvp_s1_ready_wa`、`004450_pvp_s1_ready_wa`、
      `010243_BackTitle_timeo`、`013513_BackTitle_timeo`（五張為雙視窗標準大小）、`154942_BackTitle_timeo`（兩視窗皆被 Google Play 放大）。
      (B) 以 `grep -n -F` 對**修改前 HEAD 版本** `PokeCard.py`（`git show HEAD:...`）取下列 12 種字樣的行：`EnterGame(`、`ExitAPP(`、`RebootRemote(`、`HOME_TIMEOUT`、
      `BackTitle(`、`RunningCheck(`、`find_games(`、`STATUS_EXIT`、`secondary_timeout`、`home_since`、`reboot_count`、`["region"]`；同時回報工作區版本的行數並說明差異來源
      （使用者未 commit WIP）。2026-10-04 實測 HEAD 與工作區僅 `BackTitle(`(24/23)、`STATUS_EXIT`(19/17)、`secondary_timeout`(11/10) 不同，其餘 9 種相同：5、3、2、3、5、3、10、10、28。
      (C) `Detail\` 內全部 `*_BackTitle_timeo.png`（2026-10-04 為 17 張，以執行時 `ls` 為準）及對應 `WhileForceBreak_Reboot` log 行（2026-10-04 為 3 筆）。
      (D) 1 項估算。
    verification: >
      (A) 22 項齊全，預期值如下（findAll 匹配數；「雙視窗標準」=2 指兩個視窗各 1）：
      標準錨點 `1780566611497.png`：003333＝0（QA 第 3 輪實測；標準錨點寬約 450 px，從 x≈508 延伸到約 958，被從 x=880 開始的商店視窗覆蓋，連 account1 一側也比對不到；Evidence 須以自己的實測重現）、173918＝2、172845＝2、004450＝2、010243＝2、013513＝2、154942＝0。
      find_games 錨點 `1783245393016.png`：003333＝1（對照 log `found=1`）、173918＝2、172845＝2、004450＝2、010243＝2、013513＝2、154942＝0（對照 log `got -1`）。
      新 MARKER：003333＝**恰為 1**、其餘 6 張＝0。
      偏移點擊座標：MARKER 中心＋(dx,dy) 與 `003333` 內 × 中心 (1837,64) 相距 ≤10 px，且距最大化鈕中心 (1783,64) ≥40 px、距最小化鈕中心 (1729,64) ≥90 px。
      任一格與預期不符，須在 Evidence 列為 finding 並說明對 O2 設計的影響，必要時回頭修改設計。一次性腳本與暫存檔於執行後清除，附清除後 `ls` 輸出。
      (B) 12 種字樣的 HEAD 實際行數與逐行判定表齊全，每行有「影響／無影響」與 disposition（fix／accept／defer）；其中 `PokeCard.py` 的 `ExitAPP(acc)`（`handle_exit`，原 1149 行）在
      `region is None` 時退回全螢幕搜尋的風險，以及 `ExitAPP()` 註解行（原 1314 行），必須各有明確 disposition 與理由；個人檔案頁 × 樣板精準度問題記為 defer 並指向 todo item。
      (C) 逐張分類表齊全，張數等於 `ls` 實際數；對每一類標示「新設計是否涵蓋」，未涵蓋者（至少 Google Play 放大類）記為 defer。涵蓋表必須含下列 accept 項並寫理由：
      (i) 呼叫者視窗健在、另一帳號被覆蓋→走原 `RebootRemote()`；(ii) 呼叫者視窗完全不存在、strict 無物可關→走 `RebootRemote()`；(iii) `reboot_count` 不歸零，局部重開每帳號每次執行最多一次；
      (iv) MARKER 分支未綁定呼叫者視窗，兩視窗皆被商店 tab 放大時可能關到另一帳號視窗（列 O3 觀察項）。
      (D) 估算含算式，並與 `SECONDARY_TIMEOUT`(14min)、`ENTER_TIMEOUT`(10min)、`HOME_TIMEOUT`(20min)、`BACKTITLE_TIMEOUT`(15min) 逐一比較，結論為 accept 或 defer。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      O1 判定需要修的每一項均已落實於 `PokeCard.py`，至少包含：
      (1) 新增 `DetectWindows()`：以 `1783245393016.png` 的 `findAll` 結果依 `getX()<800` 判 account1／account2，**只**為找到的帳號設定 `region`，
      **不清除**任何帳號的 `region`，回傳在運行的帳號名集合（`findAll` 丟例外視為空集合）；`EnterGame` 尾端重試段改用它。
      (2) `EnterGame(acc=None)`：`acc=None` 目標＝所有 enable 帳號；`acc` 有值目標＝`accounts` 中 `a is acc` 的帳號；`RunningCheck()` 通過即 return；
      否則 `DetectWindows()` 後**只對缺視窗的目標帳號** `RunCMD`；其後沿用 `RunningCheck(600)` 與既有 `retry missing` 段。`Game_run`、`OpenGame`、`MaintainAccount` 三處無參呼叫不需修改。
      (3) `BackTitle()` 的 `not region` 分支**維持呼叫無參 `EnterGame()`**（整機重開後只有呼叫者 `region=None`、另一帳號視窗也不在，無參版會對所有缺窗的 enable 帳號一起啟動；
      傳 `acc` 會讓另一帳號永遠不被重啟）；`EnterGame()` 返回後，**僅當 `acc["region"]` 已被重新設定（視窗已找到）時**才重設 `acc["home_since"]`，
      `acc["status_time"]` 僅在 `acc["status"]==STATUS_HOME` 時才重設；`EnterGame` 失敗（`region` 仍為 None）時兩者都不重設，使 `HOME_TIMEOUT`／`SECONDARY_TIMEOUT` 仍會逾時。
      (4) `handle_home()` 的 `HOME_TIMEOUT` 分支：`acc["home_restarts"]`（`accounts` 兩個帳號初始化新增，預設 0；`RunSelfPVP` 與 `RunPool` 開頭的欄位重設迴圈各重設為 0，
      即每個階段各有 2 次；階段內不歸零）`<2` 時 `+1`，並呼叫 `ExitAPP(acc, strict=True)`；回傳 True → `acc["region"]=None`；回傳 False → `acc["region"]=None` 後呼叫
      `utility.RebootRemote()`（不直接 EXIT），**`home_since` 與 `status_time` 在 `RebootRemote()` 返回之後才重設**；兩者皆寫 log、狀態維持 `home`（下一 tick 必走 `BackTitle()` 的 `not region` 分支）。
      `home_restarts>=2` → 執行**原本**的 `STATUS_EXIT`＋`secondary_timeout=True` 分支（行為與修改前逐字相同）。
      (5) `BackTitle()` 15 分鐘 escalation：僅當同時滿足「`RunningCheck()` 失敗、`reboot_count==1`（遞增後）、`DetectWindows()` 判定呼叫者自己缺視窗且至少另 1 個視窗存在」才改走
      `ExitAPP(acc, strict=True)`，回傳 True → `acc["region"]=None`、重設 `home_since` 與 `status_time`，`return False`（不呼叫 `RebootRemote()`）；其餘情況（0 個視窗、呼叫者健在、
      `reboot_count>=2`、strict 回 False）維持原本 `RebootRemote()` 路徑；`reboot_count` 遞增與 `reboot_count>3 -> STATUS_EXIT` 分支不動；`RunningCheck()` 通過時行為不變。
      (6) `ExitAPP(acc, strict=False)`：`strict=False`（`handle_exit` 既有呼叫）行為與修改前逐字相同；`strict=True` 時：標準錨點分支要求 `acc["region"]` 非 None，
      其後加入 `Pattern(MARKER).targetOffset(dx,dy)` 全螢幕分支，迴圈上限 5 次；**僅當迴圈因找不到任何錨點／MARKER 而自然結束且至少點擊過 1 次才回 True，達上限或零點擊回 False**。
      新增 1 張 MARKER 樣板圖依 SOP 產生。
      (7) 不改動：所有 `*_TIMEOUT` 常數數值、`find_games`、`RunningCheck`、`handle_exit`。`PokeCard.py:129` 的 `HOME_TIMEOUT` 單行註解允許更新以免失真。
    verification: >
      (a) 修改前（HEAD 快照）後 `PokeCard.py` `diff`：變動 hunk 僅限 (1)-(6) 涉及的函式／`accounts` 初始化欄位／`PokeCard.py:129` 註解；`grep -c "^def "` 前後差 = +1（修改前為 41）。
      (b) `sed -n` 輸出 `handle_home`、`BackTitle`、`EnterGame`、`ExitAPP` 新版，逐項對照 (2)-(6)；`STATUS_EXIT` 在 `handle_home` 內僅出現在 `home_restarts>=2` 的退回分支。
      (c) AGENT.md 規則 9a：`grep -n "plans/\|commit [0-9a-f]\{7\}"` 對本次新增／修改行的輸出，每個連續註解區塊 ≤1 行。
      (d) 語法檢查：`java -cp sikulix.jar org.python.util.jython <腳本>` 對修改後 `PokeCard.py` 做 `compile()`（**只 compile，不載入執行**），附輸出。
      離線 stub 測試：一次性 Jython 腳本，只 `exec` 修改後 `PokeCard.py` 中主流程 `try:`（col 0，約 1268 行）之前的原始碼片段，stub 提供 `common`（含 `init_paths`、`LogPath`、`write_log`、`pic_click`、
      `CapturePic`、`CheckDailyFinish`）、`utility`（`RunCMD`、`RebootRemote`、`OpenRemote`、`CloseRemote`）、`Region`、`Pattern`、`FindFailed`、`findAll`、`sleep`、`wait`，不碰螢幕，無需 semaphore。涵蓋並回報輸出：
      1. `EnterGame()` 無參＋單帳號 enable＋缺窗時，`RunCMD` 只對缺窗帳號呼叫一次。
      2. `EnterGame(acc)` 只啟動指定帳號。
      3. home 逾時後 `region is None`，且下一 tick `BackTitle()` 進入 `not region` 分支並呼叫 `EnterGame(acc)`，返回後 `home_since`／`status_time` 已重設。
      4. 連續 3 次 home 逾時：第 1、2 次為局部重開（strict True 時 `RebootRemote` 未被呼叫；strict False 時 `RebootRemote` 被呼叫一次），第 3 次走原 `STATUS_EXIT`＋`secondary_timeout=True`。
      5. 局部重開後 `BackTitle()` 回 True，再逾時，`home_restarts` 仍累加（不歸零），第 3 次仍退回原 EXIT。
      6. escalation：呼叫者缺窗＋另 1 窗存在→局部重開（`RebootRemote` 未被呼叫）；0 窗→`RebootRemote`；呼叫者健在→`RebootRemote`；`reboot_count>=2`→`RebootRemote`；strict 回 False→`RebootRemote`。
      7. `ExitAPP(strict=True)`：`region is None` 時不執行標準錨點分支；錨點永遠存在時 5 次內結束並回 False；點 1 次後找不到→回 True；零點擊→回 False。`strict=False` 的 `while True` 行為與舊版一致（stub 在第 N 次起回找不到時結束並回 True）。
      一次性腳本清除後附 `ls`。
      (e) 獨立 QA subagent 重新讀取修改後原始碼，逐項核對 (1)-(7)，結果附 Evidence。
      (f) commit 採 HEAD 快照隔離：`git diff-tree -r --stat HEAD <commit>` 僅含 `PokeCard.py` 與 1 張新 png，且工作區使用者原有 WIP 的 `diff` 與修改前逐字相同；commit／push 前已向使用者確認。
      (g) `agent/PROJECT.md`「Contract修復索引」補列本次修復；兩個 todo item 補處置說明。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      下次排程實際出現 `home timeout`，或出現「呼叫者自己缺視窗且另有視窗存在」的 `BackTitle()` 15 分鐘 escalation 時，log 顯示新復原路徑被執行並讓帳號恢復推進：
      出現「關窗重開」log → `EnterGame launching <僅缺少的那個帳號>` → `EnterGame OPEN` → 該帳號狀態回到 `enter`／`battle`（而非再度 `home timeout`）。
    verification: >
      以排程實際產生的 `PokeCard_<date>_Log.txt` 與 Detail log 為證據（AGENT.md 規則 8 例外：被驗證對象是腳本復原流程本身），另需該時段至少 1 張 `Detail\` 截圖佐證遊戲端確已恢復。
      單次樣本只能標示「第 1 個真實樣本」。同時回報觀察項：單一實例重啟後視窗是否落回原 X 位置（`find_games` 的 `x<800` 判定是否仍正確）、MARKER 分支是否關到非呼叫者的視窗。
      結案規則：觀察到才可 GREEN；在尚未觀察到之前 Evidence 的 O3 條目如實寫「靜態驗證完成，真實驗證待觀察」（前例：`plans/pokecard-enterbattle-stuck-tab-recovery` 的 O3），不得寫「已修復」；
      若 2026-11-04 前仍未觀察到，以 `contract-amend:` commit 將本 Contract 的 `completion` 改寫為「O1、O2 GREEN；O3 defer，移至 todo item `todo-home-close-window-restart-o3-observation.md`」，並建立該 todo item。
completion: all outcomes GREEN

## Evidence        ← 執行中／後才填
