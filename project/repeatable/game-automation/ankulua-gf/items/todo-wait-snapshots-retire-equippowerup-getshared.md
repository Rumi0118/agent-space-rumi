# `Wait_*` 逾時快照：Retire 流程持續、EquipPowerupCheck 與 GetShareDFBPostClose 增加

**狀態**：待辦（open）——**只做了次數盤點，未讀原因**
**發現日期**：2026-10-02（/game-log-review ankulua）

## 事實：`Snapshot: Wait_*` 型態次數（主 log）

| 型態 | 10-01 | 10-02 |
|---|---|---|
| `Wait_RetireSearchNameBlockClear` | 7 | 10 |
| `Wait_RetireSearchName` | 7 | 10 |
| `Wait_RetireMG` | 5 | 10 |
| `Wait_RetireOnlyShowReset` | 4 | 9 |
| `Wait_EquipPowerupCheck` | 3 | 10 |
| `Wait_EquipPowerupCheckDCheck` | 0（未列入前 8） | 4 |
| `Wait_GetShareDFBPostClose`／`...Check` | 0（未列入前 8） | 各 4 |
| 全部 `Wait_*` 合計 | 36 | （前段約 60+，未精確加總） |

分開記錄的三個現象（不合併成單一因果）：
- **Retire 流程**（`GFGunSell` 系的選槍／篩選步驟）：兩天都有，10-02 次數較多；例：10-02 19:10 `Wait_RetireDCheck`、19:12 `RetireAll`。
- **EquipPowerupCheck 連發**：10-02 03:44~03:58 約每 4 分鐘一組（`EquipPowerupCheck`＋`DCheck`），04:19~04:20 再 2 筆，共 10 筆；`GirlsFrontline` 這段時間在 `Equip Powerup`。
- **GetShareDFBPostClose**（新型態）：10-02 18:45 `GetShareD Check Pass`（間隔 28800 秒）後 `Wait_GetShareDFBPostClose`／`...Check` 連發，隨後 18:45:49 `ExitGame`。

## 未做

- 對照樣板圖／截圖看每一種為何 timeout（`Wait_*` 快照在 `Detail\`）。
- 判斷這些是否影響結果（`GunSell: 0 / 99` 等欄位為何）。
- 與 10-01 以前的基準比對（log 健康度基準盤點見 [todo-log-health-baseline.md](todo-log-health-baseline.md)，**尚未做**）。

**disposition**：open。

## 補充（2026-10-06）：`GetShareD` 逾時幾乎每次都發生

統計（主 log；`GetShareD Check Pass` 為每 8 小時的檢查點，之後 `Wait_GetShareD*` 快照為逾時）：

| 日期 | Check Pass 次數 | 其後有 `Wait_GetShareD*` 逾時的次數 | 備註 |
|---|---|---|---|
| 10-02 | 12 | 4 | 18:45 之後 ExitGame |
| 10-03 | 7 | 3 | 03:38 起連續 5 個（Page／Button／FB／PostClose／PostCloseCheck） |
| 10-04 | 8 | **8**（每次 PostClose＋PostCloseCheck 兩個） | |
| 10-05 | 8 | 5 | 03:58 起連續 5 個 |
| 10-06（至 10:55） | 3 | 1 | 10:53 起 Button／FB／PostClose／PostCloseCheck 四個逾時，**10:55:10 ExitGame** |

- 規律：幾乎每次 `GetShareD` 流程都在最後的 `PostClose`／`PostCloseCheck` 步驟逾時（各約 12 秒）；偶爾更早步驟也逾時，之後可能 ExitGame（10-02 18:45、10-06 10:55）。**原因未查**（未開啟任何對應快照）。

## 第 34 輪（2026-12-06，唯讀；兩個現象分開記）

### GetShareD 分享後關閉失敗（3 次執行 2 次失敗）
- 23:42：`PostClose`／`PostCloseCheck` 兩個都逾時，畫面全黑（Android）。
- 04:36：兩個都逾時，畫面是 Facebook 的「新貼文」編輯頁（右上「下一步」）。
- 08:11：成功。
- 位置：`GirlsFrontlineInfoRoom.lua:86-94`。驗證修法需要實際跑分享（會產生一則 FB 貼文），動手前要使用者裁示。

### EquipPowerup 一輪 39 分 48 秒（00:27:17→01:07:05）
- 由 `ItemClean`（裝備滿）觸發 `GFEquipPowerup(1)`，共 24 圈（上限 25）；對照 12-05 00:18 一輪 7 圈 7 分 51 秒。
- `Wait_EquipPowerupCheck` 逾時 10 次、`...DCheck` 4 次（本段全日 14 次），集中在前 8 圈。
- 前段每兩圈掉回一次 `GFTitle`（00:33／00:38／00:43／00:48，各 2 分 5 秒～2 分 37 秒）。
- 畫面：`Check` 逾時時停在「妖精強化」頁（不是裝備強化）；00:30 `DCheck` 逾時時開著裝備詳情彈窗（左上「返回」）。
- `Equip Powerup: N` 計數在 Check 逾時的圈也照樣 +1（`GirlsFrontlineFactory.lua:493`），次數不代表強化成功。
- 位置：`GirlsFrontlineFactory.lua:449-494`。為何會跑到妖精頁／點開詳情：尚未查明。

## 2026-12-06 game-fix --all 查證：EquipPowerup 39m48s 成因（尚未修）
- 每日額度內 25 次強化，正常一輪約 1 分（00:49→00:50 等）；耗時主因是失敗輪：`Wait_EquipPowerupCheck` 逾時＋`Wait_EquipPowerupCheckDCheck` 逾時＋BackToTitle 2～2.6 分，單輪 5 分左右，12-06 00:29–01:07 共 5 次。
- 失敗畫面（Detail/GirlsFrontlineWait_EquipPowerupCheck.png_0030，DCheck 同畫面）：開著「裝備詳情（DATASHEET）」彈窗（EOT 506），蓋住強化確認按鈕，所以 Check／DCheck 都找不到。彈窗是前一步在裝備清單點選時誤點開。
- 修法方向（未實作）：Factory.lua:443-496 轉 state flow `GFEquipPowerupNew`（頁面→選主裝備→選素材→確認），認出裝備詳情彈窗（需新抓「返回」樣板，座標約 (160,115)）時先關彈窗再繼續，不退標題重來；實跑用假計數器限 3 次。
- 計數問題：`LogFile("Equip Powerup: "..LogFileCount(99,"EquipUp"))`（:493）在 Check 失敗時也計數，失敗輪消耗額度卻沒強化。
### 2026-12-06 更正與補充（使用者線索後）
- 更正上段：失敗有兩種畫面——(a) 裝備詳情彈窗蓋住 Check／DCheck（`Check_0030`、`CheckDCheck_0030/0045`）；(b) 停在「妖精強化」頁（`Check_0034/0049`，頁內無任何警告彈窗，所以不是耗材等級提醒）。
- 使用者線索：「裝備強化的提醒可能是提醒耗材等級太高／高等級的我沒有要自動消耗」。已記入 `agent/AGENT.md`「裝備強化：高等級耗材不自動消耗」。對應樣板 `EquipPowerupOver.png`（開發值遠超最大等級所需，即使如此也要強化嗎？）、`EquipPowerupHigh.png`（高星級），現行程式遇到即 break、不確認；12-03～12-06 log 沒出現過 break 紀錄，所以 12-06 的 39 分鐘不是這個提醒造成。
- `GFEquipPowerupNew` 設計限制：不得確認 Over／High 提醒；`exists("EquipPowerupHigh.png",10)`（Factory.lua:482）每圈固定等 10 秒也是耗時來源，state flow 版改成即時檢查。

## 2026-12-06 實跑結果（GFEquipPowerupNew，已接進主流程）
- 三次單跑（假計數 EquipUp、上限 3）：測試 1 卡在妖精強化頁，三圈 fake=0（頁面／主裝備檢查把妖精強化頁的選擇欄當成裝備欄）；加 `EquipPowerupFairyPage.png` 排除後，測試 2：第 1 圈 confirm 失敗→復原→第 2、3 圈成功（fake=1）；`main` 步驟驗收加「非妖精強化頁」後，測試 3：第 1 圈 main 失敗（偵測到妖精強化頁）→ 復原（點左選單「裝備強化」）→ 第 2、3 圈成功，`Equip Powerup: 1`、`Equip Powerup: 2`，`TEST equip go=true nil fake=2`，每圈約 48 秒，不再空等 confirm。
- 已知現象：每次從標題進入後的第 1 圈，在「選完主裝備→按選擇副裝備」之間畫面會跳到妖精強化頁（c60→c61，13:36:32→:37；偵測到時還沒點 confirm）；確切是哪一次點擊造成尚未定位（候選：主裝備選擇後的星星清單迴圈點擊）。目前由 state flow 偵測＋復原吸收，成本約 1 分鐘。
- 最後一圈成功不加計數是沿用舊函式行為（break 在計數前），未改。
- 耗材高等級提醒（EquipPowerupHigh／Over）一律不確認，見 AGENT.md 裁示。
- 接線：`GirlsFrontline.lua:536`、`:571`、`GirlsFrontlineFactory.lua:22` 已改呼叫 `GFEquipPowerupNew`；舊 `GFEquipPowerup` 保留。**觀察期從 2026-12-06 起算，連續 5 個排程日 live 看到 `Equip Powerup: N` 才晉升（規則 11）。** 無 commit 備份（無 known-good 快照涵蓋新函式）。


## 2026-12-06 GetShareD 成因與修法（game-fix --all gf）
- 成因：點 FB 後發文頁約 14 秒才開（13:10 截圖：PostClose 時仍是遊戲畫面，同輪 14 秒後才出現發文頁；04:36 截圖 PostClose 樣板相似度 1.000）。舊版每步只等 5 秒就放棄→ExitGame→整輪重跑約 4 分鐘。
- 流程按 X 再按「捨棄」，不會發文（先前「會產生 FB 貼文」的假設是錯的）。
- 修法：GFGetShareDNew（GirlsFrontlineInfoRoom.lua，state flow：inPage/page/button/fb/close/discard），沒到的畫面留在原地重新偵測，不另設秒數／次數；GFGetReward 已改呼叫它。known-good：evidence\known-good-2026-12-06-inforoom。
- 單跑：TEST getshared go=true true（14:14:42；fb 步驟第一次 5 秒內發文頁未出現→重試成功，無 ExitGame）。接線後最終版尚未實跑，待下次 8 小時檢查點看 GetShareD Check Pass 後有無 RunFlow fail: fb／Wait_GetShareDFB*；觀察期自 2026-12-06 起 5 個排程日。無 commit 備份。

- 2026-12-06 22:51:26 GetShareDNew 觀察：fb 步驟 `RunFlow fail: fb`（FB app 開啟後畫面全黑，截圖 `GirlsFrontlineGetShareDNewRetry.png` 22:51:29），外層重試走 ExitGame→重進，22:52:41 ExitGame end。這是觀察期第 1 天第 1 筆 fb 失敗；是否重試後成功、FB 黑畫面持續多久，待下一次 GetShareD 看 log。
- 2026-12-06 22:50:59～22:51:45 GetShareDNew 實跑完整記錄（Detail log）：run page→button→fb（22:51:18 點 FB，`exists(GetShareDFBPostClose,5)` 5 秒內沒等到→`RunFlow fail: fb` 22:51:26）→重試時 DetectStage 認出發文頁，從 close 接續（22:51:36）→discard（22:51:43）→回傳成功，總共 46 秒，沒有整輪重跑；之後無再失敗。意思：fb 步驟 5 秒等待仍偏短（FB 發文頁約 14 秒），但狀態機重試能自癒，這次沒有造成 ExitGame 重跑。本功能每 8 小時才執行一次（28800 秒），這是第 1 次實際執行的確認事件。

- 12-07 review：`RunFlow fail: fb`→`unknown stage`→ExitGame 3 次（10:56、14:46、17:10）＋21:05 1 次；均在測試假函式污染期間（CloseAllApp 無效），見 done-testrun-residue-resynced-stubs-production-1207。

## 2026-12-08 EquipPowerup 素材清單沒打開
- 失敗截圖 `Detail\GirlsFrontlineWait_EquipPowerupCheck.png_0501.png`＝強化主頁、沒有選任何裝備（「+選擇裝備」點了沒反應或清單沒開）。
- `GirlsFrontlineFactory.lua` 新增 `GFEquipOpenListNew()`（點完確認主頁按鈕消失，10 秒仍在才補點一次），`GFEquipPowerupNew` 改呼叫它並拿掉盲點的第二次點擊。尚待當日單跑驗證，未過就從快照 `D:\GameKnownGood\GF\2026-12-08_0952` 還原。

## 2026-12-08 單跑（`GFEquipOpenListNew`）
- 裝備清單第一次點擊即開啟；之後遊戲跳出高星耗材提醒，腳本未確認並停止（`Equip Powerup Source high break.`），EquipUp 維持 8。超過每日上限的 2 星路徑未走到。

## 2026-12-08
- 12:38 分享的 `RunFlow fail: fb` 由重試自行完成（FB 頁面約 14 秒才出現）。

## 2026-12-14 log-review gf
- 12:59～13:05 `Gun Full` 後的拆解，RetireLevel／SearchName／BlockClear／MG／OnlyShowReset／DCheck 連續找不到，耗時 5 分 44 秒（平常約 1 分 40 秒）；13:06 截圖軍營 514/510（超量），13:06:26 `GunPowerupError`。
- 22:46 `RetireAll` 截圖軍營 475/510，超量沒有持續。
