# TODO — account1 視窗落點 X 從 503–506 變成 292，`x<800` 判定仍正確但原因未查（2026-10-04 發現）

## 現況（純事實）

`plans/pokecard-entergame-detect-per-account` 新增的 `DetectWindows()` 會寫 detail log `[DetectWindows] Save Region <name> (<x>,<y>,516,965)`。遊戲日 10-03 的第三輪（09:58:41 起）統計：

```
account1：X=292（45筆）
account2：X=1114（4筆）
```

先前（10-03 15:34–20:52 那輪、10-04 00:18 那輪）`find_games` 的 `[find_games] Save Region` 皆為 account1 X≈503–506、account2 X≈1114。`103451_1780562135525.p.png`（10:34:51）可見 account1 視窗左移、壓到桌面圖示，account2 仍在原位。

## 影響與待查證

- 目前**沒有造成問題**：292 < 800，`getX()<800` 仍判為 account1，`region` 隨之更新；後續 friend_click／daily_get／daily_reward／mail_receive 均正常完成。
- 待查證（未確認）：為何這輪 account1 的 MuMu 視窗落在 X≈292——該輪經過兩次整機重開與 `EnterGame` 依序啟動兩個實例，先前雙實例啟動後的落點是 503–506。視窗位置是否由 MuMu 記住、是否與 CRD 解析度／視窗狀態有關，都沒有證據。
- 風險：若落點再往右偏過 800，account1 會被 `getX()<800` 誤判成 account2（`find_games` 與 `DetectWindows` 共用這個寫法）。目前沒有證據顯示會發生。

## 待裁示

純記錄，未修復，未評估優先順序。下次再看到落點異常時，核對該輪的啟動方式（整機重開後雙實例／單一實例重啟）。

## 2026-11-09 逐日核對 account1 視窗 X（裁示:「以想辦法收尾為取向,但不要敷衍」）
### 事實（Detail log `Save Region account1 (X,26,…)`，NAS 10-01～11-07 + 本機 11-08、11-09）
- 10-01～10-02：494–501；10-03 起變成 **292**，10-03～10-29 每天都是 292（沒有再回到 503）。
- 之後**緩慢往右漂移**：10-30 起 293（偶見 326）→ 11-05 293/297/300 → 11-06 304/307 → 11-07 309 → 11-08 313～332 → 11-09 335。11-05 之後每天約 +5～20。
- account2 同期固定 1114（抽查 10-05、10-20、11-01、11-05、11-07、11-09，無變動）。
- `x<800` 判定的位置：PokeCard.py:188、:271（兩處）。

### 判讀（只到事實能支持的程度）
- 原本以為「10 月初偶發一次落點變動」不對：**不是一次性，是 10-03 以後固定在 292，11-05 起又在持續右移**。
- 不是現在的問題：335 離 800 還差 465；視窗寬 516，要與 account2（1114）重疊需 X > 約 598，也還有約 260 的距離。
- 不能說：漂移原因（MuMu 記住位置？CRD 解析度？每次重開視窗被層疊偏移？）沒有證據；不能說會一直漂到 800；不能說 11-05 起的加速與哪次改動有關。

### 待裁示
- 是否現在就加保護，或只留觀察到 X 超過某個值才處理（見本輪詢問結果）。

### 裁示結果(2026-11-09)
- 使用者看到「account1 X 10-03 起固定 292、11-05 起每天右漂(今天 335)、account2 固定 1114、離 800 還差 465」後選「找一個穩定長久解決方法」→ 決定:fix(不是只加警示、也不是放著)。方向:不再用 `x<800` 判 account1/account2(PokeCard.py:188、:271),改成不受視窗位置漂移影響的認法;具體設計與是否同時追漂移原因,走 /game-fix 時先讀這兩處上下文再定,動手前需快照。`待裁示` 已裁示。本次只記錄,尚未動程式碼。

## 2026-11-12 實作記錄（依裁示「找一個穩定長久解決方法」）
- 快照：`D:\GameKnownGood\PokeCard\2026-11-12_0106`。
- 改動（PokeCard.py）：新增 `AccountNameByX(x, all_x, screen_w, win_w=516)`；`find_games`（原 :188）與 `DetectWindows`（原 :271）兩處 `x<800` 改呼叫它。規則：同畫面看到 ≥2 個視窗 → 最左的是 account1、其餘 account2（只看相對左右，不看像素）；只看到 1 個 → 視窗中心在螢幕左半邊（`SCREEN.getW()/2`）判 account1、右半邊 account2。
- 已驗證（離線，非 live）：Jython `compile()` OK；8 組單元案例全過（含 account1 漂到 900 與單窗 800 這兩個舊碼會判錯的邊界）；SikuliX 執行環境實測 `SCREEN.getW()=1920`；6A dup-check：兩處重複的判斷已收斂成一個 helper。
- **尚未 live 驗證**：目前遠端桌面沒有開（螢幕上是本機 Chrome），要看到真實雙視窗才算確認事件。確認方式＝下次實跑 PokeCard 後 Detail log 的 `[DetectWindows] Save Region account1/account2` 與 `[find_games] Save Region ...` 仍分別對到左(≈335)／右(≈1114)視窗，且後續流程正常。**不寫已修復。**
- 沒做：漂移原因本身（MuMu 記位置？）仍未查，也未處理。

## 2026-11-20 /game-fix --all pokecard 階段 A：live 驗證（AccountNameByX）
### 事實
- PokeCard.py 修改時間 11-19 10:18，已含 AccountNameByX（:143；呼叫點 :196 ind_games、:277 DetectWindows）。
- 11-19 11:33 起至 11-20 的排程／手動 run 都跑過新版：Detail log Save Region account1 落點 X=431～438（11-20 為 435／438），Save Region account2 固定 X=1114（11-19 24 筆、11-20 20 筆）；account1 在左、account2 在右，沒有互換。
- 兩天 log 內沒有 Exception、RebootRemote，流程正常往下走（見 11-20 第二輪 log review 的 Run C／Run D 記錄）。
### 判讀
- 11-12 實作記錄寫的確認條件「Detail log 的 DetectWindows／find_games Save Region 仍分別對到左／右視窗，且後續流程正常」，11-19～11-20 兩天各自滿足。這是 AccountNameByX 在真實雙視窗上的第一次 live 觀察，**僅限雙視窗情況**。
### 不能說
- 單視窗（只看到 1 個）分支沒有自然樣本，沒被 live 驗證。
- 漂移原因（MuMu 記位置？）仍未查；X 已從 335 漂到 438，約 +100 / 11 天，趨勢仍在，目前離 x<800 舊判斷還有 360 以上。
### 待裁示
- 無。
## 2026-11-22 使用者要求「Account 1 的位置一直往右移，想辦法把它移動到固定位置」→ 走 /game-fix
### 事實（Detail log `Save Region account1 (X,26,…)` ＋ 截圖）
- 11-21：445（15:10）→ 447 → 450 → 454 → 457 → 460（13:03）；11-22：466（14:24）→ 469（15:33）→ 473（17:43）。account2 同期固定 1114。
- 整體趨勢：10-03 起 292、11-09 335、11-20 438、11-22 473，**還在往右**。
- 每一級跳升都出現在 `EnterGame launching account1` 之後（11-22：14:20:54 啟動 → 466；15:31:13 啟動 → 469；17:40:12 啟動 → 473）；同一個視窗存活期間 X 不變。
- 截圖 `173801_account2EnterLa.png`（17:38）account1 視窗左緣約 471，`174442_BTbackpre.png`（17:44）約 475：視窗**真的**移動了，不是錨點圖比對浮動。
- 偵測用的錨點圖 `1783245393016.png` 是 MuMu 分頁列（MuMu icon＋"A…"分頁＋遊戲分頁 ✕）；視窗標題列空白處（`region.x+200, region.y+25`）已被 `BackTitleGenericStep` 當成「取得焦點的點擊位置」使用（PokeCard.py:368）。
- 程式裡沒有任何移動視窗的碼；唯二的 `dragDrop`（:1051、:1210）都在遊戲畫面內。
### 不能說
- 為什麼每次啟動會右移幾 px（MuMu 還原位置時的 DPI 取整？Windows 新視窗層疊？）沒有證據。
- 不能說拖曳標題列一定能在 CRD 上成功移動視窗（還沒 live 試過）。
### 待裁示
- 無（使用者 11-22 已裁示：要移到固定位置）。

## 2026-11-22 實作記錄（`/game-fix`；使用者要求「想辦法把它移動到固定位置」）
- 快照：`D:\GameKnownGood\PokeCard\2026-11-22_1802`（236 檔，11-22 手動 run 完成後）。
- 改動（`PokeCard.py`）：新增 `PinWindowNew()`（拖標題列到 `PIN_ACCOUNT1_X=440`，容差 5，最多拖 3 次，失敗只記 log 不阻擋）與 `PinAfterLaunch(targets)`；呼叫點＝`EnterGame` 啟動成功兩個出口、`Game_run` 開頭。邏輯寫在 `agent/PROJECT.md` §3。
- live（單跑，18:04–18:10）：`PinWindow try 1: x=476 dx=-36` → `PinWindow OK x=439 (target 440)`；`ExitAPP` 兩帳號完成後 18:09:59 鎖刪除。只有這一個樣本，且是 `#TMP` 單跑，不是主流程。
- 離線：jar Jython compile OK；6A dup-check 無新增重複；`#TMP` grep=0。
- 補驗（2026-11-22 19:32–19:38，最終交付版單跑，因為上面 18:04 那次跑的是改動前的 `#TMP` 版）：用測試副本（1–1864 行與交付檔逐字相同，僅 `__main__` 不同；已封存 NAS `OldData\game-fix\pokecard\PokeCardPinTest.sikuli_20261122`、本機已刪）。流程：兩帳號都沒開 → `EnterGame` 啟動兩帳號 → `EnterGame OPEN 298s` → `PinWindow OK x=442`（`PinAfterLaunch`）→ 再呼叫一次（照 `Game_run` 開頭）`PinWindow OK x=442` → `ExitAPP` 兩帳號 → 19:38:25 鎖刪除。**這次沒有拖曳**（視窗開在 442，在 440±5 內，沒有 `PinWindow try` 行）。account2 仍在 1114。
- 最終版沒走過：拖曳動作、`EnterGame retry OK` 出口、`BackTitle` 重啟路徑、`Game_run` 本身。
- 不能說：①已修復（主流程實跑還沒看到 `PinWindow OK`；單跑的 `PinWindow OK` 只證明接線與容差判斷）；②漂移原因（沒有證據，這是釘位不是根因；19:38 這次沒漂不代表原因消失）；③BackTitle 重啟路徑、標題列被彈窗蓋住時的行為（沒走過）。
- 確認條件：下一次實際流程的 log 出現 `PinWindow OK`，且之後 `Save Region account1` 的 X 在 440±5；晉升計數見 STATE.md 追蹤表（0）。
- 待裁示：目標 X=440 是我選的（使用者沒指定）；是否也釘 account2（目前固定 1114，沒漂）——收尾時一次問。


## 2026-11-22 收尾裁示 ＋ 最終版單跑（`/game-fix --all pokecard`，game-fix 規則 7）
### 裁示結果（使用者，收尾 AskUserQuestion）
- account1 目標 X：選「用 440（Recommended）」。
- account2 要不要也釘：選「也釘住」。→ 實作：`PIN_X = {"account1": 440, "account2": 1114}`，`PinWindowNew` 逐帳號釘（`agent/PROJECT.md` §3）。上方 `待裁示` 已裁示。
### 最終版單跑（2026-11-22 21:20–21:27，含 account2 的交付版）
- 事實：測試副本 1–1868 行與交付檔逐行比對只差第 294 行註解（事後依規則 13 縮短）；兩帳號都沒開 → `EnterGame OPEN 281s` → account1 `try 1: x=446 dx=-6` → `OK x=439`、account2 直接 `OK x=1114`；測試腳本故意拖歪（account1 479、account2 1063）→ account1 `try 1 dx=-39` → `OK x=440`、account2 `try 1 dx=51` → `OK x=1115 (target 1114)`；兩帳號 `ExitAPP`（21:26:48–53）→ 鎖 21:26:53 刪除。測試副本封存 NAS `OldData\game-fix\pokecard\PokeCardPinTest.sikuli_20261122b`（193 檔／3,496,771 bytes 核對相同）後刪本機，沒有被 Dropbox 復活。
- 不能說：①已修復（還沒有主流程實跑；單跑是自己把視窗拖歪再拖回，證明的是拖曳與容差判斷，不是真實漂移被釘住）；②漂移原因；③`EnterGame retry OK` 出口、`BackTitle` 重啟路徑、`Game_run` 本身、標題列被彈窗蓋住時的行為（沒走過）；④account2 在真實流程會不會漂。
- 確認條件：同 `agent/PROJECT.md` §3「觀察狀態」；STATE.md 晉升計數 0。
- 待裁示：無。
## 2026-11-26 補（`/game-log-review pokecard`：11-25 遊戲日 08:36–08:37 account2 PinWindow FAIL ×2）
### 事實（log：`PokeCard_2026-11-25_Log.txt` 08:36:21–08:37:42；`PokeCard_2026-11-26_Log.txt`）
- 08:36:21 `EnterGame OPEN 394s` 後第一次 `PinWindow`：account1 try 1／2 `x=446 dx=-6` → 08:36:40 `OK account1 x=439 (target 440)`；account2 try 1 `x=1182 dx=-68`（08:36:49）→ try 2／3 `x=1046 dx=68`（08:36:53、08:36:58）→ 08:37:03 `PinWindow FAIL account2 x=1046 (target 1114)`。
- 緊接著第二次 `PinWindow`：account1 08:37:14 `OK x=439`；account2 try 1／2／3 全是 `x=1046 dx=68`（08:37:26、08:37:31、08:37:36）→ 08:37:41 `PinWindow FAIL account2 x=1046 (target 1114)`。兩輪共 6 次嘗試、x 都停在 1046，沒有變化。
- 這兩次 FAIL 之後 log 照常往下走：08:37:41 `account2 run`、08:37:42 `account2 home`，沒有中斷；該 run account2 後來 13:09:47 打滿 20/20（見 STATE.md 2026-11-26 列）。
- 對照：11-25 14:26:45／14:26:57、14:27:11／14:27:22、16:00:38／16:00:48，11-26 14:37:26／14:37:46、16:09:44／16:09:52、16:19:34／16:19:42 的 `PinWindow` 全部 `OK`；其中 14:37:40 account2 try 1 `x=1050 dx=64` → 14:37:46 `OK account2 x=1115 (target 1114)`（一次拖動就到位）。account1 的 OK 位置是 439、442、443（target 440）。
- 11-25 21:32:35／21:32:48 另有 `PinWindow: account1/account2 window not found`（21:08 那輪，兩個 MuMu 裝置未開機時），是另一種訊息，見 [EnterGame 未開機 item](todo-entergame-mumu-instances-stay-off-after-launch-cmd-20261125.md)。
### 不能說
- 不能說 account2 視窗 x 卡在 1046 的原因：沒有 08:37 當下的視窗截圖可看，沒有證據分辨是被別的視窗遮住、拖曳沒生效或其他。
- 不能說 try 1 的 `x=1182 dx=-68` 被拖動後落到 1046 是「拖過頭」：log 只有 x 數值，沒有拖曳起訖座標。
- 不能說這跟 account1 的 x 偏移（本 item 原症狀）是同一個機制：account1 本次 try 1／2 `x=446 dx=-6`、其後 OK，量級與方向都不同。
- 不能說 PinWindowNew 因此「已驗證」或「已退化」：08:36–08:37 之後同一日檔 14:26 起六次 pin 全 OK；晉升計數依 STATE.md 該列的規則，不在此處增減。
- 不能說已修復：沒有任何修改。
### 待裁示
- 無（觀察項；若再出現 account2 x 停住，現場記下視窗截圖再判斷，需要改機制才走 `/game-fix`）。

## 2026-12-02 `/game-log-review pokecard`：PinWindowNew 晉升判準逐日核對
判準（STATE.md「晉升追蹤」該列）：連續 5 個排程日兩帳號都有 `PinWindow OK`、視窗 x 在 440±5／1114±5；`FAIL`／`not found` 那天不計。

| 遊戲日 | 主流程輪 | `FAIL`／`not found` | 超出範圍的 `Save Region`（`Detail\` log） |
|---|---|---|---|
| 11-25 | 14:21→16:03 等 | 有（21:32 `not found`、08:37 `FAIL`） | 不計 |
| 11-26 | 14:37→16:22 | 無 | account2 1050：釘位前，14:37:46 拖回 1115 |
| 11-27 | 10:21→12:20 | 無 | 主流程輪無；446 出現在我的測試單跑 |
| 11-28 | 14:55→16:51 | 無 | account1 446：釘位前，16:40:34 拖回 439 |
| 11-29 | 15:22→17:23 | 無 | 無 |
| 11-30 | 17:19→19:24 | 無 | 無 |
| 12-02 | 17:44→19:58 | 無 | account1 446：釘位前，19:41:27 拖回 439 |

- 12-01 遊戲日沒有任何 PokeCard 作業。
- 11-27 檔內 3 個 `Exception`（16:25:19、16:48:27、20:04:24）都在我的測試單跑（`AdTabTest`／`AdTabFinal`／`WheelCap`），不在主流程輪。
- 結論：11-26～11-30 已連續 5 天，12-02 再 1 天 → 判準達成。晉升收尾（`PinWindowNew` 改名、本 item 改 `done-`）待使用者裁示；本函式沒有被取代的舊版、沒有 `#DBG`。改名屬改程式碼，review 不做。

## 2026-12-03 晉升收尾（結案）
- 使用者裁示（AskUserQuestion）：「收尾（建議）」。
- 改名 `PinWindowNew` → `PinWindow`（定義 1 處、呼叫 2 處：`PinAfterLaunch` 內、`Game_run`）。沒有舊版函式、`#DBG` 或測試碼要清。
- 改名版單跑 00:32–00:40（`PokeCard_2026-12-02_Log.txt`）：`EnterGame OPEN 298s` → 啟動後 account1 `OK x=438`、account2 `OK x=1114` → 故意拖歪 → account1 `try 1: x=478 dx=-38` → `OK x=440`；account2 `try 1: x=1063 dx=51` → `OK x=1115` → `ExitAPP` 兩帳號 → 00:39:57 放鎖；exit code 0。拖歪、拖回、關閉三張截圖核對過（前兩張 account2 畫面內容是空白白底，原因沒有判斷）。
- 沒跑到：`Game_run` 呼叫行與完整主流程、`EnterGame retry OK` 出口。
- 清理：測試副本與截圖封存 NAS `\<NAS-IP>\OldData\game-fix\pokecard\PokeCardPinFinalTest.sikuli_20261203`（雜湊比對 0 不符）後刪本機與 `R:` 鏡像。
- known-good 快照：`D:\GameKnownGood\PokeCard\2026-12-03_0045`（以 `-Force` 存，理由記在其 `KNOWN-GOOD.txt`：依據是上述單跑，所用日期 log 的 `complete run` 屬改名前那輪）。
- 運作細節移到 `runtime/OPERATION-DETAILS.md` §5。

## 已搬至（2026-12-05 領域規則掃描）

- agent/PROJECT.md §9
