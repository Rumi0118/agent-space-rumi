# O1 findings（audit）—— 2026-10-26 晚班三個症狀

checked：S1=7、S2=20、S3=8（enumeration 見 `O1-enumeration.txt`，2026-10-26 23:17:09 實測，與 Contract 寫定值相符）。
補充證據：`O1-live-observation-2314-run.md`（23:13 這一輪的被動觀察＋截圖 `live_231756_local_screen_during_0113-run.png`）。
LOG＝`<DROPBOX-ROOT>\Game\Ankulua\0AutoLog`，SKL＝`...\Sikulix-new`。

## S2 的 20 張截圖分組
- Nikke 相關 8 張：195600_RebootRemoteByC、195621_1767841373487.p、195622_1767841388816.p、200225_BackTitleBreak、200229_RebootRemote、201736_RebootRemoteByC、201756_1767841373487.p、201759_1767841388816.p。
- GF2 相關 12 張（`GirlsFrontline*`，19:41:48～20:30:34）：與 Nikke 症狀的關係：**不能說**。

## Q1　17:46～19:41 遠端遊戲／遠端桌面為何不在
### 事實
- Nikke 最後一筆活動：`Nikke_2026-10-26_Log.txt` 17:45:46 `NikkeMissionFlowTest_End`（我的單跑；結束時遊戲開著，17:45:46 `nomore` 圖 exists）。
- 18:36:43 排程器同時觸發 GF2（PID 17196）與 Nikke（PID 15140）（`game-scheduler_2026-10-26_Log.txt` `[18:36:43] Triggered GF2` / `Triggered Nikke`）。Nikke 自 18:37:12 起每分鐘 `Semaphore detected, waiting`（共 64 筆，至 19:40:19）；GF2 先拿到 lock（18:38:11 `GF2_Start`、`RemoteRun_lock.txt created`）。
- **GF2 在 18:38–18:45 對遠端 PC 做了「Chrome 遠端桌面重新啟動」**：`GF2_2026-10-26_Log.txt` 18:38:36 `EnterGame_StartGF2Launcher` → 18:39:19 `EnterGame RebootRemote XXX…`（`utility.py:136`，在 `RebootRemoteByChrome` 點完 :130–:135 的重啟選單圖之後印）→ 18:44:23 `OpenRemote ClickRemote`（相隔約 5 分鐘＝`utility.py:138` `sleep(300)`）→ 18:45:25 `EnterGame_StartGame`。GF2 呼叫 `RebootRemoteByChrome` 的位置為 `GF2.py:74`（`1758330873564.png` 找不到時）、`:84`（`doubleClick game icon error`，tmp>12）、`:200`；18:38:36～18:39:19 之間 GF2 log 沒有 `doubleClick game icon error`，故走的是 :74 還是 :200 這份 log 無法區分（`:74` 沒有自己的 log 行）。
- GF2 18:38:11～19:40:49 持有 lock；19:41:02 Ankulua 取得、19:41:19 Nikke 取得（Nikke 與 Ankulua 的 `Semaphore released` 時間為 19:41:19／19:41:02）。
### 不能說
- 不能說 Nikke 遊戲在 18:39:19 之前是否還開著（17:45:46 之後到 18:39:19 沒有任何截圖或 log 顯示遠端畫面）。
- 不能說遊戲「就是被這次重啟關掉的」：只有「重啟發生在 17:46 與 19:41 之間」這個時間事實；遠端重啟之後遊戲是否自動開啟、當時遠端有沒有其他關閉動作，沒有證據。
- 不能說 GF2 為何走到 RebootRemoteByChrome（GF2 `StartGF2Launcher` 路徑的條件 `1758330873564.png` 找不到，或其他，log 沒有記）。
- 沒有證據：Ankulua／PokeCard／Bahamut 在此窗內對遠端做過任何事（PokeCard 最後一行 14:37:46、Bahamut 04:03:14，窗內無筆；Ankulua 窗內只有 Semaphore 與 19:41:03～19:41:13 一輪）。
### 證據遺失
- 17:46～18:39 遠端畫面（無截圖）；`method="exist"` 的失敗沒有截圖。

## Q2　19:42～20:18 兩輪 launcher 迴圈（RunCMD cmd 27 次）
### 事實
- 原始碼：`Nikke.py:93` `if (not exists("1722238017424.png"))` → `:100` `utility.RunCMD(r"C:\NIKKE_HMT\Launcher\nikke_launcher_hmt.exe",10)` → `:101` `common.pic_click("1722237985536.png", sec=10, method="exist", delay=2, click_away=True)`；失敗累計 tmp>12（第 14 次）印 `StartNikkeLauncher_WhileForceBreak`（`:104–:106`）。兩輪各 13／14 次與此相符（19:42:33～19:54:30 共 13 次＋19:55:29 break；20:04:05～20:17:04 共 14 次＋20:17:04 break）。
- `utility.py:105–:126` `RunCMD`：先 `pic_click("1734311968999.png", sec=60)`（該圖＝工作列**搜尋放大鏡圖示**，已開檔看過）→ 打字、Enter、`sleep(idle)`；結尾兩個 `exists(…,3)`：`1778741708239.png`（搜尋面板分頁列「全部／應用程式／文件／網頁／更多」）、`1783776995195.png`（面板右上角「… ─ ☐ ✕ 聊天」）找到即印 `RunCMD need check` 並點擊。**即 `RunCMD` 是把指令打進 Windows 搜尋框**。
- 10-26 晚班主 log 每一輪 `RunCMD cmd` 後都有 `RunCMD need check`（例：20:16:48 `RunCMD need check`；23:14:27 起同款，見補充證據）＝每輪按 Enter 後搜尋面板仍開著。
- 兩輪都沒有 launcher 圖出現（每輪 `1722237985536.png` Not Found）。Nikke 相關截圖僅有 RebootRemote 時的 195600／201736（遠端桌面乾淨）；**沒有任何一張是 `RunCMD` 之後的畫面**。
- 補充（23:13 那輪的被動觀察，非 19:42 那輪）：搜尋框文字為 `C:\NIKKE HMT\L\_ㄅ`、面板「找不到…對應的結果」、遠端輸入法「中」。
- 對照：17:32:32 `RunCMD cmd` 後 17:33:33 `StartNikkeLauncherEnter`（第 1 輪成功）。
### 不能說
- 不能說 19:42～20:17 兩輪的畫面也是這個樣子（沒有截圖）；不能說字被打亂的成因（輸入法、打字速度、其他）；不能說 17:32 與失敗輪差在哪；不能把兩輪「一輪 13 次、一輪 14 次」解讀成任何成因。
### 證據遺失
- 指令後畫面（19:42～20:17 全程）無截圖；`method="exist"` 失敗不留截圖。

## Q3　20:23:28 後第一個未印 log 的呼叫
### 事實
- 最後一筆 Detail log：`1730859087358.png` Not Found（`BackTitle` `Nikke.py:185`，20:23:28）。`:186` `common.pic_click("1730607207757.png", sec=0, method="exist", delay=2, click_away=True)` 無任何後續 Found／Not Found 記錄（`common.py:370–:383`：`exist` 分支不論找到與否都會寫一行 detail log，故 `:186` 的 `reg.exists(target, 0)` 沒有回來，或程序在 `:185` 與 `:186` 之間停止）。
- 23:02 觀察：java 18376 存活、5 秒 CPU 增量 0、累計 663 s 不動；`RemoteRun_lock.txt` 自 19:41:19 在；排程器每 5 分鐘 `Nikke skip: already running`。
- 20:25:43～20:30:34 Detail 仍有 5 張 `GirlsFrontline*` 截圖，GF2 三個 log（主／GF2／GF2Send）在 20:23 之後都沒有對應行，**產生者不明**。
- 原始碼層面可能阻塞位置（只是列舉，不是結論）：(a) `:186` 的 `reg.exists(target,0)`（SikuliX 螢幕擷取呼叫不返回）；(b) 擷取後 `_do_click` 的 `click()`／`sleep(delay)`（`common.py:319–:336`）——但 :186 沒有 Found 行，且 `exist` 分支先 click 後寫 log（:375–:376），故 `click` 阻塞在邏輯上無法排除；(c) 程序被外部因素凍結。
### 不能說
- **沒有執行緒傾印可用（程序已於 23:07 被終止），只能列原始碼層面可能性，不能斷言實際卡點**；不能說與 GF2 截圖有關；不能說與新函式有關。
### 證據遺失
- java 執行緒傾印；卡住當下的本機／遠端畫面；23:07 我終止行程與刪除 lock 前，未取任何診斷（使用者指示當下先停止）。

## Disposition（預寫，核對後不變）
| finding | disposition | 說明 |
|---|---|---|
| Q1 遠端遊戲為何不在 | defer | 有「GF2 18:39:19 重啟遠端」的時間事實，但遊戲重啟前是否開著、重啟是否為原因皆無證據；待使用者裁示要不要追 GF2 為何走到 RebootRemoteByChrome |
| Q2 launcher 不出現 | defer（O2 補單點畫面證據；23:13 輪已有被動觀察） | 成因不明 |
| Q3 20:23:28 後靜默 | defer | 無執行緒傾印；診斷（心跳／傾印）待使用者裁示 |
