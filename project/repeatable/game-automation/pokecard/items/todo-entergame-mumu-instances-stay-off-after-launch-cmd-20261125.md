# TODO — 11-25 晚間 random 補打：EnterGame 打了啟動指令但 MuMu 兩個裝置一直「未開機」，約 2 小時沒有任何一場（2026-11-26 review 發現）

> 一個症狀一個 item。同一晚、同一段時間還有別的事（Nikke 殘留視窗、`1794220000003.png` wait-Failed、`RunCMD Fail`），**各自只記事實，不代表有因果**；`RunCMD` 語意見下方「事實 4」。

## 目標對應
維護 PokeCard 點擊腳本、追蹤 log 的 fail／異常，直到兩個帳號的每日任務都收完 → 這段是 `daily_reward` 偵測到之後的 `random` 額外補打（事實 1）。

## 2026-11-26 /game-log-review pokecard（只記錄，未改程式碼）
### 事實（log：`PokeCard_2026-11-25_Log.txt` 21:08:02–23:08:01；排程：`game-scheduler_2026-11-25_Log.txt`）
1. **這輪是 `daily_reward` 已完成後的額外 run**：21:08:02 `daily_reward … detected` → `RunPoolNew START target=random win_target=20`（`PokeCard.py` 1937–1953 的「每日完成後」分支）。21:07:43 排程 `Triggered PokeCard (PID=15204)`（手動觸發，PokeCard 只有手動）。
2. **時間線（`EnterGame` 全程沒有走到第一場）**：
   - 21:09:11 launching account1 → 21:09:12 `RunCMD cmd: …MuMuNxMain.exe -p jp.pokemon.pokemontcgp -v 0`；21:11:08 account2（`-v 1`）。
   - 21:23:22 `EnterGame retry missing: ['account1','account2']`（約 12 分後），再打兩次指令；21:32:23 `EnterGame fail`。
   - 21:33:26 第二輪 launching → 21:47:35 retry missing → 21:56:39 `EnterGame fail`。
   - 21:57:13 第三輪 launching，**21:58:13、21:59:21 兩次 `RunCMD Fail:`MuMuNxMain…`**，21:59:32 `OpenRemote Click-ASUS-BX303U`；22:09:43 retry missing，22:18:43 `EnterGame fail`、`EnterGame fail x3 -> RebootRemote`。
   - 22:18:46 `RunCMD cmd: C:\Tools\Reboot.bat`，22:24:10 `EnterGame Reboot.bat`；之後 account2／account1 `home timeout -> recover` → `BackTitle WhileForceBreak_Reboot #1` → **22:25:17、22:26:32 兩次 `RunCMD Fail:C:\Tools\Reboot.bat`**、`CloseRemote fail`；22:27:05 `OpenRemote Click-ASUS-BX303U`、22:27:39 又一輪 launching。
   - 22:41:47 retry missing → 22:50:47 `EnterGame fail` → `WhileForceBreak_Reboot #2`，22:50:54 `RunCMD cmd: C:\Tools\Reboot.bat`→ 22:56:18 `EnterGame Reboot.bat`；22:57:27 `RunCMD Fail:C:\Tools\Reboot.bat`、22:57:36 `CloseRemote fail`；22:58:12 `OpenRemote Click-ASUS-BX303U`、22:58:43／23:00:40 又一輪 launching（23:00:41 `RunCMD cmd … -v 1`）。
   - **23:00:41 之後 log 沒有任何行，直到排程 23:08:01 `Stop-GameScripts: killed 8 process(es), semaphore cleared`**（約 7 分 20 秒空白）。
3. **畫面證據（`Detail\`）**：`213522_account1EnterLa.png`（21:35）遠端桌面上 MuMuPlayer 多開管理器開著，**裝置 #0、#1 都顯示「未開機」**；桌面背景還有一個 NIKKE 視窗停在「正在登入遊戲…」。`230039_account1EnterLa.png`（23:00，第二次 `Reboot.bat` 之後）：桌面乾淨（沒有 NIKKE 視窗），MuMuPlayer 管理器開著，**#0、#1 仍都「未開機」**。對照成功啟動（11-26 08:31，`083148`）：管理器開著、#0 載入中。
4. **`RunCMD`／`Reboot.bat` 的 log 語意（讀 `libs\utility.sikuli\utility.py:112-133` 確認）**：`RunCMD(cmd, idle)` 先在遠端畫面找 CMD 視窗樣板 `1734311968999.png`（相似度 0.85、等 60 秒）；找到才印 `RunCMD cmd:` 並打字，找不到印 `RunCMD Fail:`。所以 `RunCMD cmd:` 只代表「找到 CMD 視窗並打了字」，不代表指令在遠端執行成功。`RebootRemote()`＝`RunCMD("C:\Tools\Reboot.bat",300)` → **無條件**印 `EnterGame Reboot.bat XXXX…` → `CloseRemote()`。所以 22:24:10、22:56:18 兩行接在 `RunCMD cmd:`＋300 秒等待之後；22:25:25、22:26:40、22:57:35 三行緊接在 `RunCMD Fail:`（22:25:17、22:26:32、22:57:27）之後約 8 秒，那三次 `Reboot.bat` 根本沒打進遠端 CMD。log 上「有打字的 `Reboot.bat`」只有 22:18:46 與 22:50:54 兩次。
5. **對照（log 直查）**：同一個遊戲日檔（`PokeCard_2026-11-25_Log.txt`）內，08:36:21 `EnterGame OPEN 394s`、14:26:31 `EnterGame OPEN 272s` 都成功；`EnterGame fail` 只出現在 21:32:23、21:56:39、22:18:43、22:50:47 這輪。`PokeCard_2026-11-26_Log.txt` 只有 16:09:35 `EnterGame OPEN 148s` 一行 OPEN、0 行 `EnterGame fail`。
6. **同一輪的其他畫面事實**：21:32:35／21:32:48 log `PinWindow: account1 window not found`／`account2 window not found`，與 213522 截圖「#0／#1 未開機」同一時段。其餘（NIKKE 視窗蓋住遠端桌面、本機桌面截圖、`1794220000003` wait-Failed）見 [mumu-store](todo-mumu-store-window-covers-account2-startup-reboot.md) 2026-11-26 補。

### 未查證（log／截圖沒有證據的項目，只記狀態）
- MuMu 一直未開機的原因、NIKKE 視窗是否為原因（21:35 有、23:00 沒有，兩時間點裝置都「未開機」）、`RunCMD Fail` 為何間歇出現、23:00:41→23:08:01 空白的原因、兩次有打字的 `Reboot.bat` 是否真的重開機、遠端機當下的 `MuMuNxMain.exe` 行程與 MuMu 管理器狀態（log 沒有）：都未查證。
- 與 [first-launch-no-window-12min](todo-entergame-account2-first-launch-no-window-12min.md)（10-06，單一帳號、第二次啟動成功）是否同機制：未查證。
- 沒有任何修改，不是已修復。

## simply-check 紀錄
- 2026-11-26 第一次（fresh 唯讀 subagent）：`simply-1 | no | … | deviation: (1) 「見規則：不動其他遊戲持鎖時的遠端畫面」「需要先確認鎖空」沒有出處；(2) 「不新增程式機制…」是 agent 自加的負面聲明；(3) 「不能說」7 條除規則 2、3 外沒有出處且與事實重複`
- 2026-11-26 處理：刪「鎖空」字句與「不新增程式機制」；「不能說」節改為「未查證」節。
- 2026-11-26 第二次（fresh 唯讀 subagent）：`simply-1 | no | … | deviation: (1) 「待裁示」整節——使用者已裁示刪掉待裁示段（requirements-raw.md:288、:511），「若再出現且證據足以指向機制」是 agent 自加條件；(2) 「缺的資訊」的觸發條件／現場查證步驟沒有出處，可併入未查證；(3) 標題「累計 1 次」無出處`
- 2026-11-26 處理：刪「待裁示」節；「缺的資訊」併進「未查證」一句；標題與 STATE 列刪「累計 1 次」。
- 2026-11-26 第三次（fresh 唯讀 subagent）：`simply-1 | no | … | deviation: (1) 「目標對應」中「沒有影響每日任務，但佔住遠端機與鎖約 2 小時」是 agent 自下的影響判斷；(2) 事實 6/7/8 是別的症狀／與 mumu-store item 重複；(3) 事實 9 與事實 4 重複`
- 2026-11-26 處理：刪影響判斷；事實 7（之前的 Nikke）刪除、事實 8 縮成指標；事實 9 併入事實 4。
- 2026-11-26 第四次（fresh 唯讀 subagent）：`simply-1 | no | … | deviation: (1) 「目標對應」宣稱兩帳號每日任務已收完，指向的 STATE 列不存在，README 目標句才是出處；(2) 事實 6（Nikke／Ankulua 等鎖）是其他遊戲狀況，應分開記`
- 2026-11-26 處理：「目標對應」只留目標句與事實 1 指標；刪事實 6（等鎖），事實 7 改為 6。
- 2026-11-26 第五次（fresh 唯讀 subagent）：`simply-1 | no | … | deviation: (1) 事實 2 的「包含 PokeCard、Nikke、Ankulua 的 java 與其他行程」無出處且與「明細沒有記」矛盾；(2) 「可能是使用者按 tray Stop」是推測，已被未查證節涵蓋；(3) 對 mumu-store 的指標重複`
- 2026-11-26 處理：三處皆刪／合併（只留 `killed 8 process(es)` 與空白時間；指標只留事實 6 一處）。
- 2026-11-27 第七次（fresh 唯讀 subagent，審 PROJECT.md 第 5 節＋兩個 item 的 2026-11-27 補）：`simply-1 | no | … | deviation: (1) 「推薦（待使用者裁示…）」的「待裁示」標記無出處；(2) 「只列證據，不加限制條件」是無出處的負面聲明；(3) 使用者原話與桌面圖示、OPEN 秒數在三處重複；(4) 2026-11-27 原話未寫入 USER-PROMPT.md`
- 2026-11-27 處理：(1)(2) 改標題；(3) 原話與桌面圖示只留 PROJECT.md 第 5 節＋USER-PROMPT.md，item 改為指標，OPEN 秒數只留本 item；(4) 原話補進 `pokecard/USER-PROMPT.md`。
- 2026-11-27 第八次（fresh 唯讀 subagent，修後）：`simply-1 | no | … | deviation: (1)(2)(3) 本 item 查證 1／2 與未查證和 PROJECT.md 第 5 節重複；(4) OPEN 秒數在 mumu-store 表格重複；(5) PROJECT.md「log 上的關分頁紀錄」逐日清單與 mumu-store item 重複`
- 2026-11-27 處理：本 item 只留 OPEN 秒數與 11-25 原因未查證，其餘改指標；PROJECT.md 關分頁紀錄改指標；mumu-store 表格與推薦的秒數改指標。
- 2026-11-27 第九次（fresh 唯讀 subagent，修後）：`simply-1 | no | … | deviation: (1) PROJECT.md「log 上的關分頁紀錄」指標指向不存在的逐日清單；(2) mumu-store 表格「Google Play 關分頁自 11-09 起幾乎每天有紀錄」無出處且與同檔 11-15 更正（11-11～11-14 為 0）矛盾；(3) 「143325 是 11-03 的圖」排除說明無出處`
- 2026-11-27 處理：刪 PROJECT.md 該 bullet；表格改成已核對的日期（11-09 ×3、11-10 ×1、11-21 ×2、11-11～11-14 為 0）；刪排除說明。
- 2026-11-27 第十次（fresh 唯讀 subagent，修後）：`simply-1 | no | … | deviation: (1)(2)(3) 兩個 item 內純指標的「使用者原話」小節與「本 item 不重複」句可刪；(4) PROJECT.md「管理器開著不代表遊戲開成功」是 agent 自下推論，無出處`
- 2026-11-27 處理：四處皆刪（兩個「使用者原話」指標小節、「本 item 不重複」句、PROJECT.md 該推論句）。
- 2026-11-27 第十一次（fresh 唯讀 subagent，修後）：`simply-1 | no | … | deviation: (1) 三種做法表第 3 列「第二分頁自己也有 ✕，點錯會關掉遊戲」無樣本無原話；(2) PROJECT.md「尚未實作、尚未裁示」是待裁示標記變形；(3) 本 item 2026-11-27 補與 11-26 節重複；(4) PROJECT.md「蓋住的是作用中分頁」由兩樣本歸納成通則`
- 2026-11-27 處理：(1)(2) 刪；(3) 刪重複句；(4) 小標改「視窗尺寸兩筆樣本」。
- 2026-11-27 第十二次（fresh 唯讀 subagent，修後）：`simply-1 | no | … | deviation: (1) 三種做法表第 3 列「視窗開商店分頁會從直向變橫向、第二分頁位置跟著移動」是兩筆樣本歸納的通則，其中 11-21 那筆視窗沒變大；(2) 本 item「11-25 晚間…見上面 11-26 節」是純指標；(3) PROJECT.md:79 兩條 bullet 黏在同一行`
- 2026-11-27 處理：(1) 該列改「無」；(2) 刪該指標；(3) 拆成兩行。
- 2026-11-27 第十三次（fresh 唯讀 subagent，修後）：`simply-1 | no | … | deviation: (1) PROJECT.md 第 5 節「視窗尺寸兩筆樣本」與「第三分頁看過三種」兩段重複廣告 item 事實 A／B（常駐文件與 item 各存一份）；(2) 廣告 item 三種做法表第 3 列「無｜無｜無數據」三格空欄可合併`
- 2026-11-27 處理：(1) PROJECT.md 兩段刪，改指向廣告 item「2026-11-27 補」節事實 A／B；(2) 第 3 列改「沒有程式也沒有樣本」一格。
- 2026-11-27 第十四次（fresh 唯讀 subagent，修後）：`simply-1 | no | … | deviation: 「程式現況」同一組事實在三處各寫一份（PROJECT.md:83、廣告 item 三種做法表「程式現況」欄、事實 B 末句）；PROJECT.md:79 的 11-25 21:35／23:00「#0／#1 未開機」啟動器畫面與本 item 11-26 節事實 3 重複`
- 2026-11-27 處理：「程式現況」只留 PROJECT.md §5；廣告 item 表刪該欄、事實 B 末句改指標；PROJECT.md:79 改指向本 item 事實 3，成功對照畫面（11-26 08:31）併入事實 3。
- 2026-11-27 第十五次（fresh 唯讀 subagent，修後）：`simply-1 | no | evidence: PROJECT.md 第 5 節（:73-83）、mumu-store item「2026-11-27 補」（:308-336）、EnterGame item「2026-11-27 補」（:29-33）與「2026-11-26」事實 3（:19）；USER-PROMPT.md:326-344 | deviation: (1) PROJECT.md:79 純指標；(2) EnterGame item「2026-11-27 補」OPEN 秒數與 11-26 事實 5 重複，起算時間 08:29:52／14:22:05／16:07:09 非 log 行；(3) mumu-store 事實 B 末句「兩次 close GooglePlay tab 之後第三分頁在 00:39 截圖仍存在」無出處，表格第 2 列重複；(4) 表格第 2 列「41 秒／20 秒」「約 102 秒」重述事實 A／B；(5) 推薦第一點「使用者的三個條件」不準（原話只有「速度快穩定度高」一個條件）；(6) PROJECT.md:83 行號 424-465 不含 :467 RebootRemote`
- 2026-11-27 處理：(1) 刪 PROJECT.md:79；(2) 刪 EnterGame item「2026-11-27 補」整節，mumu-store 表格第 1 列改指 11-26 事實 5；(3) 事實 B 末句改成只留指標、表格該句刪；(4) 表格第 2 列改指事實 A／B；(5) 改成使用者原話；(6) 行號改 424-467。
- 2026-11-27 第十六次（fresh 唯讀 subagent，修後）：`simply-1 | no | evidence: todo-mumu-store-window-covers-account2-startup-reboot.md:330（三種做法表第 2 列）vs NAS PokeCard_2026-11-20_Log.txt:34330,34469、PokeCard_2026-11-21_Log.txt 8 筆 | deviation: 表第 2 列「Google Play 關分頁 log：11-09 ×3、11-10 ×1、11-21 ×2，11-11～11-14 為 0」無法回溯到 log（「11-21 ×2」實為 11-20 檔 2 筆，11-21 檔本身 8 筆）；「速度」欄是純指標欄`
- 2026-11-27 處理：表第 2 列計數整串刪，表改兩欄（做法｜證據與速度），第 2 列只指事實 A／B（事實 B 註明是 11-20 檔）。待第十七次。
- 2026-11-27 第十七次（fresh 唯讀 subagent，修後）：`simply-1 | no | evidence: todo-mumu-store-window-covers-account2-startup-reboot.md:325,327-331,334; todo-entergame-mumu-instances-stay-off-after-launch-cmd-20261125.md:17 vs :25 | deviation: (1) mumu-store:325 純指標／「不重複」句，與第十次已刪的同類句相同，可刪；(2) mumu-store:327-331 三種做法表第 1、2 列只是指標，:334 推薦又重述同一批證據，整張表可併入推薦；(3) EnterGame item:17「（第二次整台重開）」與 :25「是否真的重開機：未查證」矛盾，無出處；mumu-store:329 把 Reboot.bat 對到做法1 也是 agent 自行對應；(4) mumu-store:317、:334「遊戲開頭畫面」不符截圖：143543_account2EBSP.png 是「對戰」頁，只有 003936_BTbackpost.png（事實 B）才是標題畫面`
- 2026-11-27 處理：mumu-store 純指標句與三種做法表併入推薦（證據只留一份）；刪「（第二次整台重開）」與 Reboot.bat→做法1 的對應；「遊戲開頭畫面」改為事實 A＝對戰頁、事實 B＝標題畫面。待第十八次。
- 2026-11-27 第十八次（fresh 唯讀 subagent，修後）：`simply-1 | no | evidence: todo-mumu-store-window-covers-account2-startup-reboot.md:325 vs :320-321；NAS PokeCard_2026-11-20_Log.txt 00:37:35、00:39:24、00:39:36 | deviation: (1) :325「事實 B 為標題畫面」佐證不成立（標題畫面是 00:39:24 返回鍵之後，不是 00:37:35 關分頁之後）；(2) :316 把 143309_BTbackpost.png 標 14:33:11，檔名與 log 皆 14:33:09；(3) 次要：PROJECT.md:78「未查證」其實 083148 截圖 tooltip 可查`
- 2026-11-27 處理：(1) 推薦第一點刪「事實 B 為標題畫面」，只留事實 A；(2) 時間改 14:33:09；(3) 維持「未查證」，不屬刪減項。待第十九次。
- 2026-11-26 第六次（fresh 唯讀 subagent，已修後，原樣）：`simply-1 | yes | evidence: 目標對應←README 目標第 3 點＋USER-PROMPT.md:26；一個症狀一個 item←SPEC-game-log-review §2 規則 3（requirements-raw.md:516、522）；「沒有任何修改，不是已修復」＋未查證節←規則 2（:232）、規則 4（:544） | deviation:` → SIMPLY PASS。

## 2026-12-07 /game-log-review pokecard：整機重開後兩條啟動指令 `RunCMD Fail`，等 600 s 後 `retry missing` 才成功
- 18:04:47、18:05:56 兩條 `MuMuNxMain.exe … -v 0/-v 1` 皆 `RunCMD Fail`；18:06:12～18:16:17 無 log；18:16:17 `EnterGame retry missing: ['account1','account2']`，重送後無 Fail，18:21:03 `retry OK`。
- 時間線與判讀限制（不能證明 RunCMD 失敗原因）記在 [todo-find-games-timeout-recurring-20261110.md](todo-find-games-timeout-recurring-20261110.md) 同日段落；本項只加上這一筆事實：兩條啟動指令都失敗、重試後成功；本輪沒有回頭統計歷史次數。