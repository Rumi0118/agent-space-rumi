# 點擊座標落在螢幕外（outside any screen）[error]（2026-11-08）

## 2026-11-08 /game-log-review 建立
### 事實
- `0AutoLog\PokeCard_launch_output.txt`（SikuliX 標準輸出）共 64 筆 `[error] Location: outside any screen (x, y) - subsequent actions might not work as expected`；其中 31 筆在 11-08 18:25 那一輪（Temurin 64 位元啟動之後）、33 筆在檔內更早的部分。
- 座標集中：`(1353,1353)` 21 次、`(549,1353)` 14 次、`(552,1353)` 10 次、`(1354,1352)` 9 次、`(549,1352)` 7 次。
- 同檔內的 `[log] CLICK on L(1897,15)@S(0)[0,0 1920x1080]` 顯示本機螢幕是 1920x1080，y=1353 超出此範圍。
- 主 log 與 Detail 沒有找到與這些行對應的失敗；這一輪整體仍跑到 `RunPoolNew COMPLETE`。
### 不能說
- 不能說這些座標對應哪個動作、哪個函式（輸出沒有時間戳，也沒對上主 log）。
- 不能說它們造成了哪個失敗，也不能說無害（SikuliX 的訊息本身寫「後續動作可能不如預期」）。
- 不能說跟 64 位元切換有關：檔內釘版本前的部分也有 33 筆。
### 待裁示
- 要不要查：缺的證據是「這些座標是哪段程式碼點的」。候選做法：不改程式碼，先用該座標在 PokeCard.py 搜 `Location(`／`.offset(` 的呼叫點，或對照 launch output 前後的 `[log] CLICK` 行。
## 裁示結果(2026-11-08)
- 問題:64 筆 `outside any screen` 不知來源。使用者選「先查來源,不改程式(Recommended)」→ 決定:investigate(只對照程式碼與啟動輸出找出點擊來源並記錄,不改程式碼)。`待裁示` 已裁示;查證結果待追加。
## 查證結果(2026-11-08,依上面裁示只查來源、未改程式碼)
### 事實
- 啟動輸出裡 `[error] Location: outside any screen` 那一行,前後都是 `[log] CLICK on L(x,y)@S(0)[0,0 1920x1080]`(都在螢幕內),錯誤行本身沒有對應的 `CLICK` 行。所以這些座標**不是** SikuliX 已執行的點擊,是某個建立 `Location`／移動滑鼠的動作印的。
- `PokeCard.py` 與 `libs/common.py` 內以 `Location(`、`mouseMove`、`hover(`、`1353`、`1352` 搜尋:`libs/common.py` 的 `Location(` 用在 `pic_click` 隨機點擊（:327、:335 為 `Location(100,100)`）與拖曳（:531、:537）;`PokeCard.py` 有 `hover(m)`（:613、:897、:912）、`dragDrop(Location(...))`（:1074）、`click(Location(...))`（:1080、:1089）。沒有任何地方直接寫 1353／1352 這個數字。
- 座標形態:y 固定在 1352～1353,x 為 549／552／1353／1354,其中 (1353,1353) 的 x、y 相同。
### 不能說
- 找不到來源:沒有證據顯示是上述哪一處印的;不能說是 `hover`／拖曳／`pic_click`,也不能說不是。
- 不能說這跟 `mouse` 停放位置、遠端桌面視窗位置有關(沒查)。
### 待裁示
- 無新增。要確定來源需要「在錯誤出現前後加時間戳或函式標籤的偵測」(要動程式碼,須另走 `/game-fix`);或比對 `RemoteRun`／CRD 視窗座標,目前沒做。先留著。

## 2026-12-05 /game-fix：來源查到，已改（觀察中）
### 事實
- 來源：`BackTitle` 的 `pic_click(Pattern("1790755161824.png").similar(0.85).targetOffset(-216,394))`（註解「MUMU 的強制廣告」）。該樣板是「≡」圖示，首頁底部導覽列右端也命中（y≈959），加上偏移後落在 y≈1353，超出 1080。
- 標題畫面的「≡」在 y=141，偏移後點在「點擊畫面開始遊戲」，這一支是有作用的，所以規則保留，只略過螢幕外座標。
- 離線比對現有截圖：偏移後在螢幕外 660 張、螢幕內 52 張（全部是 y=141）。
- `BackTitle ad found` 在 11-20～12-04 的 log 共 604 次。
### 修改
- 新函式 `TitleTapNew(region)`：命中後只有目標 y 在螢幕內才點；`BackTitle` 原 3 行換成呼叫它。改前複本在 session scratchpad `PokeCard.pre-titletap.py`；最近完整跑完快照 `D:\GameKnownGood\PokeCard\2026-12-05_0145`。
### 實跑（單跑，不是排程輪）
- 候選版 14:36–14:48、接入版 14:50–14:59，各兩帳號：`outside any screen` 0 筆；標題畫面 y=535／536 有點、之後到首頁；首頁 y=1353／1354 沒點，截圖前後仍在首頁；`ExitAPP` 兩帳號後放鎖。
- 測試副本與 32 張截圖封存 `<NAS-SMB>\OldData\game-fix\pokecard\2026-12-05`。
### 還沒有的證據
- 排程輪還沒跑過這一版。看 `0AutoLog\PokeCard_launch_output.txt` 下一段 `PokeCard.bat start` 之後有沒有 `outside any screen`。不能說已修復。

## 2026-12-05 排程輪第 1 個樣本
- 15:52 起的排程輪：`PokeCard_launch_output.txt` 該段 0 筆 `outside any screen`、`EnterGame OPEN 259s`、`GREEN LIGHT`；晉升追蹤 1/5。上面「還沒有的證據」已補到第 1 天。

## 2026-12-15 晉升收尾（`TitleTapNew` → `TitleTap`，已改 PokeCard.py）
- 排程輪 `outside any screen` 0 筆且有 `EnterGame OPEN`：遊戲日 12-05、12-09～12-14（`PokeCard_launch_output.txt` 本機與 NAS 封存）。連續 5 日達標。
- 改動只有函式名與呼叫處名稱；`BackTitle` 是每輪呼叫一次的探測函式，本次沒改它的步驟，不轉 state flow。
- simply-1 | no | evidence: PokeCard.py:468-477 and the call at :549; the template, offset and on-screen guard trace to items\done-clicks-outside-screen-errors-20261108.md:30-35 and OPERATION-DETAILS.md §9:95-96, but nothing in the three named sources (that item, §9, AGENT.md) covers PokeCard.py:476-477 or :475 | deviation: the follow-up `pic_click("1790755102280.png")` with its `BackTitle ad found` log and `and onscreen` log condition (:476-477), and the `sleep(0.5)` (:475, which matches the default delay at common.py:313), have no SPEC section or user ruling words as a source
- 2026-12-15 已補出處（不改碼）：這兩處是改版前 `BackTitle` 原有行為，寫進 OPERATION-DETAILS §9；出處是原始碼，不是使用者原話。
- 改名後單跑（2026-12-15）：第一次 11:12 失敗在測試殼（沒設 `status_time`，未走到 `TitleTap`）；補上後 11:20–11:29 兩帳號 `TitleTapTest home`、`done remaining=[]`、`ExitAPP` 兩帳號、`outside any screen` 0、`Traceback` 0、鎖已放；11:28:56 `BackTitle ad found`（`TitleTap` 內的記錄行，表示該函式在最後版有執行到）。測試副本與 4 張測試截圖封存 `<NAS-SMB>\OldData\game-fix\pokecard\2026-12-15\`。
- 2026-12-15 結案：晉升收尾三件事完成（舊內嵌寫法已移除、函式正名、測試碼與截圖清掉）。
