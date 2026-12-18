# PokeCard 運作細節（下次動手會用到的做法，不放 item）

> 規則出處：game-fix 規則 13（2026-11-27 使用者：「讓之後不管處理那個部分細節都要存到專案方便下次查詢」「要整理一份運作細節來記錄」）。
> item 只留事件過程；這裡記「怎麼做、怎麼驗證、樣板鎖定哪個對象」。

## 1. 廣告分頁（Google Play／MuMu商店／Chromium）關閉

### 樣板與鎖定對象（`PokeCard.py` `BackTitle` 的 `for _gp, _lbl in (...)` 迴圈）
| 樣板 | 對象 | 設定 |
|---|---|---|
| `1794220000001.png`（142x30） | Google Play 分頁（3 分頁寬度） | `similar(0.85).targetOffset(56,0)` |
| `1794220000002.png`（106x30） | Google Play 分頁（4 分頁寬度） | `similar(0.85).targetOffset(36,0)` |
| `1794220000003.png`（140x27） | MuMu商店 分頁 | `similar(0.80).targetOffset(56,0)` |
| `1794270000001.png`（140x27，2026-11-27 新增） | Chromium 分頁，寬版（icon＋「Chromium」＋✕，視窗約 x208–1193） | `similar(0.80).targetOffset(56,0)` |
| `1794270000002.png`（124x27，2026-11-27 新增） | Chromium 分頁，窄版（標題被截成「Chromiu」，視窗約 x240–1163） | `similar(0.80).targetOffset(48,0)` |
| `1794360000001.png`（114x27，2026-12-09 新增） | Google Play 分頁，更窄版（標題截成「Google P」，3 分頁、視窗約 x242–1160；`CloseAdTabNew()`） | `similar(0.85).targetOffset(45,0)` |
- 都是「icon＋標題＋✕」整段比對，✕ 靠 `targetOffset` 落點；不能用視窗相對座標，因為廣告分頁作用中時 MuMu 視窗會放大並位移（左窗約 x208–1193、y43–975，正常態為 R[442,26 516x965]）。
- 圖 `1794270000001.png` 取自 `hist_003923.png`（11-20 遊戲日 00:39 account2 的 Chromium 說明頁分頁）。

### 怎麼隨時開出一個 Chromium 分頁（測試用）
遊戲內 ☰（左窗約 abs (915,143)、右窗約 (1582,143)；相對視窗左上角 +473,+117）→ 選單「聯絡我們」（左窗約 abs (700,410)；相對 +258,+384）→ 開出 Pokémon 支援頁的 Chromium 分頁。分頁列變成「Android Device｜Pokémon C ✕｜Chromium ✕」。

### 驗證方法與判準
- 2026-11-27 live：樣板分數 0.94，落點在 ✕（668,67），分頁關閉、視窗回到 2 分頁；沒有 Chromium 分頁時 `pic_click` 回 None，不誤點。
- 窄版同一個畫面上：寬版樣板 None、窄版 1.0（互不誤命中）；窄版 live 點擊後分頁關閉。同一種分頁會因視窗寬度出現兩種版本，之後遇到別的分頁（Google Play 等）比對不到時，先看是不是又一個寬度變體。
- 單看一次「點到 ✕」不夠，最後交付版要用 `BackTitle` 在真的 Chromium 分頁下跑（見 §2 測試副本寫法）。
- 晉升追蹤：連續 5 個排程日（game-fix 規則 11）。

## 2. 測試副本（SikuliX 互動／單跑）的寫法與地雷
- 啟動（PowerShell，不能用 bash 的 `cmd //c`）：`Set-Location ...\Sikulix-new\SKL; cmd /c "...\SKL\runsikulix.cmd -r ..\<name>.sikuli > <out> 2>&1"`；PokeCard.bat 寫法同。
- 測試副本 = 複製 `PokeCard.sikuli` 全部 png ＋ `PokeCard.py` 的前 N 行（到 `STATUS_HANDLER` 結束）＋ 臨時 main；檔名改成 `<name>.sikuli/<name>.py`。
- 臨時 main 一定要：先 `Semaphore wait/lock` → `OpenRemote` → `DetectWindows`；`finally` 裡先 `ExitAPP` 有 region 的帳號、再 `Semaphore release`（規則 8(c)，2026-11-22 使用者：「沒有exitAPP 不能放鎖」）。
- 地雷：
  - `from sikuli import *` 蓋掉 Python 內建 `all()`／`any()`，臨時碼不要用。
  - 測試後 Chromium／廣告分頁殘留會讓 MuMu 視窗放大位移，`DetectWindows()` 存的舊 region 對不到 ✕，`ExitAPP` 會直接 `finish` 而沒有 `closeMUMU`（2026-11-27 實際發生，視窗被留在遠端桌面）。臨時 main 的 `finally` 要先關殘留分頁（寬、窄兩種樣板）、再 `DetectWindows()`、再 `ExitAPP`，最後才放鎖；放鎖後用截圖確認遠端桌面沒有殘留視窗。
  - 清殘留視窗的做法（2026-12-09 實跑）：拿鎖 → `OpenRemote` → `acc["region"]=Region(441,26,516,965)` 呼叫一次 `BackTitle`（關分頁）→ `acc["region"]=None` → `DetectWindows()` → `ExitAPP` → 截圖確認。
  - 「聯絡我們」開 Chromium 分頁可能超過 8 秒；測試碼要輪詢（每 3 秒看一次、最多 30 秒），不要只等固定秒數。
  - Jython 的 `open(f).read()` 不關檔，之後 `os.remove` 失敗（unknown error）；互動指令檔要自己 `close()`。
  - 指令檔連寫兩條會競爭刪除；一次只寫一條，等回覆再寫下一條。
  - `Remove-Item` 對不存在的路徑在 PowerShell 工具會被擋，不需要時直接略過。
- 啟動寫法：在 `SKL` 目錄下 `cmd /c ".\runsikulix.cmd -r ..\<名>.sikuli > out.txt 2>&1"`，`.\` 不能省（2026-12-08：省了會回 not recognized）。
- 排程器約每 5 分鐘（xx:x4:25／xx:x9:25）拉起 Ankulua 搶鎖：啟動單跑要先等鎖空（等待迴圈），不要看到鎖就放棄。

## 3. 清理
- 測試資料夾（`PokeCardAdTabTest.sikuli`、`PokeCardAdTabFinal.sikuli`）先複製到 NAS `<NAS-SMB>\OldData\game-fix\pokecard\`、核對後才刪本機（game-fix 規則 8b）。
- `0AutoLog\Detail\*_AdTab_*.png`、`*_AdFinal_*.png` 測試截圖刪掉。
- 做拉回動作的程式（2026-12-03 查）：`GameLogBridge_Pull`／`pull-scripts.ps1` 已於 11-27 停用，現在是 `game-scheduler.ps1` 的 `Invoke-SyncAndArchive`，每 5 分鐘一輪：Pull（`R:` → `D:`，`/E /XO`）、Push（`D:` → `R:`）。確認「沒有被拉回」要看 `0AutoLog\game-scheduler_YYYY-MM-DD_Log.txt` 刪除後有幾次 `SyncArchive job started`（12-03 刪完後 00:44–01:09 六輪，兩邊都沒有回來）。
- **只刪本機會被拉回來**（2026-11-27 實際發生，刪完又出現兩次）：當時是 `pull-scripts.ps1` 把 `R:\CloudData\ImageShare\Dropbox\Game` 以 robocopy `/E /XO`（不 purge）複製回 `D:\...\Game`，而 `R:` 鏡像上有測試資料夾，本機刪掉後下一輪又被拉回。清理要**同時刪 `R:\CloudData\ImageShare\Dropbox\Game\Sikulix.dota.v1.4\Sikulix-new\<測試資料夾>` 與本機 `D:` 那份**（NAS 封存核對後才刪），並過幾分鐘再確認兩邊都沒有。
- 2026-12-05 又發生一次：15:00:40 只刪本機，15:04:26（`SyncArchive` 起跑 1 秒後）整夾與 32 張 `Detail` 截圖被拉回；15:33 兩邊一起刪。
- 測試資料夾放 `Sikulix-new\` 底下會被 push 到 `R:`；下次測試完要照上面兩邊都清。

## 4. log 判讀（2026-12-02 review 整理）
- log 最新行在檔案最上方（`tac` 後才是時間順序）；一個檔＝一個遊戲日（14:00 換日），同一檔可能含我自己的測試單跑，看 `Exception` 前先分清是哪一輪。
- 主 log 找不到的點擊要看 `Detail\PokeCard_YYYY-MM-DD_Log.txt`：`pic_click` 預設 `exist` 法的 `Found` 只寫在 Detail log，且點的是樣板命中範圍內的隨機點，不記座標。
- 數命中次數時 `Found: X` 會連 `Not Found: X` 一起算到，要用 `\] Found: X`。
- 「要送出『謝謝！』嗎？」確認框的灰色 X 和郵件面板的 X（`1778061107345.png`）是同一種（比對 0.981／0.987）；`PassClick` 會點「謝謝！」。見 item [thanks-dialog](../items/todo-mail-receive-thanks-dialog-judged-as-mail-panel-20261202.md)。
- 2026-12-05 起 `OpenMailPanel` 的 check 排除這個框（`agent/PROJECT.md` §1）。過去 564 張已存截圖：`1782815938424.png` ≥0.9 的 13 張全是確認框。
- `Detail\` log 的 `Save Region` 可能是 `PinWindow` 釘位前的偵測值（超出 440±5／1114±5），要看後面有沒有 `PinWindow OK`。
- `click_all` 的 log 行沒有帳號標籤，要靠前後分段的帳號行（`<帳號> run`／狀態行）歸屬。
- 領取成功截圖名稱：`DGDone`（每日領取）、`DRClaim`（每日獎勵）、`MRDone`（信箱）。
- `ClaimAllMail fail` 之後約 3 秒直接結束，可能是 FLOW 最後一步 `check` 已成立的正常路徑（`agent/PROJECT.md` §10），先看截圖再判斷。
- 人工監看加手動截圖是已知踩雷：會搶 `Detail` log 的寫入鎖、可能把遠端桌面焦點移走而截到本機桌面；用腳本的 `CapturePic`。
- 每日領取贈品：step2 樣板 `1780563002355.png` 和商店「每日禮物」區塊同圖樣，單獨 `Found` 不能證明確認框出現；已兌換狀態本來就沒有「免費」鈕，等約 73 秒是既有行為。來源 `../items/todo-dailyget-claim-gift-step3-fail-but-done-logged.md`。
- 本機滑鼠被鎖的症狀：`SetCursorPos` 回 False、`checkMousePosition` 警告、前景是 `remoting_desktop` 而點擊沒送達。
- friend_click 點擊到下一頁出現：12 個 log 日成功的最長 17 秒（社群）／13 秒（他人的收藏），失敗一律 90–91 秒；數字與限制見 item [friendclick](../items/todo-friendclick-slow-efficiency-measurement.md) 2026-12-02 節。

## 5. 視窗釘位 `PinWindow`（邏輯見 `agent/PROJECT.md` §3）

- 單跑驗證寫法（2026-12-03 用過，依 §2 做測試副本）：`ExitAPP` 已開的視窗 → `EnterGame()`（走啟動後釘位）→ `DetectWindows()` → 對每個帳號 `dragDrop` 標題列（`region.x+200, region.y+25`）故意拖歪（account1 +40、account2 −50）→ `PinWindow()` → `DetectWindows()` 印 x → `finally` 裡 `ExitAPP` 兩帳號後才放鎖。判準：log 有 `try 1` 與之後的 `OK`，x 在 440±5／1114±5，拖歪與拖回各截一張圖核對。
- `DetectWindows()` 只在比對到視窗時寫 `region`，視窗關掉後**不清空**。`ExitAPP` 之後 log 印出的 region 是舊值，視窗是否真的關了要看截圖。依程式碼，`PinWindow: <帳號> window not found` 只有在 `region` 從沒被設過時才會出現。
- 拖不動的案例（2026-11-26 08:36–08:37，記在 `PokeCard_2026-11-25_Log.txt`）：account2 `try 1 x=1182 dx=-68` 之後兩輪共 6 次都停在 `x=1046` → `FAIL`，流程照常往下、當天仍打滿。原因不明（沒有當下截圖）。再出現時先截下視窗畫面再判斷，要改機制才走 `/game-fix`。

## 6. friend_click（`ProcessFriendQueue`）運作（2026-12-04 查）

- 做的事：在「他人的收藏」頁的卡片列按讚（`1780562428575.png`），拖一次往右捲，一輪 3 次拖曳，兩帳號交錯。
- 成功出口兩個（`_process_friend_queue`，2026-12-05 接入、12-15 正名）：①到底：拖曳前後用 `ListSnap`／`ListMoved` 比卡片列，**連續 3 次沒變**（使用者裁示）就回 `True`，log `friend_click list end at drag <n>`，次數存 `acc["fc_still_count"]`，`_dropdown_page`（重新進頁、列表回起點）歸零；②保底：原 `fc_dragged_total > 40`。約 21 秒／次拖曳。
- `click_all` 的命中數整段幾乎恆為 4 of 4，不能拿來判斷到底；這一段不截圖。
- 清單有右端（使用者 12-04 目視）。12-05 量測：account1 第 21 次、account2 第 19 次是最後一次有移動；account1 第 1 次拖曳沒動（單次沒動不能當到底）。詳見 item [detect-list-end](../items/done-friendclick-detect-list-end-20261204.md)。

## 7. 遠端筆電離線／遠端沒連上的判斷（2026-12-05）
- `utility.OpenRemote()` 在目標電腦離線時照樣 `OpenRemote Click-ASUS-BX303U` 並回 True（清單樣板 `Enter_chrome_BX303-1.png` 對灰色離線列也命中）。**這行 log 不代表連上。**
- 臨時 main 要判斷有沒有連上：`OpenRemote()` → 等 15 秒 → 截圖 → `exists(utility.img("Enter_chrome_BX303-1.png"), 0)` 仍為真＝沒連上，`CloseRemote` 後記 `NOT_CONNECTED`，不可往下把「偵測不到 MuMu 視窗」當成清理完成。
- 離線的畫面證據：CRD 清單列為灰色、右側「上次上線時間」。`ping` 主機名稱解析不到，不能當依據。
- 停在裝置清單頁的自動重連（2026-12-05 接入）：`BackTitle` 開頭呼叫 `RemoteListReconnectNew()`，清單樣板在畫面上就記 `RemoteListReconnectNew device list -> OpenRemote`、截圖 `CrdList`、`utility.OpenRemote()`；不 return，原 15 分鐘階梯照舊。只管清單頁，本機桌面畫面沒有清單列、不在範圍。筆電離線時會點到灰色列（沒反應）。
- 遠端桌面視窗被蓋住（2026-12-06 接入）：遠端桌面是自己一個視窗、工作列有自己的圖示。`Game_run` 每圈呼叫 `CrdFrontNew()`：標題列按鈕（`utility.img("1753932378459-1.png")`）不在畫面上 → 截圖 `CrdCovered`、點工作列圖示（`utility.img("Enter_chrome_icon-1.png")`）→ 回來就記 `CrdFrontNew back on screen=1` 並接 `RemoteListReconnectNew()`。蓋住期間 `battle` 狀態看不到遊戲，點擊與 ESC 會打進蓋住它的視窗（12-05 實例）。每圈只查一次，長步驟中途蓋住要等該步驟結束。
- 共用庫已有離線樣板 `libs\utility.sikuli\RemoteOffline.png`（`RebootRemoteByChrome` 在用；本專案還沒拿它做過比對驗證）。
- 清理探針：`Sikulix-new\PokeCardCleanup.sikuli`（約 30 秒；連上時對偵測到的帳號 `ExitAPP`）。

## 8. 單跑沒結果就停掉時先查桌機電源（2026-12-05）
- 症狀：單跑 log 停在中途、沒有例外、沒有 `DONE`、鎖檔留著。
- 查法：`Get-WinEvent` System 記錄的 id=1074（關機／重開要求）與睡眠／喚醒事件，對照 log 最後一行時間；排程器會記 `Orphan lock cleared`。
- 中斷代表沒跑到 `ExitAPP`，要另外確認遠端 MuMu 視窗有沒有殘留。

## 9. 標題畫面點擊 `TitleTap`（2026-12-05；2026-12-15 晉升正名，原名 `TitleTapNew`）
- `1790755161824.png`（「≡」）+ `targetOffset(-216,394)`：標題畫面的「≡」在 y=141，偏移後點「點擊畫面開始遊戲」；首頁導覽列右端也會命中（y≈959），偏移後 y≈1353 在螢幕外。
- 現行做法：偏移後的目標 y 小於 `SCREEN.getH()` 才點。
- `outside any screen` 只印在 SikuliX 標準輸出（排程輪是 `0AutoLog\PokeCard_launch_output.txt`），主 log 看不到。
- 第二下 `1790755102280.png`（點不到且目標在螢幕內才記 `BackTitle ad found`）與第一下之後的 0.5 秒等待，是沿用改版前 `BackTitle` 原本就有的行：舊行為 `pic_click` 命中 → `pic_click("1790755102280.png")`，`pic_click` 預設點後等 0.5 秒。原始碼副本：`<NAS-SMB>\OldData\game-fix\pokecard\2026-12-05\PokeCardFcEndTest.sikuli`。
- 與舊行為的差異：第一下目標在螢幕外時，第二下仍會找一次（舊版該情況不會走到第二下）。

## 10. 清單滾輪有時沒作用（2026-12-06）
- `WheelToTarget` 的滾法（游標移到清單列後 `WHEEL_DOWN 1`）有時清單完全不動：同一晚 4 次不動、之後同樣做法 1 次立刻捲動。成因未查明。
- log 的 `WheelToTarget list end without target` 實際意思是「清單沒動且目標不在畫面」，不保證真的到底；之後 `run_flow` → `BackTitle` 重開再試，是設計中的復原路徑。
- 查滾輪問題用清單區前後截圖比對（矩形同 `ListSnap`：`region.x+30, region.y+400, w-60, 340`）；歷史數字見 item `todo-runpool-random-wheeltarget-level-loop-borderline-match-20261113`。

## 11. 遠端機跳出 Windows 設定畫面（2026-12-06）
- 遠端機（ASUS-BX303U）的 Windows「讓我們完成裝置設定」類畫面：已用 reg 值關閉，值與寫入紀錄見 `../../nikke/runtime/OPERATION-DETAILS.md`（搜 `ScoobeSystemSettingEnabled`）。
- 仍跳出時：先點「繼續」再點「取消」（使用者提供的做法）。

## 12. 啟動遊戲前先確認遠端在畫面上 `LaunchAccountNew`（2026-12-08）
- `utility.RunCMD` 自己找搜尋圖示（`utility.img("1734311968999.png")`，等 60 秒）；遠端桌面不在畫面上時只會記 `RunCMD Fail`。
- `LaunchAccountNew(name)`（`EnterGame` 兩個啟動點）：`Remote_ready`（圖示不在 → 截圖 `LaunchNoRemote`、`utility.OpenRemote()`、log `RemoteReadyNew search icon=`）→ `Launch_cmd`（視窗已偵測到就不重送）。遠端本來就在畫面上時不會有 `RemoteReadyNew` 行。
- 共用的 `utility.py` 沒有改。

## 13. 錯誤框清單 `ERROR_DIALOG_PAIRS`（2026-12-08）
- `PokeCard.py` 一份「（文字樣板, 按鈕）」清單：配對錯誤、連線錯誤、帳號在其他裝置登入、上次對戰未結束。`BackTitle` 與 `handle_battle_new2` 共用；新錯誤框加在這裡，兩個狀態都吃得到。
- 12-05 來源截圖離線比對（門檻 0.85）：連線錯誤文字 1.000、重試鈕 1.000／0.977、配對錯誤文字 1.000。
- 錯誤框沒辦法隨時重現，live 只能等自然出現。

## 14. 進對戰失敗的復原 `EnterRecover`、Play Games 取消 `PlayGamesCancelNew`（2026-12-08）
- `PersonalEnterSelfPVP` 的 recover：對戰分頁已亮（`nav_battle_selected.png` 0.90）且畫面沒有 `1789122209416.png` → 留在原頁（log `EnterRecover: battle tab selected, keep page`），超過 `BACKTITLE_TIMEOUT` 或其他情況走原本的 `BackTitle`。12-08 看過的 9 張失敗截圖裡 8 張是對戰分頁還在載入。
- 「建立 Play Games 個人資料」框：`BackTitle` 在點標題前呼叫 `PlayGamesCancelNew(acc)`，只按取消；**不可按「登入帳戶」**。
- `common.pic_click` 的 `method="find"` 只找不點，要點用 `"wait"`／`"exist"`。

## 15. 自打開戰要確認按鈕消失 `PressBattleBothNew`（2026-12-15）

- 兩邊 ready 後 `click_all` 按「對戰！」，再確認兩個視窗的「對戰！」鍵（`1778060103485.png`）都消失，才轉 `battle`。
- 沒消失：log `battle self start not registered`，維持 `battle_self_ready`，下一輪兩邊一起再按；超過 `BATTLE_FORCE_TIMEOUT` 走 `battle self start timeout -> STATUS_HOME`。
- 只按到一邊時：被按的視窗顯示「正在尋找對戰對手」，另一邊仍有「對戰！」，重按剩下那顆就會開打。
- FLOW 兩步的 `check` 固定 False（每次先按再確認），所以開戰前 log 會有一行 `unknown stage`，屬正常。
- 依據與單跑紀錄：[item](../items/todo-selfpvp-battle-start-click-not-registered-20261213.md)。

## 16. 收信好友卡片、私人房停等、每日領取截圖（2026-12-15）

- `_claim_all_mail_new`：畫面出現好友卡片（`1780456418811.png` 0.90）就按 X（`1778061107345.png`），log `mail_receive friend card -> close`。live 尚未遇到。[item](../items/todo-mail-receive-thanks-dialog-judged-as-mail-panel-20261202.md)
- `EnterBattleSelfNew`：已在私人房（`pvp_private_room_header.png`）就停等回 False，log `EnterBattleSelfNew: private room shown, stop waiting`；12-15 單跑兩帳號都看到。[item](../items/todo-enterbattle-fail-family-merged-20261110.md)
- `_claim_free_gift`：領完回標題前截 `<帳號>DGDone`，排程輪真的領到時才會出現。

## 17. 促銷包裹滑開 `MailPackSwipeWideNew`（2026-12-15）

- `handle_mail_receive` 看到包裹字樣就呼叫。state flow 兩步：`Pack_drag`（視窗相對 68→450 的 `dragDrop`）、`Pack_wide_drag`（偶數次且字樣仍在：30→490 分 10 段拖）。
- 包裹左右緣在視窗相對 68～71／450～454（12-15 量測）。舊拖曳起終點剛好壓在兩緣上，所以備援拉到包裝外。
- 兩次都沒開走既有 `PACK_STUCK_SEC`（3 分鐘）→ `RecoverAndRetry`。
- 驗證看 log：`MailPackSwipeNew try 2 stepwise x 468->928`（account1）／`x 1144->1604`（account2）`pack text still=`。新版尚未在實際包裹上跑過。
