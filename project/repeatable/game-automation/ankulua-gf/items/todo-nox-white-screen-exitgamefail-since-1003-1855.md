# 【進行中】10-03 18:55 起 Nox 畫面全白，GFTitle 空轉＋ExitGame 連續失敗（已 15 小時）

**狀態**：事件已結束（10:35 空轉停止，11:33 Nox 重啟後恢復）；**根因與防護缺口仍 open**——原「截至 10:00 仍在發生」為當時狀態
**發現日期**：2026-10-04（/game-log-review ankulua）

## 事實（log＋已看截圖＋即時查證）

- **起點**：10-03 `18:55:25 AutoBackupMission Running Disable` 是主 log 最後一筆正常進度；`18:53:58 BackupMissionGo` 內 `Mission running check` 觸發 `GFTitle Start`（18:53:59）後，**再也沒有 `BackToTitle`**（18:53:59 之後全部兩個 log 的 `BackToTitle` 次數＝0）。第一次 25 輪重置在 19:09:53，第一次 `Snapshot Alert: ExitGameFail` 在 19:12:29。
- **規模**：ExitGame 10-03 19~23 點每小時 8~11 次（共 48 次）；10-04 00~09 點每小時 9~10 次（共 95 次，至 09:54）；Detail 累計 2,476 行 `GFTitle Round`。每次重置後固定接 `ExitGameFail`（`GFExitGame()` 連按 3 次 Home 仍找不到 `Desktop.png`），**不再出現 `ExitGame end`**——這是與前三次的差別。
- **畫面（已看 2 張，已封存）**：`GFTitleGFExitGame.png`（09:51）與 `ExitGameFail.png`（09:53）**都是整張全白**。
- **Nox 狀態（09:58 即時，唯讀）**：`Nox`／`NoxVMHandle`／`NoxVMSVC`／`nox_adb` 全部 `Responding=True`，不是行程無回應；console 工作階段 Active（非 RDP 斷線），無鎖定畫面。
- **記憶體（對照 10-01）**：系統可用 RAM **0.5 GB**（10-01：1.8 GB，總量 15.9 GB）；`NoxVMHandle` 工作集 **66 MB**（10-01：873 MB），6 秒 CPU 3.28（10-01：14.02）；Claude desktop 16~17 個行程（10-01：14）。
- **監控端**：SikuliX `Ankulua` 腳本每 5 分鐘 start/done（約 10~13 秒），log 內**沒有任何偵測／重啟／Nox 關鍵字**；`game-scheduler` log 沒有卡住／重啟相關紀錄。→ 目前沒有任何機制會處理「畫面全白」。

## 不能下的結論

- **畫面為何全白未知**：可能是 Nox 顯示卡住、渲染逾時、GPU／OpenGL 問題，或被系統壓縮記憶體後無法繪製——都吻合現有證據，**沒有一個被證實**。
- **VM 工作集 66 MB＋可用 RAM 0.5 GB 是強烈的線索，但仍是相關性**：不知道工作集是「先被壓縮，才白屏」還是「白屏後 VM 閒置所以變小」。
- 與「開著 Claude desktop → 負載高」的關聯：同時刻 Claude desktop 行程數較多、可用 RAM 更低，**但無對時證據**。見 [todo-claude-desktop-load-sensitivity.md](todo-claude-desktop-load-sensitivity.md)（已補本次數字）。

## 需要使用者介入

- 在 Nox 視窗看一下現在是不是白的／有沒有回應；是否重啟 Nox 由你決定（我**沒有**動 Nox、沒有殺任何行程）。
- 重啟前後各記一次 `NoxVMHandle` 工作集與可用 RAM，能直接驗證「記憶體壓力 → 白屏」。

## 關聯（各自成項，不合併）

- 防護缺口：[done-gftitle-no-escape-for-unknown-dialog.md](done-gftitle-no-escape-for-unknown-dialog.md)（已補第 4 種卡法與本次規模）
- 前三次缺隊長卡死：[done-team2-leader-dialog-stuck-since-1315.md](done-team2-leader-dialog-stuck-since-1315.md)
- 證據：[runtime/evidence/2026-10-04-nox-white-screen-exitgamefail/MANIFEST.md](../runtime/evidence/2026-10-04-nox-white-screen-exitgamefail/MANIFEST.md)

## 恢復經過與重啟後量測（2026-10-04 13:52 追蹤，log＋行程資料已驗證）

- **白屏空轉結束**：最後一次 `ExitGameFail` 為 10:34:58；ExitGame 當日累計 102 次（09:54 時為 95）。10-03 18:55 → 10-04 約 10:35，**空轉約 15 小時 40 分**。10:35~11:33 之間 log 沒有新進度（那段時間發生什麼未查）。
- **Nox 重啟**：`Nox` 行程 StartTime **10-04 11:33:02**（`NoxVMHandle` 11:33:12，`nox_adb` 11:34:32；原本是 09-28 23:45）。**誰重啟的、怎麼重啟的未確認**（行程資料只證明「重啟過」）。
- **腳本恢復**：11:36:54 `Script Load` → 11:37:19 `ResourceCount Start` → 11:43:20 `BackToTitle, Use Time: 5min 47sec`（首輪冷啟動，較慢）→ 11:43:27 起 `GunMade` 等正常進度；13:50 `Mission 81n, Use Time: 13min 44sec`、`Mission Start: 81n, today: 3/5`。Runtime Error 0。**僅證明恢復，不證明根因**；重啟前的原因（畫面為何全白）仍未知。
- **重啟後記憶體**（13:52）：可用 RAM **1.24 GB**（白屏時 0.5 GB）；`NoxVMHandle` 工作集 **754 MB**（白屏時 66 MB）、Private 1,911 MB。→ 工作集在重啟後回到 10-01 的正常量級（873 MB）；**不能分辨「工作集小」是白屏的原因還是結果**。
- **Nox VM 設定（`BigNoxVMMgr showvminfo`）**：記憶體 **8,064 MB**、2 CPU、vram 32 MB、graphics `vboxvga`、3D 加速 off、OS 類型 Other Linux (32-bit)。宿主總 RAM 15.9 GB → VM 配置佔一半。
- **宿主記憶體分佈（13:52，依私有記憶體）**：`claude` 16 行程 3,213 MB（WS 1,600）｜`NoxVMHandle` 1,911 MB｜`powershell` 10 行程 620 MB｜`svchost` 74 行程 487 MB｜`MsMpEng` 369 MB｜`mstsc` 346 MB（啟動於 10-04 08:56）｜`FortiClient` 263 MB。commit 21.9 / 36.2 GB；分頁檔 20,755 MB，目前用 1,510 MB（峰值 5,189 MB）。
- **Claude desktop 與白屏起點的關係（部分證據）**：目前最早的 `claude` 行程 StartTime 為 **10-02 06:17:16**，仍存活 → 10-03 18:55 白屏起點時**至少有一個 claude 行程在跑**（但當時行程數與記憶體無紀錄）。這支持「起點時 Claude desktop 是開著的」，**不支持因果**。

## 補充（2026-10-04 16:52）

- 重啟後 4 小時：無新卡死、`ExitGameFail` 0、Runtime Error 0；ExitGame 13:52 後僅 2 次。
- **更正對「可用 RAM」的解讀**：16:52 可用 RAM 0.60 GB 且腳本正常，見 [todo-claude-desktop-load-sensitivity.md](todo-claude-desktop-load-sensitivity.md)「反例」。白屏時的可用 RAM 不是區分條件。

## 補充（2026-10-06）

- Nox 重啟後約 47 小時（至 10-06 10:55）**無第二次白屏**；`ExitGameFail` 自 10-04 10:35 起 0 次；ExitGame：10-04 傍晚 8、10-05 全日 14、10-06 至 10:55 共 5，皆為有原因的零星事件。
- 白屏當時「Nox 工作集 66 MB」的線索已被 10-06 的量測削弱（工作集 128 MB 時腳本正常），見 [todo-claude-desktop-load-sensitivity.md](todo-claude-desktop-load-sensitivity.md)。

## 2026-10-15 04:25~07:47（純事實）
- 04:25:07 RemainCheck（Mission white 迴圈）結束後無新 log；04:51:17 起 GFTitleGFExitGame ×15（04:51→07:46，每約 13 分鐘）夾 ExitGameFail ×14（04:54→07:35）。
- 04:51 截圖：結算畫面上有 Android「「系統 UI」沒有回應」對話框；07:46 截圖對話框已不在，07:47:25 ExitGame end，07:51:44 BackToTitle 206min 37sec 後主流程繼續。
- 這段與 11隊隊長彈窗（Team10 簽名）無關，分開記錄；誰/什麼讓它在 07:47 恢復無證據（有無手動操作未知）。
- 證據：runtime/evidence/2026-10-15-system-ui-not-responding-0425-0747/


## 2026-11-20 第 18 輪補記：11-19 07:40 起畫面全白、GFTitle/ExitGame 空轉（至 11-20 09:06 仍在）

**事實**
- 第一個停止點：11-19 07:40:19 `GFGetReward Start`（同秒 `CombatMoniFailMoniCombine` 截圖）；07:40:32 起 `GFTitle Round 1`，之後沒有再出現任何功能的 Start／Use Time，只剩 GFTitle 25 輪 → `ExitGame Start` → `ExitGameFail`，每圈約 13～19 分鐘（07:41:56、07:58:59、08:15:06…至 11-20 09:02 仍持續，約 25 小時 20 分）。
- 截圖：本機僅剩 11-19 09:05 `GFTitleLoop10_0905` 與 11-20 09:02 `GFTitleLoop10_0902`，兩張都是整張全白（與 10-03 同型）。07:40 當下的畫面沒有可看的截圖（已不在本機）。
- 前一段：11-19 02:45:30 Script Load → 03:xx～07:40 正常推進（ResourceCount、GunFinish、LivingRoom、SkillUp、BackupMission、GetReward、Moni Combat）；05:12→07:09 每 29 分鐘一次 `Script Start` 為設計等待。02:45 之前：RemainCheck 迴圈最後一筆 01:56:01，到 02:45:30 Script Load 之間無 log；排程器 02:xx 無對應 Triggered（hour<4 不觸發），誰重載腳本沒有證據。
- 排程器每 5 分鐘 `Ankulua skip: already running`；11-20 起 Ankulua 每輪 `Script start/done` 約 11 秒，沒有偵測／重啟機制。
- 即時（11-20 09:08，唯讀）：Nox 165 MB、NoxVMHandle 225 MB、皆 Responding=True、可用 RAM 約 7.5 GB（10-04 當時可用 0.5 GB，這次不是同樣的低記憶體數字）。

**不能說**
- 全白原因未知；10-04 的記憶體線索（可用 RAM 0.5 GB、VM 66 MB）這次不成立，不能沿用。
- 07:40:19 前一刻畫面是否已白、是否與 CombatMoniFail 有關：沒有截圖，無法判定。

**待裁示**
- 這是同一個「全白無人處理」缺口的第二次完整發生（第一次 10-03，約 15 小時；這次已 25 小時）。是否要做偵測並處理（例如連續 N 輪 ExitGameFail 後通知／重啟 Nox），要不要做、做哪一種由使用者決定；目前我沒有動 Nox。

### 裁示結果（2026-11-20）
- 使用者選「加偵測並自動重啟」：偵測全白（連續多輪 ExitGameFail 且畫面全白）後自動重啟 Nox 再繼續跑。決定：fix（另走 /game-fix 評估與實作，需使用者說開始才動手；牽涉重啟 Nox，要先設計誤判防護與不影響 Nikke／GF2 共用 Nox 的範圍）。第 18 輪「待裁示」已裁示。


## 2026-11-22 第 20 輪補記：11-21 07:32 起第三次全白、GFTitle/ExitGame 空轉（至 11-22 18:23 仍在）

**事實**
- 範圍：11-20 22:01 → 11-22 18:23。本機主 log 只剩 11-21 00:01 起；11-20 22:01→11-21 00:01 本機沒有 log（本輪沒補看）。
- 11-21 00:01→07:31 正常推進（ResourceCount、GunFinish、LivingRoom、SkillUp、BackupMissionGo、GetReward）。第一個停止點：07:31:21 `GetReward Start`（07:31:22 GetShareD Check Pass）→ 07:32:42 `ExitGame Start`／07:33:28 `ExitGame end`；之後沒有任何功能的 Start／Use Time，只剩 `GFTitleLoop10` → `ExitGame Start` → `ExitGameFail`，每圈約 8 分鐘。
- 11-22 10:36:29 `Script Load`、10:36:44 `ResourceCount Start`，之後無任何 Use Time／下一功能；10:40:17 起又回到 GFTitleLoop10／ExitGame 循環（11-22 共 104 次 ExitGame Start；11-21 共 122 次）。
- 截圖：`GFTitleGFExitGame_1820.png`（11-22 18:20）整張全白，檔案大小 2508 bytes，與同日其他 GFTitle/ExitGame 截圖大小相同；11-21 23:50、23:59 的同名截圖也是 2508 bytes（只打開 18:20 這一張看）。
- 即時（11-22 18:2x，唯讀）：Nox 行程 StartTime 11-22 09:26:41（NoxVMHandle 09:26:55），09:25:57 有一次 `ExitGame Start`，都 Responding=True；NoxVMHandle 工作集 110 MB、可用 RAM 2.82 GB。
- 排程器端：Ankulua 每輪 `Script start/done` 約 11–19 秒；10:36:12 該輪後有 Script Load，10:39、10:44、10:49 的同樣 start/done 沒有 Script Load。
- 同一功能旁：11-19 07:40 的停止點也是 `GFGetReward Start` 之後；這次是 `GetReward Start` 後約 1 分鐘進 ExitGame。兩次時間都在 07:3x–07:4x。

**不能說**
- 全白原因未知；Nox 09:26 重啟後 10:36 仍立刻白，不能說「重啟 Nox 就會好」。
- 兩次都在 GetReward 附近、時間都在 07:3x，只是兩筆觀察，不能說 GetReward 或該時間點造成全白。
- 10:36 Script Load 是誰觸發、為何只有這次載入：沒有證據。
- 11-22 09:26 Nox 重啟是 ExitGame 流程做的還是別的原因：沒有證據。

**待裁示**
- 11-20 已裁示「加偵測並自動重啟」（另走 /game-fix，使用者說開始才動手）；尚未動手，這是第三次完整發生（約 34 小時，仍在進行）。需要使用者決定：現在就開始做、還是先手動重啟 Nox 讓它繼續跑。

### 裁示結果（2026-11-22）
- 使用者選「先不動」。決定：defer（只記錄；11-20 的「加偵測並自動重啟」裁示仍在，尚未動手）。


## 2026-11-24 第 21 輪補記：11-22 18:23 → 11-24 11:32，白屏空轉又發生多段（有的自己恢復）

**事實**
- 11-22 白屏段結束：主 log（NAS `Record\GirlsFrontline_Nov_22.txt`）18:29:25 有 `Script Load`（我 18:23 查時還在白屏；誰觸發沒有證據），之後 22:59:14 又一次 Script Load；11-22 23:40–23:57 為正常的 `Equip Powerup` 推進。
- 11-23：`GetReward Start` 後接 `ExitGame Start` 的 ExitGame 段共 7 段（11-23 11:52、12:14、18:59、22:47 起，11-24 00:08、08:32 等）。其中 11-23 11:52 `ExitGame end` 後 11:55:00 `Script Load` 正常接 ResourceCount；其餘幾段變成 GFTitle／ExitGame 空轉：
  - 11-23 18:59→20:44：10 次 ExitGame Start（約 1 小時 45 分）。
  - 11-23 22:47:54 `GetReward Start` → 22:48:43 ExitGame Start → 22:49:29 end，之後空轉 41 次 ExitGame Start 至 11-24 07:09:36；**07:14:58 `BackToTitle, Use Time: 505min 28sec`**，GetReward 接著繼續（07:33 `GetReward Daily, Use Time: 525min 3sec`）。→ 這段**沒有 Script Load、自己恢復**，約 8.5 小時（與 10-15 的 206 分鐘自行恢復同型，見上）。
  - 11-24 08:32→09:16：6 次 ExitGame Start，之後恢復（11:24 `AutoMissionGo, Use Time: 101min 53sec`，11:33 LivingRoom 正常）。
- 11-24 07:58:59 `Script Load`：發生在 07:57:25 `TakeBackSangvisFerri` 結束後約 1.5 分，之後 GFInitial／ResourceCount 正常。
- 11-24 11:32 狀態：主流程正常推進（Mission 81n、LivingRoom Click Good）。
- 另：11-23 Detail log 在 13:04:02（`GFMissionRemainCheck` 迴圈）之後到 18:22:33 `Script Load` 沒有任何 log，約 5 小時 18 分；同時段排程器 `Ankulua` 每 5 分鐘有 `Semaphore detected, waiting` 約 334 筆、14:08:51 排程器 log 有 `WARNING: orphan lock + untracked java.exe`。這段與白屏分開記錄，只有事實，沒有成因。
- 這幾輪全白空轉的起點多數緊接在 `GetReward Start` → `ExitGame` 之後（11-19 07:40、11-21 07:31、11-23 22:47、18:58）；11-23 11:51 同樣流程卻正常接 Script Load，所以不是每次 GetReward 都白。

**不能說**
- 為什麼有時自己恢復（11-24 07:14）、有時要 Script Load：無證據。
- 全白成因仍未知；GetReward 附近只是重複出現的時間位置，不能說 GetReward 造成。
- 13:04→18:22 的空窗與排程器 semaphore 等待、orphan lock 警告的關係：無證據，不能說是因為鎖。
- 11-22 18:29 與 11-24 07:58 的 Script Load 是誰觸發：無證據。

**待裁示**
- 無新增；11-22「先不動」的裁示仍有效（偵測自動重啟未實作）。補充資訊供日後裁示：全白最長 8.5 小時～35 小時，部分會自己恢復。


## 2026-11-25 第 22 輪補記：11-24 11:32 → 11-25 00:18，白屏空轉共 6 段、佔全日約 18 小時

**事實**
- 11-24 ExitGame 空轉段（主 log，ExitGame Start 次數／起訖）：00:08→07:09（41，07:14:58 `BackToTitle 505min` 恢復，無 Script Load）；08:32→09:16（6）；12:35→14:19（9，14:27:38 `BackToTitle 127min` 恢復）；15:21→17:50（12，17:58:00 Script Load 結束）；18:11→19:53（9，20:00:06 `BackToTitle 121min` 恢復）；20:01→23:46（20，之後恢復）。
- 起點：15:19:29 `GetReward Start` → 15:21:41 ExitGame Start（與 11-19、11-21、11-23 同位置）；其餘幾段起點同樣在 `GetReward` 之後 1～3 分鐘內（08:28:38 GetReward Start → 08:32:12）。
- 恢復方式：兩段是 `BackToTitle` 逾時型自行恢復（無 Script Load：07:14、14:27、20:00），一段是 Script Load（17:58）。
- 11-25 00:17 主流程正常推進（Mission `Moni: Combine`），00:19:19 `GetReward Start`；之後尚未看。
- 11-24 全日 1 個 Round finish（12:17:42，258min 17sec）；ExitGame 98 次。

**不能說**
- 為什麼 `GetReward` 之後 ExitGame 會進入空轉：無證據；11-23 11:51 同流程曾正常。
- 恢復方式的差異（BackToTitle 逾時 vs Script Load）的成因：無證據。

**待裁示**
- 無新增；11-22「先不動」仍有效。補充資訊：11-24 全日約 18 小時在空轉，只完成 1 個 Round。

## 2026-11-26 第23輪 log review（範圍 11-25 00:19 → 11-26 21:11；只查記錄，未改程式碼）
事實：
- 空轉段（GFTitle／ExitGame 循環，時間 日-時:分）：25-00:23→10:27（63 次）、25-14:46→16:07（8）、25-16:54→17:29（5）、25-21:10→22:33（9）、25-23:20→26-06:05 含 26-00:21 起（37）、26-09:21→09:40（3）、26-14:15→14:39（3）、26-15:41→18:29（17）、26-20:47→21:05 仍在進行（log 最新為 GFTitleLoop10_2105）。
- 離開空轉的方式全是 BackToTitle，沒有 Script Load：25-10:36 `612min`、26-06:11 `360min`、26-18:34 `172min`。
- 每次空轉都在 `GetReward Start` 之後 1–2 分鐘開始（25-00:19、16:53、23:18；26-09:18、15:40、20:46），但 Round finish 後那次（25-14:32、20:59；26-08:56、14:00）也接著進 ExitGame 循環，並非每個 GetReward 都空轉（26-09:21、14:15 的段只有 3 次就結束）。
- 期間沒有 Exception／Runtime Error 行。
不能說：
- 不能說原因已知；不能說 BackToTitle 是「修復」，它只是長時間後的自行回到標題。
待裁示：無新增；11-22「先不動」仍有效。

## 2026-11-28 第24輪 log review（範圍 11-26 21:11 → 11-28 22:18；只查記錄，未改程式碼）
事實：
- 11-26 20:47 起的空轉於 11-27 00:07 以 BackToTitle（101min 51sec）脫離，00:53 Script Load。
- 11-27 的 GetReward 後（06:06、11:28、15:52、19:06、21:16）ExitGame Start 每次只出現 1 次，不是長串循環；11-27 全日有 4 次 Script Load（00:53、15:18、18:44、20:57），這兩天之前（11-25～26）都沒有 Script Load。
- Round finish：11-27 10:33 579min；23:47 168min；11-28 04:25 273min；11-28 11:44 256min；13:53 124min；14:35 38min。
- 11-28 14:43 GetReward 後，15:11→22:07 出現 30 次 ExitGame Start（含 22:09 ExitGameFail），到 22:12 仍在 GFTitleLoop，這段尚未脫離。
- 期間沒有 Exception／Runtime Error 行。
不能說：
- 不能說 11-27 的 Script Load 是修復或與空轉有關（沒查它由誰觸發）；不能說原因已知。
待裁示：無新增；11-22「先不動」仍有效。

## 2026-11-29 第25輪 log review（範圍 11-28 22:18 → 11-29 21:49；只查記錄，未改程式碼）
事實：
- 11-28 15:11 起的空轉在 22:25:00 以 Script Load 結束（22:07 最後一次 ExitGame Start）。
- 11-28 22:25 之後到 11-29 21:49，沒有再出現長串空轉：每次 GetReward 後 ExitGame Start 只 1 次；僅 11-29 19:39→19:59 有 3 次，之後 20:27 GetReward 正常接續。
- 這段 Round finish 12 個：58、30、581、260、115、57、34、32、31、48、90、28 分（11-28 23:23／23:55；11-29 09:38、14:03、16:03、17:01、17:38、18:13、18:49、19:39、21:14、21:46）。
- 沒有 Exception／Runtime Error。
不能說：
- 這 24 小時沒空轉，不能說問題已修復（沒做任何修改，原因未知）；11-27 也曾有過幾天沒長空轉的情況（見第24輪），不能據此推斷已消失。
待裁示：無新增；11-22「先不動」仍有效。

## 裁示（2026-11-29）：取消 11-22 的「先不動」
- 使用者原話：「先不動的裁示取消」。
- 效果：11-22 的 defer 作廢；11-20 的裁示「加偵測並自動重啟」重新成為待辦，改動走 `/game-fix`。

## 2026-11-30 第26輪 log review（範圍 11-29 21:49 → 11-30 10:52；只查記錄，未改程式碼）
事實：
- 11-29 21:49 → 11-30 05:05：每次 GetReward 後 ExitGame Start 只 1 次，沒有長串空轉；Round finish 7 個：34、29、35、46、245 分（11-29 22:23、22:54、23:32；11-30 00:21、04:32）加 11-29 21:46 前已記的 28 分不重複計。
- 11-30 05:05:19 `GetReward Start` 後，05:06→10:48 出現 42 次 ExitGame Start，10:51 仍有 ExitGameFail／GFTitleAfterExit；空轉已約 5.7 小時，尚未脫離（本輪結束時仍在進行）。
- 沒有 Exception／Runtime Error，沒有 Script Load。
不能說：
- 原因未知；上輪的平靜期後再次空轉，不能說問題已消失。
待裁示：無新增；使用者 11-29 取消「先不動」，「加偵測並自動重啟」待辦中，等使用者說開始走 /game-fix。

## 2026-12-01 第27輪 log review（範圍 11-30 10:52 → 12-01 23:20；只查記錄，未改程式碼）
事實：
- 11-30 05:05 起的空轉沒有中斷：11-30 10:41→23:55（85 次）接 12-01 00:04→13:12（96 次），合計約 32 小時（05:05 → 13:12），之後 12-01 13:30:35 與 13:52:20 兩次 Script Load。
- 12-01 13:52 之後：14:34 GetReward 後 ExitGame Start 只 1 次，Round finish 182min（16:54）、237min（20:56）；17:43、21:22 的 GetReward 也只 1 次 ExitGame Start，沒有再空轉。
- 離開空轉靠的是 Script Load（沒有 BackToTitle 長時間脫離）；Script Load 由誰觸發本輪未查。
- 沒有 Exception／Runtime Error。
不能說：
- 不能說 Script Load 是修復；原因未知，這是目前記錄到最長的一次（約 32 小時）。
待裁示：無新增；「加偵測並自動重啟」待辦，等使用者說開始走 /game-fix。

## 2026-12-02 第28輪 log review（範圍 12-01 23:20 → 12-02 23:42；只查記錄，未改程式碼）
事實：這段沒有長串空轉（00:58、09:28 的 GetReward 後 ExitGame Start 各 1 次）。另有 13:21 起的靜默，分開記在 todo-nox-process-gone-script-not-reloaded-1202。
不能說：不能說白屏問題已消失。

## 2026-12-04 第30輪 log review（範圍 12-03 22:27 → 12-04 08:23；只查記錄，未改程式碼、未跑腳本）
事實：
- 22:56 GetReward 後 ExitGame（22:57:44→22:58:30）正常；23:32 起進入空轉。
- 23:32 → 07:20:43：ExitGame Start 33 次、ExitGameFail 32 次；抽查的 GFTitleGFExitGame 截圖為 2,508 bytes。
- 07:23:53 SikuliX 點 Ankulua start，07:23:55 Script Load；之後仍白：07:26 的 GFTitleLoop10_0726 為 2,508 bytes，GFTitle 跑到 Round 17（07:30:12）。
- 07:29:17 SikuliX 偵測到 Ankulua message → 07:29:27 `Close message failed, restarting Nox` → 07:30:07 Started Nox → 07:33:55 Script Load。
- 重啟 Nox 後：GFTitleLoop10_0738 為 450,563 bytes，08:19 走到 GetReward。
- 07:23 之前 SikuliX 的 Ankulua 從 04:09:09 等 semaphore 到 07:23:22（約 3h14m），這段沒有執行任何 GF 檢查動作；同時段 scheduler 有 Nikke／Bahamut／GF2 在跑。
- 04:03 每日清理觸發 RemoteReboot（04:04–04:09 完成），之後 ExitGame 空轉仍持續。
- scheduler：00:08:36 `screen unchanged for 3 ticks` 警告 1 次；12-04 `orphan lock + untracked java.exe` 警告 12 次。
觀察：
- 本輪「只重載腳本」之後畫面仍白，「重啟 Nox」之後畫面恢復。第27輪寫的「離開空轉靠的是 Script Load」只查了 GF log，沒有查當時是否也重啟 Nox。
不能說：
- 只有一次觀察，不能說重啟 Nox 是修復；白屏原因未知。這次重啟是 Ankulua message 關不掉引發的，不是為白屏做的。
待裁示：無新增。「加偵測並自動重啟」待辦中；動工時可參考本輪觀察（重啟對象是 Nox，不只腳本），走 `/game-fix`。

## 2026-12-05 14:23 再現（唯讀）
- 14:20 GFTitleGFExitGame → 14:23 ExitGameFail；`GFTitleAfterExit_1423` 全白（`runtime/evidence/2026-12-05-logistics-popup-stall/white-screen-1423.png`，`GFTitleLoop10_1412` 大小相同、未開圖）。
- 14:24 `adb shell screencap` 回傳 0 位元組（rc=0），adb 裝置仍在線。
- Pokecard session 通知：13:34–14:15 SikuliX 因其造成的 DLL 問題未跑起來、14:19:59 起恢復（未自行查證）；與白屏是否有關：沒有證據。
- 12-05 14:33（第32輪）：仍全白（`GFTitleLoop10_1427` 2,508 B；`adb screencap` 0 byte、裝置 online），Detail `GFTitle Round 23`。Nox PID 12580（10:55:57 起）WS 42 MB。

## 2026-12-05 21:23 重要更正（第33輪 review，唯讀）：Nox 畫面並沒有全白
- 21:23 以 `PrintWindow` 抓 Nox 視窗：正常的 Android 桌面（有 AnkuLua Pro2、少女前線圖示，狀態列時鐘 9:23）。證據 `runtime/evidence/2026-12-05-nox-restart-script-not-loaded/2125_nox_window_now.png`。
- 同一時段：腳本快照 14:12 起 61 張全部 2,508 B（全白）；`adb exec-out screencap -p` 0 byte（21:23）。
- 15:44 PC 截圖 `Detail\154442_1697446410799.p.png` 也顯示 Nox 有正常畫面（最近使用的 app 清單）。
- 所以今天這次是 **Android 端截圖失效**（腳本看到的是空白圖，視窗顯示正常），不是畫面變白。腳本因此比不到 `Desktop.png` → `ExitGameFail` 無限循環。
- 10-03、10-08 的同型事件是否也是如此：推測（10-08 18:58 視窗同樣是 Android 桌面），未證實。
- 14:12→21:22：ExitGame Start 30、ExitGameFail 30、ExitGame end 0。Nox PID 12580 未重啟。
- 外層 `Ankulua.py` 15:34～15:44 有 `Desktop ankulua icon found`，之後沒有；視窗現在看得到 AnkuLua 圖示卻沒被點：原因未查（可能被其他視窗蓋住，推測）。

## 構想（未實作；取代先前的「偵測白圖」方向）
- 以「`adb screencap` 回傳 0 byte」作為確實沒辦法完成的證據，呼叫 `Ankulua.py` 既有的 `restartNox_inner()` 後重試（依據：game-fix 規則 10 逾時＝復原後再試、跳出要有確實沒辦法完成的證據）。
- 未驗證：正常運作時是否從不回 0 byte（今天 08:43 正常抓到圖，樣本只有這一次）；重啟後腳本是否載入（見 todo-nox-process-gone-script-not-reloaded-1202）。

## 2026-12-05 21:31～21:41 /game-fix 復原實測（持鎖操作，只重啟，未改任何碼）
- 21:31:17 `screencap` rc=1、0 byte。21:31:18 `am force-stop` AnkuLua（行程確認消失）後仍 rc=1、0 byte → **故障在 Android／Nox 層，只重啟腳本 app 沒用**。
- 21:31:39 `taskkill /IM Nox.exe /F`；30 秒後 NoxVMHandle 10904 仍在；21:32:11 啟動 `Nox.exe`。之後 NoxVMHandle 為新行程 13884（21:32:46），沒有另外手動砍它。
- 21:34 `boot_completed=1`，當下第一次 screencap 沒有回傳結果；21:35:22 rc=0、342,581 bytes（桌面畫面正常）。
- 21:36:02 `am start` AnkuLua → 21:38:13 `Script Start` → 21:40:53 遊戲啟動畫面（adb 截圖）。21:41 放鎖。
- 結論範圍：本次「重啟 Nox」（`Ankulua.py` `restartNox_inner()` 的同一動作：砍 Nox.exe 後再啟動）恢復了截圖。只有 1 次樣本。
- logcat（`runtime/evidence/2026-12-05-capture-failure/logcat_stuck.txt`）：AnkuLua 的 `ImageReader_JNI ... maxImages` 警告與 surfaceflinger `Invalid display`；緩衝只涵蓋 21:26 起，**無法判定它們是否就是 14:12 的起因**。

## 外層 Ankulua.py 復原（2026-12-05 接進主流程；觀察期起算 12-05）
- 函式 `runNoxAdbNew`／`noxScreencapOkNew`／`startAnkuluaIfGoneNew`（`Ankulua.sikuli/Ankulua.py`）。Nox 行程在時：adb 截圖 0 byte → `restartNox_inner()`；否則 AnkuLua 行程不在（`ps` 有 system_server 但沒有 `com.appautomatic.ankulua.pro2`）→ `am start`。
- 實測：正常狀態連 3 次無誤判；停掉 AnkuLua 後跑正式 `Ankulua.bat`：22:07:01 偵測 → 22:07:10 Script Load → 22:07:19 Script Start。`restartNox_inner()` 單跑 22:01:44～22:06:17，22:06:24 腳本重新載入。
- 沒實跑到：「0 byte」分支本身（無法人為製造）。下次發生看外層 log `adb screencap returned 0 byte`。
- 改前版本：`D:\GameKnownGood\Ankulua-outer\2026-12-05_pre-recover\Ankulua.py`。
- 觀察期（game-fix 規則 11）：連續 5 個排程日無誤觸發、遇到症狀時有復原，才改名拿掉 New。

## 2026-12-06 /game-fix --all：GFExitGameNew（白圖時結束腳本，交外層復原）
- 作法：新函式 `GFSnapIsWhiteNew`、`GFExitGameNew`（`GirlsFrontline.lua`，舊 `GFExitGame` 保留）。ExitGame 迴圈超過 3 次仍看不到桌面時存 `ExitGameFail` 截圖；檔案小於 3000 B（12-05 白圖為 2,508 B）判定為截圖失效，印 `ExitGameFail: capture is white, scriptExit` 並 `scriptExit("Stop")`，之後由外層 `Ankulua.py`（12-05 已接）偵測 adb 截圖 0 byte→`restartNox_inner()`／AnkuLua 不在→`am start`。依據：本 item 12-05 結論（故障在 Android/Nox 層、只有重啟 Nox 才恢復）與規則 10（確實沒辦法完成的證據＝截圖本身是白圖）。
- 單跑（TestRun，22:35–22:36）：`TEST white=true normal=false missing=false`；真實畫面 `ExitGame end`（42 秒）；強制白圖路徑印出 `ExitGameFail: capture is white, scriptExit`。
- 單跑沒涵蓋：`TestGuard.lua:13` 把 `scriptExit` 攔成錯誤，所以「真正結束腳本後外層 5 分鐘內重啟」沒實測；證據只有 `Ankulua.py` 程式碼與 12-05 的復原紀錄。
- 已接進主流程（2026-12-06 22:37 重載）：`GirlsFrontline.lua` 124、238、263、564、603、624 行與 `GirlsFrontlineInfoRoom.lua` 118 行。沒換：589／599 行（Stop 檔分支，本來就接著 scriptExit）、`Auto1.lua:165`（使用者的程式碼）。
- 改前版本：`evidence/known-good-2026-12-06-exitgame/GirlsFrontline.lua`。
- 觀察期（規則 11）：自 2026-12-06 起連續 5 個排程日無誤判（`ExitGame end` 正常出現、沒有誤觸發 scriptExit）；等到真的出現白圖，確認 `scriptExit` 後外層重啟，才晉升（舊版移除／正名）。- 最終版實跑（觀察期第 1 天）：2026-12-06 22:51:53 正式流程呼叫 `GFExitGame` 位置換成 `GFExitGameNew`（GetShareDNew 外層重試的復原），22:52:41 印出 `ExitGame end`（48 秒），沒有誤觸發 scriptExit。

## 2026-12-08 收尾
- 本日 ExitGame Start 33／end 33、ExitGameFail 0、「capture is white」0。近 7 天 ExitGameFail：12-04 30、12-05 30、12-06 1、12-07 5、12-08 0。

## 2026-12-14 log-review gf：任務中白畫面
- 15:28:26 `No Mission Team,error.` → 15:30:58 `GFMissionLongClickFail_1530` 截圖全白 → 之後 log 靜止到 15:44:04 外層 `adb screencap returned 0 byte, restarting Nox`（15:48:37 重新載入）。約 13 分鐘空轉。
- 事實：白畫面發生在任務地圖流程中，Lua 內沒有走 ExitGame。`No Mission Team` 與白畫面的先後因果未證實。

## 2026-12-15 log-review gf：凌晨白畫面
- 00:52:24 進 81n → 01:00:54 `GFTitleLoop10` → 01:15:48 `GFTitleGFExitGame` → `RunFlow fail: desktop` ×4 → 01:19:02 `ExitGameFail: capture is white, scriptExit` → 01:36:33 外層 `adb screencap returned 0 byte, restarting Nox` → 01:41:16 重新載入。
- 00:52 起約 49 分鐘沒有任務進度。排程在 01:18 之後顯示 Ankulua running 到 01:43（外層那一輪在跑），期間有自行恢復。

## 2026-12-17 log-review gf
- 12-15 `ExitGameFail` 2 次（含 01:19 凌晨白畫面）；12-16、12-17 為 0 次，兩天無 8 分鐘以上的 log 空窗。
