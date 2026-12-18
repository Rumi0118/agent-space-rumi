# TODO — `CloseRemote fail` 幾乎每天出現 1~2 次（沒有專屬項目，2026-11-10 新開，只記事實）

> 專案目標對應：每日排程（selfPVP → RunPool）能一路跑完。這是 `--all` 盤點時發現「log 天天有、卻只被當成別的項目附帶證據」的症狀。純事實記錄，不下因果結論。

## 2026-11-10 `/game-fix --all pokecard` 盤點
### 事實（log 證據）
- 本機＋NAS log（09-30～11-09，共 41 份）逐日計數 `CloseRemote fail`：10-01=2、10-07=2、10-08=1、**10-16 起每天都有**（10-16～10-29 每天 1 次、10-30=2、10-31=1、11-02=1、11-03=1、11-04=1、11-05=2、11-06=1、11-07=1、11-08=1、11-09=1；10-12～10-15、10-29、11-01 無）。
- 最近四天（11-06～11-09）每一次都長這樣：`HH:MM:SS MAIN: RunSelfPVP done -> RunPool(limit,50)` 與 `CloseRemote fail` 同一秒，其前 3～4 秒是 `EnterGame Reboot.bat XXXX…`（例如 11-09 17:59:54 → 17:59:58；11-07 17:43:05 → 17:43:09）。
- 既有 item 只把它當時間線的附帶一行記錄：`todo-friendclick-slow-efficiency-measurement.md:105`（「原因未查」）、`done-selfpvp-unconditional-reboot-after-runselfpvp-wip.md:8,30`（待查「`CloseRemote` 在交接時的行為」）等 9 份；沒有任何一份在查這個失敗本身。
- `RunSelfPVP` 之後無條件重開機是使用者 10-17 已裁示的刻意 workaround（見 `done-selfpvp-unconditional-reboot-after-runselfpvp-wip.md`），本項不討論該重開機該不該存在。

### 不能說
- 不能說 `CloseRemote fail` 的原因（還沒回原始碼確認它在什麼條件下印、也沒有畫面證據）。
- 不能說它造成後續任何失敗（RunPool 在此之後多半照常開跑）；也不能說它無害。
- 不能說它與 `EnterGame Reboot.bat` 的先後有因果（只是同一秒前後的 log 事實）。

### 待裁示
- 無（2026-11-10 使用者裁示：各開一個，只記事實）。

### 裁示結果(2026-11-10)
- 使用者選「各開一個，只記事實 (Recommended)」→ 開本項，只記事實，這輪不改程式碼。下一步（階段 C 第 ⑥ 類）：回原始碼確認 `CloseRemote fail` 的印出條件與前後呼叫，再決定要不要加 `#DBG` 截圖。

## 2026-11-10 補充事實（使用者回報遠端筆電 09:30 斷線；只記事實，不下因果）
- 使用者看到遠端筆電約 09:30 斷線。09:30 當下沒有任何我們的腳本在操作遠端筆電：最後一次遠端使用是 GF2（07:17:51 ExitAPP_Start、07:19:07 GF2_End、鎖已刪）；Nikke 06:15:00 結束；PokeCard 上一輪 11-09 19:04:09 結束（RunPoolNew COMPLETE → CloseRemote → GREEN LIGHT）。
- 08:33～09:44 只有 Ankulua（本機 Nox，每 5 分鐘一次、約 12 秒）在跑，不經 CRD。
- 排程器 09:44:51 觸發 PokeCard（主 log 09:45:08 `PokeCard start`、09:45:10 `OpenRemote ClickRemote`、09:45:40 `Click-ASUS-BX303U`），其後 09:47:12、09:48:20 出現 `RunCMD Fail:`（MuMuNxMain.exe）。
- log 沒有任何一行記錄斷線本身。
- 不能說：斷線原因（可能對得上 game-sikulix-index 的「遠端重開機後 CMD 視窗不見」依賴，但沒有證據）。
- `daily_reward` 標記日以 `reset_hour=14`（PokeCard.py:26）換日：11-10 14:00 前仍算 11-09 日，且 11-09 17:54 `RunSelfPVP: secondary phase timed out -> daily_reward NOT locked`，所以 11-10 兩次啟動都走 `if not CheckDailyFinish('daily_reward')` 分支（09:45:08、11:05:52），`else` 分支的 `RunPool(target="random"…)`（PokeCard.py:1635）不會執行。

### 2026-11-10 11:17 使用者提供 Chrome 遠端桌面截圖（事實）
- 裝置清單：ASUS-BX303U 顯示離線，「上次上線時間：上午9:31」；SVQ-10305DT005、Rumi_V4 為線上；截圖當下本機時間 11:17。
- 對照主 log：PokeCard 09:45:40 `Click-ASUS-BX303U` 時，該裝置依 CRD 已離線約 14 分鐘；其後 RunCMD Fail、EnterGame retry、`home timeout`、排程器 10:08～10:43 `screen unchanged` 都發生在離線期間。
- 不能說：離線原因（斷電／睡眠／網路／重開機皆無證據）；上述 log 失敗是否全由離線造成（未逐條對）。

### 2026-11-11 11:30 使用者回報「卡在 CRD 連線畫面」→ 實際畫面與 log（事實）
- CRD 裝置清單 11:13／11:14 的 EBStuck 類截圖已顯示 ASUS-BX303U「線上」；11:30 桌面截圖：CRD 已連上 ASUS-BX303U，遠端桌面可見，但**沒有 CMD 視窗、沒有兩個 MuMu 視窗**（桌面有 MuMuPlayer、Reboot.bat 捷徑）。
- 主 log 循環（約每 10 分）：`OpenRemote Click-ASUS-BX303U`（11:07:17／11:17:40）→ `EnterGame launching account1/2` → `RunCMD Fail: MuMuNxMain.exe -p jp.pokemon.pokemontcgp -v 0/1`（11:28:50 等）→ `EnterGame retry missing: ['account1','account2']`（11:27:49）；10:50～11:14 另有 `RunCMD Fail: C:\Tools\Reboot.bat`、`find_games TIMEOUT: expected 2 but got -1`、`BackTitle WhileForceBreak_Reboot #1~#3`。
- 對應 game-sikulix-index「RunCMD 依賴遠端 CMD 視窗」已知依賴；不能說遠端桌面這個樣子的成因（重開機與否無證據）。

## 2026-11-12 /game-log-review（11-11 run A 再現）
### 事實
- 對應目標項：每日任務跑完後乾淨收尾，不阻擋下一輪。
- 11-11 run A（`PokeCard_2026-11-10_Log.txt`）`CloseRemote fail` 共 3 次，`OpenRemote wait fail` 1 次，發生在 10:22 reboot 之後的救援循環內（RunCMD Fail ×19、find_games TIMEOUT ×5 同一段）。
- 11-11 run B（`PokeCard_2026-11-11_Log.txt`）沒有 CloseRemote fail，最後 `CloseRemote -> GREEN LIGHT complete run` 正常。
### 不能說
- 不能說成因；3 次 fail 當下的畫面沒逐張對。
### 待裁示
- 無（沿用只記事實）。

## 2026-11-27 /game-fix --all pokecard 階段 C：回原始碼確認印出條件＋重新計數（事實）
### 原始碼
- `utility.py:40-44`：`CloseRemote()` 先 `exists(img("1753932378459-3.png"), 0)`（零等待，CRD 分頁工具列樣板）；有 → 點 `targetOffset(133,4)`，沒有 → 印 `CloseRemote fail`。所以「fail」只代表**呼叫當下畫面上找不到那張工具列樣板**，不代表「關 CRD 的動作失敗」。
- `CloseRemote()` 目前被呼叫的地方：`utility.RebootRemote()`（`utility.py:129-133`，`RunCMD(Reboot.bat,300)` → 印 `EnterGame Reboot.bat XXX` → `CloseRemote()`）、`RebootRemoteByChrome()`（`utility.py:148`）、PokeCard.py 主流程尾端（`PokeCard.py:1947`，印 `RunPool(limit) done -> CloseRemote -> GREEN LIGHT`）。`PokeCard.py:1941-1942` 的 `RebootRemote()`／`CloseRemote()` 目前是註解掉的。
### 計數（本機 11-27＋NAS `Record\`，逐檔 `Select-String`）
- 11-12～11-26 逐日 `CloseRemote fail`：**只有 11-25 有（3 次）**，其餘 0；11-27（今天，到 18:xx）0。11-06～11-09 那種「`RunSelfPVP done -> RunPool` 同一秒＋`CloseRemote fail`」每天 1 次的型態，11-12 起沒再出現（11-12～11-24 的 CloseRemote 行都是主流程尾端正常點擊）。
- 沒查：註解掉 `PokeCard.py:1941-1942` 的確切日期（只確認現在是註解狀態，與 11-12 起次數歸零同期，不下因果）。
### 11-25 三次的前後文
- 22:18:43 `EnterGame fail x3 -> RebootRemote` 起，當晚 `RebootRemote` 共 5 次：
  - `RunCMD cmd: Reboot.bat`（真的打進去）→ 22:24:10、22:56:18 的 `EnterGame Reboot.bat XXX` 之後**沒有** `CloseRemote fail`。
  - `RunCMD Fail:Reboot.bat`（找不到 CMD 視窗）→ 22:25:17／22:26:32／22:57:27 的 `XXX` 之後**都有** `CloseRemote fail`（22:25:26、22:26:41、22:57:36）。
  - 5 次裡 fail 與「RunCMD Fail」同進同出（3/3 有、0/2 無）。這是樣本很小的對應事實；不能說成因。
- 該晚的 `_RebootRemote` 截圖已不在 `Detail\`（本機只留近期；`Glob *_RebootRemote*` 只有 `…ByC.png` 十幾張，是別輪的 RebootRemoteByChrome），沒有畫面證據能說明 fail 當下 CRD 在什麼畫面。

### 不能說
- 不能說 fail 當下 CRD 分頁／工具列處於什麼狀態（沒有該時刻截圖）。
- 不能說 RunCMD Fail 造成工具列找不到（3 vs 0 太小，且兩者都可能是「CRD 不在預期畫面」的同一個症狀）。
- 不能說「天天 1～2 次」還成立：11-12 起只剩 11-25 一天。

### 判斷與下一步
- 這個 item 原本盯的「每日排程 selfPVP→RunPool 之間每天 fail」在 11-12 起已不再發生；只剩 RebootRemote 在 `RunCMD Fail` 時印一次，屬於「遠端救援循環」的附帶訊號，已由 `todo-crd-gone-…`／`find_games`／RunCMD 依賴相關 item 各自在追。
- 本項不改 `utility.py`（共用庫，且目前沒有每日影響、也沒有畫面證據）；要補證據的最小做法是等下一次 `RebootRemote` 遇到 `RunCMD Fail` 時 `CloseRemote()` 判斷前後各留一張全螢幕（`#DBG`），這要動共用的 `utility.py`，留待結尾依規則 12 問使用者，或下次該救援再次發生再議。

## 2026-12-08 結案（`/game-fix --all pokecard`）

- 11-26～12-08 共 13 個 log 檔：`CloseRemote fail` 0 筆；`RebootRemote` 1 次（12-07 18:02:36），沒有伴隨 `CloseRemote fail`。本項原症狀沒有再發生，`utility.py` 不改。再出現時另開 item 並先取畫面證據。
