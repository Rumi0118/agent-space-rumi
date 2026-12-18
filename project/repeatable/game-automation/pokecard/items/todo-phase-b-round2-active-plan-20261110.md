# 計畫 — `/game-fix --all pokecard` 第 2 輪裁示：「以積極處理方向」規劃（2026-11-10）

> 這是計畫入口，不是新症狀。使用者在階段 B 第 2 輪對四個家族都回答「以積極處理方向來說該怎麼規劃」，沒有選「不處理」。下列做法是我依 `/game-fix` 規則擬的規劃，每個家族的 item 只追加一行指回本檔。

## 共同原則（來自使用者既有裁示）
- 先查事實、有證據才動手；「log 沒再出現」不能寫成已修復，只能寫「最後看到日期」。
- 只加 `#DBG` 截圖，不新增動作／函式／fallback（使用者 10-15 規定）；要「通用解法」的只有已裁示的 Q2 廣告（BackTitle 階梯）與 Q1（`x<800`）。
- 需要停下來問的情況照舊：觸發 `RebootRemote`、動 `libs/common.py`、終止非自己的行程、`XxxNew` 接進主流程。
- 共用一台遠端機與 `RemoteRun_lock.txt`，實跑串行。

## 每個家族的做法
### A. 每日領取（4 份）
1. 先做唯讀：用 10-30 以後 log 數每天兩個帳號的 `daily_reward` 完成紀錄與 `daily_get` 失敗，確認「總目標」是否每天達成。
2. `todo-dailyget-claim-gift-step3-fail-but-done-logged`：回原始碼確認「第 3 步失敗卻記為完成」的條件。這是記錄是否準確的問題，可直接修的話走步驟 0～10。
3. 其餘 2 份（重跑、空白畫面）：用 log 查最後發生日，沒有近期證據就註明「觀察中」。

### B. 自我對戰卡住（6 份）
1. 唯讀：逐份回原始碼確認該步驟的迴圈有沒有逾時出口，並用 10-30 以後 log 查有沒有再發生。
2. 有再發生的 → 排進階段 C，先 `#DBG` 截圖再看；沒再發生但沒有逾時出口的 → 在 item 記「缺逾時出口」，列為候選，等下一次同型事件有畫面再修。
3. 不為這 6 份各自新增函式。

### C. 好友點擊、啟動登入、視窗（15 份）
1. 唯讀：原始碼審查 friend_click 各路徑的逾時出口、`DetectWindows` 與 `EnterGame` 的視窗判斷；log 查 10-30 以後的 `home timeout`（3 筆）、`EnterGame` 重試（4 筆）、`OpenRemote wait fail`（最後 11-02）。
2. 與 Q1（`x<800` 改穩定辨識帳號）重疊的視窗類 item，併入 Q1 一起做、一起驗證。
3. 近期 log 仍有證據的（home timeout、EnterGame 重試）排進階段 C；其餘註明最後發生日。

### D. 流程構想（6 份）
1. 截圖寫檔競爭（`todo-capturepic-race-condition-enoent`）：先查 10-30 以後有無 `ENOENT`；若有證據，因為在 `libs/common.py`，要走 `game-shared-change-guard`，屆時停下來問。
2. 行程靜默死亡：log 掃描發現 `NoneType` 最後出現在 11-08（1 筆），先對時間查是不是同一件事，不能直接說相關。
3. 「連續 N 次落空通用警報」與「改程式前強制檢查行程」：不新建機制。前者併入 Q2 的 BackTitle 階梯做法；後者只在 STATE 寫成「流程提醒」，不做程式。
4. 跑完自我對戰無條件重開機：維持使用者 10-17 的刻意 workaround，不動。

## 階段 C 的優先順序（本輪全部家族合併後）
1. Enter_battle 合併項（HIGH）。
2. Q1（`x<800`）與 Q2（BackTitle 階梯）。
3. C 家族有近期證據的（home timeout、EnterGame 重試）。
4. A 的 step3 記錄準確性（小而確定）。
5. 其餘：只做唯讀事實補充，不動程式。

## 2026-11-15 唯讀事實補充：症狀「最後出現日」（`/game-fix --all pokecard` 再次盤點，階段 C 的唯讀項）
> 目標：維護 PokeCard 點擊腳本，持續追蹤 fail／異常直到兩帳號每日任務收完。本節只補共同原則第 1 條要的「最後看到日期」，**沒有改任何程式、沒有跑行程**；各家族 item 不逐檔追加，統一記在這裡。

### 事實
- 現況（11-15 11:41）：`RemoteRun_lock.txt` 不存在、無 PokeCard java；11-14 23:12:48 之後 PokeCard 沒有新運行（主 log 最後一行即我的單跑 harness 結束）。PokeCard 為手動啟動（`SKL\PokeCard.bat`），所以沒有新事實可分析。
- 掃描：NAS `00 Old Game Log\Record` ＋本機 `0AutoLog`，主 log `PokeCard_2026-10-30` 至 `2026-11-14` 共 16 個日檔，數「含關鍵字的行數」（不是事件數）：
  - `home timeout`：11-05／06／07 各 1、11-09 ×2、11-10 ×4、11-11 ×1、11-12 ×3；**最後 11-12**，11-13、11-14 無。
  - `find_games TIMEOUT`：10-31 起幾乎每天 1～5（11-10 ×5 最多）；**最後 11-13 ×2**。`WhileForceBreak_Reboot` 同型，**最後 11-13 ×2**（11-10 ×9 最多）。
  - `NoneType`：11-08 ×1、11-13 ×1（11-13 即 `PersonalEnterSelfPVP` 的 region-None，11-13 23:59 已加守衛、未 live 驗證，見 todo-friendclick-region-none-exception-after-reboot.md）。`region missing in`：只有 10-31 ×1。
  - `OpenRemote.*[Ff]ail`：10-31、11-02、11-10 各 1；**最後 11-10**。`RunCMD Fail`：10-31 ×3、11-09 ×20、11-10 ×19；**最後 11-10**。
  - `password marker mismatch`：11-02／05／08／10 各 1、11-09 ×6；**11-13 ×156、11-14 ×182**（兩天大多是離房確認框迴圈放大，見 done-selfpvp-password-typed-wrong-20261114.md）。`password typed mismatch`：11-14 ×1＝我 22:07–23:07 的人為注入測試，**不是自然發生**。
  - `Enter_battle` 失敗行：10-30 ×19、10-31 ×41、11-03 ×38 … 11-10 ×22、**最後 11-11 ×12**；11-12～11-14 用同一關鍵字掃到 0。
  - `STATUS_EXIT`：每天 1～4（10-30～11-13 共 11 天有）。細項：11-11 `mail_receive timeout -> STATUS_EXIT` ×2（17:55、18:00；規則 10 的對象，11-12 已改為重試）；11-13 `PersonalEnterLimit: CRD gone -> STATUS_EXIT` ×2（01:16／01:17，對應 todo-personalenterlimit-crd-gone-runpool.md，條件是 CRD 視窗消失，未改）。
  - `Exception Error`：11-03、11-08、11-13（NoneType）各 1；11-14 的 4 筆全是我的單跑 `#TMP` harness 結尾（22:07／22:35／23:12 密語測試、17:47 未完成對戰框測試），**不是症狀**。
  - `daily_get`：10-30～11-13 每天都有行（8～47），只證明該狀態有被走到。
  - 掃到 0 筆：`ENOENT`、`secondary_timeout`、`ExitAPP.*Fail`、重複登入字樣（`重複登入|duplicate login|被登出`）。
- 與計畫家族的對應（只是「最後看到」）：A 每日領取＝daily_get 天天有行、細項成敗未逐日核；B 自我對戰卡住＝`password marker mismatch` 與 11-14 配不到對手是近兩天主要事件，其餘卡住類（surrender、holo、battle-status）沒有在上述關鍵字出現，未逐筆查；C 啟動／視窗＝home timeout 最後 11-12、find_games／Reboot 最後 11-13；D 流程構想＝`ENOENT` 0 筆（截圖寫檔競爭 10-30 起無證據）、NoneType 11-08／11-13 各 1。

### 不能說
- 不能說「關鍵字 0 筆＝已修復或不再發生」：關鍵字是我依 item 標題猜的 log 標籤，沒有逐一回原始碼核對每個標籤的印出條件；重複登入字樣可能根本不是 log 裡的實際文字。
- 不能說 `daily_get` 有行＝每日領取成功；也不能說 11-12～11-14 的 Enter_battle 失敗已消失（可能是標籤不同或該期間跑的路徑不同）。
- 不能說 11-13、11-14 的 `password marker mismatch` 是 338 次獨立打錯字：絕大多數是離房迴圈的重複。
- 不能說 find_games／Reboot 的連續出現彼此有因果；沒有查。

### 待裁示
- 無（本節是事實補充）。要不要把「最後發生日」≥ 4 天前的 item 再改 `done-` 或封存，需要使用者另行裁示；本輪不動。

## 裁示結果（2026-11-16，`/game-fix --all` 階段 B）

- 題目：最後一次出現超過 4 天、已裁示且結尾「無新增／已結案」的約 53 個 item，要改名 done-、封存到 NAS，還是保留。
- 使用者選擇：**全部保留不動**。
- 據此：本輪不改名、不封存任何 item；下輪盤點仍會列出它們。本 item 的「≥4 天要不要結案」待裁示標為已裁示。

## 2026-11-24 /game-fix --all pokecard 本輪狀態（事實；本機現存 log 只有 11-22、11-23 兩天，更早的已封存 NAS，所以「最後看到日」只能核到 11-23）
### 本輪動手的
- `MailOkDismissNew`（OK 提示框；item [card-reveal](todo-mail-receive-card-reveal-after-pack-open-stall-20261121.md)）與 `_claim_all_mail_new`（空白禮物盒清單；item [blank-gift-box](todo-mail-receive-blank-gift-box-list-grey-claim-20261123.md)）：已接進主流程，編譯＋dup-check 通過，12:16–12:28 兩帳號正常路徑單跑無回歸；**OK／空白兩條分支都還沒 live 走到**，待觀察，不能說已修復。晉升追蹤列在 STATE.md（計數 0）。
### 11-22～11-23 兩天關鍵字（同本檔上節掃法，標籤是我猜的，只說明「有出現」）
- 仍在發生：`Enter_battle` 失敗行 11-22 ×30、11-23 ×19；`home timeout` 11-22 ×4、11-23 ×5；`mail_receive timeout` 11-22 ×3、11-23 ×2（即上面兩個 mail item 的症狀）；`STATUS_EXIT` 11-22 ×4、11-23 ×2；`WhileForceBreak_Reboot` 11-22、11-23 各 1；`RunCMD Fail` 11-23 ×2。
- 兩天 0 筆：`find_games TIMEOUT`、`NoneType`、`Exception Error`、`OpenRemote…fail`、`password marker mismatch`、`CRD gone`（只代表這兩天；不代表已修復）。
- `ClaimAllMail fail` 11-22 ×53、11-23 ×56：這是 FLOW 步驟名稱的探測失敗行，大量出現是正常探測，**不能當症狀**（`_claim_all_mail` 舊 item 的「領完卻判定失敗」要看有沒有單獨一行 `mail_receive` 後仍逾時，不是看這個計數）。
### 不能說
- 不能說 Enter_battle 家族已修復：兩天仍有 49 行；本輪沒有針對它動手（本輪已裁示的修復只有上面兩個 mail 分支），也沒有新證據分辨成因。
- 不能說其餘 item 的症狀「已消失」：log 只覆蓋兩天。
- 此節寫成時沒有任何 item 被改名、封存（當時 11-16「全部保留不動」仍有效；**已被下方「裁示取消」取代**，改名／封存結果見最後一節）。

## 裁示取消（2026-11-24，使用者）
- 使用者原話：「舊 item：11-16 你裁示『全部保留不動』，本輪沒有改名或封存任何一個。　把那個裁示取消」
- 效果：上節「全部保留不動」不再有效；舊 item 要依 `/initiative` 與 `--all` 階段 A 重新逐條判定（以現況為準：症狀還在發生就修、沒證據的不封存、能收尾的才收尾）。封存一律走 NAS（先複製、核對、才刪本機）。

## 2026-11-24 舊 item 重新判定結果（/game-fix --all pokecard 階段 A，依 `/initiative`；以 log 與原始碼現況為準）
### 已收尾（改名 `done-`，各 item 末尾有「重新判定」段附證據）
- `done-runselfpvp-unconditional-reboot-workaround`、`done-selfpvp-unconditional-reboot-after-runselfpvp-wip`（`PokeCard.py` 的 `RebootRemote` 呼叫已註解）、`done-scheduler-launch-native-lib-collision-20261106`、`done-entergame-detect-accounts-and-per-account-launch`。連結已同步改（STATE.md 與 4 個引用它們的 item；`runtime/PROCESS_LOG.md` 是歷史紀錄，不改）。
### 新發現、已另開 item
- [battlereturn-timeout-fires-at-first-battle-end-tick](todo-battlereturn-timeout-fires-at-first-battle-end-tick-20261124.md)：`BattleReturn timeout BackTitle` 在 `battle_end` 第一個 tick 同秒出現，11-07～11-23 共 11 次，最近 11-23；原因讀碼推論為進入 `battle_end` 時沒重設 `status_time`，**未動手**。
### 仍在發生、不收尾（本輪不動、有明確下一步）
- Enter_battle 失敗家族：11-22 ×30、11-23 ×19，尚未針對它動手；先前盤點最後 FAIL 在近日仍有。
- `home timeout`／`mail_receive timeout`／`STATUS_EXIT`／`WhileForceBreak_Reboot`：11-22、11-23 皆有。mail 兩條分支（OK 提示框、空白清單）已接進主流程，待 live 觀察。
- `RunCMD Fail` 11-23 ×2：沿用 game-sikulix-index 已記載的「遠端 CMD 視窗相依」。
### 不收尾也不封存（沒有證據）
- 其餘 item 的症狀在本機只有 11-22／11-23 兩天 log，NAS 舊 log 已逐日核到 11-10；沒有「症狀已消失且已核對原因」的證據者一律保留，不用「很久沒出現」當收尾理由。
- `done-date-changed-popup-ok-not-handled-20261116`：DayChanged 11-20、11-23 又出現，保留觀察。
### 要使用者決定的（依規則 12 逐件用 AskUserQuestion 問）
- 見本輪對話；答覆寫回對應 item。

## 2026-11-27 /game-fix --all pokecard 階段 A 盤點：症狀「最後出現日」（live log，不是文件；11-01～11-26 逐日數行數，NAS 舊檔＋本機 0AutoLog）
> 目標句：維護 PokeCard 點擊腳本、追蹤 log 的 fail／異常，直到兩個帳號的每日任務都收完。計數是「含關鍵字的行數」，標籤依 item 標題與原始碼印出字串，仍不是事件數。
### 仍在發生（階段 C 要動）
| 症狀關鍵字 | 最後出現日（行數） | 對應 item |
|---|---|---|
| `Enter_battle fail` | 11-26 ×7（11-25 ×95，最多）；大寫 `FAIL` 最後 11-21 ×1 | [enterbattle-fail-family-merged](todo-enterbattle-fail-family-merged-20261110.md) 與其證據檔 |
| `hoverPic fail` | 11-25 ×33（11-23 ×59、11-19 ×88） | [hoverpic-shortwait](todo-hoverpic-shortwait-scope-decision.md)、[wheeltarget](todo-runpool-random-wheeltarget-level-loop-borderline-match-20261113.md) |
| `home timeout` | 11-26 ×1（11-24 ×17） | [home-timeout-entergame-retry](todo-home-timeout-entergame-retry.md) 等 |
| `ClaimFreeDailyGift fail` | 11-26 ×4（11-24 ×39；每天都有） | [dailyget-claim-gift-step3](todo-dailyget-claim-gift-step3-fail-but-done-logged.md) |
| `mail_receive timeout` | 11-24 ×1（11-23 ×2、11-22 ×3） | mail_receive 家族（已接進主流程，待 live 觀察） |
| `WhileForceBreak_Reboot` | 11-25 ×4 | [mumu-store-window](todo-mumu-store-window-covers-account2-startup-reboot.md)、[entergame-mumu-instances](todo-entergame-mumu-instances-stay-off-after-launch-cmd-20261125.md) |
| `CloseRemote fail` | 11-25 ×3 | [closeremote-fail](done-closeremote-fail-after-runselfpvp-daily.md) |
| `DayChanged` | 11-25 ×1（11-19、11-22、11-23 也有） | [date-changed-popup](done-date-changed-popup-ok-not-handled-20261116.md) |
| `BattleReturn timeout` | 11-23 ×2 | [battlereturn-timeout](todo-battlereturn-timeout-fires-at-first-battle-end-tick-20261124.md) |
| `EnterGame fail`／`EnterGame retry missing` | 11-25 ×5／×4 | EnterGame 家族 |
| `ad found` | 每天 14～117（11-25 ×117 最多） | 廣告分頁（使用者 11-27 裁示做選項 2） |
### 近期沒有再出現（只寫最後出現日，不寫已修復）
- `find_games TIMEOUT` 最後 11-18 ×1；`RED LIGHT` 最後 11-21 ×1；`CRD gone` 最後 11-16 ×2；`OpenRemote wait fail` 最後 11-10 ×1；`Exception` 最後 11-14 ×8（其中 4 筆是我的單跑測試結尾，見 11-15 節）。
### 不能說
- 不能說「沒再出現」＝已修復；不能用「很久沒出現」當結案理由（11-24 裁示）。
- 沒有 log 關鍵字可查的 item（彈窗類、畫面類、單次樣本），下一步是逐條回原始碼與截圖判定，不是用本表蓋章。
