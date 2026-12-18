# O1 稽核表（wiki 基準 sha256 `dcae6f35…27e6`，R_W 命中 39 行）

live 證據指向 `live_checks.txt`：L1＝ps1 grep（rc=1，無輸出）＋CHANGELOG v1.4.0；L2＝`Test-GameRunning`／`Invoke-Bat`／`Invoke-Tick`／`$menuPokeCard` 摘錄；L3＝RebootV4 執行中程序／工作排程器／開機啟動／Run 機碼／檔案（全部未發現 RebootV4 在執行；`.py`、`.bat` 仍存在）；L3s＝ps1 內 `RebootV4` 計數 0。

類型：(i) 現況式、(ii) 歷史、(iii) 指引式、(iv) 無關。規則編號＝Contract J1'。

| # | 行 | 原文片段 | 所在小節（日期依據） | 類型 | live 核對 | disposition（規則） | 理由 |
|---|---|---|---|---|---|---|---|
| 1 | 31 | 「…24hr 常駐在家用機桌機上運作」 | `## Overview`（無日期） | (i) | L1–L3 未蒐集「24hr 常駐」證據 | **defer**（6） | 現況式主張且無 live 證據可判真偽；不含 RebootV4 故不屬規則 1 |
| 2 | 39 | 「RebootV4.sikuli：已退役為純參考，24hr 監測職責已移交 game-scheduler.ps1」 | `### SikuliX 系統`（無日期） | (i) | L3：未見 RebootV4 執行，`.py`/`.bat` 仍在；與 wiki 方向一致，但 live 只證明「未見執行」 | **defer**（1） | RebootV4 退役敘述；依 2026-08-29 裁示以 wiki 為準，2026-10-14 使用者只接受 SKILL 不寫退役（D-1），未授權改 wiki 退役敘述 |
| 3 | 113 | 「dropbox-game-bridge 正確路徑 `R:\CloudData\…`（2026-08-21 更正，舊路徑 `D:\DropboxRealSync` 是…placeholder，從未實際同步）」 | `## 架構事實更正（2026-08-20）` | (ii) | 與 SKILL F7 實測一致（`D:\DropboxRealSync` Test-Path False；`R:\CloudData…` True，見 F7 plan evidence） | accept（4） | 帶日期的更正史，與 live 一致 |
| 4 | 115 | 「push-log.ps1 頻率歷程：2 分鐘 → 10 分鐘（2026-08-21 更改…）」 | 同上 | (ii) | 與 F7 L2 `PT10M` 一致 | accept（4） | 帶日期的歷程 |
| 5 | 200 | 「`if ($script:Paused) { return }` ← 暫停在這裡 skip 觸發」 | `## Scheduler 暫停行為說明`（無日期） | (iv) | L2 `Invoke-Tick`：`if ($script:Paused) { Write-SchedLog "Tick skipped (paused)"; return }`，一致 | accept（5） | `skip` 為程式碼註解脈絡，非排隊設計；live 一致 |
| 6 | 236 | 「RebootV4 重啟機制偶爾開出無 `-r` 參數的空白 IDE，造成打包衝突或點擊失準」 | `### 空白 SikuliX IDE 搶焦點`（無日期） | (i) | L3：未見 RebootV4 執行；成因無法由 live 反證 | **defer**（1） | RebootV4 重啟機制成因敘述，屬使用者裁示範圍 |
| 7 | 272 | 「遠端機器平常應該有一個 CMD 視窗常駐，但重啟後 CMD 視窗不會自動恢復…」 | `### RunCMD 依賴 CMD 視窗`（無日期） | (i) | 遠端機器狀態，本機無法驗證 | **defer**（6） | 現況式、無 live 證據 |
| 8 | 314 | 「…測試時 RebootV4 常駐監測正在跑、未暫停，semaphore 保護有效」 | `### SikuliX 截圖的隱性失敗（2026-07-25 驗證）` | (ii) | 不適用（當時事件） | accept（4） | 標題帶日期的驗證紀錄，陳述的是 2026-07-25 當時情況，不是「現在仍在跑」 |
| 9 | 320 | 標題「### D:\DropboxRealSync 是死路」 | 自身（無日期） | (iv) | 與 #3 同；`Test-Path` False | accept（5） | 標題命中的是路徑名，設計主張與 live 一致，不適用規則 3 |
| 10 | 322 | 「`D:\DropboxRealSync` 從未連接任何 Dropbox 客戶端…對它的 robocopy 已移除（2026-08-20）」 | `### D:\DropboxRealSync 是死路` | (ii) | 與 #3 一致 | accept（4） | 行內帶日期，與 live 一致 |
| 11 | 327 | 「用途：常駐式視覺驗證工具，用於確認 Nikke 腳本改動後行為正確」 | `## NikkeCheck.sikuli（驗證工具）` | (iv) | 無關（NikkeCheck 的描述） | accept（5） | 「常駐」指另一個工具，非 scheduler／RebootV4 |
| 12 | 440 | 「…2026-07-27 探測腳本執行期間跟 RebootV4 監控寫入同一 Detail 資料夾發生檔案鎖衝突…」 | `### live-remote-probe-file-lock-race` | (ii) | 不適用 | accept（4） | 行內帶日期的事件紀錄 |
| 13 | 445 | 標題「### Invoke-Tick queue fix（2026-08-26）」 | 自身（帶日期） | 標題；其設計主張（queue／PendingGame／Test-SemFree）已被 live 取代 | L1：ps1 grep 無輸出（rc=1）；CHANGELOG v1.4.0 Removed 列出全部；L2 `Invoke-Bat` 僅 `skip: already running` | **fix**（3） | 命中行本身是小節標題，且標題未標示已被取代 |
| 14 | 447 | 「症狀：PokeCard 長時間持 semaphore 時，Nikke/GF2/Bahamut 自動排程被靜默 skip…」 | `### Invoke-Tick queue fix（2026-08-26）` | (ii) | 不適用 | accept（4） | 該節症狀紀錄 |
| 15 | 449 | 「根因：`Invoke-Tick`…`if (Test-SemFree) { Invoke-Bat } else { skip }`…」 | 同上 | (ii) | 不適用 | accept（4） | 該節根因紀錄（舊版程式） |
| 16 | 452 | 「1. `Invoke-Tick`：Nikke/GF2/Bahamut 改為直接呼叫 `Invoke-Bat`…由 `Invoke-Bat` 內部處理 queue」 | 同上 | (ii) | L2：`Invoke-Tick` 仍直接呼叫 `Invoke-Bat`（一致）；但 `Invoke-Bat` 內已無 queue（L1） | accept（4） | 該節 2026-08-26 的修法紀錄；已被取代部分由 445／469 的標記涵蓋 |
| 17 | 453 | 「2. `Invoke-Bat`：若 PendingGame 已是其他遊戲 → log "deferred"…」 | 同上 | (ii) | L1：無 PendingGame／deferred | accept（4） | 該節修法紀錄 |
| 18 | 454 | 「3. `pendingTimer`：移除 10 分鐘 timeout…」 | 同上 | (ii) | L1：無 pendingTimer | accept（4） | 該節修法紀錄 |
| 19 | 455 | 「4. Ankulua 例外：維持 skip…」 | 同上 | (ii) | L2：Ankulua 為 `Invoke-Bat "Ankulua"`（無 `Test-SemFree`） | accept（4） | 該節修法紀錄；表列／清單不得行尾加註 |
| 20 | 461 | 表列「Nikke / GF2 / Bahamut … 排隊等待，no timeout…」 | 同上 | (ii) | L1／L2 同 #16 | accept（4） | 決策表列，位於帶日期小節，歸 (ii)；markdown 表格列不得加註 |
| 21 | 462 | 表列「Ankulua … skip…保留 `if (Test-SemFree)`…」 | 同上 | (ii) | L1：`Test-SemFree` 已移除（CHANGELOG Removed 末項） | accept（4） | 同上 |
| 22 | 463 | 表列「PokeCard … 排隊（tray click 觸發 pending 機制）」 | 同上 | (ii) | L2：`$menuPokeCard.add_Click({ Invoke-Bat "PokeCard" })` | accept（4） | 同上 |
| 23 | 465 | 「單一 pending slot 規則：…不重設 `PendingQueuedAt`…」 | 同上 | (ii) | L1：無 PendingQueuedAt | accept（4） | 該節規則紀錄 |
| 24 | 467 | 「理由：…原始設計是 skip，2026-08-26 改為 queue（no timeout）」 | 同上 | (ii) | 不適用 | accept（4） | 行內帶日期的決策理由 |
| 25 | 469 | 「修改 game-scheduler semaphore 行為前，先對照此表確認 queue/skip/timeout 是否符合設計意圖」 | 同上 | (iii) | L1／L2：此表描述的設計已被 v1.4.0 取代，照表修改會依據過期設計 | **fix**（2） | 指引式且對 live 過期 |
| 26 | 484 | 「同批的其他改動：`Update-TrayMenu` 新增 PendingGame 顯示（tray 顯示 `[Nikke 排隊]`）；SKILL.md 注釋更正…」 | 同上 | (ii) | L1：CHANGELOG Removed 含 `Update-TrayMenu` 的「排隊」顯示 | accept（4） | 該節同批改動紀錄 |
| 27 | 496 | 「`Semaphore("lock")` 的實作是直接 `open(file,'w').write("lock")`，不檢查鎖是否已存在…第三支腳本（game-scheduler 下一輪）可滑入」 | `### PokeCard.py 缺少 Semaphore("wait")（已修復 2026-08-25）` | (ii) | 不適用 | accept（4） | 標題帶日期的事故分析；「持有鎖」為 PokeCard／NIKKE 的情境 |
| 28 | 528 | 「修復（commit `ba7e914`）：6 個 bat（…/PokeCard/RebootV4）統一改為…」 | `### 2026-08-04：排程全未啟動（bat 雙重根因）` | (ii) | L3：`RebootV4.bat` 仍在（sha256 與 mtime 見 S1） | accept（4） | 帶日期的修復紀錄 |
| 29 | 533 | 「註：Nikke.bat/GF2.bat 另有 echo…；RebootV4.bat 用 `call` 關鍵字呼叫」 | 同上 | (ii) | 同上 | accept（4） | 同上 |
| 30 | 539 | 「Phase 1（scheduler 端）：…開頭加 `Test-SemFree` 守衛…`$script:RunningProcess` process tracking 管理」 | `### 2026-08-08：Semaphore deadlock` | (ii) | L1：`Test-SemFree` 已移除；`RunningProcess`→`RunningProcs`（CHANGELOG Changed） | accept（4） | 帶日期的修法紀錄；該節標題未標示已被取代 → 見 F-OOS-1，不影響本列 |
| 31 | 555 | 「scheduler 持有鎖直到 process exit，天然處理兩種情況。Ankulua.py 本身不需要自己管鎖」 | 同上 | (ii) | CHANGELOG v1.4.0：`Watch-RunningProcess` 不再於行程結束時刪除 semaphore，腳本自己的 finally release；Ankulua.py 已補回 wait/lock/finally | accept（4） | 帶日期小節內的設計說明；與 live 相反，記為 F-OOS-1，不影響本列 |
| 32 | 559 | 「RebootV4 於此次完全退役：game-scheduler SKILL.md 無任何 `RebootV4` 參照；`Watch-RunningProcess` 的 orphan lock 偵測不再過濾 RebootV4 行程；RebootV4.py 的 `restartNox()` 舊版…純舊版參考」 | `### 2026-08-08：Semaphore deadlock` | (ii)＋退役宣稱 | L3s：`game-scheduler.ps1` 內 `RebootV4` 計數 0（與「無參照」一致）；L3：未見 RebootV4 執行；live 一致但只證明未見執行 | **defer**（1） | RebootV4 退役敘述，屬使用者裁示範圍（規則 1 優先於規則 4） |
| 33 | 576 | 「…必須排除…`Semaphore detected, waiting for it to be released...` 這類鎖排隊訊息…」 | `## Nikke 加速計畫（2026-07-27，第一輪試行）` | (ii) | 不適用（log 訊息，非 scheduler 排隊層） | accept（4） | 帶日期；指的是遊戲腳本的等鎖 log |
| 34 | 602 | 「過程中發現的殘留副本（誤放在 `GF2.sikuli/` 和 `RebootV4.sikuli/` 裡的 `SevenKnightsReBirth.py`…）→ `_archived/…`」 | `### SevenKnight / SevenKnightsReBirth 退坑封存`（無日期） | (iv) | 無關（RebootV4.sikuli 僅為目錄名） | accept（5） | 封存紀錄，與排程設計無關 |
| 35 | 623 | 「封存前逐一確認這 4 個都沒被其他現役腳本（尤其 `RebootV4.py`）引用…」 | `### 工具性質 .sikuli 資料夾逐一審核`（無日期） | (iv) | 無關（檢查封存對象的引用） | accept（5） | 不是 RebootV4 退役／運作狀態的宣稱 |
| 36 | 647 | 「開始分析／修改任何遊戲自動化腳本（…/RebootV4.py/game-scheduler.ps1…）之前，第一步必須…」 | `### 任何遊戲腳本任務開始前必須先讀 game-sikulix-index`（無日期） | (iii) | `RebootV4.py` 存在（L3 e）；指引仍有效，且不涉及排隊設計 | accept（5） | 指引式但未過期；Contract 規則未明寫「未過期的 (iii)」，歸入 accept 並於此揭露 |
| 37 | 653 | 「原因：系統有多個容易混淆的層次（…；RebootV4 vs game-scheduler 職責分工；semaphore 生命週期）…」 | 同上 | (iii) 的理由句 | 未宣稱 RebootV4 已不運作或職責已移交 | accept（5） | 理由說明，不是 RebootV4 狀態宣稱；不屬規則 1 |
| 38 | 655 | 「2026-08-25 教訓：…誤以為 RebootV4 是根因（RebootV4 根本沒在跑）…」 | 同上 | (ii)＋「沒在跑」宣稱 | L3：未見 RebootV4 執行（一致） | **defer**（1） | RebootV4 不運作宣稱（規則 1 優先於規則 4） |
| 39 | 691 | 「邊界：涉及會影響現行 24hr 運作中系統的改動，仍要照一般風險判斷跟使用者確認後才動手…」 | `## Notes`（無日期） | (iii)＋(i)「現行 24hr 運作中系統」 | 「24hr 運作」無 live 證據（同 #1） | **defer**（6、7） | 與 #1 同一前提主張，無 live 證據；規則 7 取最嚴格。偏離 J1''「預期 accept」，依 J1'' 例外條款（其餘 14 行）處理，不需 contract-amend |

## 計數
表列數 = 39（#1–#39）。

- fix = 2：445、469（與 J1'' 預先登記一致）
- defer = 7：31、39、236、272、559、655、691（J1'' 預先登記 6 行＋691）
- accept = 30：J1'' 預先登記 accept(ii) 17 行（447 449 452 453 454 455 461 462 463 465 467 484 496 528 533 539 555）＋其餘 14 行中的 13 行（113 115 200 314 320 322 327 440 576 602 623 647 653）
- 2＋7＋30 = 39；每個凍結行號恰出現一次。

「其餘 14 行」與預期的差異（J1'' 例外條款內）：691 → defer（#39 推導）；其餘 13 行 accept，其中 113 115 314 322 440 576 實為 (ii)、647 653 為 (iii) 理由句、200 320 327 602 623 為 (iv)；第 647 行規則未明寫「未過期的 (iii)」，已揭露。

## F-OOS-1（out-of-scope finding，defer，不改）
第 535 行小節標題「### 2026-08-08：Semaphore deadlock」（非命中行）內的 Phase 1／`$script:RunningProcess`／「scheduler 持有鎖直到 process exit」設計（#30 539、#31 555），先被 2026-08-25（腳本端補回 wait）、再被 v1.4.0（`Watch-RunningProcess` 不再刪 semaphore，改由腳本 finally release；`RunningProcs`）取代，但小節標題未標示。依規則 3，非命中行標題不在本 Contract 範圍，只記錄，交使用者裁示是否也要在該標題加註。
