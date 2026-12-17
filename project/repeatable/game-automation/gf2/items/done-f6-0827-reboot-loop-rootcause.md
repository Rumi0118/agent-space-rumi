# F6 — 08-27 零個 `GF2_End` + 6 次 `RebootRemote` 迴圈根因未查

**狀態**：待辦（open，優先度最高——唯一「系統實際壞掉」的訊號）
**發現日期**：2026-08-28

## 內容（原 `RESUME.md` F6 逐字保留）

GF2 log：**08-27 零個 `GF2_End` + 6 次 `RebootRemote`**；對比 08-19~08-26 每天 1~3 個 End、0~1 次 Reboot。從 06:17 `LivingRoom_Room end` 之後進入 `BackTitle_WhileForceBreak_Reboot` 迴圈（08:27/08:43/09:04/09:25）。

**disposition**：fix——根因未查，是下一步 #1。08-27 那次舊回歸是否已自行恢復，也未回頭查證（本次查證只看 09-07 起的新資料，見 [[done-f9-limitevent-noreward-0907]]）。

## 額外觀察（未列為獨立 finding）

- 08-28 log 中 06:13 的 `OpenRemote`/`EnterGame` 前面沒有 `GF2_Start`，不符合腳本流程；wiki 記載 GF2 排程 05:00，實際 06:13 才動。證據不足以下結論，查本項時一併看。

## 待處理

- 查 08-27 的 reboot 迴圈根因（唯一「系統實際壞掉」的訊號）
- 確認 08-28 09:14 那輪有沒有跑到 `GF2_End`

## 2026-09-27 補記：09-21／09-24 兩次新的重現，且找到具體的程式碼層級線索

**這是 08-27 之後同一種模式的第 2、3 次真實重現**（都是查 log 才發現，不是即時觀察到）：

**09-21**：`GF2_Start` 08:46:34，`GF2_End` 11:07:32（單輪耗時 2 小時 21 分，遠超正常的 1 小時內）。09:49:53、10:10:26、10:30:56、10:51:48 共 **4 次** `BackTitle_WhileForceBreak_Reboot` → `EnterGame RebootRemote`，每次間隔約 20~21 分鐘（跟 `BackTitle()` 自己 15 分鐘 timeout + 一些緩衝吻合）。

**09-24**：`GF2_Start` 05:52:00，`GF2_End` 07:57:01（單輪耗時 2 小時 5 分）。06:25:50、06:46:38、07:07:34 共 **3 次**同樣的迴圈。

兩次都最終自行脫困、正常跑到 `GF2_End`，沒有造成永久卡死，但單輪耗時是正常值（約 1 小時內）的 2 倍以上。

**新線索——`RebootRemoteByChrome()` 自己的復原序列每次都失敗**（`libs/utility.sikuli/utility.py:126-136`）：

```python
def RebootRemoteByChrome():
    common.CapturePic(str(time.strftime('%H%M%S'))+"_RebootRemoteByChrome")
    if (exists(img("1767841183440.png"))):
        common.pic_click(img("1767841183440.png"), method="wait", delay=5)
        common.pic_click(img("1767841317272.png"), method="wait", delay=5)
        common.pic_click(img("1767841352450.png"), method="wait", delay=5)
        common.pic_click(img("1767841373487.png"), method="wait", delay=5)
        common.pic_click(img("1767841388816.png"), method="wait", random_click=False)
        ...
```

**這 5 個 `pic_click` 呼叫全部沒有指定 `sec` 參數**——`common.pic_click()` 的預設值 `sec=0`，代表 `method="wait"` 實際上是「零秒等待」，等於完全沒有給畫面轉場/loading 留任何緩衝時間。查證 09-21／09-24 兩次事故的 `[pic_click][wait] Failed` 記錄，**每一次觸發 `RebootRemoteByChrome()` 時，這條鏈裡的圖片幾乎都會 Failed**（09-21 每輪 4 張全部 Failed，共 4 輪；09-24 每輪至少 2 張 Failed，共 2 輪核對到）——這代表**復原序列本身每次執行都沒有真正點完該點的步驟**，卻仍然繼續往下跑（`common.pic_click` 的 `wait` 分支 Failed 時只記 log+CapturePic，不會中斷函式執行，跟其他 wait-click Failed 的既有行為一致）。

**推論方向（尚未證實，需要更多樣本或畫面驗證）**：`WhileForceBreak_Reboot` 需要反覆觸發 3~4 次才能真正脫困，可能正是因為每次 `RebootRemoteByChrome()` 自己的點擊鏈都因為 `sec=0` 沒等到位而部分失敗、沒有確實執行完整個重開機流程，只能靠多次嘗試碰運氣才累積推進。這是**方法論3**（間歇性失敗優先假設精準度問題，但這裡的 `sec=0` 明確是時機類——完全沒有給等待時間，不是樣板圖裁切問題）的一個新案例：這五個呼叫全部補上非零 `sec`（例如比照同函式旁 `img("1767841183440.png")` 那次呼叫用 `sec=60`）是直接對症的候選修法，但**尚未動手**，需要先確認會不會影響其他呼叫這個函式的地方（`grep -rn "RebootRemoteByChrome"` 核對呼叫點）。

**額外發現：`common.CapturePic()` 的 `[Errno 13] Permission denied` 路徑拼接 bug，原本只在 Nikke 觀察到，這次確認 GF2 也會撞到**——`RebootRemoteByChrome()` 每次觸發都伴隨 `CapturePic_CapturePic Error: [Errno 13] Permission denied: '...\Detail\<HHMMSS>_D:\\Dropbox\\Imag.png'`（09-21 共 16 次、09-24 共 4 次），錯誤訊息裡的畸形檔名（把完整路徑當檔名拼接）跟根目錄 `TODO.md`「查 Nikke CapturePic 偶發路徑拼接錯誤」那筆 2026-07-28 記錄的症狀完全一致。這代表這是**跨腳本共用 `common.py`／`utility.py` 層級的既有 bug，不是 Nikke 專屬**——已知後果：`RebootRemoteByChrome()` 開頭那行 `common.CapturePic(str(time.strftime('%H%M%S'))+"_RebootRemoteByChrome")` 存證截圖本身也失敗了，導致這幾次事故完全沒有留下畫面證據可以回頭比對到底卡在哪個畫面。

**disposition**：仍是 open，但根因已經從「完全未知」推進到「有具體、可驗證的候選機制」。下一步建議：先確認 `RebootRemoteByChrome()` 的呼叫範圍（是否只有 GF2 用，還是 Nikke/PokeCard 也共用同一個 `utility.py` 函式），再決定要不要開 Contract 修 `sec=0`（跨腳本共用檔案，依 `agent/AGENT.md` 規則5 要先走 `commands/game-shared-change-guard.md` 協作流程）。

## 2026-09-27（續）：跨 session 協作討論——呼叫範圍確認 + 精確到「哪幾個呼叫點」的證據 + 與 Nikke 協調中

**呼叫範圍已確認**（`grep -rn "RebootRemoteByChrome"` 全 repo）：只有 `GF2.py`（3 處，line 74/84/154）跟 Nikke 系（`Nikke.py`/`NikkeArkCap.py`/`NikkeCheck.py` 各 1 處）呼叫這個函式，**PokeCard 沒有呼叫**（他們用的是同檔案裡另一個函式 `RebootRemote()`，走 `RunCMD()`+CMD 視窗那條路，不受這個 `sec=0` 問題影響）。

**問過 PokeCard 的意見**（跨 session 訊息）：他們指出兩個重點——
1. **不要因為看到 5 個呼叫都是 `sec=0` 就假設全部要修**——他們自己 `pokecard-personalenterlimit-enterbattle-zerowait` 那份 Contract 的判準是先有直接證據鎖定「具體哪一個呼叫點」才動手，且修法是幫該呼叫加**可選參數**、只在有問題的那個呼叫點傳新值，其他呼叫維持零差異
2. **Nikke 那個 session 剛好也在查同一支函式**——他們查的是函式跑完後 `sleep(300)` 為什麼一天燒到 4.3 小時（跟我這邊查的 5 個 `pic_click` 的 `sec=0` 是同一函式的不同段落），建議直接跟他們對範圍，不要分頭各自提修改

**依建議重新精確核對哪幾個呼叫點真的失敗**（不是「整條鏈都失敗」）：

| 呼叫點 | 目標圖 | 09-21（4 輪） | 09-24（2 輪） |
|---|---|---|---|
| call#1（門檻檢查） | `1767841183440.png` | 從未 Failed | 從未 Failed |
| call#2 | `1767841317272.png` | **4/4 Failed** | 0/2（沒失敗） |
| call#3 | `1767841352450.png` | **4/4 Failed** | 0/2（沒失敗） |
| call#4 | `1767841373487.png` | **4/4 Failed** | **2/2 Failed** |
| call#5 | `1767841388816.png` | **4/4 Failed** | **2/2 Failed** |

**call#4／call#5 兩次事故都 100% 失敗，是最一致的候選；call#2／call#3 只在 09-21 那次失敗、09-24 完全沒事，不是均勻分佈的問題**——這代表「全部 5 個都補 `sec`」的原始想法太粗，應該優先鎖定 call#4／call#5，call#2／call#3 的失敗可能是 09-21 那次更嚴重（4 輪都卡）的連帶效應，需要更多樣本才能確認是否也要修。

**已發訊息給 Nikke 那個 session**協調（cross-session 訊息，2026-09-27），附上這份精確數據，問他們：(1) `sleep(300)` 燒時間問題是否跟這幾個呼叫點卡住有關；(2) 他們有沒有觀察到同樣「call#4/#5 特別容易失敗」的模式；(3) 要不要由他們主導這支函式的修法（畢竟 `sleep(300)` 段落跟這 5 個 `pic_click` 都在同一個函式裡，分開修風險較高）。

**Nikke 回覆（同日，跨 session 訊息）——強力印證同一組候選，而且更極端**：
1. **確認有關**：`sleep(300)` 在 5 個 `pic_click` 全部跑完後才執行，**不管前面哪幾個 Failed 都照跑**（沒有提前中斷的判斷）——所以復原流程從沒有真正成功完成過，睡完 300 秒後外層迴圈發現還是沒進遊戲，只好再觸發一次，形成整天重演的迴圈。
2. **Nikke 這邊的分布更極端**：09-26/09-27 那輪 log，call#4（`373487`）／call#5（`388816`）**19 次觸發、19 次都失敗**（100%，兩者永遠成對出現）；call#2（`317272`）／call#3（`352450`）19 次裡只失敗 2 次（08:34、08:52 那兩輪）。跟 GF2 這邊「09-21 call#2/3/4/5 全失敗、09-24 只有 call#4/5 失敗」的方向完全一致——**call#4/#5 是兩支腳本共同的、幾乎必炸的那兩步**。
3. Nikke 額外發現：09-26 這 19 次橫跨 01:59~11:12，平均每 20-40 分鐘一次，**不是好幾次獨立事件，是同一個沒被解決的狀態整天被同一個迴圈重複重試**——call#4/#5 樣板圖比對從頭到尾沒成功過，可能才是「復原流程救不回來」的關鍵，不只是 CMD 視窗本身的問題。
4. **Q3（要不要由他們主導）他們沒有自行答應**——正確指出這會動到三支腳本共用的 `utility.sikuli`，跨專案分工決定應該讓使用者裁示，不是兩個 session 私下講定，會把這則討論彙整給使用者。

**兩支腳本獨立樣本互相印證，call#4/#5（`1767841373487.png`／`1767841388816.png`）是目前證據最紮實的候選**——GF2 6 輪中 6 輪失敗、Nikke 19 次中 19 次失敗，合計 25/25。call#2/#3 的證據薄弱很多（GF2 4/6、Nikke 2/19），不建議一起動。**修法方向與主導權都還沒定案，等使用者裁示**。

## 2026-09-28：查了 5 張樣板圖實際內容（方法論3要求），且 Nikke 回報他們的事故根因是帳號登出——GF2 是否同一根因待確認

**查看 5 張樣板圖內容**（不再只憑檔名猜）：call#1「返回箭頭」、call#2「按下 Ctrl+Alt+Del」文字、call#3「前進箭頭」、call#4「電源圖示」、call#5「重新啟動」文字——**這整條鏈是 Windows 遠端桌面的 Ctrl+Alt+Del 安全畫面流程，不是遊戲畫面**。這是系統固定 UI，不太可能是樣板圖過期/裁切不準（精準度類根因的典型特徵是遊戲畫面改版，這幾張系統圖沒有改版的理由）——**這點間接支持時機類假說**（電源選單渲染需要時間，`sec=0` 等不到），但沒有失敗當下的畫面截圖（`CapturePic` 因 Errno13 bug 存不下來），還不算方法論3要求的「直接證據」等級。

**Nikke 回報（跨 session 訊息）：他們 09-26/09-27 那次事故，使用者確認真正原因是「帳號被登出」，不是樣板圖精準度或 CMD 視窗問題**——不管怎麼重試都進不了遊戲，完整解釋了他們 19/19 全失敗＋整天空轉的現象，已結案（`../nikke/items/done-rebootremotebychrome-runcmd-cmdwindow-investigation.md`）。Nikke 建議 GF2 這邊也確認 09-21/09-24 是不是同一根因。

**核對 GF2 自己的兩次事故，發現兩個關鍵差異，不能直接套用同一個結論**：
1. **`RunCMD Fail` 次數不同**：GF2 09-21／09-24 都是 **0 次**（Nikke 09-26 是 33 次）——沒有 CMD 視窗消失的連帶現象。
2. **恢復模式不同**：GF2 的兩次都是 4 次左右 `RebootRemoteByChrome()` 觸發後**自行恢復**，緊接著正常繼續跑 `Market` 購買等後續任務（例如 09-21 10:51:48 最後一次觸發後，10:58:06 就正常記錄 `Market_Infobuy success`）——不是像 Nikke 那樣卡一整天、52 次觸發、需要人工介入。GF2 這兩次比較像「暫時性卡頓、幾次重試後自己通了」，嚴重度跟持續性都跟 Nikke 的模式不一樣。

**已回覆 Nikke**：告知這兩個差異，說明還不能確認 GF2 是不是同一個「帳號登出」根因，需要問使用者當時是否也有登出/重新登入的操作。**call#4/#5 的「精準度」假說尚未撤回，也尚未確認「帳號登出」適用於 GF2**——這是唯一使用者能回答的問題（log 查不出遠端機器當下的帳號登入狀態），已在對話中詢問。

## 追加（2026-10-06 補查）：10-05 晚上一次 15 分鐘 BackTitle 升級＋重開機（單次，5/5 重開機圖都找到）

`BackTitle_WhileForceBreak_Reboot` 的來源（`GF2.py:141-169`）：`BackTitle()` 迴圈跑超過 15 分鐘，先 `utility.RebootRemoteByChrome()`（內含 `sleep(300)`），回來之後才 `savelog 'BackTitle','WhileForceBreak_Reboot'`——所以這行的時間戳比實際重開機晚約 5 分鐘。

事實（2026-10-05 晚上那輪，21:10:10 啟動，22:36:16 正常 `GF2_End`）：

| 時間 | 事件 |
|---|---|
| 21:25:15 | 點 `1767585021413.png`（進休息室），之後 `exists("1767586701821.png",120)` 找不到 |
| 21:27:16 | `LivingRoom_Break room not enter`，接 `BackTitle()` |
| 21:27:21～21:41:58 | Detail log 每約 45 秒一圈 `OpenRemote already open`＋一整串 `exist` 探測（約 20 圈），標題畫面一直沒偵測到 |
| 21:42:45 | 自動截圖 `214245_RebootRemoteByC.png`（`runtime/evidence/2026-10-06-wait-click-fails/`）：遊戲內自由視角場景（左上 Esc／P／M、右上 F1~F7、左下 Tab／B 圖示），不是標題畫面，沒有 Windows 對話框 |
| 21:42:53～21:43:13 | `RebootRemoteByChrome()` 的 5 張圖（`1767841183440`／`1767841317272`／`1767841352450`／`1767841373487`／`1767841388816`）**全部 Found**，各約相隔 6 秒；21:43:13 同秒出現 `EnterGame RebootRemote XXX…`（印出位置沒查） |
| 21:48:15～21:48:16 | `BackTitle_WhileForceBreak_Reboot`（5 分鐘後），`OpenRemote ClickRemote` |
| 21:49:33～21:52:10 | `EnterGame_StartGF2Launcher`／`StartGame`／`Guild_Start`——恢復，之後整輪正常 |

跟既有記錄的 F6 事件（09-21、09-24，各 3~4 次重開機迴圈、`RebootRemoteByChrome()` 的 call #4／#5 幾乎每次 Failed）的差別（只列事實）：
- 這次**只升級了 1 次**就恢復，沒有迴圈；
- 5 張圖**全部 Found**，沒有 `wait Failed`、沒有 `RunCMD Fail`——對「`sec=0` 讓 call #4／#5 幾乎一定失敗」這個既有觀察是一筆反例（樣本只有這 1 次，不能據此推翻）；
- 觸發點是 `BackTitle()` 15 分鐘內沒有在遊戲內自由視角場景找到標題標記（為什麼卡在那個場景沒有證據），前一步 `Break room not enter` 見 [[todo-livingroom-break-room-not-enter-120s-wait]]。

這次沒有動 F6 的任何結論（`RebootRemoteByChrome()` 的 `sec=0` 與帳號登出疑問仍維持原狀）。


## 裁示結果（2026-11-09）
- 使用者裁示：「標成『無再現，封存』（Recommended）」→ 不再主動查，若再發生重新開案。待裁示已裁示；狀態改為 closed（無再現，封存）。

## 狀態更新（2026-11-09）
依使用者裁示標為「無再現，封存」：近期 log 無再現，不再追蹤；若再發生再開新 item。

## 裁示結果（2026-11-11（/game-fix --all 階段 B））
使用者選「全部改成 done，並把舊證據封存到 OldData (Recommended)」：本 item 改名 done-、舊證據依規則 9 封存；再現則重新開案。
