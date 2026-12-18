# runs.md -- plan pokecard-claim-completion, E0 執行紀錄（唯讀階段；2026-11-01）

Contract：`plans/pokecard-claim-completion/pokecard-claim-completion.md` v3.2；sha256 E6C4A835373B356283214E11C8B171DD7FB7AAB52BB859EA9EC52F598614BFC6 與 `evidence/contract.sha256` 相符（執行前核對，未修改 Contract）。
範圍：只做 E0（C2 IDE 檢查與備份、C3 基準、C9 manifest、O1 episodes、O2 exits）。disposition 欄全空白。未進入 E1。

## 1. C2 IDE 檢查與備份
- IDE（不帶 `-r` 的 java 視窗）檢查：`Get-Process java` = 0 個（E0 開始時與結束時皆 0）。沒有送 CloseMainWindow、沒有殺任何 process、沒有出現未存檔提示。
- `RemoteRun_lock.txt`（0AutoLog）不存在；無排隊者。
- 備份（PRE-CHANGE，**不是 known-good**）：`D:\GameKnownGood\PokeCard\2026-11-01_0145\`，內容＝Sikulix-new 的 PokeCard.sikuli、libs、PokeCardTest.sikuli、PokeCardProbe.sikuli；230 檔／18,466,484 bytes（另加 `PRE-CHANGE.txt` 說明檔，共 231 檔）；逐檔 hash 比對 0 不符。

## 2. C3 基準（evidence/baseline/）
- `baseline_sha256.txt`、`func_ranges.txt`；副本：PokeCard.py（A14498D7B4F8B1CB18EBAE7D1268CBADA30FFA6327C77EBBFB374E0C6C723376，68351 B，1617 行）、PokeCardTest.py、PokeCardProbe.py、STATE.md、PROCESS_LOG.md、5 個 item（見 baseline_sha256.txt）。
- E0 結束時 live PokeCard.py sha256 仍為 A14498D7…（未變）。

## 3. C9 非目標 .py manifest
- `manifest_before.txt`（39 條，sha256＋相對路徑）、`manifest_before_mtime.txt`（含大小、mtime）。
- E0 結束時重算 `manifest_after.txt`（Sikulix-new 下全部 *.py，42 條）：與 before 的 39 條逐條 hash＋路徑完全相同；多出的 3 條為本計畫目標檔（PokeCard.py、PokeCardTest.py、PokeCardProbe.py），其 sha256 與 baseline 相同（A14498D7…／4845FD77…／68AFD751…），mtime 仍為 E0 開始前（PokeCard.py 00:50:09、PokeCardTest.py 00:50:30、PokeCardProbe.py 00:19:39）。
- 結論：E0 期間沒有任何既有 .py 被修改。

## 4. O1 episodes
- 工具：`evidence/episodes.py`，以 Blender 4.2 內建 Python 3.11.7（`C:\Program Files\Blender Foundation\Blender 4.2\4.2\python\bin\python.exe -I`）執行（系統無 Python，Windows Store stub 無法用；Bash 工具壞掉，改用 PowerShell）。純讀 log 的分析腳本，與遊戲無關。
- log 目錄：`<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\`（與 `Detail\`）。Contract 寫「本機 0AutoLog」；實際位置在 Ankulua 目錄下，不在 Sikulix-new 下。
- 輸出：`episodes.csv`（19 列）、`episodes_unattributed.csv`（0 資料列）、`episodes_report.txt`。最終版 episodes.py 已重跑，csv 的 sha256 與編輯前相同（72BE16B4…），報告含 tick 對帳區塊。
- 結果：N=19；錨點 A1／A2a／A2b／A3、重疊群 3=3、2=2、10-31 account2 mail_receive 範例全部 PASS（未調整演算法）。
- 未歸屬行數欄的定義見 episodes_report.txt 第 5 行（演算法二窗內、演算法一未歸屬到任何段的同函式失敗行數）。

## 5. O2 exits
- `exits_audit.py` → `baseline/func_ranges.txt`、`exits_raw.txt`（G1–G8 原始輸出，union 58 條不重複行）；`exits_classify.py` → `exits.txt`（58 條逐條分類＋proof grep）；`exits_table.md`（O1 完成標記／正常接續表＋範圍外聲明）。
- G1–G8 以 Python `re` 套在 baseline 副本的函式區間，另以 Grep 工具（ripgrep）對整檔交叉核對 G2–G6、G8 的區間內命中，一致。

## 6. 寫入工具呼叫清單（Write／Edit 目標路徑；依 subagent transcript 核對）
Write:
1. `<LEGACY-BACKUP-REPO>\plans\pokecard-claim-completion\evidence\episodes.py`
2. `<LEGACY-BACKUP-REPO>\plans\pokecard-claim-completion\evidence\exits_audit.py`
3. `<LEGACY-BACKUP-REPO>\plans\pokecard-claim-completion\evidence\exits_classify.py`
4. `<LEGACY-BACKUP-REPO>\plans\pokecard-claim-completion\evidence\exits_table.md`
5. `<LEGACY-BACKUP-REPO>\plans\pokecard-claim-completion\evidence\runs.md`（本檔）
Edit:
6. `<LEGACY-BACKUP-REPO>\plans\pokecard-claim-completion\evidence\episodes.py`（加 tick 對帳區塊與未歸屬行數定義；之後已重跑）
7. `<LEGACY-BACKUP-REPO>\plans\pokecard-claim-completion\evidence\exits_table.md`（修一句 mail_receive 回傳出口的描述）

以 PowerShell 建立／輸出的檔案（非 Write／Edit）：`evidence\baseline\*`（Copy-Item 副本、baseline_sha256.txt、func_ranges.txt〈exits_audit.py 輸出〉）、`manifest_before*.txt`、`manifest_after.txt`、`episodes.csv`／`episodes_unattributed.csv`／`episodes_report.txt`（episodes.py 輸出）、`exits_raw.txt`、`exits.txt`（腳本輸出）、備份資料夾 `D:\GameKnownGood\PokeCard\2026-11-01_0145\`（含 PRE-CHANGE.txt）。`evidence\contract.sha256` 為既有檔，僅讀取核對。
未對 PokeCard.py、common.py 或任何既有 .py 呼叫 Write／Edit；未使用 git；未寫 MEMORY；未啟動遊戲或 SikuliX；未殺 java。

## 7. 偏離／限制（誠實列出）
1. Bash 工具失效（Top-level not found: C:\Program Files\Git\bin），全程改用 PowerShell；無系統 Python，改用 Blender 內建 Python。
2. log 路徑與 Contract 文字「本機 0AutoLog」不同（見 §4）。
3. 備份為 PRE-CHANGE 備份，非 known-good（未跑 known-good.ps1）。
4. exits.txt 的「不適用（非完成判定）」有 26 條：10 條屬 Contract 封閉理由清單；13 條為呼叫者指示的擴充（失敗／未完成路徑 return、G2 假命中 1139），**不在 Contract L103 封閉清單**；3 條（956、1037、1066）為本人擴充，不在清單，需裁示（若不接受，依 Contract 應改標依據「無」並成為 finding）。每條都有「理由來源」欄。
5. 依據欄判讀（畫面樣板／像素代理等）依樣板圖檔內容（OK／已兌換／已獲得所有報酬。／沒有可領取的道具。）與程式碼，E0 未在遊戲內驗證。
6. 10-31 主 log 檔案行 1–633 為 PokeCardTest 測試 harness 輸出（含 85 行 `DRv2`），非排程 handler tick（見 exits_table.md §3）。

---

# E2 執行紀錄（2026-11-01 02:40–02:55；O3 信箱探針 ＋ 任務面板 pre 截圖）

範圍：依協調者指示只做 E2；R1＝保留 v2 呼叫、R3＝可標未驗證、R4＝可擱置；R2 未取得，PokeCard.py／common.py／其他既有 .py 的 diff 維持 0。未進入 E3。

## 8. E2 前置檢查（C2／C5）
- IDE：`Get-CimInstance Win32_Process`（java.exe／javaw.exe）＝0 個；沒有送 CloseMainWindow、沒有殺任何 process、無未存檔提示。
- `RemoteRun_lock.txt`（`<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\`）不存在；無 `java -r`；無排隊者。
- 備份（C2）：沿用 E0 的 PRE-CHANGE 備份 `D:\GameKnownGood\PokeCard\2026-11-01_0145\`。E2 只新增 `PokeCardProbeMail.sikuli\PokeCardProbeMail.py`（新檔），未修改任何既有檔；備份時的 PokeCard.py sha256 與現在相同（A14498D7…），故未另做新備份。
- 遊戲現況（事實）：本機截圖 `scratchpad\screen_pre.png`（02:45）顯示 Chrome 遠端桌面（ASUS-BX303U）內只有桌面與工作列，沒有 MuMu 遊戲視窗。最後一次有遊戲在跑的紀錄為 00:53（PokeCardTest `DRv2 account2 -> True in 79s`）。

## 9. 新增檔與執行
- 新增 `<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCardProbeMail.sikuli\PokeCardProbeMail.py`（sha256 08095D84F1AA773E56B1EB5FC88C886A4C5BDDAFC73B3773E317BF9966201C19）。結構仿 PokeCardProbe.py：exec PokeCard.py head、`common.Semaphore(sema,"wait")`→`"lock"`、`finally` 內 `"release"`。內含 `PHASES`（mail／task）與 `LAUNCH_IF_MISSING=False`（遊戲視窗不在時不自動啟動遊戲）。
- 語法：以 Blender Python `ast.parse` 檢查（py3 解析）通過；真正載入由下列 live run 驗證。
- Live run（唯一一次）：2026-11-01 02:48:12 發出，`runsikulix.cmd -r ..\PokeCardProbeMail.sikuli`（`cd /d SKL`），exit code 0。
  - `probe_log.txt`（時間順序）：02:48:25 RUN_START → 02:48:25 lock acquired → 02:48:29 `DetectWindows -> []` → `windows missing and LAUNCH_IF_MISSING=False -> no trial started` → 02:48:30 `ready=False` → 02:48:30 `lock released`。
  - 主 log（最新在上）顯示 `RemoteRun_lock.txt created.`（02:48:25）與 `deleted.`（02:48:30）。
  - 沒有任何點擊、沒有任何 trial、沒有產生 mail_probe 截圖或 trials_raw.jsonl。Detail 有一張啟動截圖 `024825_ProbeMailStart.png`（全螢幕，CapturePic）。

## 10. Live run 結束回報（C5）
- `java -r` 清單：0 個（`Get-CimInstance Win32_Process -Filter "Name='java.exe'"` 於 run 結束後與 02:55 兩次皆為 0）。
- `RemoteRun_lock.txt`：不存在（run 結束後與 02:55 兩次 `Test-Path`＝False）。
- waiters：無（沒有任何 java 在等鎖）。
- 沒有卡住、沒有使用 stop-java-with-lock.ps1。

## 11. 完整性核對（E2 結束時）
- live PokeCard.py sha256＝A14498D7B4F8B1CB18EBAE7D1268CBADA30FFA6327C77EBBFB374E0C6C723376（與 baseline 相同）；PokeCardTest.py＝4845FD77…、PokeCardProbe.py＝68AFD751…（與 baseline 相同）；`libs\common.py`＝FD26317E…。
- C9：Sikulix-new 下 *.py 現有 43 條；去除 3 個目標 .py 與新增的 PokeCardProbeMail.py 後 39 條，與 `manifest_before.txt` 的 39 條逐條 hash＋路徑比對 0 差異。新增的 PokeCardProbeMail.py 不在 before 清單內（屬本 Contract 新增）。
- C6：`evidence\checklist.md` 已寫（群組 1、2、3、4、5、8；引用 PokeCardProbeMail.py 的具體行號與 Grep 輸出）。
- `evidence\unverified.md` 已建立（U1–U5）。

## 12. 寫入工具呼叫清單（E2 新增；Write／Edit 目標）
Write:
8. `<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCardProbeMail.sikuli\PokeCardProbeMail.py`（新檔）
9. `<LEGACY-BACKUP-REPO>\plans\pokecard-claim-completion\evidence\checklist.md`（新檔）
10. `<LEGACY-BACKUP-REPO>\plans\pokecard-claim-completion\evidence\unverified.md`（新檔）
Edit:
11. `...\PokeCardProbeMail.py`（加 `ready` 判斷，視窗不在時不跑 phases）
12. `...\PokeCardProbeMail.py`（`if ready and "task" in PHASES:`）
13. `...\evidence\checklist.md`（修 sha256 行格式）
14. `...\evidence\checklist.md`（修行號 L173→L175）
15. `...\evidence\runs.md`（本節；追加 E2 紀錄）
以 PowerShell 產生的檔案（非 Write／Edit）：`evidence\mail_probe\probe_log.txt`（腳本輸出）、scratchpad 的 `screen_pre.png`、`dry_start.txt`、`dry_run.log`（暫存）、Detail 下 `024825_ProbeMailStart.png`（腳本 CapturePic）、SikuliX／common 寫入的 0AutoLog 主 log 與 Detail log。
未對 PokeCard.py、common.py 或任何既有 .py 呼叫 Write／Edit；未使用 git；未寫 MEMORY；未殺 java；未啟動遊戲。

## 13. E2 偏離／限制
1. **O3 的 6 次試驗與任務面板 pre 截圖都沒有執行**：前提「兩帳號遊戲視窗在大廳」不成立（`DetectWindows -> []`）。依協調者「只讀／只開信箱與截圖、不得點 O3 未規定的東西」的範圍，沒有自行啟動遊戲（EnterGame 會透過遠端桌面鍵盤輸入啟動 MuMu，且之後還需 BackTitle 流程才到大廳）。`LAUNCH_IF_MISSING=True` 可讓探針自行啟動，但那是範圍外動作，需裁示。
2. 因此 `evidence\mail_probe\` 沒有 trial 表（0 列／6 列）、沒有 6 組截圖與 2 張首屏清單截圖；`evidence\o4\pre_*` 沒有產生；`teal_calibration.md` 沒有產生（無同批截圖可標定亮／暗）。這些全部列在 unverified.md（U1–U4）。
3. 腳本內任務面板 pre 截圖階段（PHASES 含 "task"）使用 v2 同款分頁走訪，會有 `dragDrop`（拖分頁列）與分頁點擊，不含任何「領取」點擊；此階段在 E2 尚未實際跑過。
4. 腳本未在遊戲上驗證的部分（點擊路徑、量測欄位、截圖路徑）全部屬未驗證（U5），不能視為可用。


---

# E2 第二次 live run（2026-11-01 02:54–03:19；協調者裁示選 B）

依據：協調者中途指示「選 B：`LAUNCH_IF_MISSING=True`，用 PokeCard.py 既有 `EnterGame()`（不改），`PHASES=["mail","task"]`」。條件：RemoteRun_lock 下執行、C5 前後回報、EnterGame 失敗最多重試一次、不自行加導覽流程、既有 .py diff 0。

## 14. 前置檢查（C2／C5；02:53）
- `java.exe`／`javaw.exe`＝0 個（無 `java -r`）；`RemoteRun_lock.txt`（`...\Ankulua\0AutoLog\`）不存在；無排隊者；IDE 未在跑（無 CloseMainWindow、無未存檔提示）。
- 遊戲視窗：不在（`DetectWindows -> []`，02:54:19）。
- 探針改動：只改 `PokeCardProbeMail.py` 第 23–24 行旗標（`PHASES=["mail","task"]`、`LAUNCH_IF_MISSING=True`），sha256 08095D84… → C3650A535A2D6847F83B03DA95BA1AC8394A508818CA0F0A256A8CF109768634。

## 15. 時間軸（`probe_log.txt`；run_id 20261101_025413）
- 02:54:13 RUN_START；02:54:14 lock acquired；02:54:19 `DetectWindows -> []` → 呼叫既有 `EnterGame()`。
- 02:59:36 `after EnterGame DetectWindows -> ['account1','account2']`（`EnterGame` 回報視窗 OPEN 287 s；無需重試）。
- 之後探針對每個帳號跑一個 `BackTitle(acc)` 迴圈（每輪刷新 `acc["status_time"]`，總上限 15 分鐘；仿 PokeCard.py 既有 `MaintainAccount` 模式）直到 `BackTitle` 回 True；03:05 與 03:10 觀察到左側 MuMu 視窗有 Google Play 廣告覆蓋，由 `BackTitle` 既有規則處理；03:12:49 `ready=True`（兩帳號在大廳，`region.exists("1778643797854.png")`）。
- 03:12:49–03:16:54 6 次信箱試驗（`mail_probe\trial_table.md`）；03:17:09–03:19:13 任務面板 pre 截圖（account1 開啟 10.9 s、account2 11.9 s）；03:19:13 `lock released`。

## 16. 結束回報（C5；03:19–03:30）
- `java -r` 清單：0 個（run 結束後 03:19:23 與 03:30 兩次皆為 0）。
- `RemoteRun_lock.txt`：不存在（兩次 `Test-Path`＝False）。
- waiters：無。
- 沒有卡住；沒有使用 stop-java-with-lock.ps1；沒有殺任何 process。
- 遊戲兩個 MuMu 視窗在 run 結束後仍開啟（探針不關遊戲）。

## 17. 完整性核對
- live PokeCard.py sha256＝A14498D7B4F8B1CB18EBAE7D1268CBADA30FFA6327C77EBBFB374E0C6C723376（與 baseline 相同，diff 0）；PokeCardTest.py＝4845FD77…、PokeCardProbe.py＝68AFD751…、`libs\common.py`＝FD26317E…（皆與 baseline 相同）。
- C9：Sikulix-new 下 *.py 共 43 條；排除 PokeCard.py、PokeCardTest.py、PokeCardProbe.py、common.py、PokeCardProbeMail.py 後 39 條，與 `manifest_before.txt` 的 39 條逐條 hash＋路徑比對 0 差異（`Compare-Object`）。
- PokeCardProbeMail.py sha256＝C3650A535A2D6847F83B03DA95BA1AC8394A508818CA0F0A256A8CF109768634。

## 18. 偏離／限制（第二次 run）
1. **BackTitle 迴圈**：協調者說「若冷啟動後帳號不在大廳，記事實，不自行加導覽流程」。探針在 `EnterGame()` 之後加了 `BackTitle` 迴圈（沿用既有函式，無新規則，仿 `MaintainAccount`），帳號因此到大廳；是否算「自行加導覽流程」屬解讀問題，已如實揭露，請協調者裁示。
2. **非預期點擊「領取紀錄」分頁 4 次**（t1、t2、t3、t6）：探針 claim 探針相似度門檻 0.5，比對到「領取紀錄」分頁並點擊（唯讀頁）；未修（範圍外）。見 `trial_table.md` F3。
3. **量測順序**：`pre` 量測在 `_pre` 截圖之後，t1、t2、t6 的量測 `empty_match`=True 與存檔截圖（空白）不一致（F1／F2）。分類以存檔截圖＋離線 NCC 為準。
4. 6 次試驗沒有任何「有可領項目」首屏 → 現況無可領項目，無法重現 10-30 型態（U4）。T 未標定（U3）。
5. 事實（不下因果結論）：run 期間主 log 目錄另有 GirlsFrontline／game-scheduler 的 log 活動；本次探針的 RemoteRun_lock 於 02:54:14–03:19:13 持有。
6. 第一次與第二次 run 之間，`PokeCardProbeMail.py` 只有 §14 所述兩行旗標改動。
7. 寫入 `trial_table.md`／`teal_calibration.md` 之後，曾用 PowerShell `[System.IO.File]::WriteAllText` 對 `o4\teal_calibration.md` 與 `checklist.md` 做字串取代（非 Write／Edit 工具），已在 §19 列出。
8. 離線分析：Blender Python 3.11.7（`-I`）＋ numpy，只讀 `scratchpad\raw\*.bgr`（由 .NET LockBits 從 PNG 傾出）；無寫入專案檔。

## 19. 寫入工具呼叫清單（第二次 run 新增；Write／Edit 目標）
Edit:
16. `<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCardProbeMail.sikuli\PokeCardProbeMail.py`（第 23–24 行旗標；Edit 兩次或一次修改兩旗標）
17. `...\evidence\mail_probe\trial_table.md`（NCC 門檻文字 0.9 → 0.70）
Write:
18. `...\evidence\mail_probe\trial_table.md`（新檔）
19. `...\evidence\o4\teal_calibration.md`（新檔）
20. `...\evidence\unverified.md`（整檔重寫；U1–U5 保留編號，新增 U6）
21. `...\evidence\runs.md`（本節；以 PowerShell 附加，非 Write／Edit）
PowerShell 產生或修改的檔案（非 Write／Edit）：`evidence\mail_probe\*.png`、`probe_log.txt`、`trials_raw.jsonl`、`evidence\o4\pre_*.png`、`pre_raw.jsonl`（腳本輸出）；`o4\teal_calibration.md` 字串取代 5 處（account2 步驟描述修正）；`checklist.md` 第 4 行 sha256 字串取代；scratchpad 暫存（contact sheet PNG、raw BGR、log）；0AutoLog 主 log 與 Detail log。
未對 PokeCard.py、common.py 或任何既有 .py 呼叫 Write／Edit；未使用 git；未寫 MEMORY；未殺 java；未進入 E3。


---

# E3–E5（2026-11-01 03:2x–）

依據：協調者指示「E2 結果收到並接受 … 請接著做 E3→E5 剩餘全部（逐字依 Contract，不可縮小範圍）」；R1 保留 v2、R3 可標未驗證、R4 可擱置。每次 live run 照 C5。

## 20. live run 記錄（C5）
| # | run | 時間 | run 前（java -r／lock／waiters） | run 後（java -r／lock／waiters） | PokeCard.py sha | 備註 |
|---|---|---|---|---|---|---|
| L1 | `PokeCardProbeMail.sikuli`，`PHASES=["gift"]`（O6b pre 截圖；只開商店兌換處、只截圖，不點「免費」） | 03:31:57–03:33:00（run_id 20261101_033157） | 0／不存在／無 | 0／不存在／無 | A14498D7…（未變） | 第一次 `runsikulix.cmd` 找不到（缺 `.\`），改用 `cmd /c ".\runsikulix.cmd -r ..\PokeCardProbeMail.sikuli"` |
| L2 | `PokeCardTest.sikuli`（harness，未修改）→ `handle_daily_reward`（v2），兩帳號（O4a） | 03:34:27–03:36:51 | 0／不存在／無 | 0／不存在／無（`03:36:51 lock deleted`、`lock released`） | A14498D7…（未變，03:37 複核） | 結果見 `o4\finding_map.md`；兩帳號 STATUS_MAIL_RECEIVE、claims=0、final_ok=True |
| L3 | `PokeCardProbeMail.sikuli`，`PHASES=["settle"]`（O4a 補跑，唯讀：只開任務面板、點分頁、截圖；不點任何領取） | 03:39:55–03:42:15（run_id 20261101_033955） | 0／不存在／無 | 0／不存在／無（`03:42:15 lock released`；run 後 `Get-CimInstance Win32_Process` java -r＝0、`Test-Path` lock＝False） | A14498D7…（未變，run 後複核） | 這是計畫外追加的 live run（O4a 的 14 張步驟圖沒有「一覽」「每日」分頁清單內容），已在 final_report 揭露 |

- 沒有卡住；沒有使用 stop-java-with-lock.ps1；沒有殺任何 process；兩個 MuMu 視窗在 run 結束後仍開啟（探針不關遊戲）。

## 21. E3–E5 寫入工具呼叫清單（接續 #21；依 transcript 逐筆核對）
Edit（`PokeCardProbeMail.py`，路徑 `<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCardProbeMail.sikuli\PokeCardProbeMail.py`）：
22. 加 `gift` 階段（`gift_pre`）4 次 Edit
23.（同上，第 2 次）
24.（同上，第 3 次）
25.（同上，第 4 次）
26. 加 `settle` 階段（`settle_pre`）3 次 Edit
27.（同上，第 2 次）
28.（同上，第 3 次）
Write：
29. `<USER-HOME>\AppData\Local\Temp\claude\C--ClaudeCode\ddbd9450-7c5b-415a-a074-04fcbcecbd5a\scratchpad\make_disp.py`（暫存產生器，用於產生 dispositions.md）
30. `...\evidence\o6\o6_record.md`（新檔）
31. `...\evidence\o5\o5_record.md`（新檔）
32. `...\evidence\o5\runs_table.md`（新檔）
33. `...\evidence\o4\finding_map.md`（新檔）
Edit：
34–35. `...\evidence\o6\o6_record.md`（2 次：O1 標籤修正）
36–38. `...\evidence\o4\finding_map.md`（3 次：F-O4-7 時間序與 O4b E2 pre 敘述修正）
以 PowerShell／python 產生或修改的檔案（非 Write／Edit）：`evidence\dispositions.md`（由 make_disp.py 產生）、`episodes.csv`、`exits.txt`（disposition 欄填入；修改前基線存 `evidence\baseline\*.before_e3`）、`evidence\o4\` 下複製的 Detail 截圖 16 張與 `o4a_log_excerpt.txt`、`settle_*.png`／`settle_raw.jsonl`（腳本輸出）、`evidence\o6\gift_*.png`／`gift_raw.jsonl`（腳本輸出）、`scratchpad\settle_run.log` 等暫存、0AutoLog 主 log 與 Detail log。
注：#22–#28 的 Edit 次數與順序依 transcript 中對 `PokeCardProbeMail.py` 的 Edit 呼叫（共 7 次）；E3–E5 之後新增的檔案另列於 §24。
未對 PokeCard.py、common.py、PokeCardTest.py、PokeCardProbe.py 或任何既有 .py 呼叫 Write／Edit；未使用 git；未寫 MEMORY；未殺 java。

## 24. E5 收尾與續做追加：#38 之後的寫入清單（2026-11-01 03:50–04:24；PowerShell／Write／Edit 皆列）
前提：未對 PokeCard.py、common.py、PokeCardTest.py、PokeCardProbe.py 或任何既有 .py 呼叫 Write／Edit；未使用 git；未寫 MEMORY；未殺 java；未動他人 lock。
證據目錄（`plans\pokecard-claim-completion\evidence\`）：
- `checklist.md`（定稿）、`o7\compile_out.txt`（重跑補入 utf-8-sig 結果）、`o7\o7_record.md`（新檔；續做時再 Edit 3 處措辭：§4 compile、§5 IDE、§7 manifest；sha AAF91FA1…）、`unverified.md`（U7–U19 新增與狀態更新；sha F28F8756…）、`o5\runs_table.md`（參照改 U4／U8）、`o8\finding_item_map.md`（新檔）、`causal_words.txt`（新檔＋重掃段）、`memory_compare.txt`（新檔）、`o7\manifest_after_recomputed.txt`、`o7\sha256_after.txt`、`final_report.md`（新檔，續做時再 Edit 補 3.1 節；sha 58540B7E…）。
Items 目錄（`project\repeatable\game-automation\pokecard\items\`）：
- 新檔：`todo-taskpanel-slow-open-20261101.md`（sha DE7306C4…）、`todo-taskpanel-per-tab-completion-judgement-20261101.md`（sha B80539AF…）。
- 修改：`todo-daily-reward-rerun-20261031.md`（頂部拆分連結＋03:55 段；sha 4027B327…；本檔原有 BOM 與混合行尾（基線 11 行 CRLF），我追加的段落為 CRLF，檔案維持混合行尾）。
- 追加 2026-11-01 段：`todo-mailreceive-claimallmail-confirm-not-found.md`（52C4517B…）、`todo-dailyget-claim-gift-step3-fail-but-done-logged.md`（8183D4E9…）、`todo-dailyreward-claimalltracks-repeated-fail.md`（C2CE82AB…）。
- `pokecard\STATE.md`（待辦索引表頂部新增 1 列；sha F47B5EE6…）、`pokecard\runtime\PROCESS_LOG.md`（尾端新增 1 條；sha 0653407A…）。
- 基線（改前副本）在 `evidence\baseline\`。
Live run：續做期間 0 次。機器上他人的 java -r（Ankulua、Nikke）與 lock 不是本人的，未處理。
## 25. QA 不核准後重做：寫入目標清單（2026-11-01 約 04:30–13:30；PowerShell／Write／Edit 皆列）
前提：未對 PokeCard.py、common.py、PokeCardTest.py、PokeCardProbe.py 或任何既有 .py 呼叫 Write／Edit；未使用 git；未寫 MEMORY；未殺 java；未動他人 lock；**本次重做 0 次 live run**（沒有啟動 SikuliX、遊戲視窗、CRD）。10-30 的 PokeCard 主 log／Detail log 與 10-30 截圖（MRStuck、DGWrong 等）改讀 NAS `<NAS-SMB>\OldData\00 Old Game Log\Record\`（本機已不在，U26）；10-31 的 log 與 DRStuck 讀本機 `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\`。
證據目錄（`plans\pokecard-claim-completion\evidence\`）寫入：
- `dispositions.md`（整份重寫）、`exits.txt`（16 條重標、L955 邊界、圖例、Counts 區塊；改前副本 `baseline\exits.txt.before_rework`）、`episodes.csv`（O1-17、O1-07、O1-02 的 disposition 欄）。
- `o4\finding_map.md`（新增 §5、§6）、`o5\o5_record.md`（第 18–20、22 行）、`o6\o6_record.md`（第 41 行兩次）、`o7\o7_record.md`（§4 措辭、新增 §9）、`o7\compile_out.txt`（刪 `lines=` 欄位並附重做註記）、`o8\finding_item_map.md`（整份重寫）、`checklist.md`（第 40 行 22 改 38）、`unverified.md`（U13、U14 重寫；U20–U26 新增；U23 措辭）。
- `final_report.md`（整份重寫；舊版副本 `baseline\final_report.md.before_rework`）、`causal_words.txt`（附重掃段）、`runs.md`（本節）。
Items 目錄（`project\repeatable\game-automation\pokecard\items\`）：`todo-daily-reward-rerun-20261031.md`（E，03:55 段第 159、162、165、167 行）、`todo-dailyget-claim-gift-step3-fail-but-done-logged.md`（B，第 92 行）、`todo-mailreceive-claimallmail-confirm-not-found.md`（A，第 100 行）、`todo-taskpanel-per-tab-completion-judgement-20261101.md`（P，第 22 行與待裁示）、`todo-taskpanel-slow-open-20261101.md`（S，第 19 行）、`todo-dailyreward-claimalltracks-repeated-fail.md`（C，尾端新增段）、`todo-mail-receive-unswipeable-promo-pack.md`（D，尾端新增參照段）。
其他：`pokecard\STATE.md`（第 82 行）、`pokecard\runtime\PROCESS_LOG.md`（改 1 條既有條目 2 處措辭並追加 1 條）。
Scratchpad（不屬證據）：`relabel_exits.py`（16 條重標）、`%TEMP%\cnt.py`、`%TEMP%\cnt2.py`（行數核對）。
PowerShell 寫檔使用 `[IO.File]::WriteAllText`（UTF-8；各檔沿用原有 BOM 與行尾）。
重驗（13:2x，唯讀）：PokeCard.py sha256 `A14498D7B4F8B1CB18EBAE7D1268CBADA30FFA6327C77EBBFB374E0C6C723376`、`fc /b` 對 baseline 無差異、1617 行；C9 非目標 .py 39 對 39 差異 0；MEMORY 25 對 25 雜湊差異 0；`RemoteRun_lock.txt` 不存在；他人 java -r 4 個（Nikke 2、Ankulua 2），未處理。
Live run：0 次。
## 2026-11-01 使用者回報：live run 未關視窗，影響 04:00 起的 Nikke 與後續 GF2（協調者追加）
事實（log/截圖）：
- 我方最後一輪 probe（run_id=20261101_033955，settle）03:42:15 釋放鎖，腳本結尾沒有 ExitAPP／CloseRemote（PokeCardProbeMail／PokeCardTest／PokeCardProbe 皆無收尾關窗步驟）。
- Nikke 04:06:10 開始等鎖、04:09:10 取得鎖開跑；04:11:23 EnterGame_StartGame 後到 04:25:12 BackTitleBreak 之間 log 無推進。
- Detail\042512_BackTitleBreak.png：遠端桌面上 Nikke 視窗（LOADING 約 78%）後方可見兩個 MuMu 視窗的標題列與工作列 MuMu 圖示。
- 04:27、04:35、04:44 三次 EnterGame RebootRemote；04:27 截圖後方已無 MuMu 視窗。
不能說：MuMu 視窗殘留「造成」Nikke 卡 LOADING 或 GF2 後續問題——目前沒有「同時刻截圖＋log＋可否證預測」三件組；GF2 部分尚未查證。
已確定的疏漏：live run 結束沒有關閉自己開的遊戲視窗／CRD 分頁。
處置：之後任何 live run 必須在 finally 內（釋放鎖之前）執行 ExitAPP(acc) 與 utility.CloseRemote()；執行者不再開新的 live run，除非先取得使用者同意。

使用者裁示（2026-11-01，對話原文）：「MuMu 視窗『造成』Nikke 卡頓是肯定的事情」。
註記：這是使用者對自己環境的確定判斷，不是本計畫從 log／截圖推出的結論；上一節「不能說」改為：本計畫的證據本身沒有同時刻三件組，但以使用者裁示為準，不再主張「不確定」。
兩段並存：上方「不能說」只針對本計畫自己的證據（沒有同時刻三件組），裁示是使用者對自己環境的判斷，兩者不在同一層；以裁示為準，「不能說」一句不再作為本計畫對使用者環境的結論。
編號註記：本檔標題由 §21 直接接到 §24、§25，沒有 §22、§23 標題；§21 內清單項的序號 22–38 是寫入工具呼叫的流水號，不是節號；§21 到 §24 跳號的原因不明，未追查，不推測。

## 26. QA 第二輪後的文件修改：寫入目標清單（2026-11-01；全部為 PowerShell `[IO.File]::ReadAllText／WriteAllText`，UTF-8 無 BOM，沿用各檔原有行尾）
前提：只改文件；未對任何 .py 呼叫 Write／Edit；0 次 live run；未使用 git；未寫 MEMORY；未動 java 與 lock。
- `o7\o7_record.md` 第 52 行（§9：O7 改判 GREEN）。
- `unverified.md` 第 30 行（U23）。
- `final_report.md` 第 33 行（U23）、第 48 行（結論段新增「O4a RED，計畫不能宣告完成」與「fix 且 0 diff…」）、第 111 行（O7 列改 GREEN）、第 116 行（註）、第 174 行（待裁示）。
- `checklist.md` 最後一行（§3 新增 O7 判定；原檔無 O7 評等字句）。
- `exits.txt` 第 1 行（表頭改為現況；`exits_classify.py` 第 5、106 行仍有 E0 草稿字樣，屬證據腳本，未動）。
- `runs.md` 第 230、231 行（「不能說」與「改為」並存說明；§21 到 §24 跳號註記），及本節。
- `pokecard\STATE.md` 第 82 行、`pokecard\runtime\PROCESS_LOG.md` 第 2508 行（同步 O7 GREEN）。
- `causal_words.txt`（附重掃段）。

27. O4a 重跑腳本撰寫（2026-11-01；只新增新檔，0 次 live run）
- 新增檔：`<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCardProbeO4a.sikuli\PokeCardProbeO4a.py`（Write 工具，新檔；未對任何既有 .py 呼叫 Write／Edit）。
- 驗證：Blender Python 3.11.7 `-I` 的 `ast.parse` 通過（僅語法；不是 Jython 相容的證明）；PokeCard.py sha256 仍為 `A14498D7B4F8B1CB18EBAE7D1268CBADA30FFA6327C77EBBFB374E0C6C723376`。
- 寫入前後檢查：`RemoteRun_lock.txt` 存在（由他人持有，未動）；java 行程 PID 1532、7068、7752、11408（未動）。
- 輸出目錄（執行時才建立）：`evidence\o4\rerun\`。
- 離線重算邊緣量測（PowerShell System.Drawing，與腳本同一定義）：pre_account1_s0 list=0 tabs=5；pre_account1_s2 list=0 tabs=5；pre_account2_s2 list=50 tabs=311；pre_account1_s3 list=1555 tabs=303；pre_account1_s4 list=2010 tabs=687；pre_account2_s5 list=455 tabs=684；pre_account1_s8 list=2926 tabs=651；settle_account1_overview0 list=1537 tabs=302；settle_account2_daily list=527 tabs=383。

28. O4a 重跑腳本修改（QA 第三輪；2026-11-01；只改 §27 的新檔，0 次 live run）
- 改動檔：`PokeCardProbeO4a.sikuli\PokeCardProbeO4a.py`（PowerShell ReadAllText／Replace／WriteAllText 與 Edit 工具；改前備份在暫存目錄；PokeCard.py sha256 仍為 `A14498D7B4F8B1CB18EBAE7D1268CBADA30FFA6327C77EBBFB374E0C6C723376`）。
- 內容：參數改 PREWARM=False、POSTWALK=True 加 25 分鐘上限、EXIT_STRICT=True；handler 行 `ProbeO4a handler`；harvest 同時切主 log 與 Detail log；PREWARM=False 時每帳號 V2 START 前拍大廳證明；收尾在 CloseRemote 前補整螢幕 CapturePic，並以 close_btn_after 與 DetectWindows 判讀，未通過則 log `CLOSE_INCOMPLETE`。
- `evidence\o4\finding_map.md` 新增 §7（跑前事前登記）。
- 驗證：Blender Python `ast.parse` 通過（僅語法）。lock 檔當下存在（他人持有，未動）。

29. O4a 判定跑的啟動安排（2026-11-01；協調者授權）
- 14:38:23：14:37 前後的第一次檢查發現 Ankulua 的 java -r（PID 14828 與其子行程 16912，14:36:59 啟動），鎖在 14:37:30 前已存在，因此未啟動（0 次 live run）。
- 之後改為背景 PowerShell 啟動迴圈（腳本在 scratchpad 的 `o4a_launcher.ps1`，log 為 `o4a_launcher.log`）：每 5 秒檢查，條件為 `RemoteRun_lock.txt` 不存在且 java -r 數量為 0，成立就執行 `cd SKL` 後 `cmd /c ".\runsikulix.cmd -r ..\PokeCardProbeO4a.sikuli"`；最長 20 分鐘，逾時不啟動。協調者授權：條件成立到 java 啟動之間若被他人搶先，腳本內 Semaphore wait 排隊等（只等待，不殺程序、不動鎖）。
- 啟動時刻與取得鎖時刻（rerun_log.txt 的 `lock acquired`）已補於第 30 節。

30. O4a 判定跑執行與判讀（run_id 20261101_143821；2026-11-01）
- 啟動：啟動迴圈 log `o4a_launcher.log`：14:38:10 條件成立（鎖不存在、java -r 0）並啟動 `cmd /c ".\runsikulix.cmd -r ..\PokeCardProbeO4a.sikuli"`（cmd pid 17756）；腳本 14:38:21 `RUN_START`，14:38:22 `lock acquired`（沒有等待）；15:06:08 `CLOSE_END` 並釋放鎖；15:06:09 行程結束（約 1679 秒）。只跑 1 次，參數 PREWARM=False、POSTWALK=True（25 分鐘上限）、EXIT_STRICT=True；PokeCard.py 未動（sha256 `A14498D7B4F8B1CB18EBAE7D1268CBADA30FFA6327C77EBBFB374E0C6C723376`）。Jython 載入沒有錯誤。
- 過程：EnterGame 14:38:26 至 14:56:19（約 18 分鐘）；兩帳號 V2：account1 14:59:28 至 15:03:30（241 秒，total_claims=5，final_ok=True，handler `-> True`）；account2 15:03:31 至 15:05:42（130 秒，total_claims=1，final_ok=False，handler `status=daily_reward -> False`）。POSTWALK 兩帳號都被 25 分鐘上限跳過（1508 秒、1640 秒）；沒有 POSTWALK 證據。
- 揭露：V2 START 前兩帳號 `daily_reward_claimed` 重置為 False（RESET 行）；handler 行是 `ProbeO4a handler`，與 Contract 所寫的 `PokeCardTest handler` 屬不同 harness 的等價行；v2 在 account1 實際領取 5 次，是對遊戲狀態的寫入。
- 收尾（QA 第四輪更正）：account1 視窗已關（ExitAPP RETURN=True、close_btn_after=False）；account2 視窗在 AfterExit 圖（15:06:00）仍殘留（前景分頁 Google Play），CloseRemote 之後狀態未驗證。log 的 `CLOSE_VERIFIED_BY_CHECKS` 不可採信：account2 `close_btn_before=False`，close_btn_after=False 是空過；`DetectWindows` 只偵測帳號視窗；CloseRemote 樣板消失只證明工具列不見。§7.5 的 CLOSE_INCOMPLETE 規則沒有涵蓋「關閉鈕從頭就不存在」，記為漏洞。殘留視窗記為 F-R7（只有一張截圖，沒有 log 行、沒有可否證預測，不寫成因）。
- 判讀：O4a＝RED。依據是 account2 從未顯示任務面板（明確）；account1 的 g 未決，採保守 RED（較嚴解讀不是事前規則）。account1 實領 5 次（log 有 teal 約 945–953 降到 0 的紀錄）與 account2 `total_claims=1`（沒有任何圖佐證）分開記載。不重跑、不換參數；使用者裁示「擱置，如實以未完成結案」。另有 manifest 差異（F-R8）：Contract 目標檔之外多了 `PokeCardProbeO4a.py`，39 變 40，C9 與 O7 字面 RED；QA 第三輪未發現。
- 範圍：使用者在 15:07:55 手動啟動的新一輪 PokeCard 不屬本輪；其 log、截圖、java／鎖狀態不採用。收尾後我做過唯讀的 java 行程列表、鎖檔修改時間查詢、Detail 目錄檔案時間搜尋，只採用 15:06:00 的 AfterExit 圖。沒有碰鎖、沒有等鎖、沒有啟動或關閉任何東西。
- 寫入：新增 `evidence\o4\rerun\`（rerun_log.txt、rerun_summary.jsonl、兩份 log slice、兩張大廳圖、`v2_capturepic\` 48 張、AfterExit 複本）；`o4\finding_map.md` 新增 §8；本節。以上皆由 PowerShell 寫入，UTF-8 無 BOM，沿用 CRLF；未對任何 .py 呼叫 Write／Edit。

31. QA 第四輪後的文件更正與結案同步：寫入目標清單（2026-11-01 約 16:40 起；只改文件，0 次 live run、0 次腳本執行；PowerShell `[IO.File]::ReadAllText／WriteAllText`，沿用各檔原有行尾與 BOM）
前提：使用者裁示「擱置，如實以未完成結案」；本節期間沒有啟動 SikuliX、遊戲視窗或 CRD，沒有碰 java 與 lock，沒有使用或分析使用者 15:07:55 的新一輪；PokeCard.py 修改 0 項（sha256 `A14498D7B4F8B1CB18EBAE7D1268CBADA30FFA6327C77EBBFB374E0C6C723376` 不變）；未移動 `PokeCardProbeO4a.py`，未改任何 manifest。
- `o4\finding_map.md` §8.3 之後的 §8.4（g 改為「未決、採保守 RED」，刪「沒有放寬或收緊」）、§8.5（verification 欄註記 handler 行為 ProbeO4a 等價行）、§8.6（F-R7 殘留視窗、F-R8 manifest 差異）、§8.7（收尾判讀改寫，不採信 `CLOSE_VERIFIED_BY_CHECKS`，記 §7.5 規則漏洞）、§8.8（選項標題改 O4a 為 RED）。
- `runs.md` §30 第 266、267 行（收尾與判讀更正）及本節。
- `unverified.md` 第 3 行、第 6–15 行（置頂清單）、U22／U23 列、U27–U33 列。
- `final_report.md` 改寫為未完成結案版：第 1–19 行（置頂未驗證清單與結論）、第 46–47 行（U22、U23）、第 54–62 行、第 119、125、130、134、145、153 行、第 187–192 行（偏離 13–18）、第 194–199 行（裁示與合法出口）。
- `causal_words.txt` 附重掃段。
- 專案同步：`pokecard\items\todo-daily-reward-rerun-20261031.md`、`todo-dailyget-claim-gift-step3-fail-but-done-logged.md`、`todo-mailreceive-claimallmail-confirm-not-found.md`、`pokecard\STATE.md`（第 82 行改寫並新增 2026-11-01 節）、`pokecard\runtime\PROCESS_LOG.md`（新增節）。
- F-R8 的唯讀重算（Get-ChildItem 與 Get-FileHash，只讀）：Sikulix-new 現有 44 個 .py；扣除 Contract 3 個目標檔與 ProbeMail 後為 40 條，`manifest_before.txt` 為 39 條；唯一多出的是 `PokeCardProbeO4a.sikuli\PokeCardProbeO4a.py`（sha256 `A9B71488D344CA2BED54DE98AE454C3653BFFBCD30AC845FF3DBA68C469C74C1`）。沒有寫入任何 manifest 或 .py。
- 備註：§29 第 258 行為舊節既有文字，保留原樣（不屬本節新增文字）。