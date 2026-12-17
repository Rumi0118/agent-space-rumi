# todo — 10-13 23:24 PeakWeekly 之後 16 分鐘重連迴圈、最後 `EnterGame RebootRemote`（畫面是「新週期開啟」覆蓋層）

狀態：觀察中（1 次、1 張畫面證據；為何比不到、覆蓋層何時出現、覆蓋層是否每個新週期都出現，都沒有證據；10-12 06:54 的 3 分鐘已於 10-14 核對為正常時長，不是同型停頓）
發現日期：2026-10-14（`/game-log-review gf2` 第八次）

## 事實（log＋已開圖）

- 10-13 晚上輪（`GF2_Start` 22:44:18、`GF2_End` 00:07:25，共 1 小時 23 分；其他輪約 1 小時）。主 log 23:24:38 `PeakWeekly_Start`；Detail 23:24:36／23:24:42 `1763977167769.png` Found（PeakWeekly 入口），23:24:47／23:24:56／23:25:05 `PeakWeeklyEnter` 三個 `wait` 目標 `1753837251289`／`1753840793977`／`1763973675474.png` 全 Found。
- 之後 23:25:11 起進入 `OpenRemote already open` → 點 `Enter_chrome_BX303-1` → 再探測 15 個樣板（`1753836949990`、`1753837175128`、`1753840890885`、`1754361946024`、`1765280699141`、`1758791257304`、`1753837333869`、`1753947942083`、`1755150371864`、`1753837222969`、`1753839090102`、`1766018300684`、`1753838850004`、`1763977167769` 等）**全部 `[exist] Not Found`**，約每 44～46 秒一輪，共約 20 輪（`OpenRemote already open` 數 20、23:25～23:40 間約 430 行）。
- 23:40:25 自動截圖 `234025_RebootRemoteByC.png`（已開圖）＝**「新週期開啟　13天17小時後重置／獎勵已重置」覆蓋層**（紅色鷹徽，獎勵四格：150、1、2、46000），全畫面，沒有任何按鈕或關閉鍵可見。
- 23:40:53 `EnterGame RebootRemote`；23:45:55 `BackTitle_WhileForceBreak_Reboot`；23:47:44 `EnterGame_StartGame`；23:49:16～23:49:34 `PeakWeeklyEnter` 三目標再次 Found；23:49:44 `PeakWeekly_skip`（`1763973764265.png` 未出現，沒有領取）→ `Market_Start`。**重啟後這個覆蓋層沒再出現／沒再擋住流程。**
- 其他同日 PeakWeekly：10-13 05:43:12→05:46:01（skip，2 分 49 秒）、10-13 02:33 輪 03:04:33→03:07:16（skip，2 分 43 秒）都沒有這段迴圈。
- **（10-14 10:xx 更正）10-12 06:54:31 PeakWeekly_Start 不是停頓**：原本這裡寫成「類似但短的停頓」是誤判。06:54:31→06:58:05 共 3 分 34 秒，是走了**領取路徑**（06:57:53 `1763973764265.png` Found）；Detail 內 3 次 `OpenRemote already open`（06:55:05／06:55:49／06:56:35）是 `PeakWeeklyEnter` 內 `BackTitle()` 的正常探測節奏（每輪約 45 秒），與 skip 路徑相同。

## 判讀限度（不編因果）

- 覆蓋層是 23:40:25 才拍到，23:25～23:40 中間沒有畫面；「迴圈全程都是這個覆蓋層」是**與 15 個樣板全 Not Found 一致的推測，不是證據**。
- 「新週期」＝每 14 天重置一次的巔峰週期，覆蓋層是否每個新週期的第一次進入才出現、為何 `RebootRemote` 後消失，沒有證據。
- 這段停頓的程式路徑（`EnterGame` 重連迴圈的哪一個函式、為何 `1753947942083.png`（`GF2.py:163` 的 `exist`）這次比不到）沒回 `GF2.py` 逐行追；`common.py` 不動。
- 不是 `wait` Failed（探測全是 `exist`），所以沒進 `wait-click-fails.md`。

## 與其他症狀的關係

獨立記錄：與 [[todo-remote-desktop-error-dialog-covers-screen-1005]]（Windows 遠端桌面對話框蓋住畫面）、[[todo-openremote-wait-fail-1004-evening]] 的相似點只有「畫面被非預期覆蓋層擋住、樣板找不到」，兩者都沒證據是同因。

## 下一步（只是規劃，未動手；動手前先過 `sikulix-maintain-checklist`）

1. 等下一個新週期（約 2026-10-27）或再出現同型停頓時，要有「迴圈進行中」的截圖證據——現在的自動截圖只在 `RebootRemote` 當下拍。
2. 判斷方向：先確認「該覆蓋層是否要手動點一下才消失」（請使用者回答），再決定是補關閉步驟還是縮短重連迴圈上限；不是延長 timeout。

## 2026-10-14 10:xx 補充（`/game-log-review gf2` 第九次）
- **基準時長（log 事實）**：`PeakWeekly_Start`→`PeakWeekly_skip`：10-11 06:50:11→06:52:35（2:24）、10-11 21:58:49→22:01:32（2:43）、10-12 03:04:33→03:07:16（2:43）、10-13 05:43:12→05:46:01（2:49）、**10-14 07:00:59→07:03:45（2:46）**；領取路徑 10-12 06:54:31→06:58:05（3:34）。每次 Detail 都有 2～4 輪 `OpenRemote already open`＋`1753947942083.png` 探測（`PeakWeeklyEnter` 內的 `BackTitle()`），約 45 秒一輪。
- **離群只剩 10-13 23:24:38 一次**（約 20 輪、25 分鐘到 23:49:44 skip）。10-14 07:00 這輪 skip 路徑一切正常、無覆蓋層、無 RebootRemote；10-14 早上輪 `RebootRemote` 0 次。
- 判讀限度不變：覆蓋層仍只有 23:40:25 一張截圖；沒證據說它每個新週期都會出現。下一個新週期約 2026-10-27，那時要有迴圈進行中的截圖。

## 2026-10-15 使用者回覆
- 問「該覆蓋層是否要手動點一下才消失」→ 使用者答「不確定，印象中好像要」。這是記憶，不是證據；仍未解。下次新週期約 2026-10-27，那時要有「覆蓋層出現當下」與「點擊後」的截圖才能判定；現有自動截圖只有 10-13 23:40:25 一張。

## 2026-10-26 補充（`/game-log-review gf2` 第十一次）：「新週期」覆蓋層在週一 PVP 再次出現（同一張畫面型態）
- 10-26 06:27:32 `[pic_click][wait] Failed: 1753840933456.png`（`MissionPVPEnter()` 後等 PVP 頁面標記）；06:28:18 `Failed to recognize any number`／`Mission_PVP OCS fail`。截圖 `062732_1753840933456.p.png`（已開圖）＝全螢幕「**新週期　實兵演習　已開啟　點擊任意位置繼續**」遮罩（畫面時鐘 06:27）。與 10-19 07:08 同畫面型態（見 `runtime/wait-click-fails.md` 10-19 補記）。`062818_OCSfail.png` 本次未開圖。
- 事實：這個 PVP 週期遮罩在 10-19、10-26 兩個週一的第一輪都出現；之後 `MissionPVP_Already complete`（06:42:44）、整輪 06:05:10～07:07:34 乾淨結束。遮罩被什麼關掉、為何前面沒被點掉：**沒有證據**。
- 不能說：這與本 item 的巔峰週期覆蓋層（10-13 PeakWeekly）是同一機制——兩者都是「新週期」字樣，但一個在 PVP、一個在 PeakWeekly，沒有證據是同因；分開記錄。
- 待裁示：無（沿用本 item「下一步」：該覆蓋層是否要手動點一下才消失，請使用者回答）。

## 裁示結果（2026-11-09）
- 追加事實：11-09 06:39:37 `Failed 1753840933456.png`（截圖 063937_1753840933456.p.png）、06:40:58 `Failed to recognize any number`＋`064058_OCSfail.png`，與 10-26 同型（週一第一輪 PVP「新週期」遮罩，第 3 個樣本：10-19、10-26、11-09）。OCS 失敗是遮罩的連帶症狀（10-26 亦同序），不另開 item。
- 使用者裁示：「遇到遮罩就點掉（Recommended）」→ 做法：進 PVP 前/找不到 PVP 頁面時，先 exists 看遮罩，有就點掉再繼續；走 /game-fix 單跑驗證。待裁示已裁示。注意此 item 的 PeakWeekly 覆蓋層與 PVP 遮罩為不同機制，修的是 PVP 遮罩（`missionpvp-ocs-scan-second-slot-1105` 同函式範圍）。

## 2026-11-11 追加（`/game-log-review GF2`，11-10 晚上輪）：同型停頓第二次，覆蓋層有畫面證據

### 事實
- 11-10 晚上輪 `GF2_Start` 23:08:24、`GF2_End` 00:22:18（約 1 小時 14 分）；evening 輪 Failed 0 筆、Exception 0。主 log：`23:42:23 PeakWeekly_Start` → （無任何 log）→ `23:58:27 EnterGame RebootRemote` → `00:03:29 BackTitle_WhileForceBreak_Reboot` → `00:07:21 PeakWeekly_skip`。對照早上輪 PeakWeekly 約 2 分半（11-10 06:57:53→07:00:26、11-11 06:50:31→06:53:17）。
- **第一個停止前進的點**＝`PeakWeekly()` 內的第二次 `PeakWeeklyEnter()` → `BackTitle()`（Detail log）：23:42:28 `1763977167769.png` Found（首頁入口）→ 23:42:33／23:42:41／23:42:50 `1753837251289`／`1753840793977`／`1763973675474.png` 三個 wait 目標全 Found（第一次 `PeakWeeklyEnter` 走完）→ 23:42:55 起 `OpenRemote already open`＋15 個樣板全 `[exist] Not Found`，每輪約 45 秒、共約 20 輪，到 23:57:58 為止 → 23:58:08~27 `utility.RebootRemoteByChrome` 的 5 個步驟 Found → `EnterGame RebootRemote`。這與 `BackTitle()` 的 15 分鐘上限一致（23:42:55 + 15 分 ≈ 23:58）。
- 23:58:00 自動截圖（證據 `evidence/2026-11-10_235800_RebootRemoteByC_newcycle-overlay.png`，已開圖）＝**「新週期開啟　13天17小時後重置／獎勵已重置」覆蓋層**（紅色鷹徽、獎勵四格 150／1／2／46000），與 10-13 23:40:25 那張同畫面（同樣字樣「13天17小時後重置」）。全畫面，看不到按鈕或關閉鍵。
- 重啟後 00:07:21 `PeakWeekly_skip`，覆蓋層沒再擋住流程（與 10-13 相同）。其後 Market 照常跑，晚上輪 00:22:18 乾淨結束。
- 與 10-13 對照：兩次都是 **晚上輪、PeakWeekly 第二次 `PeakWeeklyEnter` 的 `BackTitle()` 停住、約 16 分鐘後 RebootRemote、之後 skip**。兩次畫面證據都是同一張覆蓋層。兩次日期 10-13、11-10 相差 28 天＝兩個 14 天週期。
- 10-27（兩週期中間那次）：22:46:15 `PeakWeekly_Start` → 23:02:13 `EnterGame RebootRemote` → 23:10:38 `PeakWeekly_skip`，同樣形狀的停頓；但 23:01:45 自動截圖（已開圖，證據 `evidence/2026-10-27_230145_RebootRemoteByC_reconnect-failed-dialog.png`）是**「極限峰值」頁面上的「重連失敗，即將返回登入介面」對話框**（有「確認」鈕），不是新週期覆蓋層；且那天 19:06~22:22 已因連線問題連續 RebootRemote 多次。

### 不能說
- 不能說覆蓋層在 23:42:55 就已經出現：23:42:55~23:57 之間沒有畫面（`BackTitle` 的探測是 `exist`，沒有截圖）。只有「23:58 時覆蓋層在」＋「15 個樣板自 23:42:55 起全找不到」，兩者一致，但覆蓋層出現的時間點是推測。
- 不能說這個覆蓋層「點一下就消失」：沒有點擊前後的畫面；使用者 10-15 的回答只是「印象中好像要」。
- 不能說 10-27 的停頓與覆蓋層有關：該次畫面是重連失敗對話框，是另一種擋住畫面的東西（與 [[todo-remote-desktop-error-dialog-covers-screen-1005]] 同類：被非預期對話框擋住、樣板找不到），分開記錄。
- 不能說「每個新週期的第一個晚上輪都會出現」：只有 10-13、11-10 兩個樣本有畫面證據（10-27 為不同畫面）。

### 待裁示
- 這是同一個覆蓋層第二次造成約 25 分鐘（到 skip 為止）的損失。候選處理（尚未動手，需使用者裁示後走 `/game-fix`）：(a) 新增 `PeakWeeklyNew`（已有，未接進主流程）內在進頁後先 `exists` 看「新週期開啟」覆蓋層、有就點一下螢幕任意處（先單跑確認點擊真的能關掉；需要等下一個新週期＝約 2026-11-24 才能 live 驗證）；(b) 先只在 `BackTitle()` 逾時前（約 5 分鐘）多拍一張截圖，確認覆蓋層出現的時間點與是否要點擊；(c) 不處理，接受每 14 天一次約 20 分鐘損失。與「PVP 新週期遮罩」不是同一畫面、不同機制（見 [[todo-peakweekly-new-cycle-overlay]]）。

### 裁示結果（2026-11-11）
使用者選「先多拍證據 (Recommended)」：在卡住期間（`BackTitle` 逾時前）多拍畫面，確認覆蓋層何時出現、點一下是否消失，再決定修法。僅加存證截圖（不新增動作／fallback），走 `/game-fix`；下次新週期約 11-24 才能取得。上方 11-11「待裁示」已裁示。

### 2026-11-12 log review（PeakWeeklyNew 接入後首兩輪）
- **事實**：`PeakWeeklyNew()`（= `PeakWeekly()` + `BackTitle()`，GF2.py:1047）11-11 接入主流程後跑了兩輪：11-11 晚 19:20:35 `PeakWeekly_Start` → 19:23:52 `PeakWeekly_skip`（約 3 分 17 秒）→ 同秒 `Market_Start`；11-12 早 07:08:44 Start → 07:11:38 `skip`（約 2 分 54 秒）→ 07:13:33 `Market_Start`。兩輪皆無 `Failed:`、無 `BackTitle` 15 樣板全 Not Found 的停頓、無 `WhileForceBreak`；對照 11-10 夜 23:42 起停頓約 25 分鐘。
- **不能說**：兩輪都走 `skip`（`1763973764265.png` 沒出現）→ 領取分支、新週期遮罩分支都沒被走到；不能說「25 分鐘停頓已修好」，只能說「這兩輪沒有重現」。log 也看不出停頓當初是在 `PeakWeeklyEnter` 還是 `BackTitle`，所以無法證明是 `PeakWeeklyNew` 的改動造成差異。
- **待裁示**：無（繼續觀察；新週期約 11-24 前後才能驗遮罩分支）。


## 2026-11-21 /game-fix --all 本輪記錄（只讀 log，未改程式；來源：NAS GF2_2026-11-20、本機 GF2_2026-11-21）
- 事實：11-20／11-21 四輪 `PeakWeekly_skip`（約 2.7～2.8 分），無重連迴圈；新週期約 11-24，到時看覆蓋層與存證截圖。

## 2026-11-24 /game-log-review gf2（預測，唯讀）
- 事實：11-24 早輪 `PeakWeekly_Start 07:08:24` → `PeakWeekly_skip 07:11:05`（2 分 41 秒，與 10-13 的 skip 同長），無迴圈、無 RebootRemote；同輪 log 沒有 `NewCycleOverlay clicked`。
- 推算（不是證據）：10-13 23:40 覆蓋層寫「13天17小時後重置」，每 14 天一期 → 下一期重置約 11-24 16:40 前後，今晚輪（約 18:39）是第一個可能遇到覆蓋層的輪次。
- 觀察判準：今晚 log 若出現 `NewCycleOverlay clicked` 且 PeakWeekly／PVP 不再停滯＝11-09 修法第一次 live 證據；若仍出現 15 分鐘迴圈或 RebootRemote，開新案（本 item 尚未修復，不稱已修復）。

## 2026-11-25 /game-log-review gf2（11-24 晚輪：新週期覆蓋層第一次實際遇到）
- 事實（`GF2_2026-11-24_Log.txt`）：晚輪 `19:40:26 PeakWeekly_Start` → `20:02:00 BackTitle_WhileForceBreak_Reboot` → `20:03:59 EnterGame_StartGame` → `20:06:47 PeakWeekly_skip`；Start→skip 共 26 分 21 秒（正常 2～3 分）。同輪 log 沒有 `NewCycleOverlay clicked`。
- 截圖：19:43 與 19:56 兩張畫面相同，停在「新週期開啟 13天21小時後重置」覆蓋層（週期起點約 16:40，與 11-24 預測一致）。
- 程式（`GF2.py` 現況，read-only 檢視）：覆蓋層處理 `gf2-pvp-newcycle-continue.png` 只在 `MissionPVPEnter()`；`PeakWeeklyEnter()` 沒有處理，所以這次卡在 PeakWeekly 進入階段，靠 15 分鐘 BackTitle 逾時＋RebootRemote 才復原。
- 同日第三輪（22:28 進遊戲）`23:01:52 PeakWeekly_Start → 23:04:52 skip`（3 分），沒有停滯；覆蓋層是否只出現一次沒有證據，不推論。
- 狀態：本 item 仍未修復。review 不改程式；修法走 `/game-fix`，使用者 2026-11-12 已裁示「先多拍證據」，這次留下的兩張截圖即該證據。建議（待使用者裁示，未實作）：`PeakWeeklyEnter` 比照 `MissionPVPEnter` 先看有無該覆蓋層、有就按「繼續」鈕（同一張 `gf2-pvp-newcycle-continue.png`、同一動作，不加新門檻）；依規則 6 另建 `PeakWeeklyEnterNew`。simply-check 自檢：這個做法沒有新增數字門檻或限制，來源是現成 `MissionPVPEnter` 同動作；實際是否同一張按鈕圖適用 PeakWeekly 覆蓋層，要 live 驗證（尚未驗證）。

## 2026-11-28 `/game-fix --all GF2` 處理（PeakWeekly 覆蓋層，不稱已修復）
- 證據判讀：兩次覆蓋層畫面（11-10 證據檔、11-24 截圖）都是「新週期開啟／XX 天後重置／獎勵已重置」，**畫面上沒有「點擊任意位置繼續」字樣**，所以 PVP 的 `gf2-pvp-newcycle-continue.png` 不適用；11-10 該覆蓋層擋了 15 分鐘無自行消失。覆蓋層出現位置：第一次 `PeakWeeklyEnter()` 之後、第二次 `PeakWeeklyEnter()` 的 `BackTitle()` 卡住。
- 新增（未接入）：樣板 `gf2-peak-newcycle-title.png`（由 11-10 證據截圖裁「新週期開啟」標題）、`PeakWeeklyEnterNew()`（進頁後若出現覆蓋層→記 `PeakWeekly NewCycleOverlay clicked`、點標題、前後各拍 `*_PeakNewCycleBefore/After.png` 存證）、`PeakWeeklyNew2()`（第一次進頁改用 New）。舊 `PeakWeekly`／`PeakWeeklyNew` 不動。
- Live 單跑 `PeakWeeklyNew2()`（無覆蓋層的日常路徑）：00:09:30 Start→00:15:42 `PeakWeekly_skip`→`ExitAPP`→鎖 00:18:07 刪除，函式本身沒壞。
- **未驗證（無法現在驗）**：覆蓋層分支（樣板是否命中、點標題是否真的能關掉都沒證據）；下個新週期約 2026-12-08 16:40 前後。因此**未接入主流程**，也不稱已修復。
## 2026-12-05 `/game-fix --all gf2`：覆蓋層版接入排程
- 使用者裁示（AskUserQuestion）：「現在就接上排程 (建議)」。主流程改呼叫 `PeakWeeklyNew2()`；舊版 `PeakWeeklyNew()` 保留，要退回改回那一行。
- 覆蓋層分支仍未 live 驗證（不稱已修復）。驗證點：2026-12-08 約 16:40 新週期後的晚輪。
- 預期：log `PeakWeekly NewCycleOverlay clicked`、`Detail` 有 `*_PeakNewCycleBefore/After.png`、PeakWeekly 段不出現 15 分鐘 BackTitle 重開。

## 2026-12-09 /game-fix --all gf2：覆蓋層分支已 live 驗證
- 12-08 晚輪 `19:53:31 PeakWeekly NewCycleOverlay clicked` → `19:56:01 PeakWeekly_skip`（2 分 30 秒，無 15 分鐘迴圈、無 RebootRemote）；存證 `Detail\195331_PeakNewCycleBef.png`／`195339_PeakNewCycleAft.png`。覆蓋層分支第一次 live 看到確認事件。
- 晉升進度（連續 5 排程日）以 `gf2/STATE.md` 晉升追蹤為準；覆蓋層只在新週期出現，其餘日靠 `PeakWeekly_skip` 正常時長作確認。

觀察檢查：起算=2026-12-11 天數=5 事件=PeakWeekly_Start

## 2026-12-13 /game-fix --all gf2
- 早輪 08:40:13 `PeakWeekly_Start` → 08:43:04 `PeakWeekly_skip`，正常。晉升觀察 3/5（observation-check），未滿。
