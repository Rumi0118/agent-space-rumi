# PROCESS_LOG

（append-only，逐 session）

## 2026-10-01 — session 1：建立專案

- 使用者要求新增 `ankulua-gf` 並先讀 `Ankulua\GirlsFrontline` 內容做 index。
- 查 TAXONOMY/CONTRACT；gf2 為範本。查 wiki（`game-automation-system.md` Ankulua 段僅 4 行）確認 ankulua-gf = 舊版 GirlsFrontline。
- 校對 live：log 10-01 19:02 仍在寫，與 wiki「不再更新」不符。
- 建立 README／STATE／USER-PROMPT／agent/AGENT／agent/PROJECT（CODE INDEX）／items/done-project-setup。
- 未做：commit（等使用者）、更新 wiki／TAXONOMY 的領域描述、為 §6 五點陷阱各自立 todo。

## 2026-10-01 — session 1（續）：拆 items

- 使用者要求「參考其他專案把問題拆分成 items」。格式參考 gf2 的 `todo-*.md`（狀態／日期 header ＋ 內容 ＋ 待使用者決定）與 STATE 的待辦索引表。
- 拆 items 前實證，**更正一處先前錯誤**：`GFChangeTeamPOS` 第一份在 `--[[ ]]` 註解內，不是重複定義；已修 `PROJECT.md §4/§6`、`AGENT.md` 規則 3。
- 另實證：Lua 全無 git 變更；Ankulua 下 99 筆 `??`（皆 `image/00*.png`）＋1 筆 ` M`；ADProGo/SevenKnightsGo 僅在被註解的 `MainInterface()` 賦值；Snapshot 檔名無分隔符是設計。
- 新增 7 個 `items/todo-*.md`，更新 STATE 待辦索引。依「concurrent symptoms 各自一項」原則未合併。
- 未做：commit（等使用者）；未讀 `SnapshotCore` rename 是否失敗、未讀狀態檔 flag 值。

## 2026-10-01 — session 1（續2）：使用者陳述最大問題＋實證調查

- 使用者陳述：開著 Claude desktop → 負載高 → 逾時 → 卡非預期迴圈。
- 實測：Nox 吃 ~2.3 核（總 58%）、RAM 空閒 1.8/15.9 GB、Claude desktop 14 行程 1.75GB／~0.3 核、`claude-allow-click.exe` 持續佔 ~0.27 核（未查用途）。Claude desktop 於 19:05 重啟，**無法回溯對時**。
- log 實證：10-01 ExitGame 134 次（09-30＝138）；10-01 13:15 起卡在遊戲彈窗「第2梯隊沒有分配隊長」，GFTitle 無限循環 6.5h+，**仍在卡住**；兩張截圖（13:15、19:40）皆為同一彈窗，故**本次不是負載造成**。
- 源碼：`GFTitle()`（GirlsFrontline.lua:124）`while not exists("CombatIcon.png",0)` 無 break，`tmp>25` 只重置不退出。
- 09-30 04:02→10-01 09:54 一次 GFTitle 花 1792 分鐘（34h 輪），原因未知。
- 推翻自己先前推測：`todo-exitgame-frequency-expected` 的「ExitGameRe＋RandomWait 設定」推測不成立，已改結論。
- 新增 5 個 item，更新 STATE。**未改任何 Lua、未動 Nox 畫面、未 commit。**

## 2026-10-01 — session 1（續3）：34 小時事件補充

- 使用者回報 34 小時事件與 13:15 事件同型，差別是 team 11 缺 leader。
- 交叉驗證 log：04:02 `GFMissionTeamInStartfail_0401` 與今天 13:15 同失敗點；Team10 之後下一隊為 Team11；前兆 `GFMissionLongClickFail` 連發相同。彈窗文字無直接證據（截圖已不在本機）。
- 更新 round-2051min、team2-leader、gftitle-no-escape 三項與 STATE；補登 USER-PROMPT。未改 Lua、未 commit。

## 2026-10-01 — session 1（續4）：事件解除驗證

- 修正：上一輪用 `python` 做的 STATE／exitgame／USER-PROMPT 編輯**沒有生效**（python 為 stub，靜默失敗，當時沒驗證就回報完成）；本輪起全部以 Edit 重做並用 grep 驗證。
- 使用者在 Nox 補第 2 梯隊隊長，回報原因確為「第二隊沒有隊長」。
- log 驗證：20:12:19 `BackToTitle, Use Time: 416min 39sec`（卡 ~6h57m），GFTitle 脫困。後續任務接續情況未觀察。
- 事件已解除；根因（12:33 `GunChangeTeam2Leader.png` 比對 0 分）與防護缺口（GFTitle 無出口、34h 同型事件）仍 open。未改 Lua、未 commit。

## 2026-10-01 — session 1（續5）：狀況存檔

- 使用者要求「先把狀況存回資料夾內儲存」。
- 新增 `runtime/evidence/2026-10-01-team-leader-missing-gftitle-loop/`：8 張截圖（cp -p，檔名加時間前綴；其中 5 張已看、3 張未開）、5 份 log（2 全檔＋3 時間窗節錄）、機器負載快照、`MANIFEST.md`。
- 新看到的證據：12:33 選角清單畫面完整渲染（不像渲染延遲）；12:34 梯隊 1 第 5 格空。已補進 `gunchangeteam2leader`、`claude-desktop-load`、`team2-leader`、`round-2051min` 四個 item。
- 保存原因：遊戲端 `GFTitleGFExitGame.png` 每次重置覆蓋同名檔，09-30 起點截圖已找不到——事故證據不存檔就會消失。
- 未做：commit（等使用者）；未改 Lua。

## 2026-10-02 — session 1（續6）：/game-log-review ankulua（首次例行 review）

- 前置：讀 STATE；`git pull --ff-only`＝Already up to date；工作區有其他 session 未提交變更（nikke／pokecard／game-scheduler／plans），**未碰**。
- 蒐集：`game-log-query.ps1` 對 GirlsFrontline 丟 `No log files found`（檔名／行格式不同，工具未支援）→ 依 command 規則不當成「沒異常」，改手動 grep。已確認 game-scheduler log：Ankulua 每 5 分鐘觸發、排程未暫停。
- 範圍：10-01 20:12 脫困後 → 10-02 19:33。結果：無再現的 GFTitle 無出口循環（10-02 ExitGame 12 次，18:26/34/45 三次有 `CombatPageFail`／`Wait_GetShareDFBPostClose` 原因、BackToTitle 4~5 分鐘恢復）；Runtime Error 0；`TimeLimit` 五次 29 分週期為設計。
- 新症狀／延續（分開記錄）：10-02 01:11~01:45 換隊失敗鏈自行恢復（補進 `gunchangeteam2leader`）；脫困後觀察（補進 `team2-leader`）；新 item：白圖長時＋TeamClickFail（畫面已看、已封存）、`Wait_*` 快照盤點、log-query 工具缺口。
- 證據：`runtime/evidence/2026-10-02-log-review/`（1 張已看截圖＋兩份主 log＋MANIFEST）。
- STATE：新增 log-summary 表與 10-02 現況列；待辦 15 項。
- 未做：改善構想／程式碼修法（本輪未提出；`sikulix-maintain-checklist` 為 SikuliX 方法論，Lua 修法選項 A~D 仍待使用者裁示，未套用）；`GFChange3Fail_0113`／`0145` 截圖未看；ExitGame 12 次中 6 次未查原因；未 commit。

## 2026-10-03 — session 1（續7）：team 11 隊長又空（第 3 次同型事件）

- 使用者回報「11 隊隊長剛剛又空了，我剛剛把它加回去」。
- log 驗證：00:46:41 `GFMissionTeamInStartfail_0046`（Mission 81n）→ GFTitle Round 23（00:55:08）→ **00:55:37 `BackToTitle, Use Time: 8min 42sec`**，ExitGame 0 次。彈窗文字**未截到**（失敗快照為人形資料頁）；「team 11」為使用者回報。
- 跨事件對照（用 10-01 存的備份副本核對 09-30／10-01，因本機 log 已被封存機制移走）：每次卡死前都有 `GFChange3Fail → Change Team Reset → HK416in → G11in` 失敗鏈；4 天 7 次失敗鏈、3 次後續卡死。新增 `todo-change3fail-chain-precedes-leader-empty`（機制未證實）。
- 順帶確認：10-02 19:22 白圖 TeamClickFail 連發自行結束（19:36 完成），其餘 5 場白圖 23~27 分，第 1 場 337 分為離群值——更新 white item。
- 更正自己 10-02 的說法：失敗鏈不是孤立事件（`not find` 才是）。
- 證據：`runtime/evidence/2026-10-03-team11-leader-empty-again/`（2 張已看截圖＋主 log＋Detail 節錄＋MANIFEST）。
- 未做：讀 `GFChange3`／`GFChangeReset` 程式碼；看 09-30 其餘三次與 10-02 01:13 的失敗截圖；查「11 隊」與 log 中 `Team10Leader` 的對應；10-02 19:33 後 7 次 ExitGame 原因；未改 Lua、未 commit。

## 2026-10-04 — session 1（續8）：/game-log-review ankulua（第 2 次例行 review，10-03 全天～10-04 10:00）

- 前置：讀 STATE；`git fetch --all`＋`git status -sb`＝與 origin/main 同步（新規則，不用 pull）；他人變更在 plans/gf2、plans/nikke、pokecard，**未碰**；本專案目錄在 git 仍為未追蹤（`??`）。`game-log-query` 仍抓不到此格式（既有 item），改手動 grep。
- 結果：**10-03 18:55 起 Nox 畫面全白，GFTitle＋ExitGameFail 空轉至少 15 小時（進行中）**。ExitGame 10-03＝56（19~23 點 48）、10-04 至 09:54＝95；Runtime Error 0。兩張快照（已看）全白。Nox 行程 Responding=True；可用 RAM 0.5 GB（10-01：1.8）、`NoxVMHandle` 工作集 66 MB（10-01：873）、Claude desktop 16~17 行程（10-01：14）。SikuliX 端 `Ankulua` 腳本每 5 分鐘 start/done，無偵測或重啟。→ 新 item `todo-nox-white-screen-exitgamefail-since-1003-1855`；證據 `runtime/evidence/2026-10-04-nox-white-screen-exitgamefail/`。
- 更新：`claude-desktop-load`（補量測表，仍是相關性）、`gftitle-no-escape`（第 4 種卡法、選項 B 對 4 次皆適用）、`change3fail-chain`（10-03 又一次 00:59，無後續）、`mission-white`（337→331 分連兩天，不是離群值）。
- STATE：新增進行中列、10-03／10-04 log-summary；待辦 17 項。
- 白屏起點定位：`18:55:25 AutoBackupMission Running Disable` 為最後正常進度；`18:53:59` 之後 `BackToTitle` 次數 0。
- 未做：改善構想／程式碼修法（選項 B 仍待使用者裁示，`sikulix-maintain-checklist` 未套用）；沒有動 Nox／沒殺行程；白屏起點當下的記憶體無量測；未 commit（專案目錄仍未追蹤）。

## 2026-10-04 13:52 — session 1（續9）：記憶體問題「怎麼辦」＋恢復追蹤

- 使用者針對 10-04 量到的記憶體數字問「這個怎麼辦」。先重新量測（唯讀）：白屏已結束——最後 `ExitGameFail` 10:34:58；Nox 於 11:33 重啟（行程 StartTime，誰重啟未確認）；腳本 11:36 重載並正常運作（log 驗證到 13:50）。
- 新量測：可用 RAM 1.24 GB、`NoxVMHandle` 工作集 754 MB（對照白屏時 0.5 GB／66 MB）；Nox VM 配置 8,064 MB／2 CPU；Claude desktop 16 行程私有記憶體 3,213 MB；最早 claude 行程 10-02 06:17 仍存活（白屏起點時至少 1 個行程在跑）。
- 寫入：白屏 item「恢復經過」節；claude-desktop-load item 補充；STATE 兩列改為「已恢復，根因未知」。
- 提出方案（未實施，等使用者裁示）：A 持續記錄＋卡死偵測（推薦）、E `GFTitle`／白屏防護、B 減少 Claude desktop 佔用、D Nox 優先權、C 降低 Nox VM RAM、F 加 RAM。

## 2026-10-04 16:51 — session 1（續10）：/game-log-review ankulua（第 3 次，13:52 → 16:51）

- 前置：STATE 讀過；`git fetch --all`＋`status -sb`＝與 origin/main 同步；本專案目錄仍未追蹤（`??`）。新規則：`game-log-query` 只看本機約 2 天；NAS 封存路徑 `\192.168.14.14\OldData\00 Old Game Log\Record\` 可看到 GirlsFrontline 的 log（Sep_30、Oct_01、Oct_02）與截圖（10-02、10-03 的失敗鏈截圖）。`game-log-query` 對本專案仍不支援（既有 item），手動 grep。
- 結果：重啟（11:33）後 4 小時腳本正常：Mission 52 連續 4 場 20~26 分、`ExitGameFail` 0、Runtime Error 0、ExitGame 13:52 後 2 次；13:19 一次換隊失敗鏈無後續。
- 新發現（截圖，NAS）：10-02 `0145` 與 10-03 `0046` 是同一張人形資料頁；10-02 `0113` 與 10-03 `0016` 都是梯隊 10 只剩 Zas M21、4 格空 → 補進 `change3fail-chain`。09-30 起點截圖 NAS 也沒有，確定無法取得 → 補進 `round-2051min`。
- 更正自己前一輪的推論：可用 RAM 16:52＝0.60 GB 且腳本健康 → 「RAM 約 0.5 GB」不能單獨解釋白屏（補進 `claude-desktop-load`、`nox-white-screen`）。`BackToTitle` 重啟前後同量級（平均 132 s vs 192 s，n 小），不能說變慢。
- 新 item：`todo-livingroomgo-1939-after-restart`（低優先觀察）。STATE 待辦 18 項。
- 未做：A（持續記錄＋卡死偵測）仍在等使用者裁示；`GFTitle` 防護；`NAS_GFChange3Fail_0059.png` 未看；未 commit。

## 2026-10-04 — session 1（續11）：使用者更正截圖解讀＋重讀 GFChange3／GFChangeReset

- 使用者：「梯隊10僅剩Zas M21是合乎預期的結果」→ **撤回**我前兩輪「換隊失敗時梯隊 10 被留在只剩一人的中間狀態」的解讀（`change3fail-chain`、兩份 MANIFEST 已補更正；先前段落保留不改，以更正段為準）。
- 讀碼（`ChangeTeam.lua:240-288`、`Mission.lua:454-541`、樣板 `ChooseGunIn.png`）：`GFChange3Fail`＝選中隊有空格（樣板是「＋選擇角色」）→ 先拍快照再**無條件** `GFChangeReset()`；Reset 改寫梯隊 1／2／9／10 的成員／隊長位，不含 11 隊；`GFChangeQuick` 為 52／81n 的例行呼叫。
- 統計：5 天 50 次 `ChangeQuick`、9 次進 Reset（18%）；3 次缺隊長卡死全在某次進 Reset 後 30~42 分內（粗估偶然機率 ~0.4%）。時序關聯變強，**機制仍未證實**。
- 不吻合：10-01 彈窗＝第 2 隊（與 Reset 改梯隊 2 隊長位吻合）；09-30、10-03 使用者回報「11 隊」→ Reset 不動 11 隊，需釐清哪個流程動到。
- 未做：讀 `GFChangeInSpeGun`／`GFGFChangeInTypeCheck`／白圖流程對隊長位的操作；`A` 監控與 `GFTitle` 防護仍待使用者裁示；未改 Lua、未 commit。

## 2026-10-04 — session 1（續12）：存入使用者補充（梯隊 2／10 僅隊長；不改 code）

- 使用者：「梯隊10和梯隊2這邊預期都只有隊長一個人／先把資訊存回專案記錄／一樣都先不要改我的code」。
- 已存：`USER-PROMPT.md`（原文）、`agent/PROJECT.md §7 領域知識`＋`§8 動手規範`、`agent/AGENT.md` 規則 8（不改 Lua）與規則 9（看編隊截圖前先讀 §7）、`change3fail-chain`（含意與未驗證項）、`team2-leader-dialog`（梯隊 2 整隊空）、STATE 該列。
- 含意（推得）：梯隊 2／10 正常即有空格 → `ChooseGunIn.png` 檢查在這兩隊上無法區分成功／失敗。9 次進 Reset 的選中隊別只確認 3 次。
- 未做：未改任何 Lua／Nox／行程；未 commit；梯隊 11 的預期編成待使用者回答。

## 2026-10-04 晚 — session 1（續13）：「11 隊被點錯」調查（唯讀）

- 使用者：「11隊預期上不會變動／他會被改到就是哪裡步驟按錯去改到他了」→ 存 `USER-PROMPT.md`、`PROJECT.md §7`。
- 驗證三個假設：(1)「Reset 最後一步失敗 ⇒ 卡死」——9 次 Reset 對照**否定**（10-02 01:13 與 10-03 00:16 簽名相同，只有後者卡死；09-30 03:20、10-01 12:34 窗口內反而乾淨）。(2)「Team10／Team11 樣板互相誤認」——離線 NCC 0.473 vs 門檻 0.85，**不被支持**（粗略，未含實機底色）。(3) **截圖位元組比對（md5）**：10-02 `Wait_ChangeTeamCheck_0119`＝`TeamInStartfail_0145`、10-03 `Wait_ChangeTeamCheck_0021`＝`TeamInStartfail_0046`——兩天各自在 Reset 最後一步逾時後，畫面停在同一個人形資料頁（劊子手-血魔獵狂 NO.175）約 25 分鐘；梯隊 10 第 1 格是 Zas M21 → 疑似點到另一隊第 1 格。
- 證據：`runtime/evidence/2026-10-04-log-review-pm/`（MANIFEST 補 md5 與新增 3 檔）。寫入 `change3fail-chain`、`PROJECT.md §7`、STATE。
- 待使用者回答：劊子手-血魔獵狂是否為 11 隊隊長；10-02 當時 11 隊隊長是否也被動過。
- 下一步（唯讀、未做）：讀 `GFChangeChooseTeam`（`:196-211`）的選梯隊邏輯。未改 Lua、未動 Nox、未 commit。背景 `ls` NAS 目錄的指令可能仍在跑（無影響）。

## 2026-10-04 深夜 — session 1（續14）：調查「點錯頁籤」（唯讀，使用者授權隨意調查、不改 code）

- 讀碼：`GFGFChangeInTypeCheck`、`GFChangeInSpeGun`、`GFChangeInZasM21`、`GFChangeTeamPOS`（第二版）、`SwipeRandom`、`GFChangeChooseTeam`、`GFChange3`、`GFChangeReset`；`GFChangeTeamPOS(n)` 在選人頁出現後會點**底部已選成員列第 n 格**（`42~142, 612~702`）。
- 關鍵發現：把 4 張 `GFChange3Fail` 截圖的**左側頁籤列**並排（灰底＝選中）——剛點 `Team9`，選中的卻是 **10**（10-02 01:13、10-03 00:16、10-04 13:19 三次）；10-03 00:59（選中 9，真沒補滿）、10-01 12:34（選中 1，正確）為對照。→ 新 item `todo-team-tab-click-selects-neighbor`；`PROJECT.md §6` 加第 5 條陷阱。
- 否定的假設：Reset 最後一步失敗 ⇒ 卡死（9 次對照）；Team10／Team11 樣板誤認（NCC 0.473）；`ChangeTeamCheck→Team9` 時間差可預測偏移（FAIL 34s vs OK 37s，24 次）。
- 推論鏈（未證實，待使用者確認劊子手-血魔獵狂是否為 11 隊隊長）：點 Team9 偏到 10 → 假 Fail → Reset → 點 Team10 偏到 11 → `GFChangeTeamPOS(1)` 點到 11 隊隊長 → 資料頁／隊長被移除。偏移候選機制：清單捲動後的過期座標點擊（方向 N+1 與觀察一致），對時間敏感，**與負載的關係無對時資料**。
- 先前的更正：我先前看截圖誤以為「被選中的是梯隊 10」是預期，實為**點錯的結果**。
- 暫存：NAS Detail（Sep_30／Oct_01／Oct_02）與本機 Oct_03／Oct_04 的 Detail 已複製到 scratchpad（非專案資料夾）供分析。
- 未改 Lua、未動 Nox、未 commit。A（記憶體記錄）與 `GFTitle` 防護仍待使用者裁示（皆不在「不改 code」授權內的部分需另行同意）。

## 2026-10-05 — session 1（續15）：使用者更正「劊子手不是 11 隊隊長」

- 使用者：「劊子手-血魔獵狂不是 11 隊的隊長」→ 我上一輪「資料頁＝11 隊隊長、Reset 最後一步偏到 11 隊」的推論**作廢**（已在 `todo-team-tab-click-selects-neighbor`、`change3fail-chain`、`PROJECT.md §7`、STATE 標明）。教訓：我把「資料頁」與「11 隊隊長被改」連起來是無證據的跳躍；兩件事現在分開看。
- 新取證（唯讀）：`TeamLeaderItem` 只有 10 項；`GunChangeTeamNLeader.png` 是「隊長 N」橘色標籤裁圖；標籤樣板互相 NCC ≤ 0.829 < 0.85（「隊長 1 誤配 10」不被支持）；「選擇梯隊」彈窗頁籤＝1、2、9、10、11、12、13（11、12 有 CAUTION）；融合勢力清單有 `編隊中 12`、`編隊中 13`。
- 仍成立：點 Team9 偏到 10（3 次）→ 假 Fail → 進 Reset；Reset 後 30~42 分內卡死的統計關聯。
- 待使用者回答：劊子手-血魔獵狂在哪隊哪位？11 隊隊長是誰？11 隊被動到時 12、13 隊有沒有也被動？
- 未改 Lua、未動 Nox、未 commit；證據新增 `Detail_Team9/10/11.png`（`runtime/evidence/2026-10-04-log-review-pm/`，Team10、Team11 已看）。

## 2026-10-05 — session 1（續16）：劊子手不在任何隊／11 隊隊長＝代理人／12、13 沒被動

- 使用者三項說明（`USER-PROMPT.md`）。重要修正：我先前假設「資料頁的人＝被點到那一隊的成員」是**錯誤前提**；劊子手不在任何隊 → 那張資料頁是**選人清單裡的卡片**。「Reset 最後一步偏到 11 隊」**未被推翻**，改為 H4（見 `todo-team-tab-click-selects-neighbor` 末節）。
- 取證（唯讀）：選人頁有「人形／融合勢力」兩分頁（`Wait_RetireSearchName_1324／1240` 快照，已看；兩次搜尋框皆空，`type("M21")` 沒生效）；`RetireOnlyShow／Reset／Check` 樣板＝「顯示種類 FILTER BY／重置／確認」；`GFChangeTeamPOS(n)` 第二版點底部固定座標。
- H4 的 3 個遊戲 UI 前提（開在融合勢力分頁？該分頁有無底部成員列？左下卡是否劊子手？）待使用者回答；代理人如何被移除仍無解。
- 未改 Lua、未動 Nox、未 commit。

## 2026-10-06 10:55 — session 1（續17）：/game-log-review ankulua（第 4 次，10-04 17:00 → 10-06 10:55）

- 前置：STATE 讀過；`git fetch --all`＋`status -sb`＝與 origin/main 同步；本專案目錄仍未追蹤。hook 又提示新增 permission-lifecycle TODO：`TODO.md` 已有 3 筆相同條目（539、688、712），**未重複新增**；刪除 `pending-audit.json` 先前被權限分類器擋下，**未重試**，標記檔留原處。
- log：本機 10-05、10-06；10-04 全日取自 NAS（`Record\GirlsFrontline_Oct_04.txt`）。`game-log-query` 仍不支援此格式，手動 grep。
- 結果：無卡死循環；Runtime Error 0；`ExitGameFail` 自 10-04 10:35 起 0；`GFChange3Fail` 自 10-04 13:19 起 0（約 27 次 `ChangeQuick`）；10-05 00:05、03:34 兩次 GFTitle 25 輪重置成功恢復。
- 新症狀：10-05 Mission 52 單場 331 分（`RemainCheck` 251 分、1,296 輪空等，起點 `CombatMoniScheduleRun_Fail_0951`，截圖已被覆蓋）→ 新 item；10-06 白圖 297 分（更新 white item：不固定在白圖、不是每天）；`GetShareD` 逾時統計（補進 wait-snapshots item）。
- 更正自己：10-06 量測 `NoxVMHandle` 工作集 128 MB 時腳本正常 → 「工作集小＝白屏訊號」作廢；新線索＝Nox 私有記憶體 1.9→3.8 GB（45 小時，相關性）。已補進 `claude-desktop-load`、`nox-white-screen`。
- 證據：`runtime/evidence/2026-10-06-log-review/`（1 張已看截圖＋兩份主 log＋機器快照＋MANIFEST）。
- 未做：讀 `GFMissionRemainCheck`；任何 `GetShareD` 快照；A（持續記錄）、`GFTitle` 防護仍待使用者裁示（A 是新腳本、不在「不改 code」範圍；B 要改 Lua 需另行同意）；待使用者回答的 H4 三題；未 commit、未改 Lua。

## 2026-10-08 — session 1（續18）：/game-log-review ankulua（第 5 次，10-06 10:55 → 10-08 18:58）

- 前置：STATE 讀過；`git fetch --all`＋`status -sb`＝ahead 8（本機領先），他人變更在 plans/gf2*，**未碰**；本專案目錄仍未追蹤。`game-log-query` 仍不支援此格式，手動統計。
- 結果：**GF 腳本自 10-08 15:38 起停擺（進行中）**，log 停寫 3 小時以上；Nox 在 Android 桌面。14:40~15:38 有 8 次 `ExitGameFail`（2,508 B 全白型小圖）。10-07 23:32 也有同型停寫（Nox 行程消失，00:43 `Ankulua.py` 重啟，02:48 腳本才重載）。→ 新 item `todo-script-silent-stop-nox-home-lock-starved-1008`；證據 `runtime/evidence/2026-10-08-log-review/`。
- 讀 `Ankulua.py`（SikuliX 端，非使用者 Lua）：只在拿到 `RemoteRun_lock.txt` 時才跑；14:25→17:59 被 PokeCard 占鎖 3.5 小時拿不到；17:59 拿到後 11 秒結束、未點 AnkuLua（原因未查）。
- 10-06 全日 ExitGame 16、10-07 13、10-08 14；`GFChange3Fail` 10-08 三次（07:41／07:56／08:20，截圖是梯隊 10 只有 Zas M21＝預期狀態）無後續缺隊長；Runtime Error 0。
- 更正：先前報告「無卡死、47 小時穩定」只到 10-06 10:55，之後至 10-08 15:38 仍無空轉，但停擺是另一型。
- 未做：沒動 Nox／沒啟動腳本；沒改任何 Lua／`Ankulua.py`；未 commit；0756／0820 失敗截圖未看；原因皆未查（見 item「待查」）。

## 2026-10-09 續19（stuck 追蹤：Desktop.png 樣板試驗與 Nox 重啟）

- 目標：接 續18，追 10-08 20:09 手動啟動後腳本仍卡 `GFTitle` 的原因。
- 做了什麼：
  - 20:15~01:08 每次以 `PrintWindow` 抓 Nox（唯讀）＋讀主／Detail log：Nox 始終在 Android 桌面、遊戲未開；`GFTitle` 空轉 25 輪→`ExitGame`→`ExitGameFail` 循環（約 10 分鐘一輪）。使用者手動點圖示兩次，仍未留住遊戲。
  - 假設「`Desktop.png` 與現桌面背景不同、NCC 0.852 邊緣」→ 使用者裁示「重截一張、原本的也留著」：備份原檔為 `Desktop_orig_20180907.png`，用 Nox 視窗 (329,416) 65×21 裁新樣板覆蓋 `Desktop.png`（01:14）。**無效**，使用者回報仍卡，裁示 revert → 已複製備份回 `Desktop.png`（md5 與原檔相同）。`Desktop2.png`（81×24）對現桌面僅 0.350。
  - 使用者 01:43 重啟 Nox → 01:46 `Script Load`、02:13:50 `BackToTitle, Use Time: 1min 46sec`、之後 Moni／Combine／Equip 正常；13:15 複查：10-09 `ExitGame end` 23、`ExitGameFail` 11（全在 00:00~01:38）、`GFChange3Fail` 3（09:53、10:10…）、無新停擺。
- 產出：item `done-script-silent-stop-nox-home-lock-starved-1008.md` 補 20:15、21:13、01:08、換樣板、還原、重啟恢復 6 段；`runtime/evidence/2026-10-08-log-review/` 加 `2113_nox_after_manual_tap.png`、`0108_nox_now.png`、`Desktop_orig_20180907.png`、`Desktop_new_20261009.png`；STATE 即時狀態改為結案摘要。
- 結論（僅事實）：換樣板無效、重啟 Nox 有效 → 卡住時 Nox／Android 端狀態是主因而非樣板分數；Nox 為何進入該狀態、為何當時 `ExitGameFail`（連按 Home 找不到桌面）**未知**。
- 未做：沒改 Lua／`Ankulua.py`；沒 commit；`Desktop.png` 已還原；10-09 的 `ChangeQuickBackError`（10:29）與 `GFChange3Fail` 未逐一看截圖；MANIFEST 尚未補 `Desktop_*` 兩列；持續記錄 Nox 記憶體／卡死偵測（選項 A）等待使用者決定。

## 2026-10-09 續20（/game-log-review ankulua：「11隊隊長又不見了」）

- 目標：查 10-09 10:52 起 `GFTitle` 卡在「第11梯隊沒有分配隊長」彈窗的原因。
- 做了什麼（皆唯讀，未改 Lua／Nox／`Ankulua.py`）：
  - 確認彈窗（`GFTitleGFExitGame` 15:11 截圖）；使用者 15:12 手動補回代理人與 9 隊第 5 格 Zas M21（我停止監看）。
  - 讀 `GirlsFrontlineChangeTeam.lua`：`GFChange3`、`GFChangeInSpeGun`、`GFChangeInZasM21`、`GFGFChangeInTypeCheck`、`GFChangeReset`、`GFChangeChooseTeam`、`GFChangeTeamPOS`。
  - 使用者說明：選已在別隊的角色→原隊那格變空（確認）；代理人與 Zas M21 不會在同一選單、11 隊頁面樣式不同（**修正我的「選人誤選代理人」假設，已排除**）。使用者提供 17:20 的 9 隊、11 隊畫面與 17:21 融合勢力選人頁（第一格「移出梯隊」、第 2 列第 1 欄＝劊子手）。
  - 座標對照：`ChangeTeamPOS(1)` 第二段（42~142, 612~702）在融合勢力頁＝劊子手（解釋詳情頁截圖）；「移出梯隊」不在此範圍（不能解釋代理人被移除）。
  - 看 08:39、09:53 `GFChange3Fail` 截圖：都是 10 隊（Zas 在第 1 格）＝預期狀態，無損傷證據。
  - 10:05–10:29 Detail log 逐步對照：`GunChangeTeam10Leader` Score 0 仍按確認→10:10 Fail（9 隊第 5 格空）→Reset→10:15:42 `Team10`、`ChangeTeamPOS Click: 1` 後無正常篩選流程，停在劊子手詳情頁；全程無 `Team11` 點擊；08:49、09:59 兩次成功對照有完整篩選流程。
- 產出：新 item `items/done-team11-leader-missing-stuck-1009-1052.md`（含全部補充段）；`done-team-tab-click-selects-neighbor.md` 追加 10-09 簽名；`runtime/evidence/2026-10-09-team11-leader/`（腳本截圖＋使用者畫面＋MANIFEST）；STATE 新增即時狀態列、10-09 摘要列、待辦索引列。
- 結論（僅事實＋標明的推論）：9 隊第 5 格空＝「選別隊角色→原格空」機制成立但哪一步未定位；`Team10` 偏到 11 隊（H4）與 log 簽名吻合，**無頁籤截圖，未證實**；**代理人何時、被哪個動作移除仍未找到**。
- 未做：沒改 Lua；沒 commit；未看 0916 `GFMissionTeamInStartfail`；`GFTitle` 防護、持續記錄 Nox／偵測、`Ankulua.py` 鎖等待防護等待使用者裁示；`TODO.md` 3 筆重複的 permission-lifecycle 項目與未追蹤診斷截圖的清理待同意。

## 2026-10-10 續21（/game-log-review ankulua：10-09 13:15 → 10-10 23:55）
- 目標：例行檢查，並找 11 隊隊長問題是否重現。
- 做了什麼：讀 10-10 10:30–11:16 Detail log；看 10:44／10:46 Wait 截圖與 11:19 TeamInStartfail 截圖；確認 11:19 後主 log 正常跑到 12:09。
- 發現：10-10 10:44 重現 10-09 10:15 簽名（`Team10`→`ChangeTeamPOS Click: 1`→Wait_Retire* 逾時約 9 分，81n 共 46 分 42 秒）；截圖顯示當時在「融合勢力」選人頁（支持 H4，未直接證實）；腳本自行恢復，無彈窗卡死。
- 產出：證據 `runtime/evidence/2026-10-10-team10-click-recurrence/`；兩個 item 追加段；STATE.md 列更新。
- 未做：沒改 Lua／Nox；沒 commit；10-09 15:17、17:38 腳本重載原因、10-09 晚間與 10-10 其他 3Fail 截圖、10-10 主 log >20 分鐘空窗皆未查；使用者待裁示項（Nox 監測、`Ankulua.py` 鎖等待、`GFTitle` 防護）未變。

## 2026-10-12 續22（/game-log-review ankulua：10-10 23:55 → 10-12 10:17）
- 目標：例行檢查；發現 10-12 02:57 起又卡 GFTitle。
- 做了什麼：讀 10-11／10-12 主 log 統計；Detail 01:17–02:35 逐步；看 0122/0150/0226 3Fail、0232 Wait、0256 StartFail、10:15 彈窗截圖。
- 發現：同畫面同簽名第三次（含 10-10 自行恢復共 4 次 Team10 偏離）；10 隊 Zas 在 01:22→01:50 間由有變空（原因未查）。
- 產出：證據 `runtime/evidence/2026-10-12-team10-empty-leader-dialog/`；兩 item 追加；STATE.md 即時狀態與 10-11/10-12 列。
- 未做：沒改 Lua／Nox；沒 commit；01:50 輪 Team10 步驟、10-11 其餘時段、10-10 後半與 10-09 晚間 3Fail 未查；待裁示項不變（Team10 點擊後加截圖、GFTitle 彈窗防護、Nox 監測、`Ankulua.py` 鎖等待）。

## 2026-10-13 續23（/game-log-review ankulua：10-12 17:16 → 10-13 10:05）
- 做了什麼：確認 10-12 彈窗卡住後的白屏（10:46 起）與 17:18 Nox 重啟後恢復；看 10-12 23:57 3Fail 截圖（9 隊第 5 格空）；掃 10-13 主 log。
- 發現：10-12 晚 Reset 鏈正常完成；10-13 Mission 52 連續重跑且 `today: 1/6` 不前進（新 item）。
- 產出：新 item `done-mission52-today-counter-stays-1-of-6-1013.md`；team11 item 追加；證據新增 2357 截圖；STATE.md 10-12／10-13 列。
- 未做：沒改 Lua／Nox；沒 commit；10:15→10:46 彈窗變白屏、17:18 誰重啟 Nox、Mission 52 計數來源、11 隊隊長現況皆未查；hook 要求的 permission-lifecycle 稽核 TODO 未新增（等你決定）。

## 2026-10-14 續24
- 目標：/game-log-review ankulua，使用者回報 11隊隊長、第1隊第5位、第9隊第5位又消失並手動補回。
- 做了：讀 10-13 Detail/主 log，看 2005/2011/1518/1548 截圖；證據複製到 runtime/evidence/2026-10-13-team11-team9pos5-team1pos5/；兩個 item 追加段落。
- 未完成：Team10 點擊瞬間無截圖、第1隊第5位消失時點未知；Lua 不動（待使用者裁示）；未 commit。

## 2026-10-14 續25
- 目標：/game-log-review ankulua，使用者回報 11隊隊長又不見、已補回代理人（約 09:23）。
- 做了：讀 10-14 主/Detail log；03:55~09:23 彈窗停滯 5.5h；02:33、03:09 兩次 Team10 簽名；證據複製到 runtime/evidence/2026-10-14-team10-signature-6th-dialog-0355-0923/；兩個 item 追加。
- 未完成：Team10 點擊瞬間無截圖；Lua 不動、未 commit。
- 續25 後續（使用者裁示「先加 Team10 點擊後的截圖」）：改 GirlsFrontlineChangeTeam.lua——GFChangeTeamPOS 新增選用參數 snapName（點擊後 Snapshot），GFChangeReset 的 Team10 步驟新增 Snapshot("ResetTeam10Tab")（ChooseTeam(10) 後）與 GFChangeTeamPOS(1,"ResetTeam10PosClick")。備份：scratchpad GirlsFrontlineChangeTeam.lua.bak_1014。尚未執行驗證（需腳本重載後下一次 Reset 才會出圖，檔名 Detail\GirlsFrontlineResetTeam10Tab_HHMM.png / ResetTeam10PosClick_HHMM.png）。
- 續25 後續2（使用者「下一個彈窗處理也加截圖上去」）：GirlsFrontline.lua GFTitle 25 輪後的 `Snapshot("GFTitleGFExitGame", true, false)` 改為 `true, true`（檔名加 _HHMM，不再覆蓋，可保留彈窗歷史）。備份 scratchpad GirlsFrontline.lua.bak_1014。未執行驗證；未新增彈窗處理邏輯（GFTitle 仍無法關閉「11梯隊沒有分配隊長」彈窗）。

## 2026-10-15 續26
- 目標：/game-log-review ankulua（10-14 09:24 → 10-15 10:10）。
- 發現：10-14 09:23 後至 22:35 無彈窗停滯（ExitGame 66 次）；10-14 18:04 腳本重載；10-15 04:25~07:47 停滯：結算畫面疊 Android「系統UI沒有回應」對話框（與 11隊彈窗不同症狀）；10-15 10:10 運作中。
- 新增的 Lua 截圖：GFTitleGFExitGame_HHMM 已生效（04:51~07:46 共 15 張）；Reset 的 ResetTeam10Tab/PosClick 尚未驗證——腳本重載(10-14 18:04)後沒有 Change Team Reset 發生（10-14 20:06 的 Wait_RetireOnlyShowReset 是別的流程）。
- 未完成：Team10 簽名自 10-14 03:09 後尚未再出現；Lua 未再動；未 commit。
- 續26 後續：依使用者指示新增 items/done-system-ui-not-responding-dialog-stall-1015.md（純記錄；未動 Lua）。

## 續27（2026-10-16）
- 目標：/game-log-review ankulua（10-15 10:10 → 10-16 10:33）。
- 發現：新截圖 ResetTeam10Tab/PosClick 首次觸發 3 組（Reset 16:25/17:46/18:55），皆正常、未捕捉簽名；3Fail 截圖為 Team9 第 5 格空，後接 Reset（設計路徑）；10-16 10:12–10:26 伺服器維護等待，GFTitleGFExitGame_1022 為標題畫面。
- 產出：evidence/2026-10-15-resetteam10-snapshots-first-fire/；兩個 item 追加；STATE 新列。
- 未完成：簽名仍待下次發生時用新截圖捕捉；Lua 未動。

## 2026-10-16 續28：Change 逐日統計補查（唯讀）
- 對 10-04~10-14 逐日統計 found／not find／Reset／Fight error；10-04~07、10-11 穩定，10-08 起退化；10-13 為獨立的 Fight error 全天症狀。
- 樣板圖與 Lua 在期間未變。已更正「無恢復步驟」推論。見 items/todo-change3fail-chain-precedes-leader-empty.md；證據 runtime/evidence/2026-10-16-team9-4person-vs-5person/。

## 2026-10-17 續29：/game-log-review ankulua（10-16 10:33 → 10-17 22:53）
- 掃本機 log：81n Zas 週期同舊型；新鏈為 Mission 52 的 3Fail→Reset→G11 not find（EM-2 詳情頁）→ChangeQuickBackError→TeamInStartfail 連 4 輪（11:05~13:29）。
- 產出：STATE 新列、三個 item 追加、證據目錄 `runtime/evidence/2026-10-17-mission52-reset-chain/`。無 Lua 修改。
- 未完成：隊1 第 5 格為何空、Reset G11 為何點進詳情頁、10-08 起退化原因（見 10-16 段）。

## 2026-10-17 續30：整理 change3fail item
- 依使用者要求把 `items/todo-change3fail-chain-precedes-leader-empty.md` 整理成結構化現況（設計／程式事實／症狀 A–E／逐日統計／假設／已撤回說法／未知／待決定／證據索引），原時序記錄整段保留為附錄。無 Lua 修改。

## 2026-10-17 續31：授權改截圖命名（Lua）
- 使用者同意「不影響運行、截圖部分可以修改」。`GirlsFrontlineChangeTeam.lua` :107（`GFChangeInSpeGun_<Gun>_fail`）與 :237（`ChangeQuickBackError`）的 `Snapshot` 第三參數 false→true，加時間後綴。備份 `.bak_1017`；diff 僅兩行。未驗證新檔名實際出現（待下次腳本載入並觸發失敗）。

## 2026-10-18 續32：/game-log-review ankulua（10-17 22:53 → 10-18 12:12）
- 腳本未重載，新快照後綴尚未出現。Mission 52 全程無鏈；81n 12:04 首次 not find，取得首張選人畫面並與 11:51 對照（見 item 追加段）。
- 產出：STATE 新列、item 追加、證據 `runtime/evidence/2026-10-18-first-notfind-picker/`（4 張）。無 Lua 修改。
- 未完成：標籤「1」意義、team 10 為何是 G11、12:04 之後是否進 Reset、腳本重載後驗證新命名。

## 2026-10-18 續33：記錄隊伍編號調整待辦
- 使用者通知遊戲內調整：Mission 52 隊1/2→7/8；後勤 3~6→1~4；自動野戰 7/8→5/6。記為 `items/done-team-reassignment-1018.md`，Lua 未動、未讀碼確認受影響位置。


## 2026-10-19 續34：/game-log-review ankulua（10-18 12:12 → 23:34）
- 腳本仍是 12:34 載入的版本（DataFile read 只有該次）。今天第一次 Reset 鏈 13:49（find 0.98 後 3Fail）；Auto 74 過濾因記憶體 7/8 未生效，今天 21 張 `CannotStartAutoCombatChooseTeam`。white 流程有多種快照（POSClickError×4／EnterWhiteNoMissionEnter／GFMissionLongClickFail／TeamInStartTimeout）尚未比對 10-17 基準。
- 產出：兩個 item 追加段、STATE 新列。無 Lua 修改。
- 未完成：重載腳本後驗證 5/6、7/8 新設定；開 GFChange3Fail_1348 與 ResetTeam10 圖；white 流程症狀分項查證。

## 2026-10-19 續35：/game-log-review ankulua（10-18 23:34 → 10-19 22:38）
- 腳本仍未重載（今天無 DataFile read）。Mission 52 10:43 用舊隊 1/2 開跑，之後 LongClickFail（白畫面）→ 12:52 ScheduleRun_Fail → RemainCheck 空等 ≥10 小時，22:37 仍在跑；主 log 停在 12:52、Detail 持續。已追加到 mission52-remaincheck item。
- 未完成：使用者手動恢復並重載腳本；讀 GFMissionRemainCheck 離開條件；開 CombatMoniScheduleRun_Fail_1252.png 與 13:49 3Fail 圖。無 Lua 修改。
## 2026-10-19 22:45 補記（Ankulua 啟動器 `Ankulua_2026-10-19_Log.txt`，與上一段 Lua 側分開）
- 啟動器（Ankulua.sikuli，game-scheduler 每 5 分鐘觸發）10-19 共 102 次執行，只有最後一次（22:39）有 2 筆 Failed：22:39:11 `1737126850565.png`（`ClearDesktop()` 內 wait）、22:39:24 `P(1697446584877.png) S:0.8`（懸浮啟動鈕 wait；前面 `exists` 已判為有）。
- 開兩張截圖（`Detail\223911_…`、`Detail\223925_…`）：22:39:11 是空的桌面（沒有 Nox 視窗）；22:39:25 是工作列檔案總管跳躍清單打開、桌面上仍無 Nox。與 Lua 側「10-19 12:52 起 RemainCheck 空等」同一天，但**兩者關聯無證據**，不合併。
- 只有 1 次、其他 101 次無 Failed；成因未查，沒開 item。無程式碼改動。

## 2026-10-20 續36：/game-log-review ankulua（10-19 22:38 → 10-20 09:37）
- 目標：例行 log 檢查 + 使用者回報「第 8 隊放到第 7 隊位置」。
- 做了什麼：讀 10-19 23:50–23:58 Detail、Team7/Team8 選隊截圖；PowerShell 灰階 NCC 比對 Team7/8/9.png（Team7→tab 7 0.964、Team8 高亮 0.905、未高亮 0.976，→ 樣板誤中 tab 8 被否定、不能用 exists 判選中）；讀 10-20 Detail（00:46 重載、81n 5/5、04:03–07:08 TimeLimit Wait 迴圈、07:59 起 Mission 52 連 5 輪）。
- 結果：10-20 後四輪 52 正常（17–23 分、Fight 1→4）；09:24 第 7 隊選中截圖可作選中狀態樣板來源。首輪 08:13 Fight 0 / Result 89 / RemainCheck 25s 原因未查。
- 未完成：選隊確認檢查（已授權）待樣板；Result 89 vs 88 的意義未讀 GFMissionRemainCheck；04:03–07:08 迴圈、排程器 07:52–08:27 「screen unchanged」警告（三遊戲同時）未分析。

## 續37（2026-10-20）選隊確認檢查
- 目標：Mission 52 新隊 7/8 選隊後確認高亮。
- 做了：新增 `GFMissionTeamSelCheck` + Team7Sel/Team8Sel.png（Lua 在 Dropbox，不在本 repo）；讀 RemainCheck，確認首輪 Result 89 為 GFCancelSet 命中 Cancel2.png。
- 未完成：實機驗證；Cancel2 內容未查明。詳見 items/done-team-reassignment-1018.md。

## 續38（2026-10-20）game-log-review 第三輪（10-20 09:37 → 22:59）
- 目標：補查 10-20 下午至晚間 log。
- 做了：查白圖 266 分離群場（含 18:16「中斷計畫」截圖）、ChangeTeamPOSClickError 日計數（10-18 前 0）、白圖 Team7 TeamIn Wait 失敗；新建 done-changeteam-pos-click-error-since-1018.md，追加白圖與 team-reassignment item，STATE 新列。
- 未完成：各項成因未查；待裁示見各 item 的『待裁示』段；選隊確認尚未重載驗證。

## 續39（2026-10-22，game-log-review 第四次：10-20 22:30 → 10-22 00:24）
- 目標：補看 10-20 夜～10-22 凌晨 log。
- 做了：白色 run 分類（Team7 Wait 失敗／Step2 迴圈／長 run）、Mission 52 10-21 六輪、POSClickError 計數；事實已寫入三個 item 的 10-22 追加段，STATE 新增一列。
- 未完成：10-22 00:22 Result 90 run 未看截圖；Step2 迴圈、Team7 Wait 失敗成因未判定；腳本未重載，選隊截圖檢查無資料。

## 續40（2026-10-22，game-log-review 第五次：10-22 00:24 → 12:54）
- 目標：補看 10-22 上午～中午 log。
- 做了：Mission 52／81n 結果、Team7Sel／Team8Sel 首批分數、錯誤計數、GFChange3Fail 08:54；事實寫入四個 item 與 STATE。
- 未完成：STeam=8 尚未驗證（GunSell 未執行）；GFChange3Fail_0854 與 Moni Fail 截圖未開。


## 2026-10-23 續41：記錄使用者規則

- 目標：把「沒有 git／未經允許不准改程式碼／要試另建函式」記入專案。
- 做了：AGENT.md 規則 10（無 git）、規則 11（不准改 Lua，試驗須在原碼外另建新函式且需允許）；USER-PROMPT.md verbatim 追加。
- 未完成：無 commit 備份（git 已刪）；.git 資料夾是否刪除待使用者答覆，先不動。


## 2026-10-23 續42：第六次 game-log-review（10-22 12:54 → 10-23 09:39）

- 做了：讀主 log 與 Detail、開 3 張截圖（Step_Fail_1954／0216、GFChange3Fail_0818）；白色 Step 2 卡約 7 小時、STeam=8 GunSell 鏈 5 次無點擊錯誤、81n 5 輪完成、GFChange3Fail 1 次，均追加到對應 item。
- 產出：4 個 item 追加段、STATE.md 新列。
- 未完成：白色 LongClick 迴圈無上限的處置待你裁示（只讀碼，不改；無 commit 備份）。

## 2026-10-24 續43：/game-log-review GF（第七輪，10-23 09:39 → 10-24 01:42）
- 做了什麼：讀 scheduler／Ankulua／Detail 主 log，開 4 張截圖（GFChange3Fail_0122、PosiRunError、GFTitleGFExitGame_2116、CombatEnterFail）。
- 產出：新 item `done-gftitle-exitgame-loop-1023-1341.md`；追加 `todo-change3fail-chain-precedes-leader-empty.md`、`todo-log-health-baseline.md`；STATE 新增 10-23 09:39 → 10-24 01:42 列。
- 未完成：ExitGame 迴圈每輪逐行未展開；52 流程 Team7Sel／Team8Sel 分數未擷取；白色 Step 2 本窗無新證據。無 commit 備份（git 已移除）。
## 2026-10-24 續44：/game-log-review GF（第八輪，10-24 01:42 → 10:56）
- 做了什麼：讀 scheduler／Ankulua／Detail 主 log；整理 81n 5/5、Mission 52 ×6、Mission 66 進行中、各 Fail snapshot 時間點。
- 產出：新 item `todo-scheduler-ankulua-retrigger-every-5min-1024.md（已於 12-01 搬到 game-scheduler/items/）`；追加 `todo-log-health-baseline.md`；STATE 新增 10-24 01:42 → 10:56 列。
- 未完成：LivingRoom Click Good Fail、CombatMoniFail 的截圖未開；5 分鐘觸發的基準未對照。無 commit 備份（git 已移除）。
## 2026-10-25 續45：/game-log-review GF（第九輪，10-24 10:56 → 10-25 11:08）
- 做了什麼：讀 Detail 10-24／10-25、scheduler、Ankulua log；開 4 張截圖（GFMissionTeamInStartfail_1500、GFMissionLongClickFail、CombatMoniScheduleRun_Fail_1557、TeamSelFail_Team7_1336）。
- 產出：新 item `done-remaincheck-loop-game-offscreen-1024-1500.md`；追加 `done-mission-white-long-run-and-teamclickfail-0919.md`、`todo-log-health-baseline.md`；STATE 新增列。
- 發現：10-24 15:00:46 起 GFMissionRemainCheck 空轉迴圈（遊戲不在畫面），至 10-25 11:08 仍在，約 20 小時。
- 未完成：10-25 Detail 起點偏晚原因、00:01 orphan lock 警告來源未查。無 commit 備份（git 已移除）。## 2026-10-26 續46：/game-log-review GF（第十輪，10-25 11:08 → 10-26 16:38）
- 做了什麼：依新 §2 第 10 點找第一個停止前進點；讀 10-25／10-26 主 log、Detail、scheduler、Ankulua log 與 Detail 檔案清單。
- 產出：新 item `done-white-script-reload-1025-2314.md`；追加 `done-mission-white-long-run-and-teamclickfail-0919.md`、`todo-log-health-baseline.md`；STATE 新增 10-25 11:08 → 10-26 16:38 列。
- 發現：第一停止點 10-25 23:14:45（白色任務 CancelSet 後腳本被重載）；其次 10-26 00:45:54 白圖 Step 6 end 後 RemainCheck 空轉 110＋53 分。
- 未完成：GFChange3Fail_0901／TeamInStartfail_2048／2151／GunPowerupError／GFTitleGFExitGame_0342 截圖未開；Nox 23:15:04 重啟來源未查；52 流程 Team7Sel／Team8Sel 分數未擷取。無 commit 備份（git 已移除）。
## 2026-10-31：第9梯隊沒有隊長（使用者回報）
- 做了什麼：讀 10-31 主 log／Detail，開 6 張截圖（GFChange3Fail_1051、ChangeInSpe_fail_1050、ResetTeam10PosClick_1056／Tab_1145、ChangeQuickBackError_1149、GFTitleGFExitGame_1225／1331）。
- 產出：追加 todo-change3fail-chain-precedes-leader-empty.md 10-31 段。
- 發現：11:49:54 起遊戲彈窗「第9梯隊沒有分配隊長」擋住，之後 GFTitle／ExitGame 迴圈至 13:36 仍未離開。
- 未完成：Team9 編成頁當時內容無截圖。無 commit 備份。

## 2026-10-31：Reset 補拍 Team7／Team9 編成頁
- 改 GirlsFrontlineChangeTeam.lua GFChangeReset() 加 2 行 Snapshot（275、284）；使用者要求。未重載、未實跑。無 commit 備份。


## 續47：2026-11-02 run 11（/game-log-review GF，窗 10-26 16:38 → 11-02 21:56）
- 範圍：10-27～10-30 讀 NAS Detail，11-01／11-02 讀本機 Detail，10-31 沿用 10-31 已記事實。
- 產出：白色任務長停滯逐日統計與 11-02 13:33 卡點追加到 todo-mission-white-long-run-and-teamclickfail-0919；Change3Fail 逐日次數與 Reset 補拍首次實跑（11-02 01:22／01:25 截圖正常）追加到 todo-change3fail-chain-precedes-leader-empty；STATE 新增一列。
- 未完成：長停滯期間無畫面證據；Script Load 10-27 20:20、11-01 23:10、11-02 04:43／09:47 原因未查；10-28～10-30 Change3Fail 截圖未逐張開。無 commit 備份。

## 續48（2026-11-06 run 12，game-log-review GF：使用者回報第七隊第五位空）
- 範圍：11-02 21:56 → 11-06；11-03、11-04 讀 NAS Detail，11-05 讀本機 Detail。
- 結果：Team7 第 5 位空的證據在 11-05 10:06（Reset 的 HK416in 後），09:19 同步驟為滿，Reset 非冪等為未驗證假設；兩個停止點（11-03 15:25、11-05 11:40）都在 GetShareDFBPostCloseCheck 之後，之後 ExitGame 迴圈；停止前截圖與正常回合相同，原因不能判定。
- 未完成：兩段靜默窗無截圖；11-05 20:02 → 23:49 Nox 重啟原因；待裁示：Reset 前補 Team7 截圖、ExitGame 迴圈補截圖。無 commit 備份。


## 續49（2026-11-06 /game-fix：加截圖）
- 依 run 12 裁示，在 Reset 的 Team7 步驟前、GFTitle 的 ExitGame 後與第 10 圈各加一張 Snapshot；改前原檔備份在 evidence\known-good-2026-11-06。
- 未實跑驗證（不操作 Nox／排程器），等下次正式排程確認 Detail 有圖。無 commit 備份。

## 續50（2026-11-08 run 13，game-log-review GF）
- 範圍：11-06 → 11-08 00:21（11-06 讀 NAS Detail，11-07／11-08 讀本機 Detail）。
- 結果：第一個停止點 11-06 17:55:58，之後 5 小時 17 分無 log 至 23:13 Script Load；11-07 ExitGame ×19；03 時 LongClickFail ×38；18:12 起 RemainCheck 迴圈（Round 39）。新加的 GFTitleAfterExit／GFTitleLoop10 截圖已產生，Loop10_0101 顯示標題頁「遊戲開始」可見。
- 未完成：靜默窗無任何證據；Loop10 其餘截圖未逐張看；ResetTeam7Before 待實跑。無 commit 備份。
## 續51（2026-11-12 run 14，game-log-review GF）
- 範圍：11-08 → 11-12 10:20（11-08～11-10 讀 NAS Detail，11-11／11-12 讀本機 Detail）。
- 結果：新增三段靜默窗的 item（11-06、11-09、11-10→11-11，最長約 18 小時，結束皆為 Script Load）；11-10 夜間 29 分間隔確認為 TimeLimit Wait 30 min，更正 run 13 的措辭；11-08 裁示的 heartbeat 與 LongClickFail 帶時間尚未實作。
- 未完成：靜默原因；11-11 08:31:38 PokeCard 啟動與 GF 重載的關係；11-06 夜間間隔逐行確認。無 commit 備份。
## 續52（2026-11-14，查「第三隊第五個人不見」）
- 結果：無 Team3 畫面證據；Reset 不碰 Team3；Team7 第 5 位 11-13 每次 Reset 前都空（09:28 補成功，16:51 Done 停在 EM-2 詳情頁）。已追加到 todo-change3fail-chain-precedes-leader-empty。
- 未完成：確認使用者指 Team3 或 Team7；是否加 GFChange3 開始與選隊失敗截圖。無 commit 備份。- 補（11-14）：使用者答某次動作切錯隊，並回報第四隊第 5 位也不見；已記入 item，加截圖待 /game-fix。無 commit 備份。

## 續53（2026-11-14 /game-fix：加觀測截圖）
- GFChange3 開始與 GFChangeChooseTeam 選隊失敗各加一張 Snapshot；備份 evidence\known-good-2026-11-14。未實跑驗證，等正式排程。無 commit 備份。

## 續54（2026-11-18 run 15，game-log-review GF）
- 範圍：僅本機 11-17／11-18（11-13～11-16 NAS 未讀）。GFChange3Start 截圖實跑確認；ChooseTeamFail／Change3Fail 0 筆；Team3／Team4 編成仍無畫面；11-17 16:59 起 Result 90＋PosiRunError 輪次待回原始碼確認。無 commit 備份。
- 補（11-18）：使用者答 Team3／Team4 已手動補回、現況五人齊全；觀測截圖維持，不改程式碼。
- 補（11-18）：PosiRunError 對應 GFMissionPosiRun(52) 找不到 Mission52e2Step3.png 後返回跳過；使用者說明回合 00＝準備模式。已寫入 mission-white item，待裁示是否走 /game-fix。無 commit 備份。

## 續55（2026-11-18，補記使用者說明）
- 記入：回合 00＝部署前準備模式；GFMissionTeamIn 第二參數 1＝部署完進關卡開始作戰；PosiRunError 發生在部署之前（行 459）。逾時跳過出口（行 392/414/466/459）只記錄。待辦：走 /game-fix 查 Mission52e2Step3.png 為何沒中。無 commit 備份。


## 續56（2026-11-18，第16輪 log review）
- 範圍：本機 11-18 09:36–10:22。第一個停止點 09:46:22 FriendHelp 結束後靜默 ~7 分，Ankulua 記錄顯示 09:48:53 Nox.exe 不存在→重啟→09:53 截圖「桌面沒有回應」→09:53:37 Script Load；排程器 09:58 orphan lock 警告。已追加至 todo-log-silence-gap-hours-1106-1111.md（事實／不能說／待裁示：無新增）。10:18 CombatMoni 截圖事實另記。無 commit 備份。


## 續57（2026-11-18，第17輪 log review，使用者回報梯隊未部署就進戰鬥被擋）
- 範圍：本機 11-18 10:22–17:56。新 item todo-team-not-deployed-start-blocked-1118.md：兩段（14:56 Mission 66、17:06 白色任務）MissionTeamEdit 未出現→GFMissionTeamIn 第一段逾時後仍進第二段按開始作戰→彈窗『我方總部必須部署小隊』。成因未判定。待裁示：走 /game-fix 加診斷或改成復原重試。無 commit 備份。


## 續58（2026-11-19，第17輪續，使用者回報同樣狀況再出現）
- 發現 0AutoLog 主 log 是精簡版，完整在 Detail；20:37 起第三段，22:25:52 後 GFMissionRemainCheck 迴圈 805 圈未離開；原始碼 289–292 elseif 串使時間上限不可達（事實，不等於成因）。已追加到 todo-team-not-deployed-start-blocked-1118.md，待裁示改時間上限。無 commit 備份。


## 續59（2026-11-20，第18輪 log review）
- 範圍：11-19 01:52 → 11-20 09:06。11-18 的 RemainCheck 迴圈最後一筆 01:56:01；02:45 Script Load 後正常到 11-19 07:40:19，之後畫面全白、GFTitle/ExitGame 空轉約 25 小時（截圖兩張全白）。已追加到 todo-nox-white-screen-exitgamefail-since-1003-1855.md；待裁示：是否做全白偵測。未動 Nox／程式碼。無 commit 備份

## 續60（2026-11-20，第19輪 log review）
- 範圍：11-20 09:06–22:01。Nox 重啟後整日正常，3 個 Round finish，11-18 的 TeamClickFail 系列本日 0；單筆 17:45 Mission 52 Fight error（38 秒）、21:55 起 EnterWhite 找不到入口循環（進行中）。已追加到 done-mission-white-long-run-and-teamclickfail-0919.md。待裁示無新增。未動 Nox／程式碼。無 commit 備份


## 續61（2026-11-22，第20輪 log review）
- 範圍：11-20 22:01–11-22 18:23（本機主 log 僅 11-21 00:01 起）。11-21 07:31 GetReward Start 後 07:32 進 ExitGame，之後畫面全白、GFTitle/ExitGame 空轉約 34 小時（11-22 10:36 Script Load 後 ResourceCount Start 即再無推進）。截圖 1820 全白。已追加到 todo-nox-white-screen-exitgamefail-since-1003-1855.md；待裁示：使用者選「先不動」（defer）。未動 Nox／程式碼。無 commit 備份。


## 續62（2026-11-24，第21輪 log review）
- 範圍：11-22 18:23–11-24 11:32（review 只查記錄、未改 Nox／程式碼）。白屏段 11-22 18:29 Script Load 結束；11-23 18:59、22:48、11-24 08:32 三段再起，22:48 那段 8.5 小時後 07:14 自行恢復（BackToTitle 505min，無 Script Load）。11-23 13:04→18:22 Detail 無 log 5h18m，與排程器 semaphore 等待／orphan lock 警告並列但無成因。已追加 todo-nox-white-screen-exitgamefail-since-1003-1855.md；待裁示無新增（11-22「先不動」仍有效）。無 commit 備份。


## 續63（2026-11-25，第22輪 log review）
- 範圍：11-24 11:32–11-25 00:18（review 只查記錄、未改程式碼）。11-24 白屏空轉 6 段合計約 18 小時，全日僅 1 個 Round finish（258min 17sec）。依 2026-11-24 規則 7，GF 沒有效率 item，新建 items/todo-longterm-speedup-total-runtime.md 並記錄 11-23／11-24 的 Round 時間與空轉時間；白屏證據追加到 todo-nox-white-screen-exitgamefail-since-1003-1855.md。待裁示無新增（11-22「先不動」仍有效）。無 commit 備份。

## 續64（2026-11-26，第23輪 log review）
- 範圍：11-25 00:19–11-26 21:11（review 只查記錄、未改程式碼）。空轉 9 段，5 個 Round finish，皆以 BackToTitle（612／360／172min）脫離、無 Script Load、無 Exception。已寫入 white-screen item 與 speedup item；無新待裁示（11-22「先不動」沿用）。

## 續65（2026-11-28，第24輪 log review）
- 範圍：11-26 21:11–11-28 22:18（review 只查記錄、未改程式碼）。6 個 Round finish、11-27 4 次 Script Load（未查觸發來源）、11-28 15:11 起空轉未脫離。已寫入兩個 item；無新待裁示。

## 續66（2026-11-29，第25輪 log review）
- 範圍：11-28 22:18–11-29 21:49（review 只查記錄、未改程式碼）。11-28 空轉 22:25 Script Load 結束，其後 12 個 Round finish、無長空轉。已寫入兩個 item；無新待裁示。

## 續67（2026-11-29）
- 使用者取消 11-22「先不動」裁示（原話「先不動的裁示取消」）；white-screen item 回到 11-20「加偵測並自動重啟」待辦，等 /game-fix 處理。

## 續68（2026-11-30，第26輪 log review）
- 範圍：11-29 21:49–11-30 10:52（review 只查記錄、未改程式碼）。5 個 Round finish；11-30 05:05 起空轉未脫離。已寫入兩個 item；偵測重啟待使用者說開始。

## 續69（2026-12-01，第27輪 log review）
- 範圍：11-30 10:52–12-01 23:20（只查記錄、未改程式碼）。空轉約 32h 後 Script Load 脫離，之後正常。新規則 8：掃描本專案 items，把 `todo-scheduler-ankulua-retrigger-every-5min-1024.md` 搬到 `game-scheduler/items/`（待裁示是查 scheduler 的完成判定），相關連結已更新；其餘 items 因內容屬本專案／跨專案觀察用而保留。

## 續70（2026-12-02，第28輪 log review）
- 範圍：12-01 23:20–12-02 23:42（只查記錄、未改程式碼）。無長空轉、無 Round finish；新 item todo-nox-process-gone-script-not-reloaded-1202。items 歸屬：本輪無新增需搬移。

## 續71（2026-12-03，第29輪 log review）
- 範圍：12-02 23:42–12-03 22:27（只查記錄、未改程式碼）。無長空轉、Round finish 11 個；新 item todo-combatpagefail-factorypagecheck-repeat-1203；靜默 08:35→10:25 補進 todo-log-silence-gap-hours-1106-1111。items 歸屬：本輪無需搬移。

## 續72（2026-12-04，第30輪 log review）
- 範圍：12-03 22:27–12-04 08:23（只查記錄、未改程式碼、未跑腳本）。白屏空轉約 8h；07:23 重載腳本後仍白，07:29–07:30 重啟 Nox 後恢復。Round finish 1 個。寫入 white-screen 與 speedup 兩個 item。items 歸屬：本輪無需搬移。

## 續73（2026-12-04～05，/game-fix 測試管道）
- 實測 adb 停啟腳本、點擊、裁圖樣板、`TestRun.lua` 單跑＋逾時接回主流程：通過。現役保留 `Auto1.lua` 掛鉤與 `TestGuard.lua`（有改使用者程式碼，使用者裁示「用甲」「現在做」）。無 commit 備份；快照 `D:\GameKnownGood\GF\2026-12-04_1921`。
- 手動取鎖擋不住排程。細節見 items/todo-adb-test-channel-for-game-fix.md；整合進 game-fix 的待辦在 game-fix 專案 items。
- 未做：Ankulua SOP 與指令對照、Lua `run_flow`、`正常結束`／`測試函式出錯` 實跑。

## 續74（2026-12-05，補齊缺漏，只讀）
- 12-04 失敗類警示對 Lua 與截圖，開 6 個 item（`items/todo-*-1204.md`）；更正 log-health-baseline：3 個 `Snapshot Alert` 是例行診斷截圖。
- STATE.md 14 行佔位索引換成現況（依各 item 既有內容；長檔只讀頭尾與裁示段，未重新驗證 live）。未改 Lua、無 commit 備份。

## 續75（2026-12-05 第 31 輪 log review）
- 範圍 12-04 08:23–12-05 08:43，唯讀（log、adb screencap、讀碼）；未改 Lua、未跑腳本；無 commit 備份。
- 主要發現：05:28 起宿舍迴圈被後勤支援彈窗卡住（進行中）。新 item todo-livingroomgo-logistics-popup-stall-1205；baseline、speedup、STATE 已更新。items 歸屬：無需搬移。

## 續76（2026-12-05，第32輪 log review，唯讀）
- PC 09:37 關機→10:54 恢復；10:55 重啟 Nox，腳本 14:08 才載入；14:12 起白屏（14:33 仍在）。
- 新線索：D: 壞區塊事件與兩次「重啟後腳本沒載入」時間相符；已建 game-scheduler item。
- 未改程式碼、未動 Nox。無 commit 備份。

## 續77（2026-12-05 21:23，第33輪 log review，唯讀）
- 仍在 ExitGameFail 循環。更正：Nox 視窗顯示正常桌面，全白的是腳本／adb 截圖。
- 未改程式碼、未動 Nox。無 commit 備份。

## 2026-12-05 21:31～21:41 /game-fix --all gf：先復原正式流程
- 14:12 起的截圖失效空轉：持鎖後確認只重啟 AnkuLua 無效，重啟 Nox 恢復；21:38:13 Script Start，21:41 放鎖。細節見 items/todo-nox-white-screen。
- 12-04 單跑殘留 `TestRun_taken.lua`、`image/ZZTestCrop.png` 已封存到 `\192.168.14.14\OldData\00 Old Game Log\ankulua-gf-test-leftovers-20261205\`（cmp 一致後刪本機）。
- 無 commit 備份。

## 2026-12-05 21:50～22:10 /game-fix --all gf 階段 C 第 1 條：外層 Ankulua.py 復原
- 4 題裁示寫入 USER-PROMPT.md、agent/AGENT.md。GF 快照 `D:\GameKnownGood\GF\2026-12-05_2157`（-Force，理由記在快照內）。
- 加兩個復原並接進主流程，實跑結果見 runtime/OPERATION-DETAILS.md。持鎖約 21:59～22:06。無 commit 備份。

## 續78（2026-12-06 09:2x～，第34輪 log review，唯讀）
- 查 12-05 23:05→12-06 09:22。正式流程進行中；宿舍首次在正式排程用新函式跑完。
- 新 item：livingroom-visit-panel-already-open、dataroom-notmade-while-producing；其餘併入既有 item。
- 未改程式碼、未跑腳本、未動 Nox。無 commit 備份。

## 續79（2026-12-06，game-fix --all gf，宿舍部分）
- GirlsFrontlineLivingRoom.lua 新增 `GFLivingRoomRecoverNew`／`GFLivingRoomVisitFriendNew`／`GFLivingRoomOpenVisitPanelNew`，已接進 `GFLivingRoomGo` 友人電池迴圈與點讚迴圈；舊內嵌碼已被取代（舊 `GFLivingRoomEnter` 仍保留）。
- 單跑驗證 3 情境＋接線最終版 2 輪（友人迴圈 13 次、點讚迴圈 3 次）通過；TestRun 檔已刪，測試截圖 6 張封存 `\\192.168.14.14\OldData\GF-test-snapshots-2026-12-06`；ExitGame 後放鎖。無 commit 備份。

## 續81（2026-12-06，game-fix --all gf，GetShareD）
- 新增 GFGetShareDNew 並接進 GFGetReward；單跑通過；TestRun 檔已刪、ExitGame 後放鎖。接線後最終版待排程觀察。無 commit 備份。

- 續82（2026-12-06）：使用者裁示後，GirlsFrontline.lua:240 Snapshot 檔名拿掉「:」，以取得 CombatPageFail:FactoryPageCheck 的畫面證據；其餘邏輯未動。文件收尾：speedup 結案成效、STATE 觀察期、sop-ankulua.md 「尚未實作」更正。

## 續83（2026-12-08，game-fix --all gf）
- 宿舍／ExitGame／自律 74／裝備清單／GetShareD 計時／宿舍離開鍵／排程面板：新函式單跑通過並接線。各條細節在對應 item。
- 排程面板失敗根因＝遊戲畫面凍結（非點位、非樣板）。14:30 接線、14:31:57 正式載入新版。
- 4 GB Nox 試行失敗（lowmemorykiller），改回 8064。
- 無 git。測試殘檔 `TestRun_taken.lua` 已刪、鎖已放。

## 2026-12-08 game-fix --all gf 收尾（14:50～15:0x）
- 各 open item 寫回當天狀態；結案：log-health-baseline（近 7 天基準）、game-fix 規則觀察檢查。STATE 索引更新，AGENT.md 補指向 OPERATION-DETAILS。
- 正式排程 14:31:57 重載後已走到：重開流程（14:39～14:40）。尚未走到：排程頁、宿舍新掛勾、GetShareD Need Wait、Auto 74 進場。

## 2026-12-08 — 工廠高星人形回收失敗

- 使用者回報；成因＝`GFCancelSet(2)` 比二次確認視窗早執行。使用者裁示「現在修，一律按確定」。
- 新增 `GFRetireDismantleNew`／`GFGunSellNew`，接進 `GirlsFrontlineFactory.lua` 兩處與 `GirlsFrontlineMission.lua:759`。
- 單跑 23:04:58 成功，軍營 511/510 → 499/510。快照 `D:\GameKnownGood\GF\2026-12-08_2243`（-Force：快照工具找不到 90 分鐘內的 `ExitGame end`）。
- 細節：`items/todo-gunsell-highstar-retire-fail-1208.md`。
- 接線後最後版本單跑：第 1 次遊戲反應停住撞測試上限，第 2 次通過（23:34:11 `Retire high star confirm`）。23:37:42 正式排程重載、鎖已放。

## 2026-12-09 — 進關卡共通函式

- 另建 `GFCombatEnterNew`／`GFSpeMissionWhiteSelectNew`，接上 8 個呼叫點（`GirlsFrontline.lua`、`GirlsFrontlineMission.lua`、`GirlsFrontlineMoni.lua`）。改前快照 `D:\GameKnownGood\GF\2026-12-09_0023`。
- 單跑兩輪（01:30～01:51、01:54～02:09），02:09:58 正式排程重載、鎖已放。
- 細節：`items/todo-combatenter-fail-1204.md`。
