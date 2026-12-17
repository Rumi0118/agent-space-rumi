# Guild 進入戰鬥部署畫面後 NoEnter 重試卡住，BackTitle 離不開（2026-11-21）

關聯：`done-guild-daily-mission-noenter-silent-skip-1117.md`（11-17 靜默跳過；其「一直重試到成功」裁示）。

## 事實（2026-11-21）
- 11-21 早輪比 11-20 早輪（約 67 分）多約 47 分鐘，其餘功能耗時與 11-20 一致；多出的時間全在 Guild。
- 起點：Guild 約 07:10 進入戰鬥部署畫面。`FinishBattle(EnterPic)`（GF2.py:171-191）點入口 → `sleep(25)` → 單次 `pic_click("1753838636249.png"（作戰開始）, sec=10, method="exist")`；找不到就回 `"NoEnter"`，函式內不記 log。
- `Guild()`（GF2.py:935-975，11-20 由 GuildNew 晉升）收到 `NoEnter` → `CapturePic("_GuildNoEnter")`、log `NoEnter retry N` → `BackTitle()` → 重進。這是 11-17 裁示「一直重試到成功」的重試分支，**今天第一次有 live 證據**。
- `BackTitle()`（GF2.py:193-232）迴圈直到偵測到標題；15 分鐘逾時才 `utility.RebootRemoteByChrome()`（log `WhileForceBreak_Reboot`）。它沒有任何會離開／點穿「戰鬥部署畫面」的動作，所以 07:10 那個畫面離不開，只能等 15 分鐘升級重開機。
- 之後兩次重開機約在 07:26、07:52（時間取自 log；遠端機是否真的重開未驗證）。
- 同日 GF2 在 05:04→06:48 等 semaphore，被 PokeCard 佔鎖（00:28:12→06:47:58，約 6h19m）擋住。這在 GF2 `Start` 之前，不計入 run 時長；屬 GF2 專案外，只記事實。

## 不能說
- 不能說為什麼部署畫面載入超過 35 秒（`sleep(25)`＋`sec=10`）：沒有畫面證據說明是遠端機慢、遊戲載入慢或畫面本身不同。
- 不能說這跟 11-17 靜默跳過是同一原因（11-17 早輪沒有截圖）。
- 不能說 07:26／07:52 遠端機實際重開了。

## 待裁示（動使用者共用函式，依規則 6 需許可）
- A：`FinishBattle` 找不到「作戰開始」時多等／再試一次，再回 `NoEnter`（共用，Mission／PVP／LimitEvent 也會呼叫）。
- B：`BackTitle()` 增加離開戰鬥部署畫面的動作（共用）。
- C：只改 `Guild()`：`NoEnter` 時先試著離開部署畫面再進 `BackTitle()`，不碰共用函式。
- 規則 10 備註：目前升級路徑（15 分鐘→重開機）本身符合「只重試不跳過」；代價是 `RemoteRun_lock.txt` 每圈佔鎖約 15 分鐘，後面等待的腳本被擋同樣時間。

## 不另開的觀察
- 11-19 02:13:55 `LimitEvent` 的 `1753840012312.png`（樣板內容＝「晶源採集」文字）單次 Failed：截圖是限時開啟活動地圖（伊利昂之圍 開啟中），畫面上沒看到該文字。原因未定，單次、已自癒，歸為未歸因 Failed，繼續觀察，不另開 item。

## 裁示結果（2026-11-21）
- 使用者選「允許改共用函式」（可改 `FinishBattle`／`BackTitle`）。待裁示 A/B/C 標為已裁示；下一步走 `/game-fix`：先看 `_GuildNoEnter` 截圖確認部署畫面長相與離開方式，再快照、改、live 驗證。

## 補充事實（2026-11-21，看 `Detail\071038_GuildNoEnter.png`）
- 07:10:38 截圖：整個畫面只有戰場地形＋5 格藍色部署格，**沒有任何 UI（無「作戰開始」鈕、無返回鈕、無隊伍列）**。也就是 35 秒後部署畫面的介面還沒出現（載入中或介面卡住），不是「畫面上有按鈕但沒點到」。
- 推論限制：只看到一張；同圈另外兩次重試（07:26、07:52）的截圖未逐張核對。
- 影響修法方向：畫面沒有可點的離開按鈕，B（讓 BackTitle 點離開）沒有依據；較貼近事實的是 A（`FinishBattle` 在介面出現前多等／重偵測）。尚未驗證，下一步先核對另兩張再定。

## 裁示收回（2026-11-21）
- 使用者收回「允許改共用函式」：「先加截圖再次確認原因之後再決定」。待裁示 A/B/C 回到未裁示；本次只加診斷截圖（`#DBG`，不新增動作／函式／fallback），不改行為。

## 診斷截圖已加（2026-11-21 10:15 後，known-good 快照 `D:\GameKnownGood\GF2\2026-11-21_1015`）
- `BackTitle()` 加 `#DBG`：卡 2 分鐘截一張 `_BackTitleStuck2min`（每次呼叫一張）、15 分鐘重開機前截一張 `_BackTitleBeforeReboot`。只加截圖，不改行為。
- Guild 既有的 `_GuildNoEnter`（NoEnter 當下）保留。下次再卡時可對照三張：35 秒、2 分鐘、15 分鐘後介面是否出現。
- 收尾：取得證據後依 game-fix 步驟 8 拔掉 `#DBG`；截圖用完依規則 8 封存。


## 2026-11-21 /game-fix --all 本輪記錄（只讀 log，未改程式；來源：NAS GF2_2026-11-20、本機 GF2_2026-11-21）
- 事實：11-21 早輪 07:10:39 `GuildNew_NoEnter retry 1` 後進 BackTitle 逾時重開兩圈（07:31、07:52），早輪總計 114.3 分；晚輪 49.9 分正常。`BackTitle()` 內 `#DBG` 截圖仍在，尚未再卡住，證據待蒐集。A/B/C 仍待裁示（使用者 11-21 收回共用函式許可，先要證據）。

## 2026-12-11 /game-fix --all gf2 查證（來源：NAS GF2_2026-11-21～12-09 歸檔 log＋本機 12-10/11）
- `NoEnter retry` 之後出現 11-28（3 次）、11-29（2 次）：每次都是 `NoEnter retry 1` → 25～30 秒內 `Guild daily mission finished already` 或 `FinishBattle Win attempt 2`，即重試分支正常復原，沒有再卡進 BackTitle 逾時重開。
- 11-21 那種「BackTitle 離不開部署畫面、等 15 分鐘重開機」自 11-22 起 20 天沒有再發生（`WhileForceBreak_Reboot` 只在 11-23、11-24、12-09，三次都不在 Guild 段）。
- 處置：A/B/C 的共用函式改動沒有失敗樣本支撐，且重試分支已 live 驗證可用，不動程式。`#DBG` 截圖（`_BackTitleStuck2min`／`_BackTitleBeforeReboot`）保留，等下次再卡時取證。

## 2026-12-13 /game-fix --all gf2
- 早輪 08:11:11 `FinishBattle Win attempt 1`，沒有 `NoEnter retry`、沒有卡在部署畫面。不改程式。
