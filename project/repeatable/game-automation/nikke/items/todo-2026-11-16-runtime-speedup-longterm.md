# 長期任務：加快 Nikke 流程，縮短從開始到結束的總時間

**狀態**：永遠持續改進（檔名維持 `todo-`、不改 `done-`；**但每次 `/game-fix --all`、`/game-log-review` 都必須推進一輪**，沒推進就是漏做，不得歸為「等待中」或「無可修項目」）
**建立日期**：2026-11-16（使用者指示）
**類型**：長期改進，不是單一症狀；不與任何單一 fail item 合併（各症狀仍各自有 item，本 item 只收「時間」維度）

## 主目標

縮短 `Nikke.py` 每一輪**從 `Nikke_Start` 到 `Nikke_End` 的總時間**。一輪一輪持續改進：每輪找出最大的時間浪費→小幅改→實跑量測→留下數字→再找下一個。

## 做法（每一輪都照這個走）

1. **量測**：用 log 的函式起訖時間算每個函式耗時，排出最耗時的前 5 名（用 `game-log-query` 的 `list-runs`／主 log 的函式起訖行；缺資料先補量測再談優化）。
2. **挑一個**：選「耗時大＋原因已有證據」的一個項目；原因沒證據先蒐集事實，不猜。
3. **小幅改**：走 `/game-fix` 流程（快照→改→單跑到成功→6A→ExitAPP→拔測試碼→封存→寫回）。
4. **量測改後**：同一函式改前改後的耗時對照，寫進下方「輪次紀錄」；沒有數字的不算完成該輪。
5. **回歸檢查**：該函式的成功確認事件仍在（例如 `_Complete` 行、計數檔），不能為了快而少做事。

## 護欄（不得違反）

- **縮短等待要有證據**：只有證據顯示操作仍安全才縮短，不盲砍（見 memory「Cut waits only with proof」）。
- **規則 10**：逾時只能「復原後重試」，不得靠跳過來變快。「條件客觀上做不到」（如時段外、每日次數用完）才可提早判定，且須先經使用者裁示。
- **快 ≠ 少做**：總時間下降但完成數／計數下降，視為退步。
- **最小幅度**：不新增 fallback／新功能，除非使用者裁示。
- 每輪只動一個項目，才能歸因。

## 基準線（2026-11-15 本機 log，單輪起訖）

| 輪 | Start | End | 總時間 |
|---|---|---|---|
| 11-15 run1 | 04:07:05 | 06:29:59 | 約 2h23m |
| 11-15 run2 | 18:49:10 | 20:42:45 | 約 1h54m |

（11-15 另有 23:06～23:20 的 PVPchampion 單跑，是我的測試，不算正式輪。10-20 的三輪為 1h51m～5h24m，差距主要來自救援循環，見 [[todo-2026-10-06-backtitle-15min-timeout-after-infinitepass]]。）

## 已知時間浪費候選（尚未逐一量測，只是起點；每一項改前都要先補證據）

| # | 候選 | 目前證據 | 狀態 |
|---|---|---|---|
| 1 | 冠軍爭霸賽回合在「結束」狀態仍耗約 8 分鐘才 Fail（佔鎖） | 11-15 23:11:41→23:19:46；NAS 上 `PVPchampion Fai` 截圖多在 23:xx，傾向是每日時段截止（日期對應未確認）。見 [[todo-pvpchampion-fail-0831-f11]] | 待裁示（提早判定屬新行為、涉規則 10） |
| 2 | 好友 GetHeart 連續 `PeopleCheck fail`、迴圈耗盡上限 | 10-20／10-21 STATE 有 56 分鐘、24 次失敗等記錄；11-15 已改版，尚未重新量測 | 待量測 |
| 3 | Balalink 約 5～15 分鐘，含 `visited` 卡住與 like 找不到的空轉 | 見 [[todo-balalinkpostclick-15min-timeout-visited-stuck]]、[[todo-2026-11-14-balalink-daily-tasks-not-completed]] | 待量測（且 11-15 起已改新版） |
| 4 | 救援循環（BackTitle 逾時→ExitAPP→重開）每圈約 N 分鐘 | 見 [[todo-2026-10-06-backtitle-15min-timeout-after-infinitepass]] | 屬「一開始不出錯就不需要」，優先修觸發原因而非救援本身 |
| 5 | 固定 `delay`／`sec` 等待總和 | 未量測 | 須逐項證據（規則見護欄） |

## 待裁示

無（目前沒有需要使用者決定的事；候選 1 要動手前會先問）。

## 輪次紀錄（只 append）

| 輪 | 日期 | 目標函式 | 改前 | 改後 | 回歸確認 | 結果 |
|---|---|---|---|---|---|---|
| 0 | 2026-11-16 | （建立基準線） | 見上表 | — | — | 尚未開始改進 |

## 本專案唯一的效率主 item（2026-11-24 使用者：「那就把每個遊戲的改善專案都各自統整成一個如何？」）
- 本檔是此專案改善效率的主 item。`/game-log-review` 每次 review 的「跑的時間」記在下方「review 跑的時間」；`/game-fix` 最後結案報告的效率成效取自下方「結案成效」（規則來源見 `skills/game-fix/history/requirements-raw.md` 558）。
- 同主題的 10-22 規劃（S1–S5 調查與候選 C1–C9）已併入本檔最下方「附錄」（2026-11-27）。

## review 跑的時間（每次 `/game-log-review` 記錄）
- 2026-11-25 00:19 review（11-24 兩輪）：早班 04:07:30→06:15:29（約 2h08m）；晚班 20:20:08→22:26:52（約 2h06m44s）。晚班 InfinitePass 21:57:52–22:15:15 共 11 圈 `Infinite Enter`、每圈 5 個 Failed（約 17 分鐘空轉，最後 `InfinitePass_enter fail`），是該輪最大單項浪費；細節見 `todo-2026-11-16-infiniteenter-all-images-failed.md`「2026-11-25 review」。
- 2026-11-25 08:29 review（11-25 早班）：04:03:01→06:20:57（約 2h17m57s），比 11-24 早班長約 10 分鐘。其中 PVProokie 只花 1m49s（0 場，見 pvprookie item），所以變長不是它造成；其餘分段沒有逐段比對，原因未查。
- 2026-11-27 review（11-25 晚班～11-26 晚班）：
  - 11-25 晚班：19:33:10 Start（19:00 起等鎖 33 分）；第一輪 20:49 後被 tray Stop 殺行程中斷（20:51:34 killed 4，見 `done-2026-11-27-nikke-run-silently-died-1125-evening.md`）；21:00:48 第二輪 21:03 launcher 失敗又中斷；00:00:05 第三輪→03:16:09 End（3h16m）。從 19:00 排程點到 End 共約 8h16m，其中含使用者手動 Stop 與重啟（20:51、21:06），最後完整 run 3h16m。
  - 11-26 早班：04:03:58→05:58:51（1h54m53s），是這幾天最短的一輪。
  - 11-26 晚班：19:31:08 Start→launcher 登入畫面迴圈（見 launcher item 11-27 追加）→21:07:24 重啟 Start→00:04:46 End（2h57m22s）；扣掉迴圈，實際跑約 2h57m。19:31→00:04 全程 4h33m，迴圈吃掉約 1h37m。
  - 觀察：效率損失最大的不是功能慢，而是「晚班起點失敗」（11-25、11-26 連兩天），遠大於任何單一函式的優化空間。
- 2026-11-27 13:41 review（11-27 重新排程那輪）：10:04 tray Stop 後，12:03:56 取得鎖 `Nikke_Start`（04:03 起排程等鎖約 8 小時），13:38 仍在跑、尚無 End（起訖與總分鐘待下次 review 補）。`BuyNormalNew refreshed` 13:28:30 成功，11-26 04:52:43 也成功（連 2 個排程日有確認事件）。11-27 00:32–01:50 另有 MissionSpe 單獨補跑 5 次，見 `done-2026-11-27-missionspe-rerun-loop-after-midnight-5-runs.md`。
- 2026-11-28 review（11-28 早班）：04:01:56 起等鎖（約 3 分），**04:04:56 `Nikke_Start`→06:18:35 `Nikke_End`＝2h13m39s**（比 11-25 早班 2h17m57s 短、比 11-26 早班 1h54m53s 長）。粗分段（取各函式 `_Start` 相鄰時間差，歸屬粗略）：EnterGame 04:06→04:10（約 4.5 分，含 launcher）；GetHeart 04:10:56→約 04:33（約 23 分）；RecycleRoom 04:35:22→04:59:54（約 24 分，仍失敗，見 `todo-2026-10-20-recycleroom-1753454920453-failed-x10.md`）；MissionSpe 05:34:25→05:49（約 15 分）；Balalink 05:59:51→06:18:04（約 18 分，06:05→06:18 同一篇貼文重複 3 圈「already liked → like not found after scroll → Failed 1778040700414」，每圈約 3 分，見 `todo-balalinkpostclick-f15-fix-triggered-still-failing-f17.md`）。本日最大單項浪費：RecycleRoom（約 24 分）與 GetHeart（約 23 分）、Balalink 空轉約 9 分。這次 review 沒有程式碼改動。

## 結案成效（每次 `/game-fix` 最後結案報告前整理：本次改動對上方時間記錄的實際影響，沒量到就寫沒量到）
- 2026-11-27 /game-fix missionSPE（MISSION 段樣板改版）：**對總時間沒量到影響**。這次改動是讓 MISSION 步驟不被跳過／不空轉（舊樣板 Not Found 會讓該段 wait 逾時），沒有縮短任何等待；本次測試重跑（約 1 小時，含兩次環境失敗）是單跑，不計入正式輪時間。效果要等 11-27 排程跑完才有數字（看 MissionSpe 區段起訖與是否出現 `mission not run`）。
- 2026-11-27 10:05 review（11-27 早班）：**Nikke 本日沒有跑到任何功能（0 筆 `Nikke_Start`）**。11-27 04:02:32 排程觸發 Nikke（PID=30684），04:03:34 起在 `RemoteRun_lock.txt` 前 `Semaphore detected, waiting`；04:27:31 該行程 finished（結束原因 log 沒寫、未查），04:27:32 排程再觸發（PID=22244），04:32:30 finished；之後另一個實例 05:18:22 起再次等鎖，到 10:04 持續每分鐘一行。鎖自 02:37:54 由 GF2 測試行程（`GF2_TestWaterNew5`）持有，同時 Ankulua、Bahamut 也在等。10:04:27 使用者按 tray Stop（killed 7、semaphore cleared），排程呈 `Scheduler paused`。因此 11-27 早班「從 Start 到 End」無數字可記；從 04:00 到 10:04 共約 6 小時為等鎖。獨立症狀見 `../../gf2/items/todo-2026-11-27-lock-held-by-gf2-test-blocks-all-runs.md`。這次沒有任何程式碼改動。


---

# 附錄：2026-10-22 縮短單輪時間規劃（2026-11-27 由原 item `todo-2026-10-22-speedup-run-duration-plan.md` 併入；原檔已封存 NAS `OldData\game-fix
ikke-gf2-items\`）


**狀態**：open（最高優先；蒐集階段；沒有任何程式碼改動；沒有任何已驗證的加速效果）

## 目前進度（2026-10-23 存檔，供接手）
- 已完成（只讀）：S1 多日分步耗時、S2 固定等待盤點、S3 BackTitle 樣板命中率、C1 LevelUp 補充、C9 前置（BackTitle 每圈耗時與圈數）。結果見下方各節。
- 使用者裁示累計：①縮短時間為最高優先（10-22）；②不可無證據直接砍 delay／wait／sleep，等待值可減但須先證明不出錯（10-23）；③改動走 `skills/game-fix/SKILL.md`：先過 checklist 11 組＋known-good 快照、一次一個函式、先新建並存 `XxxNew` 並 toggle 單跑、自己迴圈到實跑成功，遊戲 repo 腳本 commit 前先問；④候選 C1～C6 都列入（FrontlineBase 家族轉 state flow）。
- 候選清單：C1～C6（FrontlineBase 家族轉 state flow）、C7～C9（BackTitle）。目前**沒有任何候選達到可做的證據門檻**；其中 C1／C5／C7 含「縮短等待」成分，須先補證據。
- 下一項待收集（一次一項，收完先記回本檔）：`BackTitle` 多圈（≥2 圈占 61%）時，第一、二圈各點到哪些樣板、離開時最後命中什麼，找出多圈的典型原因；之後依序 C2／C3（MissionComplete／SetOff）、`FrontlineBase()` 重複呼叫是否真被略過、C4～C6。另待補：10-17 23:28 LevelUp 5 個 wait Failed 的截圖。
- 另一個 session：GF2 已做同樣規劃（`gf2/items/todo-2026-10-22-speedup-run-duration-plan.md`，措辭已改成條件式）。
- Git 現況（2026-10-23 使用者說「我把 git 刪掉了」，實測）：遊戲 repo `Sikulix-new` 已無 `.git`，`C:\ClaudeCode` 也無 `.git`；`workflow-backup` 仍有 `.git`（remote 依 memory 已移除，不 push／fetch）。因此「遊戲 repo 腳本 commit 前先問」「`Nikke.py` 未 commit 改動」等 commit 相關描述已不適用；改動的回復靠 `known-good.ps1` 快照，不靠 git。
- 使用者硬性裁示（2026-10-23，已寫入 `agent/AGENT.md` §3 規則 9、10）：現在沒有 git；沒有使用者允許不准改程式碼；要試一律在原程式碼以外另建函式。S5 因此只能「另建並存 `XxxNew`／獨立測試」，取代既有函式需使用者另行許可。
- 與本 item 無關、仍 open：`todo-2026-10-22-backtitle-stuck-scrap-shop-after-buyjunk`（卡住，輸入沒進遠端）；Nikke.py 目前有 3 輪 `/project-run` 的未 commit 改動，commit 前須先問使用者。
**提出日期**：2026-10-22（使用者問「有沒有辦法讓他再更快」，並要求先記成 item 再規劃步驟）
**動機**：使用者為了晚上能用電腦，把排程由 21:00 提前到 18:30；單輪時間越短越不佔用電腦。

## 事實
- 正常單輪時間（NAS 封存 log 的 `Nikke_Start`／`Nikke_End`，取 10-16～10-19）：
  - 凌晨 run（04:06 起）：2 小時 12 分～2 小時 42 分
  - 晚上 run：1 小時 35 分～2 小時 21 分
- 10-21 晚上那輪約 100 分鐘，依主 log 相鄰時間差歸給前一行函式的粗估（歸屬方式粗略，只能當方向）：

  | 步驟 | 約分鐘 |
  |---|---|
  | PVP | 11.9 |
  | `[pic_click]` 零散等待 | 11.4 |
  | FrontlineBase（另有 RecycleRoom 5.9、LevelUp 4.9、GetHeartStep 2.0 分列） | 10.8（含分列約 23.6） |
  | OpenBox | 7.2 |
  | MissionSpe | 6.7 |
  | TribeTower | 6.3 |
  | Buy | 5.5 |
  | BalalinkPostClick | 4.3 |
  | SimulationRoomQuick | 3.4 |
  | InfinitePass | 3.3 |
  | EnterGame | 3.3 |

- `BackTitle()`（`Nikke.py:148-190`）常態每圈約 2 分 12 秒（今天卡住期間的 Detail log 量到的圈長）；每圈約 20 個樣板 `exists`，每個 Not Found 要付一次等待。
- 今天 18:36 起的晚上 run，到 20:28 `BuyJunk skip` 為止花約 1 小時 52 分，在正常範圍內；之後的卡住見 `todo-2026-10-22-backtitle-stuck-scrap-shop-after-buyjunk`，與本 item 分開。

## 不能說
- 以上候選「改了會快多少」：未量測，不能寫成加速效果。
- 各步驟的耗時是依 log 時間差粗估，沒有逐步驗證歸屬；FrontlineBase 是不是在白等固定秒數：未看原始碼。
- `BackTitle` 每圈 2 分 12 秒裡哪一段是 `exists` 等待、哪一段是 `delay`／`sleep`：未拆。
- 沒有證據顯示縮短等待不會造成誤判。依 `sikulix-maintain-checklist` 群組 3，不能直接用縮 timeout／加速點擊換速度。

## 規劃（接下來的步驟；都是計畫，沒有被執行）
每一步完成標準寫在該步下；前一步完成並由使用者點頭才進下一步。

1. **S1 量測（只讀 log，不改程式碼）**
   - 做法：用 NAS 封存的多天晚上 run，逐步驟算耗時（同一套算法，取多天平均而不是只看 10-21），輸出各步驟的 min／max／平均。
   - 完成標準：有一張多天比較表，且標明歸屬規則；列出前 5 大步驟。
   - 邊界：只含有 `Nikke_End` 的完整 run；Start≠End 的 run 排除並註明。
2. **S2 拆解最大步驟（只讀原始碼＋log）**
   - 做法：對 S1 的前 2～3 大步驟（預期含 FrontlineBase 系列、PVP），對照 `Nikke.py` 找固定 `sleep`／`wait`／`delay`／`exists` 等待；log 內用步驟間的時間差標出「白等」的位置。
   - 完成標準：每個候選有「位置（行號）＋量到的秒數＋是等畫面還是固定秒數」。
3. **S3 `BackTitle()` 掃描順序分析（只讀）**
   - 做法：從多天 Detail log 統計每個樣板的命中次數，看命中率高的是否排在前面、從未命中的有幾個。
   - 完成標準：命中統計表；不調整順序，只提出建議。
4. **S4 把候選與風險寫進對應 item 的「待裁示」，由使用者挑哪些要做**
   - 每個候選附：預期省多少（量測值）、已知風險（對照 `sikulix-maintain-checklist` 群組 2、3、4、8、9、10、11）。
5. **S5 使用者挑定後，才進實作（每個挑定的候選各自走 `/project-run` 或 `sikulix-maintain-method`）**
   - **先新建並存的 `XxxNew` 函式測試，不直接改正式函式**（使用者 2026-10-23 再次提醒；依據 `skills/game-fix/SKILL.md` 步驟 3 的「先新建並存 `XxxNew` 再取代」）。流程：新建 `XxxNew`（正式流程維持不變、仍可跑）→ toggle-run 只跑這個新函式 → 以 log＋截圖確認實跑成功（含縮短等待時的多日無新增 Failed 證據）→ 才取代舊函式。沒有實跑證據不取代。
   - 動手前依 `sop-default-fix-flow.md` 步驟 0：完整過 `sikulix-maintain-checklist` 11 組，並用 `known-good.ps1 -Action snapshot` 做快照；一次只改一個函式。缺畫面證據時只可暫時加 `CapturePic #DBG`，不新增動作／函式／fallback。
   - 單跑：檔尾 toggle 只跑該函式、確認 `RemoteRun_lock.txt` 不存在、背景執行；每個 Failed 對一張截圖；沒成功自己迴圈改到實跑成功；收尾移除 `#DBG`／`#TMP`、`ExitAPP()`。遊戲 repo 腳本 commit 前先問；需動 `common.py`、終止行程、會觸發 `RebootRemote` 時先問。
   - 改一個、量一個：以改前改後多天的同步驟耗時對照，才能寫「變快」；單次一輪不算。
   - 若點擊流程適合，優先轉成 STATE FLOW（沿用使用者先前對 `/project-run` 的要求）。

## 與其他 item 的關係（不併）
- 卡住問題：`todo-2026-10-22-backtitle-stuck-scrap-shop-after-buyjunk`（輸入沒進遠端，未解）
- 另一個 BackTitle 15 分鐘逾時：`todo-2026-10-22-backtitle-timeout-after-pvprookie-defeat-screen`
- 這三件症狀不同、證據不同，分開處理；速度優化不能用來掩蓋卡住的根因。

## S1 結果（2026-10-22，只讀 log；10-12～10-21，21 輪完整 Start→End，來源 NAS 封存＋本機 10-21）
歸屬規則：主 log 倒序，相鄰時間差歸給「前一行」的函式前綴（`_` 前的字串；`[pic_click]` 另算），粗估，方向參考。
- 單輪時間：凌晨 run 122.8～163.5 分（10-20 04:05 那輪 323.7 分為離群，疑似另一類異常，未查，不納入結論）；非凌晨 run 93.1～175.0 分，18:00～23:00 起跑的晚間 run 93～141 分。
- 每輪平均分鐘（n＝出現的輪數，min–max 為該步驟單輪合計）：

  | 步驟 | 平均/輪 | n/21 | min–max |
  |---|---|---|---|
  | FrontlineBase（本體） | 17.7 | 21 | 0–45.2 |
  | `[pic_click]` 零散等待 | 15.4 | 21 | 2.6–37.2 |
  | PVP | 12.6 | 21 | 6.2–27.2 |
  | TribeTower | 11.7 | 21 | 5–35 |
  | OpenBox | 6.6 | 20 | 4.2–8.6 |
  | FrontlineBaseRecycleRoom | 6.2 | 21 | 5.6–13.4 |
  | BalalinkPostClick | 6.1 | 20 | 3.8–26.4 |
  | Buy | 5.8 | 21 | 5.2–8 |
  | EnterGame | 5.1 | 21 | 2.9–17.8 |
  | FrontlineBaseLevelUp | 4.6 | 21 | 2.5–5.4 |
  | MissionSpe | 4.3 | 20 | 0–11.9 |

- 同一步驟 min 與 max 差很多者（FrontlineBase 0–45、TribeTower 5–35、BalalinkPostClick 3.8–26、EnterGame 2.9–17.8、PVP 6–27）：差距來源（正常多做幾次戰鬥／遇到卡住或重試）未拆，不能直接當成「可縮的固定等待」。

## S2 結果（2026-10-22，只讀 `Nikke.py`＋`libs/common.py`）
- `common.pic_click` 的 `delay` 預設 0.5 秒（method=while 為 2、click_all 為 1），每次點擊後固定 `sleep(delay)`，再視 `click_away` 多點一次 (100,100)（`common.py:304-336`）。
- `Nikke.py` 內 `common.pic_click` 呼叫 257 處，其中 `click_away=True` 222 處，且多數同時寫了 `delay=2`；每個點擊後面固定多等 2 秒。這是 `[pic_click]` 零散等待的來源之一（log 上看到的是下一行才出現的時間差，所以歸給 `[pic_click]`）。
- 固定長等待（`delay>=10` 共 16 處，`sleep(>=5)` 共 9 處）：
  - `delay=14`：`FrontlineBaseGetHeartEnterList` :478-481（4 處，每次進諮詢名單固定 56 秒；`GetHeartStep` 最多跑 12 次／呼叫 2 次）、`FrontlineBaseLevelUp` :628-633（6 處，固定 84 秒）、`PVPchampionCheck` :726（1 處）、:991-993、:1027-1028（所屬函式未讀，S2 尚未拆）。
  - `sleep(10)`：`FrontlineBaseRecycleRoomUpdate` :604（每次更新一個種類，一輪 8 個種類＝固定 80 秒）、`FrontlineBase` :662（GetRewardDefense 之間）。
  - `sleep(14)`：`EnterArk` :689（每次進方舟；PVP／TribeTower／PVPchampion 都會經過）、`FinishBattle` :771/:774（戰鬥結束後）。
  - `sleep(5)`：:305、:309、:768、:799。
- 重複進入：`FrontlineBase()` :648-657 每個子步驟呼叫兩次（有每日完成旗標會直接略過，但第二次是否總是被略過未量測）。
- 這些固定秒數是不是「白等」：只讀程式碼看不出來，要看畫面載入實際需要幾秒。依 checklist 群組 3，不能直接把 14 改小；較穩的方向是把固定 `delay` 換成「下一張圖出現即前進」的 `wait`（本來就多數有 `method="wait"`，所以 `delay=14` 其實是在 wait 命中之後又多睡 14 秒）。這個推論要用多日截圖確認「命中當下畫面是否已可操作」才能成立，未驗證。

## S4 候選（使用者 2026-10-22 裁示「都列入」；皆未實作、未量測，預期省多少待量）
FrontlineBase 家族目前只有 `FrontlineBaseGetHeartStep`（:497）與 `FrontlineBaseRecycleRoomUpdateEnter`（:555）是 state flow；其餘仍是線性 `pic_click`。候選＝把下列線性函式改成 `common.run_flow`，並把固定 `delay=14`／`sleep(10)` 換成「下一張圖出現即前進」：
- C1 `FrontlineBaseLevelUp`（:625，6 個 `delay=14`＝固定 84 秒；平均 4.6 分/輪）——建議先做，步驟單純、好量前後。
- C2 `FrontlineBaseMissionComplete`（:426）、C3 `FrontlineBaseMissionSetOff`（:439）。
- C4 `FrontlineBaseRecycleRoomUpdate` 後半段（:572-604，現為 `StepsRun`＋`sleep(10)`×8 種類；平均 6.2 分/輪）。
- C5 `FrontlineBaseGetHeartEnterList`（:475，4 個 `delay=14`）。
- C6 `FrontlineBaseEnterBase`（:415）與 `FrontlineBase()` 本體（:645）的線性呼叫順序。
每項實作前須：完整過 `sikulix-maintain-checklist`（群組 2、3、4、8、9、10、11）、無 active `java -r Nikke.sikuli`、改一個量一個（多日同步驟耗時前後對照才能寫「變快」）。風險待逐項填（例如 check 圖是否與其他畫面重複、delay 移除後點擊後畫面未穩定）。

## 候選補充資料（使用者 2026-10-22 裁示「再多收集資訊，每一項先記錄回 item，一次收集一項」；只讀）

### C1 `FrontlineBaseLevelUp` 補充（資料：NAS 主 log＋Detail，10-16、10-17、10-19 各早晚兩輪的 `FrontlineBaseLevelUp_start` 到下一個函式 start）
事實：
- 該步驟從 `_start` 到下一函式 `InfinitePass_Start` 的耗時：10-16 早 4 分 55 秒、晚 5 分 02 秒；10-17 早 4 分 57 秒；10-19 早 5 分 03 秒、晚 5 分 09 秒（10-17 晚 5 分 21 秒，該輪 5 個 wait 全 Failed，見下）。約 5 分/輪，與 S1 的 4.6 分一致。
- 10-19 05:50:10→05:55:13（303 秒）的 Detail 時間軸拆解：
  - 05:50:10→05:51:59（約 109 秒）：進 LevelUp 前的一圈 `BackTitle` 掃描（含 05:50:10→05:50:57 的 47 秒空檔，之後是 OpenRemote；該 47 秒內發生什麼：Detail 沒有行，未判定），到 05:51:59 付費商店命中離開。
  - 05:52:03→05:52:28：`EnterBase` 後到第一個 LevelUp 點擊（25 秒）。
  - 05:52:28、05:52:44、05:52:59、05:53:16、05:53:31、05:53:47：6 個 `wait` 命中，彼此間隔 15～17 秒（＝程式的 `delay=14`＋約 1～3 秒），共約 93 秒。
  - 05:53:47→05:54:07：`GetRewardClick`／`1778781917040` 約 20 秒。
  - 05:54:09→05:55:13（約 64 秒）：離開前再一圈 `BackTitle` 掃描（21 個樣板 Not Found／Found，其中兩個 InfinitePass 圖各吃約 6 秒）。
  - 即 303 秒裡：BackTitle 掃描合計約 173 秒（57%）、6 個固定 `delay=14` 點擊約 93 秒（31%）、其他約 37 秒。
- 10-17 23:25:43 那輪：LevelUp 的 5 個 `wait`（`1753454523555`、`1777959787193`、`1777959815126`、`1777960092026`、`1777960070810`）全部 `Failed`，間隔約 16 秒（= `sec=14` 等滿＋2 秒）；該輪仍花約 5 分 21 秒才進 InfinitePass。同一輪第一個 `1777956425943` 沒有 Failed 行。其餘 5 次抽查的輪次 6 個 `wait` 都命中、沒有 Failed。
不能說：
- `delay=14` 之後畫面真的穩定了才需要那麼久，或只是保守：未驗證。`wait` 命中後點擊，畫面切換要幾秒，沒有量。
- 10-17 23:25 那輪 5 個 wait 全 Failed 的原因（當日已升級完／畫面不同／被其他視窗擋住）：未判定，沒有截圖證據（`method="wait"` Failed 才會截圖；本輪未開圖，**待做**）。
- 把 `delay=14` 去掉能省的秒數：預期上限約 6×14＝84 秒/輪，是上限不是量測值；去掉後下一步 `wait` 本來就會自己等最多 14 秒，但若遊戲動畫會吃掉點擊就會漏點，未驗證。
- BackTitle 掃描占 57% 這個比例只來自 10-19 早上這一輪（單一輪樣本）。
對候選的影響：
- C1 的上限收益約 84 秒/輪；而這一步裡 BackTitle 掃描的占比更大，所以 C8／C9（BackTitle 掃描）可能比 C1 更值得先做。要以更多輪次的 BackTitle 單圈耗時確認（C9 的前置：先用現有 Detail log 統計每圈耗時，不用先改程式碼）。
待收集：10-17 23:28 那 5 個 Failed 的截圖（NAS Record\Detail\ 找 `2328xx`、`2329xx` 的 `.p.png`）。

### C9 前置：`BackTitle()` 每圈耗時與每次呼叫圈數（資料：NAS Detail log 10-12～10-20，9 天；只讀）
方法：以每圈只出現一次的 `P(1722239898793.png) S: 0.9`（:165）行當「一圈」記號（全期間 754 個）；相鄰記號間隔 <200 秒視為同一次 `BackTitle` 呼叫內的連續圈，≥200 秒視為換呼叫／換步驟。粗估，連續兩次短步驟間的呼叫可能被誤併。
事實：
- 單圈耗時（557 個間隔）：最小 46、p25 72、中位 114、p75 141、p95 176、最大 199 秒（上限被 200 秒切點截斷）。
- 每次呼叫的連續圈數（197 條鏈）：1 圈 77、2 圈 40、3 圈 34、4～9 圈 21、10～13 圈 22；另有 25、37、67 圈各 1 條（疑似卡住或循環，沒開檔確認）。也就是「進 BackTitle 就要多圈才離開」是常態：≥2 圈的呼叫有 120 條（61%）。
- 這些間隔的加總：9 天共約 1019 分鐘（約 113 分/天）；排除 ≥12 圈的鏈約 780 分鐘（約 87 分/天）。只含圈與圈之間的間隔，沒算每條鏈第一圈進來前與最後一圈離開時的時間，所以是下限的粗估。
不能說：
- 每圈耗時有多少是 `exists` 搜尋時間、多少是固定 `delay`／`sec` 等待：Detail 各行時間差可拆（例：兩個 InfinitePass 各 6 秒），但本統計未逐樣板拆，未做。
- 為什麼很多次呼叫要 2 圈以上才離開：離開條件（:158-161）是「方舟分頁＋付費商店」同時存在；呼叫端在哪個畫面進 `BackTitle`、第一圈點了什麼才回到首頁，未逐一比對。
- 「少跑一圈」是否可行：需知道第一圈裡哪些點擊是回首頁必要的；未驗證。
對候選的影響：這是「不碰等待值」類的主要方向——找出為什麼同一次 `BackTitle` 要多圈，以及哪些呼叫是進出同一頁的重複呼叫。
下一項待收集：每次 `BackTitle` 多圈時，第一圈與第二圈各自點到哪些樣板（Found 行）、離開時最後一個 Found 是什麼（Detail log 逐圈列），找出多圈的典型原因。

## S3 結果（2026-10-22，只讀 log；10-12～10-20 的 NAS 主 log＋Detail，不含 10-21、10-22）
統計方式：對 `BackTitle()`（:148-190）用到的樣板，數主 log `] Found: <id>` 與（主＋Detail）`Not Found: <id>` 行數。注意：同一張圖在 BackTitle 以外的函式也可能被用到，所以數字是「全 log 該圖的命中率」，不是純 BackTitle 內；各圖 Not Found 約 750 次，約等於 BackTitle 迴圈圈數（9 天）。
| 樣板（行號） | Found | Not Found | 命中率 |
|---|---|---|---|
| `1722240300991` 付費商店（離開條件 :159） | 1115 | 0 | 100% |
| `1722240531432` 首頁（:182） | 632 | 121 | 83.9% |
| `1722240545412` 返回（:183） | 153 | 600 | 20.3% |
| `1722239436497`（:176） | 113 | 812 | 12.2% |
| `1722241671321` 派遣公告欄（:177） | 83 | 671 | 11.0% |
| `1730607207757` 點擊關閉畫面（:186） | 52 | 700 | 6.9% |
| `1734404568608` InfinitePass（:180，sec=5） | 32 | 722 | 4.2% |
| `Enter_chrome_BX303`（:163） | 25 | 1479 | 1.7% |
| `1722257704285`（:175） | 23 | 731 | 3.1% |
| `1722239898793`（:165） | 19 | 735 | 2.5% |
| `1722857162228`（:187） | 17 | 84 | 16.8% |
| `1743225034086`（:171） | 12 | 742 | 1.6% |
| `1730859087358` 指揮中心（:185） | 6 | 747 | 0.8% |
| `1734405368431`（:188） | 7 | 746 | 0.9% |
| `1722241572375`（:184） | 3 | 750 | 0.4% |
| `1734404597138` InfinitePass（:181，sec=5） | 1 | 752 | 0.1% |
| `1722240072317`（:168）、`1745540840596`（:178）、`1755663207856`（:179） | 0 | 754 | 0% |

事實（程式碼＋統計）：
- 迴圈每圈對這些樣板各做一次 `exist` 搜尋；`:180`、`:181` 兩個 InfinitePass 圖設 `sec=5`，沒命中時各等滿 5 秒＝每圈固定約 10 秒，而兩者命中率為 4.2%、0.1%。
- 有 3 張圖在 9 天內從未命中（`1722240072317`、`1745540840596`、`1755663207856`），另有 5 張命中率 <1%。
- 離開條件（:158-161）在每圈開頭先查一次，所以「一進 BackTitle 已在首頁」的情況不會跑進後面的搜尋。

不能說：
- 這些樣板「可以刪」或「可以移到後面」：命中率低也可能是只在特定異常畫面（登入獎勵、公告、升級）才出現，刪了會讓該異常畫面無人處理；未驗證。
- 每圈 2 分 12 秒裡各樣板各占多少秒：未拆（只量到每圈圈長，沒有逐樣板耗時）。
- 未納入 10-21、10-22 的資料（10-22 有卡住造成的大量重複圈，會扭曲統計，另行排除）。

S4 追加候選（只提建議，未實作）：
- C7 `:180`、`:181` 的 `sec=5` 改成 `sec=0`：每圈固定省約 10 秒；風險＝InfinitePass 圖若需要等彈窗淡入才會出現，會漏點。需看 InfinitePass 彈窗實際出現時序再定。
- C8 把「從未／極少命中」的樣板改成每 N 圈才檢查一次，或只在 BackTitle 超過 X 秒仍未離開時才檢查；風險同上（群組 3、9）。
- C9 先加量測：在 BackTitle 內記錄每圈各樣板搜尋耗時（只加 log，不改行為），再決定 C8 的順序；需過 checklist 群組 1、4。

## S3 之後
S1～S3（只讀）已完成；S4 候選 C1～C9 待使用者挑定後才進 S5。

## 使用者裁示（2026-10-23）：不得靠砍 delay／wait／sleep 換速度
使用者指出：單純去掉 delay／wait／sleep 會讓遊戲操作失敗，本末倒置，且早就要求避免。（checklist 群組 3 只明文寫「精準度優先於延長 timeout」，未見明文「禁止縮短」，但依此裁示一律照辦。）
- 修正（同日稍後，使用者補充）：**等待值不是不能減少，但必須先確定運作不會出錯。** 即：不可「直接」砍；要有證據證明縮短後安全，才可列為可做。
- 作廢的是「沒有證據就把等待占用的時間當成收益」：S2 推論、C1／C5「去掉 `delay=14`」、C7「`sec=5` 改 `sec=0`」、以及「省 84 秒」「省 10 秒」這類上限，**都只是等待占用的時間，不是可取得的收益**；在證據補齊前不得寫成可做。
- 縮短等待要補的證據（每個等待點都要有）：
  1. 點擊後「下一個畫面可操作」實際花幾秒的多日分布（最大值，不是平均）；
  2. 縮短值仍高於該分布最大值並留餘量；
  3. 有 `wait` 命中作為確認閘的，確認閘本身是否足以防誤點（畫面動畫未結束時是否會被點空）；
  4. 縮短後多日 log 無新增 Failed／重試，才算安全。
- 優先順序：先提「不碰等待值」的候選（移除重複工作：多餘的 `BackTitle` 圈、重複進出同一頁、已完成仍重走的流程；state flow 的「已在目標畫面就略過」）；縮短等待值列為第二類，需上述證據。

## 使用者裁示（2026-10-22）
- 「把縮短時間做最高優先權」：本 item 為目前最高優先；卡住根因的診斷排在其後（需改 `Nikke.py` 的部分仍須先問）。
- S1～S3（只讀）視為已授權，直接執行；S5 動手實作仍須使用者先挑定候選。

## 待裁示
1. 量測涵蓋 10-12～10-21（視 NAS 封存而定），執行時以實際可讀日期為準並註明。
2. S4 候選挑選：等 S1～S3 結果出來後再列給使用者。

> 2026-11-24 使用者裁示每專案效率 item 統整成一個：本檔併入主 item `todo-2026-11-16-runtime-speedup-longterm.md`，時間記錄與結案成效記在主 item；本檔內容保留作證據。

## 2026-11-28 結案成效（/game-fix --all nikke）
- 循環室升級：單跑實測 8m27s → 約 5m37s（Elysion 4m14s → 1m57s），**每日約省 2m50s 以上**；方法為補 `run_flow` 的 `check`（不碰等待值，符合本 item「先移除重複工作」優先順序）。待排程日實跑與觀察期（規則 11）確認。
- 同型候選：已掃 Nikke.py 全部 `run_flow`，僅舊循環室函式缺 `check`，無其他。

## 2026-11-28 /game-log-review nikke 執行時間記錄
- 早場（04:04:56 取鎖→06:18:35 End，共 2h13m39s）：舊版循環室 04:35:22→04:44:39（到 PVP_GetReward）9m17s，Elysion 04:35:22→04:39:27＝4m05s。
- 晚場（20:15:08 取鎖→22:00:56 End，共 1h45m48s）：**New 循環室（接主流程後第一次排程日實跑）** 20:24:08→20:31:16（到 PVP_GetReward）7m08s，Elysion 20:24:08→20:26:06＝1m58s；全程只有一次預期的 `unknown stage`（20:24:15），無循環室 Failed／Exception。單類別 Elysion 省約 2m07s。
- 規則 11 觀察：11-28 為第 1 天（Sup 有跑到、`Sup start` 20:29:39）。
- 晚場其他耗時：Balalink 21:39:20→22:00:25（約 21 分，其中 `1778040700414.png` Failed 於 21:47/21:51/21:55/22:00 每約 4 分鐘一次，見 Balalink 相關 item）；MissionSpe 21:12→21:33（Failed 9 次，21:15–21:31）。

## 2026-11-29 /game-log-review nikke 執行時間記錄
- 早場：04:10:13 開始等鎖→04:14:13 取鎖→06:34:05 End（執行 2h19m52s）。晚場：18:39:38 觸發、18:40:14 起等鎖（GF2 持鎖 18:41:15–19:29:55）→19:30:19 取鎖→21:10:28 End（執行 1h40m09s，等鎖約 50 分）。
- 循環室 New：早場 Elysion 04:36:51→04:38:48＝1m57s；晚場 19:39:21→19:41:17＝1m56s；Missilis→Sup 各類約 35 秒，兩場都無循環室 Failed／Exception，各只有一次預期 `unknown stage`。**規則 11 觀察：11-28、11-29 共 2 個排程日確認**（還差 3 天）。
- 耗時大段（早場）：GetHeart 04:20:40→04:34:14（13m34s）；Sup 後到 MoneyBuy 04:42:24→04:58:49 含 PVP（16m25s）；MissionSpe→InfinitePass 05:48:00→06:07:20（19m20s）；Balalink 06:12:53→06:34:05（21m12s，`1778040700414.png` 每約 3 分 10 秒 Failed，共 5 次）。

## 2026-11-30 /game-fix MissionSpe mission
- 效率面：這次修正不省時間，是修失敗（原本每場 Failed 5 秒等待＋`mission not run`，且當天 MISSION 獎勵沒領到）。單跑量測：啟動遊戲到 MISSION 段完成約 5 分（00:57:26 開遠端→01:02:30 結束 MISSION 段）。

## 2026-11-30 早場 /game-log-review 執行時間
- 早場：04:10:18 起等鎖→04:14:18 取鎖→06:20:02 End（執行 2h05m44s）。
- 各段：GetHeart 04:20:26→04:43:52（約 23m26s，11-29 早場為 13m34s，多約 10 分；期間 PeopleCheck fail ×2、`1776300765257.png` Failed ×2，11-29 該圖 0 次）；循環室 New Elysion 04:45:59→04:47:58＝1m59s（規則 11 第 3 個排程日確認，無循環室 Failed）；MissionSpe 05:44:06→05:47:59＝3m53s（11-29 早場 1m29s 失敗後空轉，今日 mission 實際執行）；MissionSpe 全段到 InfinitePass 05:44→06:03；Balalink 06:09:02→06:20:02（11 分，11-29 早場 21 分；今日 Failed 只剩 `1777975767541`／`1777976182280` 各 1 次，`1778040700414` 0 次）。
- 總 Failed 14（11-29 全日 24）。其他 Failed：PersonalChallengeNew 前置 `1762249843561`／`1722408019183`（05:40）、`MissionSpeSignIn`／`1789883437649`（05:51）、FrontlineBaseLevelUp 內 `1753454523555`（06:00:52）＋`1777959787193`／`1777959815126`／`1777960092026`／`1777960070810`（06:01）。

## 2026-11-30 /game-fix --all 成效紀錄
- FrontlineBaseLevelUp：舊版同步器 `delay=14` 之後 4 個 `wait=14s` 都 Failed（11-29 晚場、11-30 早場各一次）；`FrontlineBaseLevelUpNew`（delay=2）單跑五步全過、無 Failed。每趟省下 ≈ 4×14s + 殘留點擊（約 1～1.5 分）。實際成效待觀察期（11-30 晚場起 5 個排程日）的 log 量測確認，現在只是單跑一次的結果。
- 仍在拖時間（11-30 log）：GetHeart 約 23 分（對照基準 13.5 分），含 `PeopleCheck fail` ×4、`1776300765257.png` Failed ×2；另列獨立 item 處理。

## 2026-12-01 /game-fix --all nikke 成效與執行時間
- 排程場 04:14→06:28（含 GetHeart 04:20→04:43 約 23 分，仍高於基準 13.5 分）。
- 單跑（我方測試）：09:12、09:34、09:59；探針 11:52–12:20；12:23 起 GetDailyMissionNew 測試（12:45–12:49 乾淨）；PVPSpecialNew 測試 12:52–13:37、13:55–14:38。
- 停滯成因：13:05–13:57 四次單跑卡在 EnterGame 後，原因是遠端無 CMD 視窗與 Edge 蓋住 launcher，每次浪費 BackTitle 15 分鐘逾時。獨立 item `todo-2026-12-01-remote-prereq-cmd-ime-edge-after-reboot`。
- PVPSpecialNew：新增每天 2 場免費對戰（約 4 分 12 秒：14:35:00→14:37:12 兩場）；這是新功能不是提速，會增加每日執行時間。
- GetDailyMissionNew：消除第一段死按（舊版 0.607 失配），實際省時待 5 個排程日量測，現只有單跑結果。

## 2026-12-01 23:20 /game-log-review 記錄（跑時間）
- 早班排程 04:14:15 → 06:28:01（約 134 分）；晚班排程 19:32:01 → 21:18:53（約 107 分）。兩班 Start／End 各 1，無 Real errors，鎖檔已釋放、無殘留 java。
- 晚班各段（log 時間戳）：19:32 起 EnterGame 到 19:37 進遊戲；FrontlineBaseRecycleRoomNew 19:40:59–19:46:48；PVP Special 19:52–19:57；OpenBox 約 20:39–20:47；Balalink 20:58–21:18（約 20 分，其中 BalalinkPostClickNew 21:01:53–21:18:20，約 16 分半，訪問 9 篇、按讚 5 篇）。
- 晚班超過 3 分鐘的空檔：20:04 前 6 分（ArkRank_GetReward 之前）、20:25 前 4 分（unknown stage 前）；其餘 3 分。原因未查。
- BalalinkPostClickNew 21:06、21:09、21:12 各一次 `like not found after scroll`（樣板 1778040700414.png 失敗），早班 06:15–06:25 同樣失敗；已有 item `todo-balalinkpostclick-f15-fix-triggered-still-failing-f17.md`，不另開。
- 12-01 白天多段 5 分鐘空檔（12:09、12:27、12:35、13:37）是今天的測試單跑，不算排程耗時。

## 2026-12-02 /game-log-review nikke 執行時間記錄
- 早班：排程 04:11:50 啟動 → 卡在 EnterGame（CRD 斷線空轉）→ 08:34:54 被停掉；有效工作時間 0。
- 第 2 輪：09:46:18 → 最後 log 09:55:37（EnterGame→MissionComplete→SetOff→GetHeart），沒有 End 標記。
- 第 3 輪：13:30:26 → GetHeart（13:48 有 FailStreakBreak）、RecycleRoom、PVP、Buy、SimRoomQuickNew、InterceptionBOSS、TribeTower、PersonalChallengeNew（活動未開）→ 15:09:17 起卡在 MissionSpe `MissionSpeSkyIcon2.png` 空轉，17:4x 為止約 2.5 小時，由使用者要跑 PokeCard 而手動關閉（見 `todo-2026-12-02-missionspe-skyicon2-idle-spin.md`）。
- 今天 12-02 的最大時間損失是兩段**空轉**：早上約 4 小時 20 分、下午約 2.5 小時以上，都不是工作本身慢。效率改善優先順序＝消除空轉（卡在同一動作重複失敗卻不改變狀態），再談縮短各段。
- 同日另見：PVPSpecialNew 14:09:57 `flow failed 3 tries`（另開 item 才處理，見下）。

## 2026-12-03 執行時間（/game-fix --all）
- 12-02 晚班 20:42:50→22:20:25（約 98 分）。
- 12-03 早班 04:12:06→06:10:43（約 1 時 58 分）。
- 12-03 晚班 19:32:13→22:20:26（約 2 時 48 分），其中 19:33～20:35 卡在啟動器「更新」鈕重開迴圈（[[todo-2026-12-03-launcher-update-button-reboot-loop]]）。
- 本輪效率成效：尚無已接入主流程的改動，不能宣稱省時。
## 2026-12-04 /game-log-review nikke 執行時間記錄
- 早班：等鎖 04:09:07→04:10:08；Start 04:10:08 → End 06:12:19（約 122 分）。比較：12-03 早班約 118 分、12-01 早班約 134 分。
- 分段：啟動器進遊戲 04:11:26→04:16:44；GetHeart 04:17:29→04:29:21（約 12 分，PeopleCheck fail ×3）；RecycleRoom 04:32:27→約 04:39；PVPchampion 冠軍輪空跑約 5 分；Buy 05:01:59→約 05:08；TribeTower 05:17:05→約 05:28；MissionSpe 05:32:55→約 05:41；OpenBox 05:41→05:48；LevelUp 05:48:21→05:53:25；InfinitePass 約 5.5 分；Balalink 約 13 分（其中一次 like not found 約 2.7 分）。
- 新量測：回首頁迴圈（`OpenRemote already open` 到該圈最後一個檢查 `1722857068434`）全場 29 圈、合計 1792 秒（約 30 分，平均約 62 秒/圈），占整場約四分之一。每圈依序檢查二十多張樣板。例：MissionSpe 內兩次回首頁各約 3 分、2.3 分。
- 不能說：29 圈裡哪些是必要的、能省多少，未分析。
- 構想：走 /game-fix 時分析各圈進來時停在哪個畫面、第幾圈才前進，讓畫面判斷在前面就做對。

## 2026-12-04 /game-fix 觀察：RecycleRoom 的 Elysion 類別特別久
- 事實：Elysion 約 2～3.5 分，其他類別約 35 秒（12-03 04:42:32→04:44:43、20:51:48→20:55:22；12-04 04:32:27→04:34:26、11:15:54→11:18:32）。
- 11:15:54 那次 detail log：11:16:02 `unknown stage` → recover 到 11:16:49 才有下一個動作（約 45 秒，對應 `FrontlineBaseEnterBase()` 的 `exists("1734404723933.png",45)`）；11:17:33 `1753454523555.png` wait 25 失敗一次後重試成功。
- 構想（未動手）：進函式時不在基地畫面，應在前面先判斷所在畫面再回基地，而不是靠 45 秒等待落空。需先取當下畫面確認；沒有證據前不縮短任何等待。

## 2026-12-04 回首頁迴圈逐圈分析（/game-fix --all，唯讀，Detail log）
- 早班 29 圈＝26 次 `BackTitle()` 呼叫；只有 3 次要跑第 2 圈（圈與圈間隔 3 秒者）。耗時不是重複空轉多圈，是**單圈就要約 57 秒**。
- 樣本圈 04:52:39→04:53:35：`EnterGame` 約 10 秒；到首頁鍵 `1722240531432` 前的樣板檢查約 24 秒；**點到首頁鍵之後仍檢查約 22 秒**（其中 `GetRewardClick` sec=14）才回迴圈頂端判斷是否已在首頁。
- 點首頁鍵之後還命中別的樣板：12-04 38 次中 2 次、12-03 60 次中 10 次（多為「返回」`1722240545412`）、12-02 46 次中 1 次。
- 改法候選：首頁鍵點完立刻用迴圈頂端同一個首頁判斷，成立就結束、不成立照原清單跑。推估早班約省 7–8 分鐘（約 23 次 × 20 秒；推估，未實跑）。
- 取捨：`BackTitle` 有 73 個呼叫點；若回首頁後超過 2 秒才跳出彈窗，原本會被後面 20 秒的檢查接走，提早結束就接不到（log 看不出有沒有這種情況）。待使用者裁示（本輪結尾問）。

## 2026-12-04 `BackTitleNew` 實測與接線（使用者：「做，另建 BackTitleNew 實測（建議）」）
- 方舟→大廳，秒數：舊版 63、61；新版有提早結束 41、48、51；新版沒觸發 63、64、73（73 那輪首頁鍵前、兩版相同的段落就花 42 秒，其他輪 35～43 秒）。
- 提早結束 6 次觸發 3 次；觸發時首頁鍵之後只剩 2～3 秒（新版沒觸發 25～29 秒、舊版 24 秒），觸發的那次約省 21～22 秒；沒觸發的那次比舊版多 1～5 秒（樣本少，原因未確認）。
- 推估：早班 26 次呼叫、一半觸發 → 約省 4 分鐘（推估，樣本 6 次、未用完整排程驗證；取代上節的 7～8 分鐘）。
- 首頁鍵本身約在該圈第 36～48 秒才點到，之前的樣板檢查是現在最大的一段（下一個候選，未動手）。
- 沒觸發的原因：點完當下大廳還沒載好。候選：清單後段（`GetRewardClick` 14 秒之前）再判一次首頁（未動手、未量測）。
- 已接進主流程（71 呼叫＋3 參照），觀察期自 2026-12-04：連續 5 個排程日看到回大廳正常，才移除舊 `BackTitle`、正名。觀察點：回首頁超過 2 秒才跳出的彈窗是否變成下一步卡住。

- 12-04 晚班（第一次正式使用）：19:52～21:40 跑完；其中一次回首頁卡 15 分鐘重開遊戲（舊有現象，見 `todo-2026-10-22-backtitle-stuck-scrap-shop-after-buyjunk`）。這輪不列入觀察期天數，觀察期從 12-05 起算。提早結束沒有專屬 log，正式排程的省時量未量到。
## 2026-12-05 08:35 /game-log-review nikke 執行時間記錄
- 12-04 晚班：18:54:05 起等鎖 → 19:52:13 Start → 21:40:03 End（執行 1h47m50s，等鎖約 58 分）。
- 12-05 早班：04:09:14 起等鎖 → 04:15:15 Start → 07:25:03 End（執行 3h09m48s；12-04 早班 2h02m11s，多約 68 分）。
- 多出時間的兩段（log 時間差）：
  - 冠軍競技場放棄前重試 05:00:56 → 05:34:59，約 34 分（`PVPchampionCheckNew_flow failed 5 tries` ×2）；根因見 `todo-2026-12-05-pvp-arena-tile-template-champion-banner.md`。
  - 付費商店 05:41:40 → 06:24:32（Daily 開始到 Monthly 開始），約 43 分，含重開遠端機；見 `todo-2026-12-05-game-window-frozen-moneybuy-missed.md`。
- 本輪推進：量到兩段失敗耗時共約 77 分。構想：入口樣板修正實機確認後看冠軍段是否回到 5 分內；次數式放棄出口改證據式（同上第二個 item「後續」）。

## 2026-12-05 /game-fix MissionSpe 單跑觀察
- 單跑 15:02～15:20（含啟動、登入、MISSION、挑戰、簽到）約 17 分。
- 1-11 快速戰鬥結果頁停約 50 秒（15:10:55～15:11:47）。
- 之後 `BackTitleNew` 在關卡列表停約 80 秒（15:11:53～15:13:15），15:13:29 到大廳。成因未查。

## 2026-12-05 21:2x /game-log-review nikke 執行時間記錄
- 12-05 晚班：18:39:54 起等鎖 → 19:02:56 Start → 20:34:48 End（執行 1h31m52s，等鎖約 23 分）。對照 12-04 晚班 1h47m50s、等鎖約 58 分。兩晚做的事不完全相同（本晚 MissionSpe 快速戰鬥未執行），不能直接當省時量。
- 本晚 log 間隔 ≥240 秒兩處：19:47:50→19:52:25（275 秒，無限之塔戰鬥中）、20:13:50→20:18:23（273 秒，`FrontlineBaseLevelUpFlowNew` 內）。
- 升級同步器整段：早班 281 秒、晚班 278 秒、12-04 晚班 281 秒；`unknown stage` 之後到 `finish` 之間沒有任何 log 行，看不出時間花在哪一步。程式上 `enhance()` 的兩次點擊各固定 `delay=14`。
- 本輪推進：定位到這段約 4 分半沒有 log 可分析。構想：各 FLOW 步驟進出各記一行 log，先量出時間分布，再看哪段可縮（縮等待要先有證據）。

## 2026-12-05 /game-fix --all：升級同步器時間分布（更正上一段）
- 上一段「沒有任何 log 行」只看了主 log；詳細 log 有完整紀錄，不需加 log。
- 12-05 晚班（278 秒）：開始 20:13:45 → `unknown stage` 20:13:50 → recover（`FrontlineBaseEnterBase`）約 130 秒 → FLOW 四步 20:16:00～20:17:23 約 83 秒 → `BackTitleNew` 20:17:23～20:18:23 約 60 秒。
- 最大宗是 recover 與收尾的返回大廳（合計約 3 分），不是 `enhance()` 的固定等待。其中返回大廳會逐張比對約 35 張彈窗圖（每張約 1～2 秒，有幾張 5～13 秒）。
- 未改程式。構想：下一輪量返回大廳在其他呼叫點的耗時，確認是不是各功能共通成本。

## 2026-12-06 /game-log-review
- review 執行時間：2026-12-06 約 09:17 開始（中途停過一次，使用者下「重試」後完成）。
- 早班 04:15:58～06:54:20＝2 小時 38 分（12-05 早班 3 小時 10 分）。
- 本輪最大浪費：啟動段 35 分鐘（正常約 3 分鐘），見 `todo-2026-12-06-entergame-gray-crd-idle-loop.md`。扣掉它約可再省半小時。

## 2026-12-07 /game-log-review NIKKE 執行時間記錄
- review 執行時間：2026-12-07 約 10:05 開始。
- 12-06 晚班：20:09:53 Start → 21:53:13 End（約 1h43m）。12-07 早班：等鎖 04:10–04:16，04:16:01 Start → 06:16:41 End（約 2h00m；12-06 早班 2h38m，少約 38 分，其中啟動段約 34 分：12-06 啟動 35 分、12-07 1m24s；其餘約 4 分來源未拆）。
- 12-07 早班 EnterGame→StartGame 04:17:29→04:18:53（約 1m24s，對照 12-06 早班啟動段 35 分）。
- 12-07 早班無 RunCMD Fail／reboot／ForceBreak 行。
- Balalink `BalalinkLikeFlowNew_End ok=True visited=0`（06:16:08）：同批 log 前一行 `like_done=True browse_done=True`，是任務開始前就已完成而未再訪問，不是空轉。證據：任務日 08:00 重置（`OPERATION-DETAILS.md` Balalink 段），12-06 晚班 21:52:37 已 `like_done=True browse_done=True`、`visited=7`，12-07 06:15 仍屬同一任務日；12-06 早班 06:53:48 同樣 `visited=0`。此行為已記在 `todo-2026-11-14-balalink-daily-tasks-not-completed.md`（116、122、133 行：任務已滿路徑＝`visited=0`；每天兩輪、早班算前一任務日），不另開 item；Balalink 段 06:12:44→06:16:08 約 3m24s。
- `Buy_Buy check fail`（05:14:19）：出現在 BuyPVP 之後、BuyJunk skip 之前，對應使用者 12-04 裁示「BuyPVP 維持整批不買」的預期路徑（未逐行對照畫面，待下次有疑義再查）。
- 本輪推進：量到兩班起訖與分段；12-07 早班沒有新的時間浪費項。

- 2026-12-07 /game-fix --all：新增 EnterGameLauncherNew（launcher 登入中只等不重開機，防 12-06 類 ~8 分鐘空轉）；單跑 RunCMD→啟動遊戲 69 秒、64 秒（10:21→10:22、10:25→10:26）。成效待排程 live 觀察。
- 2026-12-07 23:38 log-review：晚班 20:48:11 Start → 22:23:21 End（約 1h35m；12-06 晚班約 1h43m），早班約 2h00m。晚班 launcher RunCMD→啟動遊戲 66 秒（`EnterGameLauncherNew` 第 1 個排程日）。晚班冠軍競技場戰鬥期間畫面白等約 1 分鐘（見 `todo-pvpchampion-fail-0831-f11.md`）。

## 2026-12-08 /game-fix --all 成效與量測
- 12-08 早班 04:15:47→06:10:38（約 1h55m；12-07 早班 2h00m）。
- 冠軍競技場戰鬥期間白等約 1 分鐘：已加鎖定畫面辨識（未 live 驗）。
- 新增的活動任務領取單跑 158.8 秒，其中進活動 68 秒、回首頁 70 秒，領取本身約 11 秒。可改良點：在流程已停在活動頁時順手領，省掉一次進出（約 2 分鐘／輪）。

## 2026-12-09 /game-log-review NIKKE 執行時間記錄
- review 執行時間：2026-12-09 約 22:53 開始。
- 早班 04:13:56 Start → 06:27:04 End（約 2h13m；12-08 早班 1h55m）。啟動前等鎖約 4 分鐘以上（04:09:56 起 `Semaphore detected`）；`LauncherCloseNew` 04:31:38→04:31:46 實測關掉 launcher（啟動段含它）。
- 晚班 18:40:08 Start → 20:48:27 End（約 2h08m）。Balalink 單段 20:34→20:48 約 14 分（連續五次讚，visited=7）。
- 標記表核對：攔截戰、任務領取、方舟、InfinitePass、郵件成就、冠軍（skip locked）、特殊（offseason）、MissionPass、MissionSpeTask、普通／競技場商店皆有標記，無「次數超過」。
- 只記事實：`PeopleCheck fail` 04:48:00、04:48:54、04:50:11 連三筆，屬既有 item `todo-2026-09-16-peoplecheck-fail-repeat.md`，樣板圖未核對。

## 2026-12-10 08:55 觀察（來自 GF2 /game-log-review，只記事實）
- 12-10 Nikke 04:13:53 取得鎖，到 08:55 仍在跑（約 4 小時 40 分；模組：FrontlineBaseMissionComplete 04:13 → GetRewardDefense 05:16 → FrontlineBaseRecycleRoom 05:30 → ExitAPP 08:21 → Buy 08:34 → SimulationRoomQuick 08:42 → InterceptionBOSS 08:46 → TribeTower 08:50）。同時 GF2 與 Ankulua 都在等鎖。05:30 → 08:21 之間約 2 小時 50 分在 log 頭尾之間無模組開始紀錄，尚未查原因，請 Nikke 側 review 時查該區間。

## 2026-12-10 /game-log-review NIKKE 執行時間記錄
- review 執行時間：2026-12-10 約 08:57 開始（早班仍在跑，晚段 TribeTower）。
- 早班 04:13:53 Start → 至 08:57 仍未 End（已 4h44m；12-09 早班 2h13m）。多出的時間：GetHeart 04:21→05:07 約 46 分；回收室 05:30→07:30 約 2 小時（`1753454523555/1753454920453/1754740118338` 等樣板連續失敗，3 次 ForceBreak）；特殊競技場 07:42→08:05 約 23 分加重開約 17 分（見 `todo-2026-12-10-pvpspecial-new-season-result-template-not-found.md`）。
- 晚班 EnterGame→Buy 的第二次進遊戲 08:21:40→08:23:58（約 2 分）。
- 12-10 早班 `BuyNormal bought→refreshed→bought` 已看到刷新後第二次購買（08:35:09、08:35:26、08:36:00）。
- 回收室 2 小時尚未開 item，待查（樣板 `1753454920453.png` 與 10-20 舊 item `done-2026-10-20-recycleroom-...` 同一張）。
- 2026-12-10 早班結束：04:13:53 → 09:54:16 ≈ 5h40m（12-09 早班 2h13m）。額外耗時：GetHeart 46 分、回收室 2 小時（`todo-2026-12-10-recycleroom-template-failures-2h.md`）、特殊競技場＋重開約 40 分、Balalink 按讚 09:32→09:53 約 21 分（visited=6，like_done 最後成功）。晚班尚未執行。

## 2026-12-10 /game-fix --all 時間汙染分析（早班 04:13→09:54，約 5h40m）
- 超過 10 分鐘的空窗：GetHeart 04:21–05:07（約 46 分）、回收室 05:30–07:30（約 2 小時）、特殊競技場 07:46–07:56＋重開（已修：`PVPSpecialPlayBattleNew` 處理 3 ROUND）、冠軍競技場 skip locked 後 BackTitle 08:06–08:21（15 分，競技場首頁鈕點了不離開，單跑診斷中）。
- GetHeart 與回收室同現象：入口彈窗（指揮中心／循環室）進入鈕樣板分數 0.977 但點了彈窗不離開，活動區 `NO SIGNAL`（見 `todo-2026-12-10-recycleroom-template-failures-2h.md` 12-10 14:10 補充）。這兩段合計約 2h45m，是 12-10 比 12-09 多出 3h27m 的最大來源。
- 競技場 BackTitle：`080913_BackTitleHomeSt.png` 停在 ARENA 首頁（Rookie／Special／Champion），`1722240531432.png` 首頁鈕配到 0.834 並被點擊（homeHit 計到 3）仍不離開；`082138_BackTitleBreak.png` 逾時當下才在大廳。與 10-22、11-16 同一現象（首頁鈕 Found 並被點擊、頁面不動）。
- 12-10 14:23–14:29 單跑（競技場首頁鈕）：進方舟→競技場首頁後點 `1722240531432.png`，第 1 次就離開（分數 0.94，ark=True、hubtile=False，約 4 秒）。乾淨狀態下點擊正常，08:09 當時分數僅 0.834、點了不離開 → 判斷早晨 04:24–08:21 這段遊戲對輸入反應異常（入口彈窗 NO SIGNAL、首頁鈕點了不動、中午單跑全部正常），非腳本邏輯錯。程式未改；再發生時需 BackTitle 迴圈內多補截圖（homeHit 6、10）才能分辨「遊戲沒反應」與「點偏」。測試截圖已清、測試碼已拿掉（SINGLERUN 計數 0）、ExitAPP 後 14:29:06 放鎖。

## 2026-12-11 補充（/game-fix --all，12-10 早班 5h40m 的歸因）
- 12-10 早班 04:13→09:54 比 12-09（2h13m）多 3h27m；最大兩塊是 GetHeart 約 46 分＋回收室約 2 小時，都在入口彈窗 `NO SIGNAL`、進入鈕點了不動的早晨時段發作（中午單跑同函式全部正常）。GetHeart 晚班 19:45–20:06 也失敗（約 21 分），所以不全是早晨連線問題。
- 已動作：保管箱（`GetRewardDefenseNew`）單跑通過，早班此段原本約 1 小時（05:16 起）；其餘（GetHeart、Pass 的 Hidden Badge、週任務分頁、單人突襲入口、競技場獎勵、冠軍爭霸賽應援）已各記 item，待 live 探查後修。
- 假說（未證實）：早晨遊戲連線不穩（LOADING／NO SIGNAL）是多項早晨失敗的共因；做法方向是「狀態感知等待」，不是加逾時（/initiative）。

## 2026-12-11 09:30 /game-log-review nikke（game-fix 開頭）
- 當日主 log 只走到：任務領取（04:20）→ GetHeart（04:30，FailStreakBreak）→ GetResourceQuick（04:33 起卡到 07:17）。攔截戰／方舟排名／InfinitePass／郵件成就／冠軍／特殊競技場／Mission Pass／活動任務／兩個商店 對照 LOG-COMPLETION-MARKERS 全部缺漏。
- 08:55 第二次啟動只走到啟動器就被使用者 08:57 暫停。
- 成因與處理：`done-retry-conversion-removed-restart-exit-stalled-daily-run-20261211.md`（程式已回復舊版，待晚班驗證）。
- 效率：12-11 早班實際用於有效功能約 25 分鐘（04:13～04:33），之後 ~2h44m 空轉。

## 2026-12-11 19:35 /game-log-review nikke（pass／成就沒領）
- 本次 review 耗時：約 10 分鐘（唯讀：讀 item、log、程式）。
- 晚班（17:25 起～19:22 結束）有走完所有關鍵功能；Mission Pass 與成就都「有跑但沒領乾淨」，白跑一輪：新增 `todo-2026-12-11-mission-pass-claimed-twice-tasks-still-claimable.md`，成就併入 `todo-2026-12-10-weekly-mission-tab-never-claimed.md`。

## 2026-12-11 /game-fix --all 本輪成效紀錄（規則 16）
- 本輪改動對排程時間的影響：
  - `MissionPassClaimNew`：沒有紅點時 Start→Done 約 5 分鐘（含開遠端、進遊戲、ExitAPP；單跑 21:44:40→21:49:31），邏輯上只在「命中 seen 且別處仍有紅點」才多點回轉最多 3 次（每次 +3 秒），平常不增加時間。
  - `GetDailyMissionAchievementNew`：原版只按一次「全部領取」；新版逐四個分頁各做一次紅點檢查（每頁約 +4 秒，無可領時不按），實測 GetAchievement 步驟 22:24:51→ExitAPP 22:25:54 含探查共約 63 秒；有可領時每頁再加 ClaimAllNew 的 5 秒領取等待。預期每日多約 15 秒。
- 效率面結論：本輪兩項是修漏領（正確性），沒有縮短時間；沒有可證明安全的等待可砍。

## 2026-12-12 /game-log-review（早班）
- 早班 `Nikke_Start` 04:18:02 → `Nikke_End` 06:55:01（約 2h37m）；04:10 起等鎖。
- 最長單段：`PersonalChallengeNew` 05:41:56→06:24:20（約 42 分，15 輪，每輪換隊逐一試、每隊約 15 秒）。是否可直接從上一輪打得出去的隊開始，尚無證據，先記。
- 本次 review 耗時：10:46:07 起約 6 分鐘（唯讀）。

## 2026-12-12 /game-fix --all
- 拿掉 `Balalink()` 的網頁版 LIP：12-12 早班該段約 06:51:56→06:53:35（99 秒，含兩次樣板 `Failed` 各等約 25 秒以上，且停在登入視窗什麼都沒領到）。預期每輪省約 1.5 分鐘、每天兩輪約 3 分鐘；待 12-13 早班 log 實測。
- `InfinitePass()`（12-12 早班 06:46:14→06:51:08，約 4 分 54 秒，含收尾）→ `InfinitePassNew()`（單跑 23:48:28→23:51:39，約 3 分 11 秒）。起訖條件不同，不能直接相減，看 12-13 早班。
- 本次 `/game-log-review` 耗時：約 6 分鐘（唯讀，上一節）。

## 2026-12-13 自 game-fix 移入：4 項晉升的前置條件（Nikke.py 內容，由 Nikke 專案處理；下節為 12-11 原文）
- 現況（讀 `Nikke.py` 實測）：`FrontlineBaseLevelUpFlowNew`（:1168，舊 `FrontlineBaseLevelUp` :1128、`FrontlineBaseLevelUpNew` :1148 都沒有呼叫者）；`PVPSpecialNew`／`BalalinkLoginNew` 沒有同名舊函式；`RemotePrepNew` 在共用的 `libs/utility.sikuli/utility.py:110`，呼叫者只有 `RemotePrepRecoverNew`（utility.py:143）與 `Nikke.py:173`。
- 規則 0 快照被擋：`known-good.ps1 -Action snapshot -Script Nikke` 回「Nikke_2026-12-11_Log 沒有完成標記」。最近一份 known-good 是 12-09 09:13，早於 12-11 10:18 的 `Nikke.py` 修改。不用 `-Force` 繞過。
- 觸發條件（可由腳本判斷，不是等自然事件）：當天 `Nikke_<日期>_Log.txt` 出現 `_Nikke_End` 且無 Traceback → 跑 snapshot → 再做晉升。
- 晉升做法：先封存舊函式到 OldData，再 `XxxNew` 去掉 New（含 `savelog` 事件名與 `RetryUntilDoneNew` 的 name 參數），最後把 `observation-check` 的宣告改成新事件名或移除。事件名一改，該項的觀察紀錄從新名重算，所以改完要看隔日排程 log 出現新名才算驗證（規則 7）。

## 2026-12-14 /game-log-review（早班進行中）
- `Nikke_Start` 04:17 起，08:45:16 被 `Stop-GameScripts` 停掉時仍在 `PersonalChallengeNew`（未到 `Nikke_End`），08:49 排程重新拉起 Nikke 等鎖；12-13 同段 04:13→07:34。
- 多花時間：防禦段約 57 分（12-13 約 4 分）、回收室約 43 分（約 7 分）、GetHeart 約 22 分、冠軍競技場約 14 分（LOCKED 空轉）。各記在原 item。
- 本次 review 耗時：08:43 起約 9 分鐘（唯讀）。

## 2026-12-14 早輪持鎖時間（由 /game-log-review gf2 轉記，未分析）
- Nikke 04:17:57 取得鎖，到 08:45:16 被排程器 Stop 時仍在 PersonalChallengeNew（約 4 小時 27 分）；GF2 05:04:53 起等鎖到 08:45:40。
- 主 log 可見：07:00:09～07:14:42 `PVPchampion_enter` retry 1～5 兩輪皆 `failed 5 tries`（約 15 分；相關 `todo-2026-12-13-pvpchampion-lobby-fail-evening.md`）；TribeTower 07:34～07:55；PersonalChallengeNew 08:01 起超過 43 分。

## 2026-12-14 /game-fix --all 成效
- 冠軍競技場上鎖空轉（早班約 14 分）：已改，之後的輪次直接 `skip locked`。
- 回收室（早班約 43 分）、防禦彈窗（約 57 分）：已改，單跑通過；省下多少要看明早排程輪次，尚未量到。
- 競技場回大廳 15 分逾時：原因未定，只加診斷截圖。`BackTitleNew` 卡住時每圈約 70 秒，沒有縮短任何等待（未有可安全縮短的證據）。
- 啟動器停在「正在登入遊戲…」每次多花約 16 分（12-14 單跑 15:11、15:51 各一次；13:44 那次正常）。12-08 裁示的 15 分鐘關閉重開有作用；停住原因未查明。

## 2026-12-14 /game-log-review（晚班）
- review 時間：22:46～22:50。
- 輪次：早班 04:17 起（08:45 排程器停止）、10:00→12:16（約 2h16m）、晚班 20:22→22:34（約 2h11m）。晚班 18:38 起等 PokeCard 的鎖約 1h44m。
- 晚班循環室 20:30→20:49 約 19 分（含回大廳迴圈）；回大廳迴圈合計約 45 分，見 todo-2026-10-22-backtitle-stuck-scrap-shop-after-buyjunk。
- 付費商店日禮包失敗重開一次，多約 5.5 分。
- 早班另有 `FrontlineBaseRecycleRoomUpdate_WhileForceBreak` 06:11、06:23（當天修改前）。

## 2026-12-15 /game-log-review（早班）
- review 時間：2026-12-15 10:58 起。
- 早班 04:10:27 → 06:57:57（2h47m；04:08 起先等鎖 2 分）。
- 可省：諮詢次數已用完仍空轉 04:28:01～04:30:45（約 2.7 分）＋諮詢畫面回大廳卡死 04:30:45～04:46:04（約 15.3 分，之後重開約 1～2 分）。合計約 19 分。
- 其他耗時（正常內容）：單人突擊 05:44～06:26 約 42 分。回收室 04:52～04:59 約 7 分，無 `WhileForceBreak`（12-14 早班有 2 次）。
## 2026-12-17 /game-log-review（Nikke）
- review 時間：22:05 起約 25 分（唯讀）。
- 12-16（週三）整天沒完成：排程器 00:00–09:35 paused（見 game-scheduler item）；11:04 起 PVPNew 空轉約 11 小時（`todo-2026-12-17-pvpnew-offseason-no-exit-lost-whole-day.md`），Lock cap 強制停止 1 次、Stop-GameScripts 3 次，PVPNew 之後功能全沒跑、無完成檔。
- 12-17 早班 04:09:52 → 06:40:21（2h31m）：回收室 retry 4 次（04:34–04:59，含 04:53 ExitAPP 重開約 6 分）、冠軍競技場 05:16–05:24 約 8 分（賽季間，4 張失敗截圖）。GetHeart 04:28:59 正常達 10 次（12-15 的未計次問題 12-16、12-17 早班未再出現）。
- 12-17 晚班 18:58 起：啟動器重試 19:17（約 16 分停在登入），19:22 才進遊戲；20:04 放鎖後 20:06 再接第二輪，21:35 `Nikke_End`、完成檔已建。
- 可省：冠軍競技場賽季間空轉約 8 分、PVPNew 賽季間出口（避免整天遺失）。
