# O1 審計 Evidence — pokecard-morning-run-completion-regression

審計日：2026-10-06。執行者：QA 審核角色（以 Contract O1 現行文字逐字執行，只讀，未修改 `PokeCard.py`、遊戲 repo 或其他專案檔；暫存腳本與 log 快照位於 session scratchpad，Evidence 末尾附清除說明）。

## 0. 基準驗證（Contract O1 scope 凍結值）

| 項目 | Contract 值 | 實測 | 指令 |
|---|---|---|---|
| HEAD | `cbdda75` | `cbdda75` | `git -C <DROPBOX-ROOT>\Game rev-parse --short HEAD` |
| 工作區備份 sha256 | `d3fde18258439f4923092c7cfc6587c1c8cc0c2435d1d41fe15c52657f0e0588` | 相符 | `sha256sum <scratchpad>/m2/PokeCard.pre.py`（執行者以此備份為準；工作區 `PokeCard.py` 於審計中途 mtime 變為 2026-10-06 11:42，因 O2 修改開始，故 (D)(G) 一律用備份＋git） |
| 行數 | 1372 | 1372 | `wc -l`；`grep -c '^def '`＝43；`tr -cd '\r' \| wc -c`＝0 |
| log 快照 | 5 個 NAS 檔＋本機 1 檔 | 皆已複製成快照後讀取（見下表 sha256 前 16 碼；本機 `PokeCard_2026-10-05_Log.txt` mtime 2026-10-06 09:38:48，審計時無新 run 寫入） | `cp` 自 `<NAS-SMB>\OldData\00 Old Game Log\Record\`（含 `Detail\`）與 `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\` |

快照 sha256（前 16 碼；主 log／Detail log）：09-30 `8fba7357c7b4df8d`／`764267f5cd2a3651`、10-01 `4c8efa2ee0658eb3`／`52023a26fc58b0f7`、10-02 `1204c6db4e5b0612`／`1f09d4e80a3af683`、10-03 `3017a02c38d17696`／`f71dc01d7b2839d4`、10-04 `15afa3974794213f`／`c7f09235c07240bf`、10-05 `53f3b3d4b4dbf21e`／`e77706100d87b7df`。

**log 方向與 run 範圍**：log 最新在上；run k 的內容＝其自身 `PokeCard start.` 行（含）往檔案第 1 行方向，至上一個較新 `PokeCard start.` 行之下為止；該檔最新的 run 從第 1 行起（Contract 現行定義）。日期：log 檔以「遊戲日」命名（`reset_hour=14`），檔內時間 <14:00 者為次日曆日。

---

## (A) 16 個 run 的事件統計表（16 單位）

`PokeCard start.` 行數（`grep -c -F 'PokeCard start.'`）：09-30 **4**、10-01 **3**、10-02 **1**、10-03 **4**、10-04 **1**、10-05 **3**，合計 **16**；10-05 檔最後一個 start ＝ 10-06 08:33:21（≤ 08:33:21 的界線上，之後無新 run）。

指標（每格＝該 run 範圍內 `grep -c -F` 行數；以 node 逐行 `includes` 計算，且**各檔「各 run 之和」＝整檔 `grep -c -F` 結果**，兩者核對相符）：
m1 `expected 2 but got 1`、m2 `WhileForceBreak_Reboot`、m3 `ENTER timeout`、m4 `home timeout`、m5 `battle timeout`、m6 `unknown stage`、m7 `ExceptionException`、m8 `BackTitle ad found`。
結束型態：run 範圍內有 `GREEN LIGHT complete run`→「GREEN LIGHT」；有 `ExceptionException`→「ExceptionException」；皆無→「其他」（**其他不與例外合併歸因**，原因多無法由 log 判定）。「末行」為該 run 範圍的最上一行（最後寫入的 log）。

| # | 檔 | run 起(日期 時間) | 迄 | 行範圍(含) | m1 | m2 | m3 | m4 | m5 | m6 | m7 | m8 | 結束型態 | 末行 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 09-30 | 09-30 14:17:11 | 09-30 15:56:10 | 3313–3956 | 0 | 2 | 4 | 4 | 0 | 41 | 0 | 0 | 其他 | account2 home |
| 2 | 09-30 | 09-30 16:00:25 | 09-30 16:06:26 | 3304–3312 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 其他 | Semaphore detected, waiting for it to be released... |
| 3 | 09-30 | 09-30 16:07:04 | 09-30 17:50:05 | 1904–3303 | 0 | 0 | 0 | 0 | 0 | 49 | 0 | 24 | 其他 | BackTitle ad found |
| 4 | 09-30 | 09-30 18:54:13 | 09-30 19:43:00 | 1–1903 | 0 | 0 | 0 | 0 | 0 | 7 | 0 | 8 | 其他 | account1 battle |
| 5 | 10-01 | 10-01 15:03:50 | 10-01 17:30:36 | 1968–4572 | 0 | 0 | 0 | 0 | 0 | 50 | 0 | 25 | GREEN LIGHT | RemoteRun_lock.txt deleted. |
| 6 | 10-01 | 10-02 08:32:35 | 10-02 08:32:35 | 1958–1967 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 其他 | Detail PokeCard_daily_win_count… (lock 檔存取行) |
| 7 | 10-01 | 10-02 08:47:57 | 10-02 13:09:41 | 1–1957 | 0 | 0 | 0 | 0 | 0 | 24 | 0 | 325 | GREEN LIGHT | RemoteRun_lock.txt deleted. |
| 8 | 10-02 | 10-02 16:28:43 | 10-02 19:01:55 | 1–2418 | 0 | 0 | 0 | 0 | 0 | 48 | 0 | 25 | GREEN LIGHT | RemoteRun_lock.txt deleted. |
| 9 | 10-03 | 10-03 15:34:24 | 10-03 20:52:59 | 2481–9614 | 0 | 2 | 19 | 6 | 0 | 177 | 0 | 47 | 其他 | account1 enter |
| 10 | 10-03 | 10-04 00:18:19 | 10-04 01:41:49 | 721–2480 | 2 | 1 | 2 | 0 | 0 | 28 | 0 | 13 | 其他 | detect EnterFriendListEntry |
| 11 | 10-03 | 10-04 09:35:21 | 10-04 09:35:54 | 707–720 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | ExceptionException (all(): expected 0 args; got 1) | RemoteRun_lock.txt deleted. |
| 12 | 10-03 | 10-04 09:58:40 | 10-04 11:31:24 | 1–706 | 0 | 2 | 0 | 0 | 0 | 33 | 0 | 8 | GREEN LIGHT | RemoteRun_lock.txt deleted. |
| 13 | 10-04 | 10-04 14:34:46 | 10-04 17:11:17 | 1–2448 | 1 | 1 | 1 | 0 | 0 | 43 | 0 | 25 | GREEN LIGHT | RemoteRun_lock.txt deleted. |
| 14 | 10-05 | 10-05 15:33:40 | 10-05 18:00:11 | 3131–8422 | 1 | 3 | 1 | 0 | 0 | 17 | 0 | 10 | 其他 | battle self BattleSurrender |
| 15 | 10-05 | 10-05 18:58:49 | 10-05 21:09:46 | 291–3130 | 1 | 1 | 2 | 2 | 2 | 16 | 0 | 12 | 其他 | RemoteRun_lock.txt deleted. |
| 16 | 10-05 | 10-06 08:33:21 | 10-06 09:38:48 | 1–290 | 2 | 2 | 0 | 0 | 0 | 10 | 1 | 6 | ExceptionException ('NoneType' object has no attribute 'exists') | RemoteRun_lock.txt deleted. |

各欄合計：m1 **7**、m2 **14**、m3 **29**、m4 **12**、m5 **2**、m6 **543**、m7 **2**、m8 **528**（與整檔 `grep -c -F` 逐檔相加相同）。`GREEN LIGHT complete run`：R05（10-01 15:03 起）、R07（10-02 08:47 起）、R08（10-02 16:28 起）、R12（10-04 09:58 起，結束 11:31）、R13（10-04 14:34 起，結束 17:11）共 **5** 次；10-05 檔 0 次（R14／R15／R16）。

觀察（只記事實，不併入歸因）：
- R11（10-04 09:35:21）33 秒即 `ExceptionException: all(): expected 0 args; got 1`——`WaitWindows` 的 `all()` 被 `runsikulix -r` 全域命名空間覆蓋（D1-04 引入，D2-10 修復；已記於 pokecard `PROJECT.md` 已知 bug pattern）。
- R16 為 10-06 早上 run：m1＝2、m2＝2、m7＝1（`'NoneType' object has no attribute 'exists'`）。
- R14 末行 18:00:11、R15 末行 21:09:46（`lock deleted`，前無例外與完成標記，見 `todo-run-ended-silently-mid-friendclick-2109.md`）皆為「其他」，**原因無法由 log 判定**，與 E1–E4 無關，不併入 E3。
- R01～R04、R06、R09、R10 結束型態為「其他」（log 末行無完成／例外標記，原因無法由 log 判定）。

---

## (B) 7 個版本指紋（7 單位）

**B-1～B-6：主 log 指紋各檔次數**（`grep -c -F`；欄＝log 檔，列＝指紋）：

| 指紋 | 09-30 | 10-01 | 10-02 | 10-03 | 10-04 | 10-05 | 程式碼會印出者（`git show <commit>:PokeCard.py \| grep -c -F`） |
|---|---|---|---|---|---|---|---|
| B-1 `EnterGame launching` | 3 | 8 | 3 | 12 | 4 | 16 | 6f132ef、eb38844、HEAD、工作區皆有（**無版本鑑別力**） |
| B-2 `home timeout -> recover` | 0 | 0 | 0 | 0 | 0 | 2 | 僅 HEAD(cbdda75)、工作區 |
| B-3 `home timeout -> STATUS_EXIT` | 4 | 0 | 0 | 6 | 0 | 0 | 僅 6f132ef、eb38844（cbdda75 之前） |
| B-4 `BackTitle recover: close window` | 0 | 0 | 0 | 0 | 0 | 2 | 僅 HEAD、工作區 |
| B-5 `battle timeout -> STATUS_HOME` | 0 | 0 | 0 | 0 | 0 | 2 | 僅工作區（本 session 的 `handle_battle` 出口；10-05 19:43:07 兩帳號各 1 次） |
| B-6 `friend_click timeout -> STATUS_EXIT` | 0 | 0 | 0 | 0 | 0 | 0 | 6f132ef、HEAD 有；工作區無。**16 個 run 全為 0，無法由此判定版本** |

**B-7：Detail log「連續兩行 `check ProcessFriendQueue`」（WIP 四步 `friend_click` FLOW 的指紋；HEAD／6f132ef 為三步 FLOW，`detect_stage` 由後往前走，兩行 `check ProcessFriendQueue` 不可能相鄰）各檔時間上最早的一次**（log 最新在上，取檔內行號最大者；`awk` 以去除時間戳後的相鄰相同行判定）：

| Detail 檔 | 相鄰對數 | 時間上最早的一對（第二行行號／時間） | 曆日 |
|---|---|---|---|
| 09-30 | 50 | L5994 `16:48:59` | 09-30 |
| 10-01 | 201 | L10134 `16:16:42` | 10-01 |
| 10-02 | 49 | L1678 `17:41:54` | 10-02 |
| 10-03 | 83 | L2948 `01:11:02` | 10-04 |
| 10-04 | 49 | L1677 `16:04:22` | 10-04 |
| 10-05（本機） | 67 | L1355 `20:57:45` | 10-05 |

補充：10-01 檔另有 1 筆孤立的 `check ProcessFriendQueue`（L7812，`09:14:00`，曆日 10-02），其後緊接 `[find_all] Found … count: 4` → `detect ProcessFriendQueue`，仍為 WIP 的 find_all 步驟形態，疑為遺漏一行的 log，不影響結論。`git log -S _dropdown_page -- PokeCard.py` 在所有 commit 中皆無輸出（WIP 從未 commit）。

**mtime**（`ls -la --time-style=full-iso`）：`PokeCard.html` ＝ `2026-09-30 15:59:49`（SikuliX IDE 存檔）；`PokeCard.py` ＝ `2026-10-05 18:33:48`（開工前於本 session 量測；本 session 修改 `handle_battle` 出口／`WaitWindows`）、審計中途因 O2 修改變為 `2026-10-06 11:42:31`。

**推論（皆以「缺席不得推論程式碼不存在」為前提）**：
1. WIP 四步 `friend_click` FLOW（含無 13 分鐘出口，見 E′）在 09-30 16:48:59 的第一個 friend_click 即存在，早於 `6f132ef` 的 commit（09-30 18:32:35），也早於本 session 全部修改；之後 6 個 Detail 檔皆出現。**可判定**。
2. `eb38844`／`cbdda75` 的 commit 時間為 10-04 09:37:37／09:37:45；R11（10-04 09:35:21）已跑到 `WaitWindows` 的 `all()` 例外，故 `eb38844` 的 `EnterGame` 最晚於 10-04 09:35 進入工作區。`cbdda75` 的部署時點：B-3（舊 `home timeout -> STATUS_EXIT`）最後一次出現在 10-03 檔 R09（10-03 15:34–20:52），B-2／B-4 首次出現在 10-05 檔 R15（20:03 起）；之間（10-03 20:52～10-05 20:03）沒有任何 home 逾時事件，**無法判定** `cbdda75` 實際何時進入工作區。
3. `handle_battle` 出口與 `WaitWindows` 修復（本 session，10-05 18:33 之後）：B-5 首次 10-05 19:43:07（R15）。R16（10-06 早上）內 B-5＝0、m5＝0（`handle_battle` 出口未被觸發）。

---

## (C) 10-06 早上 run 的 4 個失敗事件逐一歸因（4 單位）

**共同事實：`BackTitle` 重開機事件全表（14 次，R01–R16 全範圍；欄＝呼叫當下的帳號與其 status）**。「呼叫者 status」取重開機行之前（時間上較早、檔案中較下方）最近的 `<account> run.` 與其 `Status:` 行：

| log 檔 | 曆日 時間 | 呼叫者／status | `find_games TIMEOUT` | 重開機後第一個 tick |
|---|---|---|---|---|
| 09-30 | 09-30 14:32:52 | account2／home | got -1 | account1 home |
| 09-30 | 09-30 14:39:05 | account1／home | got -1 | account2 home |
| 10-03 | 10-03 15:50:12 | account1／home | got -1 | account2 home |
| 10-03 | 10-03 15:56:33 | account2／home | got -1 | account1 home |
| 10-03 | 10-04 00:34:01 | account2／home | **got 1** | account1 enter |
| 10-03 | 10-04 10:14:26 | account2／home | got -1 | account1 home |
| 10-03 | 10-04 10:20:40 | account1／home | got -1 | account2 home |
| 10-04 | 10-04 14:50:25 | account1／home | **got 1** | account2 battle_self_ready |
| 10-05 | 10-05 15:49:17 | account1／home | got -1 | account2 home |
| 10-05 | 10-05 15:55:34 | account2／home | got -1 | account1 home |
| 10-05 | 10-05 16:11:50 | account2／home | **got 1** | account1 enter |
| 10-05 | 10-05 20:25:57 | account1／home | **got 1** | account2 battle_self_ready |
| 10-05 | 10-06 08:49:51（**E1**） | account2／home | **got 1** | account1 friend_click |
| 10-05 | 10-06 09:32:10（**E2**） | account1／**friend_click** | **got 1** | account2 daily_get |

**14 次中 13 次呼叫者 status 為 `home`；只有 E2 是 `friend_click`。**（指令：`node R.js`，逐檔取 `WhileForceBreak_Reboot` 行與其下方最近的 `account\d run.`／`Status:`。）

### E1　08:49:51 `Reboot #1`

- **事實**（10-05 檔主 log 快照行 188–194）：08:49:23 `account2 home` → 08:49:51 `find_games TIMEOUT: expected 2 but got 1` → `BackTitle WhileForceBreak_Reboot #1` → 08:49:54 `RunCMD C:\Tools\Reboot.bat` → 08:55:18 `EnterGame Reboot.bat`。
- **呼叫當下帳號／status**：account2／`home`（`handle_home`→`BackTitle(acc)` 逾時分支；`084924_BackTitle_timeo.png` mtime 08:49:25；account2 的 `status_time` 自 `RunSelfPVP` 啟動 08:33:2x 起算，08:48:21 即滿 15 分鐘，與觸發時間吻合——此為推論）。
- **被清掉 `region` 的帳號**：只有 account2（`BackTitle` 重開機分支 `acc["region"]=None`）；account1 的 `region` 維持重開機前的舊值（非 None）。
- **`region` 之後狀態與恢復（自然實驗）**：08:55:19–08:55:24 account1 `friend_click`→`unknown stage`（舊 region，無例外）；08:56:17 `account2 home`→08:56:18 `[pic_click][wait] Failed: P(1785172034659.png)`（`BackTitle` 的 `not region` 分支，CRD 已被 `CloseRemote` 關閉）→08:56:20 `OpenRemote ClickRemote`→08:56:31 `OpenRemote Click-ASUS-BX303U`→08:57:06 `EnterGame launching account1`→08:59:05 `EnterGame launching account2`→**09:02:32 `EnterGame OPEN 329s`**，account1 回到 `friend_click`。即「HOME 狀態帳號被清 region → `BackTitle`→`EnterGame`→重設 region 並回到可用狀態」成功一次，耗時約 6 分鐘。
- **截圖**（`084924_BackTitle_timeo.png`，開檔）：右窗 account2 被放大的「MuMu商店」視窗（顯示「航海王：新世界」商店頁）蓋住；左窗 account1 在「他人的收藏」頁（`friend_click` 畫面）。(F) 表有同一事件。
- **分類**：「環境／來源未知」（MuMu 商店視窗蓋住 account2，來源未知）。觸發路徑（`BackTitle` 逾時→`RunningCheck` 找不到全部視窗→`RebootRemote`）為既有程式碼：`6f132ef` 的 `BackTitle`（`git show 6f132ef:…PokeCard.py`）已含同一結構，且同型事件 **10-04 00:34:01**（`got 1`、呼叫者 account2／home、`003333_BackTitle_timeo.png` 為「MuMu商店」蓋住 account2）發生在 `eb38844`／`cbdda75` 進入工作區（≥10-04 09:35）之前。
- **對使用者假設「本 session 的 commit 是否導致」：否**（證據：10-04 00:34:01 同型事件早於 eb38844／cbdda75；R16 內 B-2／B-4／B-5＝0，cbdda75 的 force 階梯與 `handle_battle` 出口未被觸發；`WaitWindows` 修復使 `EnterGame OPEN` 成功，E1 的恢復即經由該路徑）。
- disposition：MuMu 商店視窗問題 **defer（待使用者裁示）**；既有 `todo-mumu-store-window-covers-account2-startup-reboot.md`。

### E2　09:31:42 截圖→09:32:10 `Reboot #1`

- **事實**（快照行 1–17）：09:31:36 `account1 friend_click`（`Status: friend_click`）→09:31:41 `unknown stage`→（`BackTitle` 逾時分支，`093142_BackTitle_timeo.png` mtime 09:31:42）→`find_games, found =1`×11（Detail 09:31:52–09:32:09）→09:32:10 `find_games TIMEOUT: expected 2 but got 1`→`BackTitle WhileForceBreak_Reboot #1`→09:32:12 `RunCMD C:\Tools\Reboot.bat`→09:37:36 `EnterGame Reboot.bat`。
- **呼叫當下帳號／status**：account1／**`friend_click`**（`run_flow` 的 recover＝`lambda: BackTitle(acc)`；account1 的 `status_time` 自 08:41:26 `account1 enter → WIN TARGET REACHED` 起算；該帳號自 08:41:26 起沒有 `BackTitle_timeo` 截圖＝期間未重設，故年齡約 50 分鐘 >15 分鐘，`BackTitle` 走逾時分支）。
- **被清掉 `region` 的帳號**：account1（`acc["region"]=None`），status 仍為 `friend_click`。
- **`region` 之後狀態**：該次進行中的 `friend_click` 呼叫仍持有進入時取得的舊 `region`（closure），09:37:42–09:38:13 在重開機後的畫面上做完 `unknown after recover, start from step 0`→`EnterFriendListEntry fail` 才結束；下一輪取 `acc["region"]`＝None → E3。
- **截圖**（`093142_BackTitle_timeo.png`，開檔）：左窗 account1 被放大的「MuMu商店」視窗（「Illusion Connect: Re」商店頁）蓋住；右窗 account2 在遊戲首頁。
- **分類**：觸發＝「環境／來源未知」（商店視窗蓋住 account1，與 E1 同型）；事件落在 `friend_click` 狀態＝「由某改動引入」之可達性條件，歸屬使用者 WIP（D2-41、D2-07，無 13 分鐘出口，自 09-30 16:48:59 起已在跑；見 E3 可達性與 E′），**非本 session**。
- **對使用者假設：否**（同 E1；另 R16 中 account1 的 `friend_click` 為 WIP 版本，非 eb38844／cbdda75／本 session 變更的程式碼）。
- disposition：商店視窗 defer（待使用者裁示）；`FRIEND_CLICK_TIMEOUT`／13 分鐘出口 defer（待使用者裁示）。

### E3　09:38:48 `Exception Error: 'NoneType' object has no attribute 'exists'`

- **事實**：主 log 快照行 1–5；Detail log 快照行 1–15（09:38:44 起）：`account1 run.`→`Status: friend_click`→`account1 friend_click`→`check ProcessFriendQueue`×2→`[pic_click][find_all] Not Found: 1780562428575.png`→`check EnterOthersCollectionPage`→`ExceptionException`→`RemoteRun_lock.txt deleted`（腳本結束）。
- **呼叫當下帳號／status**：account1／`friend_click`；`region` 為 None（E2 的 `BackTitle` 重開機分支所設）。
- **證明根因為 `region` 為 None（離線 stub，真實碼）**：Jython 2.7b3，只 stub 螢幕原語／`EnterGame`／`utility.*`／假 time，真實 `detect_stage`／`run_flow` 取自 `common.py`；`Game_run` 內 status `friend_click`、`region=None`、真實 `handle_friend_click`：工作區備份（d3fde182）、HEAD(cbdda75) blob、`6f132ef` blob **三者皆丟出** `AttributeError: 'NoneType' object has no attribute 'exists'`（只證實崩潰存在，不用於歸因；指令 `java -cp …\sikulix.jar org.python.util.jython t6c.py`）。(G) 第 G7 列 raise site＝`PokeCard.pre.py:810`（`EnterOthersCollectionPage` 的 check lambda `region.exists`）。`detect_stage` 由後往前：idx3（`check: lambda: False`，log `check ProcessFriendQueue`）→idx2（check＝`find_all>2`，log `check ProcessFriendQueue`＋`[find_all] Not Found`，**不使用 region**）→idx1（`region.exists`，log `check EnterOthersCollectionPage` 後拋例外），與 Detail log 順序逐項吻合；`region = acc["region"]` 為 `friend_click` 第一行，故進入時即為 None。
- **為何 E1 同型態沒有崩潰**：E1 被清 `region` 的帳號 account2 當時 status 為 `home`（`BackTitle` 的 `not region` 分支可處理 None，E1 自然實驗證明可恢復）；account1 的 region 保持舊值（非 None），08:55:20 的 `friend_click` 無 None 解參考。全表 14 次重開機中 13 次呼叫者為 `home`；E2 是第一次、也是唯一一次呼叫者 status 非 `home`（見上表）。
- **近期引入與否（可達性判定；不依 stub 結果）**：
  1. `BackTitle` 重開機分支 `acc["region"] = None` 這一行在 `6f132ef` 即存在（`git show 6f132ef:…PokeCard.py`），非 `eb38844`／`cbdda75` 所加。
  2. HEAD／`6f132ef` 的 `handle_friend_click` 於 `status_time` 超過 `FRIEND_CLICK_TIMEOUT`（13 分鐘）轉 `STATUS_EXIT`，低於 `BACKTITLE_TIMEOUT`（15 分鐘）；`BackTitle` 逾時（→`RunningCheck`→重開機→`region=None`）需 `status_time` 年齡 >15 分鐘，因此在 friend_click 狀態下除非單次呼叫跨過 13→15 分鐘，否則不可達（程式碼第 123 行註解不變量 `SECONDARY_TIMEOUT < BACKTITLE_TIMEOUT` 的目的即在此；friend_click 是唯一超過 15 分鐘的 phase 時此不變量對它失效）。
  3. 工作區 WIP 無該出口（D2-41 刪 `handle_friend_click` 出口、D2-07 刪常數）。E′ 顯示 16 個 run 中所有 friend_click 階段為 24–207 分鐘、全表 `friend_click timeout -> STATUS_EXIT`＝0（B-6），WIP 無出口版本自 09-30 16:48:59 即在跑；`BackTitle` 逾時分支在好日子也常觸發而 `RunningCheck` 通過故未重開機（例：NAS `162935_BackTitle_timeo.png`，mtime 2026-10-04 16:29:36，當時 account2〔16:04:21 起〕與 account1〔16:08:18 起〕皆處於 friend_click 狀態超過 15 分鐘，兩者都以 `RunningCheck` 通過收場、未重開機；截圖檔名不帶帳號，歸屬帳號不明）。
  4. 因此 E3 需要三個條件同時成立：窗口被蓋住（環境）、friend_click 狀態超過 15 分鐘（WIP 無出口，09-30 起）、`BackTitle` 逾時時 `RunningCheck` 失敗；10-06 09:32 是 16 個 run 中第一次三者同時發生於 friend_click 狀態。
- **分類**：「現行程式碼缺陷」（`Game_run` 對 `region=None` 無守衛，handler 無防呆；(G) 8 個 status 實測丟例外）＋「由某改動引入」之可達性（使用者 WIP D2-41、D2-07；非本 session）。
- **對使用者假設：否**——`eb38844`／`cbdda75`／`handle_battle` 出口／`WaitWindows` 修復皆不在 E3 的呼叫鏈上（`friend_click` 與 `acc["region"]=None` 皆未被這些改動修改；R16 的 B-2／B-4／B-5＝0）。
- disposition：「`region=None` 時 handler 崩潰」**fix（O2：`Game_run` 內嵌守衛）**；D2-41／D2-07 **defer（待使用者裁示）**，已另列 todo item（O2(h)）。

### E4　account1 `friend_click` 自 08:41:56 起至 09:38:48 未完成

- **事實**：account1 首個 `Status: friend_click` 08:41:56（`account1 enter … WIN TARGET REACHED 5/5` 08:41:26）、最後一個 friend_click tick 09:38:44、例外 09:38:48；階段耗時 **56m48s（至最後 tick）／56m52s（至例外）**，28 個 tick，10 次 `unknown stage`，無 `daily_get` 狀態行。
- **對照 (E)／E′**：account1 歷史階段耗時 24m37s～48m04s（09-30 48m4s、10-01 晨 26m40s、10-01 午 41m34s、10-02 44m23s、10-03 晨 24m37s、10-04 45m19s）。
- **本 run 內的打斷**：E1 的重開機使 account1 視窗被關閉，08:49:51→09:02:32（約 12m41s）才以重啟後的視窗續做；E2 的重開機 09:32:10→09:38:13（約 6m）發生在同一次 `friend_click` 呼叫內。扣除 E1 的 12m41s 後約 44m07s，落在 account1 的歷史範圍（10-04 45m19s、10-02 44m23s）。
- **分類**：「重開機打斷」＋「遊戲內流程本身耗時」；「逾時出口缺失」是結構條件（D2-41），但在所有好日子同樣存在（E′ 的 24–207 分鐘皆無出口），不區分本次與前幾天。「未完成」的直接原因是 E3 例外終止，不是逾時。若無 E1／E2 account1 是否會在約 09:30 前完成（08:41:56＋歷史上限 48 分）——**無法判定**。
- **對使用者假設：否**（耗時結構來自 WIP＋環境打斷，非 eb38844／cbdda75／handle_battle 出口／WaitWindows 修復；R16 內後兩者的指紋為 0／neutral）。
- disposition：accept（記錄）；`FRIEND_CLICK` 無出口不變量破壞 **defer（待使用者裁示）**。


---

## (D) 68 個程式碼 hunk 的相關性判定（68 單位）

指令（`-U0 --ignore-cr-at-eol`）：
- D1（24 個）：`git diff -U0 --ignore-cr-at-eol 6f132ef cbdda75 -- Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py`；結果 24 個 `@@`（`6f132ef..eb38844` 7 個＋`eb38844..cbdda75` 17 個，各自以 `git diff` 驗證）。
- D2（44 個）：`git diff --no-index -U0 --ignore-cr-at-eol <HEAD blob> <scratchpad/m2/PokeCard.pre.py>`（與 Contract 的 `git diff -U0 --ignore-cr-at-eol HEAD -- PokeCard.py` 對同一 sha256 的工作區等價；另以 `git -C … diff -U0 --ignore-cr-at-eol HEAD -- PokeCard.py` 於審計開始時核對，同為 44 個）。

**假設揭露（Contract 要求）**：比較基準為 `6f132ef`（09-30 18:32:35，`CloseRemote` 那個 commit **不在比較範圍內**）；因 10-01 起的完整 run（R05、R07、R08、R12、R13）都在其後，將其視為「已知良好側」。本審計未對 `6f132ef` 自身的 diff 逐 hunk 判定。

**欄位**：涉及面向 R＝`region`、B＝`BackTitle`、F＝`friend_click`、H＝`handle_*` 狀態轉換／流程、T＝逾時出口、W＝視窗偵測、X＝`RebootRemote`，「無」＝不涉及。歸屬依 commit 或工作區 diff 判定：`eb38844`、`cbdda75`、使用者 WIP（未 commit，依前一計畫與本審計 B-7 判定為非本 session 產生者）、本 session（未 commit：`handle_battle` 出口、`handle_battle_self_ready` 重設、`WaitWindows` 修復）。

**disposition 規則（Contract 預先寫定）**：使用者 WIP 擁有的 hunk 只能是 accept 或 defer，並註明「待使用者裁示」；本表**沒有任何 hunk 判為 fix**——E3 類的 fix 對象是「`Game_run` 缺少 `region=None` 守衛」這個**缺漏**（見 F1），不是某個既有 hunk。

**統計**：歸屬 eb38844 ×7、cbdda75 ×17、使用者 WIP ×41、本 session ×3；涉及面向（非「無」）**56**、不涉及 **12**；disposition accept **61**、defer **7**（D2-07、D2-21、D2-22、D2-29、D2-30、D2-33、D2-41，皆為使用者 WIP 的 `FRIEND_CLICK_TIMEOUT`／friend_click 重寫相關）、fix **0**。

| hunk | diff 標頭 | +/- | 歸屬 | 涉及面向 | 內容 | disposition | 待使用者裁示 |
|---|---|---|---|---|---|---|---|
| D1-01 | `@@ -74,0 +75 @@` | +1/-0 | cbdda75 | B | account1 新增 `recover_count` 欄位（BackTitle 階梯計數） | accept | 否 |
| D1-02 | `@@ -94,0 +96 @@` | +1/-0 | cbdda75 | B | account2 新增 `recover_count` 欄位 | accept | 否 |
| D1-03 | `@@ -123 +125 @@` | +1/-1 | cbdda75 | T | `HOME_TIMEOUT` 註解文字改為「進 BackTitle(force) 階梯」（僅註解；語意見 D1-21） | accept | 否 |
| D1-04 | `@@ -253,2 +255,35 @@` | +35/-2 | eb38844 | W,R | 新增 `DetectWindows()`／`WaitWindows()`／`EnterGame(acc=None)` 開頭（依 `findAll` 設各帳號 region）；`WaitWindows` 內 `all(n in running …)` 在 `runsikulix -r` 全域命名空間下丟 `all(): expected 0 args`（10-04 09:35:54 例外，10-03 檔主 log 第 708 行），由 D2-10 修復 | accept（缺陷已由 D2-10 修復） | 否 |
| D1-05 | `@@ -257,0 +293,4 @@` | +4/-0 | eb38844 | W,R | `EnterGame` 於 `WaitWindows(…,20)` 失敗後再 `DetectWindows()` 算 `missing` | accept | 否 |
| D1-06 | `@@ -260,4 +299 @@` | +1/-4 | eb38844 | W | `EnterGame` 啟動迴圈改為只啟動缺窗帳號（`for name in missing`） | accept | 否 |
| D1-07 | `@@ -265 +301 @@` | +1/-1 | eb38844 | W | `RunCMD` 改取 `accounts[name]["path"]`（配合上一則） | accept | 否 |
| D1-08 | `@@ -267 +303 @@` | +1/-1 | eb38844 | W | `RunningCheck(600)` → `WaitWindows(targets,600)` | accept | 否 |
| D1-09 | `@@ -271,13 +307,2 @@` | +2/-13 | eb38844 | W,R | 部分偵測區塊（手寫 findAll）改用 `DetectWindows()` | accept | 否 |
| D1-10 | `@@ -292 +317 @@` | +1/-1 | eb38844 | W | `RunningCheck(300)` → `WaitWindows(targets,300)` | accept | 否 |
| D1-11 | `@@ -298 +323 @@` | +1/-1 | cbdda75 | B,T | `BackTitle(acc)` 簽名加 `force=False` | accept | 否 |
| D1-12 | `@@ -301 +326 @@` | +1/-1 | cbdda75 | B,R | `if not region and not force:`（`region` 為 None 的 EnterGame 分支，force 時跳過） | accept | 否 |
| D1-13 | `@@ -303,0 +329,4 @@` | +4/-0 | cbdda75 | B,R | `EnterGame()` 之後若 `acc["region"]` 已設，重設 `home_since`（及 HOME 時的 `status_time`） | accept | 否 |
| D1-14 | `@@ -307 +336,2 @@` | +2/-1 | cbdda75 | B,R | `if region and region.exists(…)`（None 防呆）＋成功時 `recover_count=0` | accept | 否 |
| D1-15 | `@@ -309 +339 @@` | +1/-1 | cbdda75 | B,T | `if force or time.time() - status_time > timeout` | accept | 否 |
| D1-16 | `@@ -312 +342,9 @@` | +9/-1 | cbdda75 | B,X,T | force／逾時階梯：先 `ExitAPP(strict=True)` 關窗重開，`recover_count>0` 才 `RebootRemote` | accept | 否 |
| D1-17 | `@@ -315,4 +352,0 @@` | +0/-4 | cbdda75 | B,X,T | 移除 `reboot_count>3 → STATUS_EXIT` 出口（重開機次數不再有上限）。16 個 run 內每個 run 的 `WhileForceBreak_Reboot` 最多 3 次（run 14），且分屬兩帳號，原上限從未被觸及 | accept | 否 |
| D1-18 | `@@ -347,0 +382 @@` | +1/-0 | cbdda75 | B | 重新驗證成功時 `recover_count=0` | accept | 否 |
| D1-19 | `@@ -926 +961 @@` | +1/-1 | cbdda75 | B | `ExitAPP(acc, strict=False)` 簽名 | accept | 否 |
| D1-20 | `@@ -928,0 +964,10 @@` | +10/-0 | cbdda75 | B,R | `ExitAPP` strict 分支（`while region and clicks<5`，region 為 None 時回 False） | accept | 否 |
| D1-21 | `@@ -946,7 +991,3 @@` | +3/-7 | cbdda75 | H,T | `handle_home`：`HOME_TIMEOUT` 由「直接 STATUS_EXIT（secondary_timeout=True）」改為 `timed_out` 旗標，交 `BackTitle(force)` | accept | 否 |
| D1-22 | `@@ -954 +995 @@` | +1/-1 | cbdda75 | H,B | `BackTitle(acc, force=timed_out)` | accept | 否 |
| D1-23 | `@@ -1135,3 +1176 @@` | +1/-3 | cbdda75 | 無 | `handle_exit` 註解改寫 | accept | 否 |
| D1-24 | `@@ -1144 +1183 @@` | +1/-1 | cbdda75 | 無 | `handle_exit` 註解改寫（reboot_count>3 分支現為不可達防呆） | accept | 否 |
| D2-01 | `@@ -39,2 +39,2 @@` | +2/-2 | 使用者 WIP（未 commit） | 無 | `pool_target` 模板切換 | accept | 是（commit／保留／還原由使用者決定） |
| D2-02 | `@@ -41,0 +42,4 @@` | +4/-0 | 使用者 WIP（未 commit） | 無 | 新增被註解掉的 pool 隊伍模板 4 行 | accept | 是（commit／保留／還原由使用者決定） |
| D2-03 | `@@ -50,2 +54,2 @@` | +2/-2 | 使用者 WIP（未 commit） | 無 | `pool_team_check/select` 啟用模板由 1787717… 換回 1781269… | accept | 是（commit／保留／還原由使用者決定） |
| D2-04 | `@@ -54,2 +58,4 @@` | +4/-2 | 使用者 WIP（未 commit） | 無 | `pool_team_*` 候選模板註解增減 | accept | 是（commit／保留／還原由使用者決定） |
| D2-05 | `@@ -73 +79 @@` | +1/-1 | 使用者 WIP（未 commit） | H | account1 `self_pvp_win` False→True（self_pvp 勝敗角色設定，影響 `handle_battle` 是否呼叫 `BattleSurrender`；與 E1–E4 無關） | accept | 是（commit／保留／還原由使用者決定） |
| D2-06 | `@@ -94 +100 @@` | +1/-1 | 使用者 WIP（未 commit） | H | account2 `self_pvp_win` True→False（同上，與上一則成對） | accept | 是（commit／保留／還原由使用者決定） |
| D2-07 | `@@ -119,4 +124,0 @@` | +0/-4 | 使用者 WIP（未 commit） | F,T | **刪除 `FRIEND_CLICK_TIMEOUT`（13 分鐘）與 `FRIEND_CLICK_CHUNK_SIZE` 常數** | defer | 是（commit／保留／還原由使用者決定） |
| D2-08 | `@@ -124,0 +127,4 @@` | +4/-0 | 使用者 WIP（未 commit） | T | 新增 `BATTLE_RESULT_TIMEOUT`／`BATTLE_FORCE_TIMEOUT`／`Battle_Return_TIMEOUT` 三常數（數值同原區域變數 20/30/15 分）；D2-39 使用 | accept | 是（commit／保留／還原由使用者決定） |
| D2-09 | `@@ -126,0 +133 @@` | +1/-0 | 使用者 WIP（未 commit） | 無 | 空行 | accept | 是（commit／保留／還原由使用者決定） |
| D2-10 | `@@ -274 +281 @@` | +1/-1 | 本 session（未 commit） | W | `WaitWindows` 內 `all(…)` → `set(names) <= running`（修 D1-04 的 `all()` 例外） | accept | 否 |
| D2-11 | `@@ -357,3 +364,3 @@` | +3/-3 | 使用者 WIP（未 commit） | B | BackTitle 廣告模板更換（1787822134780→1790755161824／1790755102280），`BackTitle ad found` 條件改為「第二張沒點到才記」 | accept | 是（commit／保留／還原由使用者決定） |
| D2-12 | `@@ -361 +368 @@` | +1/-1 | 使用者 WIP（未 commit） | 無 | 註解縮排 | accept | 是（commit／保留／還原由使用者決定） |
| D2-13 | `@@ -369,0 +377,2 @@` | +2/-0 | 使用者 WIP（未 commit） | B | BackTitle 新增一個彈窗模板判斷（1789792800262） | accept | 是（commit／保留／還原由使用者決定） |
| D2-14 | `@@ -371,0 +381,2 @@` | +2/-0 | 使用者 WIP（未 commit） | B | BackTitle 新增一個彈窗模板判斷（1789178531343） | accept | 是（commit／保留／還原由使用者決定） |
| D2-15 | `@@ -403,2 +414,2 @@` | +2/-2 | 使用者 WIP（未 commit） | T | `BattleResult` 兩個逾時改用常數（數值同） | accept | 是（commit／保留／還原由使用者決定） |
| D2-16 | `@@ -445 +456 @@` | +1/-1 | 使用者 WIP（未 commit） | T | `BattleReturn` 逾時改用常數（數值同） | accept | 是（commit／保留／還原由使用者決定） |
| D2-17 | `@@ -632 +643,2 @@` | +2/-1 | 使用者 WIP（未 commit） | H | `PersonalEnterLimit` 首步 action 改 `pic_click(...) and region.exists(1789386974332,90)` | accept | 是（commit／保留／還原由使用者決定） |
| D2-18 | `@@ -638 +650 @@` | +1/-1 | 使用者 WIP（未 commit） | 無 | `PersonalEnterLimit` 模板切換（check） | accept | 是（commit／保留／還原由使用者決定） |
| D2-19 | `@@ -640 +652 @@` | +1/-1 | 使用者 WIP（未 commit） | 無 | `PersonalEnterLimit` 模板切換（action） | accept | 是（commit／保留／還原由使用者決定） |
| D2-20 | `@@ -754,2 +765,0 @@` | +0/-2 | 使用者 WIP（未 commit） | F | `friend_click` 開頭兩行註解／空行移除 | accept | 是（commit／保留／還原由使用者決定） |
| D2-21 | `@@ -758,10 +768,2 @@` | +2/-10 | 使用者 WIP（未 commit） | F,B | **`friend_click` 重寫**：移除 `backtitle_ok` 與 `_recover`（guard①），新增 `_dropdown_page` | defer | 是（commit／保留／還原由使用者決定） |
| D2-22 | `@@ -769,4 +770,0 @@` | +0/-4 | 使用者 WIP（未 commit） | F,B | 移除「導覽失敗時於佇列內呼叫 `BackTitle`」的 (d) 分支 | defer | 是（commit／保留／還原由使用者決定） |
| D2-23 | `@@ -774 +771,0 @@` | +0/-1 | 使用者 WIP（未 commit） | F | 註解移除 | accept | 是（commit／保留／還原由使用者決定） |
| D2-24 | `@@ -776 +773 @@` | +1/-1 | 使用者 WIP（未 commit） | F | `wheel(WHEEL_UP, 20→40)` | accept | 是（commit／保留／還原由使用者決定） |
| D2-25 | `@@ -778 +775 @@` | +1/-1 | 使用者 WIP（未 commit） | F | `wheel(WHEEL_DOWN, 5→30)` | accept | 是（commit／保留／還原由使用者決定） |
| D2-26 | `@@ -779,0 +777,5 @@` | +5/-0 | 使用者 WIP（未 commit） | F | 新增 `_process_friend_queue` 開頭（`region.exists`） | accept | 是（commit／保留／還原由使用者決定） |
| D2-27 | `@@ -781 +783 @@` | +1/-1 | 使用者 WIP（未 commit） | F,T | 迴圈上限由 `FRIEND_CLICK_CHUNK_SIZE` 改固定 `range(3)` | accept | 是（commit／保留／還原由使用者決定） |
| D2-28 | `@@ -783,0 +786,3 @@` | +3/-0 | 使用者 WIP（未 commit） | F | 迴圈內新增 `hover`／`wheel`／`wait(5)` | accept | 是（commit／保留／還原由使用者決定） |
| D2-29 | `@@ -786,5 +791 @@` | +1/-5 | 使用者 WIP（未 commit） | F,H | **完成判準改為 `fc_dragged_total > 40` 才回 True**（取代「佇列標記消失且累計>0」） | defer | 是（commit／保留／還原由使用者決定） |
| D2-30 | `@@ -792,5 +793,2 @@` | +2/-5 | 使用者 WIP（未 commit） | F,B | 移除 (a)(c) 分支（`FCDone` 截圖、累計為 0 時 `BackTitle`） | defer | 是（commit／保留／還原由使用者決定） |
| D2-31 | `@@ -800 +797,0 @@` | +0/-1 | 使用者 WIP（未 commit） | F | 註解移除 | accept | 是（commit／保留／還原由使用者決定） |
| D2-32 | `@@ -817,0 +815,5 @@` | +5/-0 | 使用者 WIP（未 commit） | F | 新增第三個 FLOW 步驟 `ProcessFriendQueue`（check=`find_all>2`，action=`_dropdown_page`）——四步 FLOW 的指紋（Detail log 連續兩行 `check ProcessFriendQueue`） | accept | 是（commit／保留／還原由使用者決定） |
| D2-33 | `@@ -824 +826,4 @@` | +4/-1 | 使用者 WIP（未 commit） | F,B | `run_flow(FLOW, _recover)` → `run_flow(FLOW, lambda: BackTitle(acc))` | defer | 是（commit／保留／還原由使用者決定） |
| D2-34 | `@@ -827,2 +831,0 @@` | +0/-2 | 使用者 WIP（未 commit） | 無 | `daily_get` 註解移除 | accept | 是（commit／保留／還原由使用者決定） |
| D2-35 | `@@ -861 +864 @@` | +1/-1 | 使用者 WIP（未 commit） | H | `daily_get` 取 `flow_done` | accept | 是（commit／保留／還原由使用者決定） |
| D2-36 | `@@ -865 +868,2 @@` | +2/-1 | 使用者 WIP（未 commit） | H | `daily_get` 完成判斷改採 `flow_done or …`（2026-09-23） | accept | 是（commit／保留／還原由使用者決定） |
| D2-37 | `@@ -887,4 +891,5 @@` | +5/-4 | 使用者 WIP（未 commit） | H | `daily_reward` 先試 `1780563265646` 才逐分頁點 | accept | 是（commit／保留／還原由使用者決定） |
| D2-38 | `@@ -1012 +1016,0 @@` | +0/-1 | 使用者 WIP（未 commit） | F,H | `handle_enter` 移除 `fc_dragged_total = 0`（移至 `RunSelfPVP`，D2-42） | accept | 是（commit／保留／還原由使用者決定） |
| D2-39 | `@@ -1043,0 +1048,6 @@` | +6/-0 | 本 session（未 commit） | H,T | `handle_battle` 逾時（`BATTLE_FORCE_TIMEOUT`）轉 `STATUS_HOME`（plans/pokecard-battle-status-timeout-exit；10-05 19:43:07 實際觸發 2 次） | accept | 否 |
| D2-40 | `@@ -1091,0 +1102,3 @@` | +3/-0 | 本 session（未 commit） | H,T | `handle_battle_self_ready` 開戰時重設兩帳號 `status_time` | accept | 否 |
| D2-41 | `@@ -1096,10 +1108,0 @@` | +0/-10 | 使用者 WIP（未 commit） | F,T,H | **`handle_friend_click` 移除 13 分鐘逾時出口（`FRIEND_CLICK_TIMEOUT`→STATUS_EXIT）** | defer | 是（commit／保留／還原由使用者決定） |
| D2-42 | `@@ -1268,0 +1272 @@` | +1/-0 | 使用者 WIP（未 commit） | F | `RunSelfPVP` 新增 `fc_dragged_total = 0` 初始化 | accept | 是（commit／保留／還原由使用者決定） |
| D2-43 | `@@ -1345 +1348,0 @@` | +0/-1 | 使用者 WIP（未 commit） | 無 | MAIN：註解掉的 log 行移除 | accept | 是（commit／保留／還原由使用者決定） |
| D2-44 | `@@ -1347,3 +1350,2 @@` | +2/-3 | 使用者 WIP（未 commit） | H | MAIN `else` 分支（`daily_reward` 已完成時）由 `RunPool(run_account1=False)` 改為 `RunPool(target="random", win_target=20)`；早上 run 走 `daily_reward NOT done` 分支，不經此處 | accept | 是（commit／保留／還原由使用者決定） |

---

## (E) `friend_click` 階段耗時對照（6 單位）

定義（Contract）：起＝該帳號首個 `Status: friend_click`／`<name> friend_click` 狀態行；結束＝同帳號下一次出現 `<name> daily_get` 狀態行；E4 那列結束＝例外時間。兩帳號交錯運行，「期間事件」為該帳號階段的時間區間內的整個 run 事件（不分帳號）。指令：`node E.js`（逐行掃描各 run 範圍）。

| # | log 檔／run | 帳號 | 起（`friend_click` 行） | 迄 | 耗時 | friend_click tick 數 | `unknown stage` | `WhileForceBreak_Reboot` | `BackTitle ad found` | 備註 |
|---|---|---|---|---|---|---|---|---|---|---|
| E-1 | 10-03 檔／R12（10-04 09:58:40 起） | account1 | 10:33:02 | `daily_get` 10:57:39 | **24m37s** | 16 | 2 | 0 | 2 | 無逾時出口行 |
| E-2 | 同上 | account2 | 10:36:33（`Status:` 行 10:36:32） | `daily_get` 11:17:41 | **41m08s** | 29 | 9 | 0 | 3 | 同上 |
| E-3 | 10-04 檔／R13（14:34:46 起） | account2 | 16:04:21 | `daily_get` 16:31:34 | **27m13s** | 16 | 2 | 0 | 3 | 同上 |
| E-4 | 同上 | account1 | 16:08:18 | `daily_get` 16:53:37 | **45m19s** | 30 | 9 | 0 | 3 | 同上 |
| E-5 | 10-05 檔／R16（10-06 08:33:21 起） | account1 | 08:41:56 | 例外 09:38:48（最後 tick 09:38:44） | **56m52s**（至例外） | 28 | 10 | 2（E1、E2；run 內兩帳號合計） | 3 | `find_games TIMEOUT` 2、`EnterGame launching` 2；無 `daily_get` |
| E-6 | 同上 | account2 | 09:08:39 | `daily_get` 09:38:14 | **29m35s** | 15 | 2 | 1（E2） | 1 | account2 的 friend_click 於 09:31:28 前後完成（`BackTitle` 確認閘，推論），其後被 E2 重開機（09:32:10–09:37:36）延後到 09:38:14 才出現 `daily_get`；實際工作約 22–23 分 |

**E′（補充，不計入 6 單位）：所有 run、所有帳號的 friend_click 階段耗時**（同一指令對全 16 個 run；R 編號＝(A) 表序號）：

```
R03 09-30 account1 16:51:40 -> 17:39:44 = 48m04s ticks=30     R03 account2 16:48:59 -> 17:17:37 = 28m38s ticks=16
R05 10-01 account1 16:23:06 -> 17:04:40 = 41m34s ticks=27     R05 account2 16:16:42 -> 16:42:50 = 26m08s ticks=17
R07 10-02 account1 08:55:14 -> 09:21:54 = 26m40s ticks=17     R07 account2 09:00:47 -> 12:28:42 = 207m55s ticks=134
R08 10-02 account1 17:49:06 -> 18:33:29 = 44m23s ticks=29     R08 account2 17:41:54 -> 18:07:45 = 25m51s ticks=16
R10 10-04 account1 01:15:52 -> 01:41:44(最後tick,run 結束,無daily_get) = 25m52s ticks=16   R10 account2 01:11:02 -> 01:37:21 = 26m19s ticks=16
R12 10-04 account1 10:33:02 -> 10:57:39 = 24m37s ticks=16     R12 account2 10:36:33 -> 11:17:41 = 41m08s ticks=29
R13 10-04 account1 16:08:18 -> 16:53:37 = 45m19s ticks=30     R13 account2 16:04:21 -> 16:31:34 = 27m13s ticks=16
R15 10-05 account1 21:03:38 -> 21:08:32(最後tick,21:09:46 run 無預警結束) = 4m54s ticks=4     R15 account2 20:57:45 -> 21:09:05 = 11m20s ticks=9
R16 10-06 account1 08:41:56 -> 09:38:44(例外) = 56m48s ticks=28     R16 account2 09:08:39 -> 09:38:14 = 29m35s ticks=15
```

結論性事實：(1) 凡有 friend_click 的 18 個階段中，**沒有任何一個出現 `friend_click timeout -> STATUS_EXIT`**，且完成的 14 個階段全為 24～208 分鐘（>13 分鐘出口）——WIP 無出口版本自 09-30 16:48:59（R03）起實際在跑；(2) R07 的 account2 一次 friend_click 207m55s 後該 run 仍 `GREEN LIGHT`；(3) E-5 的 56m52s 扣除 E1 重開機的 12m41s 約 44m，與 account1 歷史（41m34s、44m23s、45m19s）相符。

---

## (F) 「視窗被蓋住」事件 7 筆的前置動作（7 單位）

`expected 2 but got 1`：10-03 檔 2、10-04 檔 1、10-05 檔 4，共 **7**（`grep -c -F`）。各事件前 120 秒的主 log 與 Detail log 動作以 `node F.js` 擷取（過濾 `check`／`[pic_click][exist] Not Found`／`find_games, found` 等雜訊後逐行閱讀）；`BackTitle ad found`／`Close MUMUADV` 於全部 6 個主 log 與 6 個 Detail log 中，`Close MUMUADV` 皆為 0 次。截圖皆由我開檔（`Read` 圖片）核對。

| # | 曆日 時間（檔） | 呼叫者／status（120 秒內的動作） | `BackTitle ad found`／`Close MUMUADV`（120 秒內） | 截圖（開檔所見）與類型 |
|---|---|---|---|---|
| F-1 | 10-04 00:34:01（10-03 檔 L2356） | account2／`home`（00:32:13、00:32:53、00:33:33）；account1／`enter`（00:32:31、00:33:10）各伴隨 `unknown stage`＋`unknown after recover, start from step 0`＋`Enter_battle fail`；Detail 00:33:35 `OpenRemote already open`→`RunningCheck` 的 `find_games` 20 秒→TIMEOUT | 0／0 | `003333_BackTitle_timeo.png`（NAS，mtime 10-04 00:33:34）：右窗 account2 被放大的 **「MuMu商店」**（Illusion Connect: Re 頁）蓋住；左窗 account1 遊戲首頁被商店視窗遮去右半。類型：MuMu 商店視窗。程式碼版本：早於 eb38844／cbdda75 進入工作區（≥10-04 09:35） |
| F-2 | 10-04 00:40:08（10-03 檔 L2341） | 重開機（00:39:27 `EnterGame Reboot.bat`）後：account1／`enter`→`ENTER timeout 10min -> STATUS_HOME`（00:39:29）；account2／`home`（00:39:30）→00:39:31 `[pic_click][wait] Failed: P(1785172034659.png)`（`not region` 分支）→`OpenRemote ClickRemote`→`Click-ASUS-BX303U`→`find_games`（舊 `EnterGame` 內的 `RunningCheck`）→00:40:08 TIMEOUT 之後接 `EnterGame launching account1`（**無**第二次重開機） | 0／0 | 該時間點沒有 `0040xx` 截圖；最近的 `003931_P(1785172034659.png`（00:39:31，`pic_click` wait 失敗自動截圖）開檔為**本機桌面**（`cmd.exe` 顯示 `RunCMD` 輸入 `C:\Tools\Reboot.bat` 的紀錄與記事本，CRD 尚未連上），看不到遠端 MuMu 視窗。類型：**無法判定**（重開機後遠端機只找到 1 個視窗，無視窗畫面證據；非商店視窗蓋住的證據） |
| F-3 | 10-04 14:50:25（10-04 檔 L2267） | account1／`home`（14:48:31、14:48:51、14:49:13、14:49:34、14:49:55）；account2／`battle_self_ready`＋`account1 not ready`（同頻）；Detail 14:49:58 `OpenRemote already open`→`find_games`→14:50:25 TIMEOUT→重開機 | 0／0 | `144956_BackTitle_timeo.png`（NAS，mtime 10-04 14:49:57）：左窗 account1 的 MuMu 視窗放大且停在 **Google Play** 分頁（「魔力寶貝：重返法蘭」安裝頁；分頁列 Android／Pokémon／Chromium／Google Play），遊戲分頁不在前景；右窗 account2 在「私人對戰賽」房間。類型：Google Play 視窗／分頁蓋住 |
| F-4 | 10-05 16:11:50（10-05 檔 L8241） | account2／`home`（16:11:21，前一刻 Detail 16:11:19 `[pic_click][find] Not Found: pvp_private_pvp_btn.png`、16:11:20 `Enter_PVP fail`）；Detail 16:11:23 `OpenRemote already open`→`find_games`→16:11:50 TIMEOUT→重開機 | 0／0 | `161121_BackTitle_timeo.png`（本機，mtime 10-05 16:11:22）：右窗 account2 被放大的 **「MuMu商店」**（Illusion Connect: Re）蓋住；左窗 account1 在「對戰」選單。類型：MuMu 商店視窗 |
| F-5 | 10-05 20:25:56（10-05 檔 L972） | account1／`home`（20:24:24、20:24:43、20:25:08、20:25:29）；account2／`battle_self_ready`＋`account1 not ready`；前一刻 20:23:58 `Self_pvp_password setup`、20:24:24 `setup check`；Detail 20:25:31 `OpenRemote already open`→`find_games`→20:25:56 TIMEOUT→重開機 | 0／0 | `202529_BackTitle_timeo.png`（本機，mtime 10-05 20:25:30）：左窗 account1 的 MuMu 視窗放大且停在 **Google Play** 分頁（魔力寶貝：重返法蘭）；右窗 account2 在「私人對戰賽」房間。類型：Google Play 視窗／分頁蓋住 |
| F-6 | 10-06 08:49:51（10-05 檔 L191，**E1**） | account2／`home`（08:47:59、08:49:23）；account1／`friend_click`（08:46:58、08:48:17：`ProcessFriendQueue`，Detail 08:48:29／08:48:51／08:49:12 `click_all Clicked 4 of 4`、08:49:22 `ProcessFriendQueue fail`）；Detail 08:49:25 `OpenRemote already open`→08:49:51 TIMEOUT→重開機 | 0／0 | `084924_BackTitle_timeo.png`（本機，mtime 08:49:25）：右窗 account2 被放大的 **「MuMu商店」**（「航海王：新世界」頁）蓋住；左窗 account1 在「他人的收藏」頁。類型：MuMu 商店視窗 |
| F-7 | 10-06 09:32:10（10-05 檔 L13，**E2**） | account1／`friend_click`（09:31:36）→`unknown stage` 09:31:41；Detail 09:31:43 `OpenRemote already open`→`find_games, found =1`×11（09:31:52–09:32:09）→09:32:10 TIMEOUT→重開機；窗口內另有 account2 的 `friend_click`（09:30:45）與 09:31:27–09:31:29 `BackTitle`：`[pic_click][exist] Found: P(1790755161824.png) S: 0.85 T: -216,394`→`BackTitle ad found`（account2 的 tick 內，推論為 `handle_friend_click` 完成後的 `BackTitle` 確認閘） | **1**（09:31:28，account2 的 tick 內）／0 | `093142_BackTitle_timeo.png`（本機，mtime 09:31:42）：左窗 account1 被放大的 **「MuMu商店」**（「Illusion Connect: Re」）蓋住；右窗 account2 在遊戲首頁。類型：MuMu 商店視窗 |

類型彙總：MuMu 商店視窗 4 筆（F-1、F-4、F-6、F-7）、Google Play 視窗／分頁 2 筆（F-3、F-5）、無法判定 1 筆（F-2）。**7 筆的 120 秒前置動作中沒有任何一筆含程式碼點擊該商店／Google Play 視窗的動作**（`Close MUMUADV` 全為 0，`BackTitle ad found` 僅 F-7 一次且屬 account2 的遊戲內廣告模板）；呼叫者 status：`home` 6 次、`friend_click` 1 次（F-7）。**未發現可歸因於程式碼動作的視窗蓋住原因**，故依 Contract 判為「環境／來源未知」，disposition **defer（待使用者裁示）**，不暫停。

---

## (G) 11 個 status 在 `region=None` 下的真實 handler 實測（11 單位）

方法：Jython 2.7b3（`java -cp …\Sikulix-new\sikulix.jar org.python.util.jython g2.py`），讀入備份 `PokeCard.pre.py`（sha256 d3fde182…0588），只 exec 最後一個 col-0 `try:` 之前的片段；`sys.modules` stub `sikuli`／`common`／`utility`，但**真實 `detect_stage`／`run_flow` 取自 `common.py`**；exec 前注入 0 參數 `all`；exec 後 `time` 換成固定值假模組。**stub 邊界（Contract）**：只 stub 螢幕原語（`pic_click` 回 `0`、`Region`／`wait`／`sleep`／`hover`／`wheel`／`dragDrop`／`CapturePic`）與 `EnterGame`／`utility.*`／假 time；`BackTitle`、`ExitAPP`、`BattleResult`、`BattleSurrender`、`BattleReturn`、`PassClick`、`Enter_battle`、`PersonalEnter*` 等 `PokeCard.py` 內函式**一律真實碼**。**呼叫次數上限**：`pic_click` 與其他原語各自 300 次，超過即丟 `STUB-CAP`；實測最大 `pic_click` 次數 9，**未觸頂**。**前置條件**（每列）：`acc["region"]=None`、`status_time` ＝ 假時間−60 秒（新鮮，secondary／battle 逾時分支不觸發）、`win_count=0`／`win_target=5`（`enter`、`exit` 另列達標子案例）、`home_since=None`、另一帳號 `idle`。

| row | handler | 結果（`region=None`） | 丟出位置（備份行號） | status 變化 | stub 呼叫次數 |
|---|---|---|---|---|---|
| G-1 idle | `handle_idle` | 不丟 | — | idle→idle | pic_click 0 |
| G-2 home | `handle_home`（真實 `BackTitle` 的 `not region` 分支，`EnterGame` stub 被呼叫 1 次） | 不丟 | — | home→home | pic_click 1 |
| G-3a enter（`limit`） | `handle_enter` | **丟** `AttributeError: 'NoneType' object has no attribute 'exists'` | `Enter_battle` 第 489 行 | enter→enter | 0 |
| G-3b enter（`pool`） | `handle_enter` | **丟** 同上 | `BattleEnter` 第 571 行 | enter→enter | 0 |
| G-3c enter（`random`） | `handle_enter` | **丟** 同上 | `BattleEnter` 第 571 行 | enter→enter | 0 |
| G-3d enter（`self_pvp`） | `handle_enter` | **丟** 同上 | `PersonalEnterSelfPVP` 內 lambda 第 755 行 | enter→enter | 0 |
| G-3e enter 子案例（`self_pvp`、`win_count>=win_target`） | `handle_enter` | 不丟（該分支不碰 region，`pic_click(region=None)` 走 SCREEN） | — | enter→**friend_click** | pic_click 1 |
| G-3e′ 子案例的下一個 tick | `handle_friend_click`（status `friend_click`） | **丟** 同上 | 第 810 行（`EnterOthersCollectionPage` check lambda） | friend_click→friend_click | 1 |
| G-4a battle（非 `self_pvp`，`limit`） | `handle_battle` | **丟** 同上 | `BattleResult` 第 419 行 | battle→battle | 0 |
| G-4b battle（`self_pvp`，`self_pvp_win=True`） | `handle_battle` | **丟** 同上 | `BattleResult` 第 419 行 | battle→battle | 0 |
| G-4c battle（`self_pvp`，`self_pvp_win=False`，真實 `BattleSurrender` 先跑） | `handle_battle` | **丟** 同上 | `BattleResult` 第 419 行 | battle→battle | 1 |
| G-5 battle_end | `handle_battle_end` | **丟** 同上 | `PassClick` 第 484 行 | battle_end→battle_end | 9 |
| G-6 battle_self_ready | `handle_battle_self_ready` | **丟** 同上 | 第 1083 行 | battle_self_ready→battle_self_ready | 0 |
| G-7 friend_click | `handle_friend_click` | **丟** 同上 | 第 810 行（`EnterOthersCollectionPage` check lambda，與 E3 的 Detail log 順序吻合） | 不變 | 1 |
| G-8 daily_get | `handle_daily_get` | **丟** 同上 | 第 860 行（lambda check） | 不變 | 0 |
| G-9 daily_reward | `handle_daily_reward` | **丟** 同上 | 第 906 行（lambda check） | 不變 | 0 |
| G-10 mail_receive | `handle_mail_receive` | **丟** 同上 | 第 956 行（lambda check） | 不變 | 0 |
| G-11a exit（`limit`） | `handle_exit`（真實 `ExitAPP` 非 strict） | 不丟 | — | exit→idle | pic_click 1 |
| G-11b exit（`self_pvp`，`win_count<win_target`） | `handle_exit` | 不丟 | — | exit→**enter** | 0 |
| G-11c exit（`self_pvp`，`win_count>=win_target`） | `handle_exit` | 不丟 | — | exit→idle | 0 |

（Contract (G) 的 **11 單位＝11 個 status**：idle 1、home 1、enter 1（含四種 target＋達標子案例）、battle 1（含 self_pvp／非 self_pvp 分列）、battle_end 1、battle_self_ready 1、friend_click 1、daily_get 1、daily_reward 1、mail_receive 1、exit 1；上表列出 21 行是這 11 單位的子案例展開。）

**結論**：`region=None` 下丟例外的 status 共 **8** 個——`friend_click`、`daily_get`、`daily_reward`、`mail_receive`、`battle`、`battle_end`、`battle_self_ready`、`enter`（enter 僅在 `win_count<win_target` 且未逾時；達標子案例下一個 tick 轉為 `friend_click` 才丟）；不丟者 3 個——`idle`、`home`、`exit`。與 O2(1) 的豁免清單 `(STATUS_IDLE, STATUS_HOME, STATUS_EXIT)` 一致，**ENTER 不得豁免**。補充（風險，不丟例外但值得記錄）：G-11a 的 `ExitAPP` 非 strict 在 `region=None` 時以 SCREEN 找圖，可能點到另一帳號視窗的關閉鈕（stub 下 `pic_click` 呼叫 1 次，真機行為未測）。


---

## 歸因結論清單

### 一、四個失敗事件（E1–E4）逐一回答使用者假設

使用者假設：「本來前幾天都可以完整收完的現在又改壞了」，Contract 要求回答「本 session 的 commit（`eb38844`／`cbdda75`／工作區的 `handle_battle` 出口與 `WaitWindows` 修復）是否導致 10-06 早上失敗」。

| 事件 | 分類 | 本 session 的 commit／變更是否導致 | 證據 |
|---|---|---|---|
| E1 08:49:51 `Reboot #1`（呼叫者 account2／home） | 環境／來源未知（MuMu 商店視窗蓋住 account2）；觸發路徑為既有程式碼 | **否** | `084924` 截圖開檔；`6f132ef` 的 `BackTitle` 已含「逾時→`RunningCheck`→`RebootRemote`」；同型事件 10-04 00:34:01（`got 1`、呼叫者 account2／home，`003333` 截圖為商店視窗蓋住）發生在 `eb38844`／`cbdda75` 進入工作區（≥10-04 09:35）之前；R16 內 B-2／B-4／B-5 皆 0（cbdda75 階梯與 `handle_battle` 出口未被觸發）；E1 後 `EnterGame OPEN 329s` 成功（`WaitWindows` 修復後路徑正常） |
| E2 09:31:42 截圖→09:32:10 `Reboot #1`（呼叫者 account1／friend_click） | 觸發＝環境／來源未知（商店視窗蓋住 account1）；落在 friend_click 狀態＝由使用者 WIP（D2-41、D2-07，無 13 分鐘出口）造成的可達性 | **否** | `093142` 截圖開檔；14 次重開機中唯一呼叫者 status 非 `home`；WIP 無出口版本自 09-30 16:48:59（B-7、E′）；HEAD／`6f132ef` 有 13 分鐘出口，使 `BackTitle` 15 分鐘逾時在 friend_click 狀態不可達 |
| E3 09:38:48 例外 | **現行程式碼缺陷**（`Game_run` 對 `region=None` 無守衛、8 個 status 的 handler 崩潰）＋可達性來自使用者 WIP | **否** | Detail log 順序與 (G) G-7 raise site（第 810 行）吻合；`acc["region"]=None` 一行在 `6f132ef` 即存在；`friend_click`／該呼叫鏈未被 `eb38844`／`cbdda75`／`handle_battle` 出口／`WaitWindows` 修復修改（D1／D2 逐 hunk 表）；stub：備份／HEAD／`6f132ef` 皆丟（只證實崩潰存在） |
| E4 account1 `friend_click` 自 08:41:56 起未完成 | 重開機打斷（E1 約 12m41s、E2 約 6m）＋遊戲內流程本身耗時；「逾時出口缺失」為結構條件（所有好日子同樣存在，不具區分力）；未完成的直接原因是 E3 例外 | **否** | E′：account1 歷史 24m37s～48m04s；扣除 E1 後約 44m；殘留「無 E1／E2 是否會在約 09:30 前完成」**無法判定** |

### 二、使用者假設的逐項回答

| 本 session 的 commit／變更 | 是否導致 10-06 早上失敗 | 理由與證據 |
|---|---|---|
| `eb38844`（`EnterGame(acc=None)` 偵測各帳號視窗） | **否**（附帶：其 `WaitWindows` 含 `all()` 缺陷，造成 10-04 09:35:54 R11 例外，已由 D2-10 修復，非 10-06 事件） | R16 內 `EnterGame launching`×2→`OPEN 277s`（08:38:49）、E1 後 `OPEN 329s`（09:02:32）成功；E1–E4 的呼叫鏈不經過 `EnterGame` 的變更行；同型 `got 1` 事件早於其部署 |
| `cbdda75`（`BackTitle`／`home` 恢復階梯） | **否**（部署時點**無法判定**，見 B 推論 2） | R16 內 `home timeout`＝0、B-2／B-4＝0：force 階梯在 10-06 早上未被觸發；E1／E2／E3 的路徑（`not RunningCheck()`→`RebootRemote`、`acc["region"]=None`）在 `6f132ef` 即存在 |
| 工作區 `handle_battle` 出口（本 session） | **否** | R16 內 B-5＝0、m5＝0，未被觸發；10-05 19:43:07 的 2 次觸發屬 R15，與 10-06 早上無關 |
| 工作區 `WaitWindows` 修復（本 session） | **否**（正面：修掉 `all()` 例外） | R16 的 m7 僅 1 筆（E3 的 `NoneType`），無 `all()` 例外；`EnterGame` 兩次皆 OPEN |

綜合：**10-06 早上失敗的歸因為「環境（MuMu 商店／Google Play 視窗蓋住；`got 1` 型態自 10-04 00:34 首見，放大視窗現象最早有證據為 10-03 15:49（見文末補充））＋使用者 WIP 的 `friend_click` 無逾時出口（自 09-30 16:48:59 起）＋既有的 `region=None` 防呆缺漏」，不是本 session 的 commit 或變更。**「前幾天都完整收完」的 5 個 run 中，friend_click 同樣 24～208 分鐘、同樣經歷 `BackTitle` 逾時分支，差別在「窗口被蓋住」與「重開機發生在 friend_click 狀態」兩者首次同時發生。

### 三、findings 與 disposition

| id | 位置 | 內容 | disposition |
|---|---|---|---|
| F1 | `Game_run()`（備份 1200–1233 行）／(G) 8 個 status | `region=None` 時 `friend_click`／`daily_get`／`daily_reward`／`mail_receive`／`battle`／`battle_end`／`battle_self_ready`／`enter` 的真實 handler 丟 `'NoneType' … 'exists'`；`idle`／`home`／`exit` 不丟 | **fix**（O2：`Game_run` 內嵌守衛，豁免 `(IDLE, HOME, EXIT)`） |
| F2 | D2-07、D2-41（及相關 D2-21／22／29／30／33） | 使用者 WIP 刪除 `FRIEND_CLICK_TIMEOUT` 與 `handle_friend_click` 的 13 分鐘出口，使 `SECONDARY_TIMEOUT < BACKTITLE_TIMEOUT` 不變量對 friend_click 失效（E2／E3／E4 的結構條件）；friend_click 階段 24～208 分鐘 | **defer（待使用者裁示）**，O2(h) 新建 todo item |
| F3 | E1／E2／(F) 共 7 筆 | MuMu 商店視窗 4 筆、Google Play 分頁 2 筆、無法判定 1 筆（F-2）蓋住視窗；未找到可歸因的程式碼動作（`Close MUMUADV`＝0） | **defer（待使用者裁示）**（環境／來源未知；`todo-mumu-store-window-covers-account2-startup-reboot.md`） |
| F4 | E3 09:38:14–09:38:44 | `RebootRemote` 後另一帳號 account2 的 `region` 為舊值（非 None），在 `daily_get` 上以舊 region 空轉約 30 秒（`Not Found` 全數，`EnterShopRedeemPanel fail` 09:38:34）；守衛不處理 stale region | accept（記錄於 O2(h) done item） |
| F5 | `handle_exit`／`ExitAPP`（備份 966–985 行）／G-11a | `region=None` 時非 strict `ExitAPP` 以 SCREEN 找圖，可能點到另一帳號視窗的關閉鈕（未在真機測試） | accept（記錄） |
| F6 | `BackTitle` `not region` 分支（備份 333–342 行）／E1 08:56:18 | CRD 未開時每輪 `pic_click(method="wait", sec=0)` 失敗→記一行 `Failed`＋`CapturePic`→`EnterGame`；`EnterGame` 不保證重設 region（錨點被蓋住時仍為 None，靠 `HOME_TIMEOUT` 升級）；E1 自然實驗證明可恢復 | accept（記錄） |
| F7 | D1-17 | `reboot_count>3 → STATUS_EXIT` 出口被移除（重開機次數無上限）；16 個 run 內每 run 最多 3 次、分屬兩帳號，原上限從未被觸及 | accept |
| F8 | D1-04／D2-10 | `eb38844` 的 `all()` 缺陷（10-04 09:35:54）已由本 session 的 `WaitWindows` 修復 | accept（已修復，記錄） |
| F9 | R14／R15 | R14 末行 18:00:11、R15 `21:09:46` 無預警結束（無例外／完成標記）；結束原因無法由 log 判定，與 E1–E4 無關 | accept（`todo-run-ended-silently-mid-friendclick-2109.md` 已記） |
| F10 | `BackTitle` 逾時基準（E1） | `RunSelfPVP` 啟動時設 `status_time`，`EnterGame` 啟動窗口的時間（R16 08:33→08:38:49）也算進 15 分鐘；E1 在 08:49:23 觸發（≈16 分鐘）與此吻合（推論，未再驗證） | accept（既有行為，記錄） |

### 四、需要使用者裁示的事項

1. **`FRIEND_CLICK_TIMEOUT`／13 分鐘出口**：使用者 WIP 已刪除（D2-07、D2-41），friend_click 階段 24～208 分鐘；是否恢復、改值或接受（Contract 預先寫定 O2 不處理）。
2. **MuMu 商店／Google Play 視窗蓋住**：7 筆（4＋2＋1 無法判定）；是否要處理（目前無程式碼動作可歸因）。
3. **是否 commit 使用者 WIP**（41 個 WIP hunk：friend_click 重寫、模板切換、BATTLE 常數、MAIN `else` 分支改 `RunPool(target="random")` 等）：本審計與 O2 都不碰。
4. **`reboot_count>3` 出口移除**（D1-17）是否接受重開機次數無上限。

---

## 結案數字

- outcome：O1（audit）
- checked：**119** ＝ (A) 16 ＋ (B) 7 ＋ (C) 4 ＋ (D) 68 ＋ (E) 6 ＋ (F) 7 ＋ (G) 11
- enumeration：本檔 (A) 16 列表、(B) 6 指紋×6 檔表＋Detail 6 檔表、(C) 14 次重開機表＋E1–E4 四節、(D) 68 列 hunk 表（D1-01…24、D2-01…44）、(E) 6 列表＋E′ 18 階段、(F) 7 列表、(G) 11 status／21 子案例表。
- findings：F1–F10（見上表）；disposition 分布 fix 1、defer 2（F2、F3）、accept 7。
- status：O1 證據已備，待 QA 執行後審核。

## 暫存檔清除

審計用腳本與 log 快照（`A.js`／`B.js`／`E.js`／`E2.js`／`F.js`／`R.js`／`Dtab.js`、`logs/`、`detail/`、`D1.diff`／`D2.diff`、`qa2/g2.py` 等）全部位於 session scratchpad（`…\scratchpad\a\`、`…\scratchpad\qa2\`），**不在專案目錄內**；專案目錄內本次只新增 `plans/pokecard-morning-run-completion-regression/evidence/o1-audit.md`（本檔）。scratchpad 內容依指示保留，待之後一併清除；清除後 `ls` 將由 coordinator 於 O2(i) 附上。

## 補充（執行後審核 D3）

- R16（10-06 08:33 起）整個 run 的 `Status: battle` 為 0（`win_count` 開局即 5/5），因此 `handle_battle` 逾時出口與開戰重設在 10-06 早上**完全沒被執行**，不只是「未觸發」。
- 放大視窗現象早於 `got 1` 型態：`154942_BackTitle_timeo.png`（mtime 10-03 15:49:43，兩視窗都被放大成 Google Play 分頁）、`101353_BackTitle_timeo.png`（mtime 10-04 10:13:53，一個商店頁加一個 Google Play 頁），皆屬 `got -1`（QA 開檔確認）。
