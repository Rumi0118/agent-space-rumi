# `InfinitePass()` 結尾的 `BackTitle()` 連續兩次跑滿 15 分鐘才被 `ExitAPP()` 強制離開，之後整個遊戲重啟

**狀態**：待辦（open；2026-10-07 診斷截圖已部署，並於 10-07 23:08 首次被真實 timeout 觸發、留下畫面；根因**未知**；呼叫點不只 `InfinitePass()`，見 2026-10-08 追加）
**發現日期**：2026-10-06（`/game-log-review nikke` 例行檢查，`BackTitle_WhileForceBreak` 標籤回原始碼分類時發現）

## 事實（log、Detail log、原始碼逐項核對）

| 發生時間 | 前一筆 log | 本項 log | 之後 |
|---|---|---|---|
| 10-05 run#3（日曆日 10-06 00:24） | `00:08:22 InfinitePass_enter check` | `00:24:28 ExitAPP_Start` → `00:24:36 BackTitle_WhileForceBreak` | `OpenRemote ClickRemote` → `EnterGame_StartNikkeLauncher`（00:25:01）→ 遊戲重啟，run 最終 00:37:22 乾淨結束 |
| 10-06 run#1 | `05:49:41 Infinite Enter`（第二次 `InfiniteEnter`） | `06:04:58 ExitAPP_Start` → `06:05:05 BackTitle_WhileForceBreak` | `OpenRemote ClickRemote` → `EnterGame_StartNikkeLauncher`（06:05:23），run 最終 06:20:06 乾淨結束 |

1. 每次中間隔 15～16 分鐘，**主 log 完全沒有任何一行**。
2. 10-06 的 Detail log（本機）這 15 分鐘共 485 行，其中約 20 輪規律的探測（約每 46 秒一輪，如 `1722857068434.png`、`1734404597138.png`、`1722240531432.png`、`1734405368431.png`、`1755663207856.png`、`Enter_chrome_BX303-1.png` 的 `[pic_click][exist] Not Found`），**整個清單與 `BackTitle()` 的迴圈本體（`Nikke.py:160-188`＋`CloseLevelUpBuy()`）一致**，且沒有 `CloseRemoteChrome()` 的圖（`1780491282640`／`1782040338310`／`1780493586634`）。也就是：`InfinitePass()` 最後一步 `BackTitle()`（`Nikke.py:268`）持續找不到「回到首頁」的判斷（`1773153628191.png` ＋ `1722240300991.png`，兩個都是**沒有 log 的裸 `exists(...,0)`**），一直跑到 `timeout = 15 * 60`（`:150-155`）→ `ExitAPP()` → 重新啟動遊戲。
3. **沒有這 15 分鐘任何一張畫面**：10-06 05:49～06:06 本機 Detail 沒有任何 `.png`（探測是 `method="exist"`，不會截圖）；10-05 那次也找不到。**所以不知道當時畫面是什麼**。
4. 發生頻率：10-02～10-04 共 4 輪有跑完 `InfinitePass()`（都沒有 `BackTitle_WhileForceBreak`）；10-05 run#2 `InfinitePass` 正常結束、後面也沒有；10-05 run#3 與 10-06 run#1 兩次都出現。**兩次之外沒有其他發生**。

## 與其他項目的關係（先分開記錄，不假設因果）

- 同一天（10-05）早上的 run#1 有遊戲 PC 畫面被「遠端桌面連線」錯誤對話框蓋住的現象（見 [[todo-2026-10-05-remote-desktop-error-dialog-covering-game-screen]]），但本項目發生在**晚上 run#3 與隔天 10-06**，目前**沒有任何畫面證據**證明當時畫面上有沒有這個對話框，不能預設是同一原因。
- 不同於 [[todo-2026-10-03-0533-run-ended-without-nikke-end-after-tribetower]]、F2：這兩次 run 最後有乾淨結束、有 `Nikke_End`，`BackTitle` 15 分鐘 timeout 是設計好的恢復機制（`ExitAPP()` 後重啟）有作用的結果，**代價約 15 分鐘＋一次遊戲重啟**。

## 為什麼列 defer、可能的方向（僅列選項，**不是這輪要做的決定**）

- 沒有畫面就沒辦法判斷是「首頁判斷圖過期」「畫面被別的視窗蓋住」還是「遊戲狀態異常」。依 `commands/sikulix-maintain-method.md` 規則 4（預期要出現的畫面確認要有失敗截圖），低風險的診斷補強是在 `BackTitle()` 的 15 分鐘 timeout 分支（`:152-155`，進入 `ExitAPP()` **之前**）加一張 `common.CapturePic(...)`，下次重現就有畫面可看——**只加診斷、不改流程**。
- 兩次樣本數太少，不能說趨勢。

## 2026-10-07 追加：診斷截圖已部署（`/project-run`，plans/nikke-backtitle-timeout-capturepic）

- 做了什麼：`Nikke.py` `BackTitle()` 的 15 分鐘 timeout 分支、`ExitAPP()` **之前**新增 2 行（一行指標註解＋`common.CapturePic(str(time.strftime('%H%M%S'))+"_BackTitleBreak")`，`Nikke.py:153-154`）。game-automation repo commit `b8f9548`（只含這 2 行，未 push；使用者工作區的 `MissionSpeEndDate`／`MissionSpeMissionRepeat` 未 commit 修改原樣保留）。timeout 值、`ExitAPP()`、流程順序都沒改。
- 狀態（10-07 當時；**10-08 更新：已於 10-07 23:08 首次觸發，見下一節**）：**尚未被真實 timeout 觸發、截圖效果未驗證**；`CapturePic` 只保證攔住 Python 層 `Exception` 並寫 log，Java 層例外沒有證據（已記為 accept 的殘餘風險）。**根因仍未知**，本次沒有做任何根因判斷。
- 下次重現時去哪裡看：本機 `0AutoLog\Detail\<HHMMSS>_BackTitleBreak.png`（已封存日在 NAS `Record\Detail\`），時間要對得上主 log 的 `BackTitle_WhileForceBreak` 前一刻；若沒有這張圖，再查主 log 有沒有 `CapturePic Error`。
- 完整 Contract／Evidence：`plans/nikke-backtitle-timeout-capturepic/`。

## 2026-10-08 追加：診斷截圖首次真實觸發（`/game-log-review nikke`，10-07 run#2）

事實（主 log、原始碼、截圖逐項核對）：
- 發生時間：10-07 run#2（22:41:12 起）。主 log 由新到舊：`22:52:48 FrontlineBaseGetHeartStep_WhileForceBreak` → （15 分鐘主 log 完全無行）→ `23:08:06 ExitAPP_Start` → `23:08:14 BackTitle_WhileForceBreak` → `23:08:16 OpenRemote ClickRemote` → `23:08:41 EnterGame_StartNikkeLauncher`，之後 `GetHeartEnter`（23:12:03）重新進入、run 於 00:42:20 乾淨結束（無 Exception）。這是第 3 次 `BackTitle_WhileForceBreak`（前兩次 10-05 run#3、10-06 run#1）。
- **呼叫點與前兩次不同**：`Nikke.py` `FrontlineBaseGetHeart()` 迴圈 `runtime > 12` 印 `FrontlineBaseGetHeartStep_WhileForceBreak` 後 `break`，接著呼叫 `BackTitle()`（`:509`）。前兩次的前一筆 log 是 `InfinitePass` 相關。所以「只發生在 `InfinitePass()` 結尾」不成立，檔名裡的 `after-infinitepass` 只描述前兩次，**沒有改檔名**。
- 診斷截圖：`0AutoLog\Detail\230805_BackTitleBreak.png`（mtime 23:08:06，與 `ExitAPP_Start` 同秒；檔名 21 字元未被截斷；主 log 沒有 `CapturePic Error`）。畫面內容：遠端桌面裡的遊戲視窗停在**「諮詢」列表頁**（頂部標題「諮詢」，分頁 ALL，右上「諮詢次數 0/10」呈灰色，列表有多位妮姬的好感度 RANK／COMPLETE 卡片，左下有「返回」與首頁按鈕）；沒有「遠端桌面連線」錯誤對話框、沒有其他視窗蓋住。
- 同一輪 22:51～22:52 主 log 連續 `GetHeartStep` ↔ `PeopleCheck fail` 交替（run#2 全輪 `PeopleCheck fail` 26 次），run#1 同樣有 2 次 `GetHeartStep_WhileForceBreak`（04:28、04:34）但**後面的 `BackTitle()` 沒有 timeout**。run#2 也有第 2 次 `GetHeartStep_WhileForceBreak`（23:16:57，重啟後），之後也沒有 timeout。

目前能說的／不能說的：
- 能說：診斷截圖機制在真實 timeout 時有效（有圖、沒報錯）；這次 `BackTitle()` 超時時畫面停在「諮詢」列表頁。
- **不能說**：為什麼 `BackTitle()` 迴圈沒有離開這一頁（沒有逐張核對 `BackTitle()` 迴圈裡每個樣板圖是否能在這個畫面上命中；`1773153628191.png`／`1722240300991.png` 是首頁判斷，裸 `exists(...,0)` 沒有 log）；也不能把前兩次（`InfinitePass()` 結尾，無畫面）推論成同一畫面；`GetHeart` 為何走到 `PeopleCheck fail` 迴圈也不在本項範圍。三個現象（GetHeart 迴圈上限、BackTitle timeout、諮詢次數 0/10）先分開記錄，不假設因果。
- 可能的下一步（**僅列選項，未裁示、尚未實作**）：(1) 在 `BackTitle()` 迴圈內，對「諮詢」頁加一個返回／首頁判斷（需先 `sikulix-maintain-checklist.md` 11 組，且要驗證樣板圖，屬改流程，不是診斷）；(2) 繼續累積樣本——下次再有 timeout 時看是不是同一畫面；(3) 另外查 `GetHeart` 在諮詢次數用完（0/10）後的行為，這屬於 `FrontlineBaseGetHeart()` 的既有項目（見 `done-frontlinebase-getheart-hang-fix-f13.md`）。
- 後續觀察：該截圖 `230805_BackTitleBreak.png` 會被 `push-log.ps1` 封存到 NAS `Record\Detail\`（本機約保留 2 天）；若要保留當事證，需在封存前複製。

## 2026-10-08（傍晚）追加：10-08 run 沒有再發生 timeout

事實（`Nikke_2026-10-08_Log.txt`，04:08:04～06:13:17 乾淨結束；查詢時間 18:52）：
- 主 log 沒有 `BackTitle_WhileForceBreak`、沒有 `CapturePic Error`；本機 `Detail\` 今日沒有新的 `*_BackTitleBreak.png`（只剩 10-07 23:08 的 `230805_BackTitleBreak.png`）。
- 同一個 `FrontlineBaseGetHeart()` 呼叫點：`GetHeartStep_WhileForceBreak` 04:28:25、04:34:04 兩次，之後 `BackTitle()` 都**沒有**走到 timeout（沒有 `ExitAPP_Start`／`BackTitle_WhileForceBreak` 接在後面）。`InfinitePass()` 結尾的 `BackTitle()` 同樣沒有 timeout。
- 累計仍是 3 次 `BackTitle_WhileForceBreak`（10-05 run#3、10-06 run#1、10-07 run#2），**只有最後一次有畫面**；10-08 沒有新樣本。10-08 run 的結果不能推論「已經改善」，單輪沒發生只是沒有新資料。

目前能說／不能說、可能的下一步選項與 2026-10-08 凌晨那節相同，沒有新增證據，**不重複改寫**。
- 事證封存（2026-10-08）：10-07 23:08 的診斷截圖 `230805_BackTitleBreak.png` 已複製到 `../runtime/evidence/2026-10-07-backtitle-timeout/`（含 `MANIFEST.md`：來源、sha256、主 log 兩行原文、畫面所見）；原檔未動，資料夾僅在工作區、未 commit。

## 2026-10-18 追加（`/game-log-review nikke`；第 4 次觸發）
- **10-17 run#2 22:49～22:50**：`BackTitle()` 15 分鐘 timeout 第 4 次（`22:50:01 WhileForceBreak`），**呼叫點是 `SimulationRoomQuick()` 結尾**（`Nikke.py:817-839` 以 `BackTitle()` 收尾）——與先前的 `InfinitePass()`、`FrontlineBaseGetHeart()` 結尾合計至少 3 個不同呼叫點。
- 診斷截圖 `Detail\224952_BackTitleBreak.png`（`common.CapturePic` 機制再次驗證可用）：**畫面是大廳**，方舟圖示與「付費商店」字樣都在畫面上（旁邊有 LITTLE WITCH TRICK 橫幅）。
- 離線驗證（SikuliX `Finder` 對該截圖，沒碰遠端）：離場條件的兩張樣板 `1773153628191.png`（方舟圖示）命中 0.989、`1722240300991.png`（付費商店，targetOffset 前的樣板本身）命中 0.969——**截圖當下兩張樣板都能命中，樣板不吻合不能解釋這一次**。
- 不知道：這 15 分鐘畫面上實際是什麼（只有 timeout 當下的一張）。「大廳較晚才出現、而 `BackTitle()` 迴圈裡 timeout 檢查在離場檢查之前（`Nikke.py:152` vs `:158-161`）」只是候選，**未驗證**；兩條 `exists(...,0)` 都沒有 log，無法回溯。
- 沒有程式碼改動。若要加診斷：只能新增截圖／log（使用者 10-15 裁示「可以新增截圖，不要新增動作」），需使用者決定。

## 2026-10-20 追加（`/game-log-review nikke`；第 5 次觸發）

- 10-20 run1 07:10:52 `BackTitle_WhileForceBreak`：log 順序 `PVP_Champion` 06:53:47 → `ExitAPP_Start` 07:10:44 → `BackTitle_WhileForceBreak` 07:10:52 → `OpenRemote` 07:10:55 → launcher `RunCMD` 07:11:23 → `EnterGame_StartGame` 07:12:27。呼叫點在 `PVP_*` 之後（06:53:47～07:10:44 之間主 log 無行約 17 分鐘，符合 15 分鐘上限）。
- 診斷截圖 `Detail\071043_BackTitleBreak.png`（已開）：畫面是**方舟大廳**（LOST SECTOR／TRIBE TOWER／SIMULATION ROOM／ARENA／INTERCEPTION／SOLO RAID／MUSEUM）。上次（10-17）截圖是主大廳；這次是方舟分頁，兩次畫面不同、分開記。
- 本次**沒有**做離線 `Finder` 樣板比對（10-18 做過的那個步驟），所以「離場樣板是否能在這張截圖命中」未驗證。
- 不知道：這 15 分鐘的畫面變化。沿用先前結論：診斷只能新增截圖／log、不新增動作，需使用者裁示。

## 2026-10-20 run2 追加（`/game-log-review nikke`，17:59 補查；13:10:09）

- 事實：`13:10:09 BackTitle_WhileForceBreak`，呼叫點為 `SimulationRoomQuick()` 結尾（`Nikke.py:942`；前一行 `12:53:56 FinishBattle_WhileForceBreak`、`12:54:01 Failed 1749691022536.png`）。`13:10:00 ExitAPP_Start`（`CapturePic` 在 `ExitAPP` 前，`130959_BackTitleBreak.png` 檔名 13:09:59）→`OpenRemote` 13:10:12／13:10:30→launcher `RunCMD` 13:10:44→`EnterGame_StartNikkeLauncherEnter` 13:11:44→`EnterGame_StartGame` 13:11:48→`InterceptionBOSS_Tuesday Skip` 13:14:08（後續流程正常往下跑）。
- 事實（已開 `130959_BackTitleBreak.png`）：畫面＝模擬室「請選擇增益效果 1/3」對話框，與 12:53／12:54 兩張同一畫面、同一 16 分鐘沒變化；**不是大廳或方舟主選單**（10-17、10-20 run1 的 `BackTitleBreak` 截圖是大廳／方舟）。`BackTitle()` 迴圈的返回／回大廳樣板沒有對應此對話框按鈕的證據（未逐一開圖比對 `BackTitle()` 內樣板）。詳見 [[done-2026-10-08-finishbattle-100-cap-0531-0542]] 同日節。
- 累計：`BackTitle_WhileForceBreak` 已知 10-17 22:50、10-20 07:10:52、10-20 13:10:09（先前實例見上方各節）；本次呼叫點與 10-17 相同（`SimulationRoomQuick` 結尾），但畫面不同（10-17＝大廳）。成因未判定，無修法構想。

## 2026-12-04 /game-fix 現況
- `BackTitle_WhileForceBreak`：11-25～12-01 每日 0～5 次、12-02 11 次、12-03 4 次、12-04 早班 0 次。根因仍依各次畫面分開判定；保持開啟。

## 2026-12-12 /game-fix --all 查證
12-05～12-12 BackTitle_WhileForceBreak 6 次（12-05:1、06:1、09:2、10:2），12-11、12-12 0 次；仍依各次畫面分開判定，保持開啟。

## 2026-12-14 /game-fix --all（06:56:14 第 1 次當日觸發）

- 呼叫點：`PVPSpecial` 第 2 場打完（06:40:41）後的 `BackTitleNew`。
- 點擊紀錄（`Detail\Nikke_2026-12-14_Log.txt`，逐次點擊都有）：06:41～06:56 每圈約 70 秒，每圈點首頁 `1722240531432` 再點返回 `1722240545412`；畫面只從特殊競技場清單（06:43:33 `064333_BackTitleHomeSt*.png`）退到競技場大廳（06:56 `065606_BackTitleBreak.png`）。離線比對三張截圖，返回鍵固定在 (243~244,878)、首頁鍵在 (314~315,876)，位置正確 → 點到位置但畫面多半沒跳轉。ExitAPP 重開後 06:58 恢復正常。
- 附帶：`點擊關閉畫面`（`1730607207757`，相似度 0.7）在這幾張上誤中 0.72／0.79（不在彈窗上），每圈多等 10 秒找「確認」；不是沒跳轉的原因。
- 原因未定（遊戲端卡住／遠端輸入延遲兩者都可能）。曾把診斷截圖改成第 3 次起每圈一張，simply-check 判 `no`（門檻「3」無出處）；不設門檻會每天多約 200 MB（今天首頁鍵點 153 次），已還原成原樣。下次卡住時比對第 3 次與 `BackTitleBreak` 兩張截圖。
