# 11 隊隊長又不見了：10-09 10:52 起 GFTitle 空轉 4 小時以上

**狀態**：進行中（使用者 15:12 前後手動把代理人換回 11 隊，恢復與否見下方驗證）
**發現日期**：2026-10-09（使用者回報「11隊隊長又不見了」）
**型態**：與 [done-round-2051min-stuck-0930-1001.md](done-round-2051min-stuck-0930-1001.md)、[done-team2-leader-dialog-stuck-since-1315.md](done-team2-leader-dialog-stuck-since-1315.md) 同型（缺隊長彈窗 + `GFTitle` 無出口，見 [todo-gftitle-no-escape-for-unknown-dialog.md](todo-gftitle-no-escape-for-unknown-dialog.md)）。

## 事實（log／截圖，已驗證）

- 主 log `GirlsFrontline_Oct_09.txt`：`10:52:43 Mission Enter: Mission: 81 ,diff: 3` 是最後一行非 ExitGame 的紀錄；其後（至 15:11）只剩 `GFTitleGFExitGame`→`ExitGame Start`→`ExitGame end` 循環（約每 6~7 分鐘一輪，今日共 50 次 ExitGame Start），**約 4 小時 20 分**。Detail log 同時間為 `GFTitle Round 1~25` 重複。
- 15:11 `GFTitleGFExitGame.png`（25 輪重置時存的畫面）：彈窗「**第11梯隊沒有分配隊長，請先配置。**」＋「前往編成」「自動編成」兩鍵（`evidence/2026-10-09-team11-leader/1511_GFTitleGFExitGame.png`）。每輪 ExitGame 後重開遊戲仍回到同一彈窗。
- 起點：10:52 `GFMissionTeamInStartfail_1052`（Mission 81n）。之前 10:31~10:50 連續 `GFMissionLongClickFail`×多次、`TeamClickFail`（TeamIn: Team9／Team10），10:29 `ChangeQuickBackError`。`1052_GFMissionTeamInStartfail.png` 畫面是**劊子手-血魘獵狂**的角色詳情頁（NO.175）——不是編隊頁。
- 換隊前置：10:07~10:10 `Change Team`→`ChangeInSpe not find: GunChangeTeam10Leader.png`→`GFChange3Fail_1010`→`Change Team Reset`；09:53 同型（`GFChange3Fail_0953`）；08:42 `ChangeInSpe not find: ChangeGunG11in.png`、08:39 `Change Team Reset`。→ 與 [todo-change3fail-chain-precedes-leader-empty.md](todo-change3fail-chain-precedes-leader-empty.md) 一致：換隊失敗鏈出現在缺隊長之前（時序事實，因果未證）。
- 使用者：15:12 前後手動把代理人換上 11 隊。

## 未知／未查

- 11 隊隊長何時被移走（08:42~10:52 之間哪一步）：未查。劊子手頁面是誤點或換隊流程中跳入，未確認。
- 0839／0953／1010 三張 `GFChange3Fail` 截圖尚未逐張檢視。
- H4（頁籤點擊選到鄰格）三個 UI 問題仍待使用者回答。

## 驗證（手動補隊長後）

見下方追加。

### 15:13 觀察（使用者手動補隊長後）
- 15:13 `PrintWindow`：Nox 在遊戲主選單（有「戰鬥」「編成」，無彈窗；`1513_nox_window.png`）。`NoxVMHandle` CPU 約 75%。
- 主 log 最後仍是 `15:11:01 ExitGame Start`（先前每輪 `ExitGame end` 約 35 秒內出現，這次 2 分半仍無）；Detail 最後為 `GFTitle Round 25`。**尚未看到 `BackToTitle`**，是否脫困待下一次 log 更新確認。

## 補充（15:14）：使用者回報 9 隊第 5 人（Zas M21）也不見，已手動補回；懷疑是 8-1 夜戰換人點錯隊
使用者原話：「第九隊的第五個人不見了，我懷疑是在打 8-1 夜戰的時候換人點錯隊伍把 11 隊隊長弄丟」「第九隊第五人 Zas M21 我也手動補回去了」。以下**只列證據，使用者的假設尚未證實**。

### 當天 8-1 夜戰（Mission 81n）的換隊時間線（主 log）
- 每打一次 81n 都跑 `Change Team`→`ChangeInSpe: GunChangeTeam10Leader.png`→`TeamIn Team9`→`TeamIn Team10`：08:24、09:17、09:30、09:42 皆順利。
- `GFChange3Fail`（換隊後 `ChooseGunIn.png` 仍在）→ `Change Team Reset`：08:39（接 08:42 `ChangeGunG11in.png` not find）、09:53（接 HK416in／G11in 皆 found）、10:10。Reset 流程（`GirlsFrontlineChangeTeam.lua:267-288`）依序動 **1 隊 5 號位（HK416）→2 隊 1 號位（G11）→9 隊 5 號位（ZasM21）→10 隊 1 號位（ZasM21）**；**程式裡沒有碰 11 隊**。
- **10:10:17 `GFChange3Fail` 截圖**（`evidence/…/1010_GFChange3Fail.png`）：畫面為**梯隊 9**，只有 Rhino／春田／SCAR-H／SCAR-L 四人，**第 5 格空（「選擇角色」）**＝使用者說的 9 隊第 5 人（Zas M21）在 Reset 之前就已不在 9 隊。
- 10:10 Reset 之後：10:11 HK416in、10:13 G11in 成功；**10:13~10:27 反覆 4 輪**「`RetireSearchName`→`RetireOnlyShow`→`RetireOnlyShowReset`→`RetireAssRIFLE`→`RetireSearchNameCheck`→`Retire5Star`→`RetireOnlyShowCheck`」Wait 截圖（約每 2 分 15 秒一輪，共約 14 分鐘）；10:27:44 `Wait_ChangeTeamCheck` 截圖是**劊子手-血魘獵狂角色詳情頁**（`1027_Wait_ChangeTeamCheck.png`）→ 10:29:54 `ChangeQuickBackError`（找不到 `MissionStep.png`）→ 10:31 起 `GFMissionLongClickFail` 連續、`TeamClickFail`（Team9／Team10）、10:52 `GFMissionTeamInStartfail`（畫面同樣是劊子手詳情頁）→ `GFTitle` 空轉。
- 09:53 `GFChange3Fail_0953`、08:39 `GFChange3Fail_0839` 截圖尚未逐張看。

### 判讀（僅事實，不編因果）
- 時序上：9 隊第 5 格空（10:10 已見）→ Reset 流程在 10:13~10:27 卡在選人／確認，停在劊子手詳情頁 → 10:31 起編隊點擊全失敗 → 10:52 彈窗「第 11 梯隊沒有分配隊長」。
- **11 隊隊長是何時、被哪一步移走：沒有直接證據**（Reset 程式不碰 11 隊；11 隊在 09:42 前後是否完整無截圖）。使用者的「換人點錯隊伍」假設與 [done-team-tab-click-selects-neighbor.md](done-team-tab-click-selects-neighbor.md)（H4：點頁籤選到鄰格；`GFChangeChooseTeam` 對 Team>9 多滑一次）同方向，**但那份也是假設**。
- 代理人調走 vs Zas M21 調走：兩者都是「角色被叫去別處後原隊位置變空」的樣態，是否同一原因未知。
- 待補證據：11 隊正常時（例如 08:20 前）的編隊截圖；`GFChangeInZasM21` 與 `GFChangeInSpeGun` 的選人邏輯（看是否可能把已在別隊的角色「移走」）。

## 補充（15:30）：兩個選人函式的讀碼結果（`GirlsFrontlineChangeTeam.lua`，只讀，未改）
使用者說脫困結果由他手動處理，我不再盯 log。

**`GFChangeInSpeGun(Type,Gun)`（96-114）**
- 流程：進 `RetireOnlyShow` 清單 → `GFGFChangeInTypeCheck(Type)` 設篩選 → 最多滑 3 次找樣板 `Gun` → `GetmatchScore(Gun)<0.86` 就只寫 `ChangeInSpe not find` 並截圖，**不點、回傳 nil**；否則 `WaitClickRandom(Gun,0)` 點該樣板。
- 呼叫端 `GFChange3`（240-265）**不檢查回傳值**，接著照常點 `ChangeTeamCheck.png` 確認 → 找不到角色時，「沒選到人」會被直接確認提交。
- 沒有任何一步檢查「被點的角色目前屬於哪一隊」或「選完後目標隊伍是不是預期的人」。

**`GFChangeInZasM21(Posi)`（116-137）**
- 用篩選 `ChangeGunZasM21.png`（搜尋 "M21"＋5 星）後，`findAllNoFindException("ChangeGunZasM21in.png")`，依 X 由小到大排序，點 `pts[Posi]`（9 隊用 1、10 隊用 2）。
- **沒有 nil 防護**：若只找到 1 張卡，`pts[2]` 為 nil。若清單排序／篩選與預期不同，`pts[1]`/`pts[2]` 可能不是預期那張。
- 篩選迴圈（`GFGFChangeInTypeCheck`，13-61）最多 5 輪、直到 `RetireFilterCheck.png` 出現才停；10:13~10:27 的 4 輪 Wait 截圖（每輪都有 `SearchName`／`Retire5Star`／`OnlyShowCheck`）符合這個「篩選一直沒確認成功」的樣態（推論，未逐張核對 RetireFilterCheck）。篩選沒套上時清單是全部角色，點到卡片本體會開角色詳情頁，與 10:27 截圖（劊子手詳情）一致。

**其他**
- `TeamLeaderItem`（`GirlsFrontlineInitial.lua:360`）只有 **1~10 隊**，沒有 11 隊；Reset（267-288）也只動 1、2、9、10 隊。→ 腳本沒有「換 11 隊隊長」的路徑。
- 「點到已在別隊的角色，遊戲是否會把該角色從原隊移走、讓原隊該格變空」是**遊戲行為，我未驗證**；若是，則選錯卡（`pts[Posi]` 抓到另一張 Zas M21，或樣板誤配到別隻）就足以解釋 9 隊第 5 格被清空。11 隊代理人如何被移走：**程式碼讀完仍無路徑**，只剩「頁籤點擊選到鄰隊（H4）／選人時誤選代理人」兩種未證實的可能。

**待使用者確認的遊戲事實**：在編隊選人時，選一個已在別隊的角色，原隊該格會變空嗎？（可解釋 9 隊第 5 格；若會，也可解釋「選到代理人」會把 11 隊隊長清掉。）

## 補充（2026-10-09 使用者裁示與修正）
- 使用者確認：選人時選「已在別隊」的角色，原隊那格會變空。→ 可解釋 9 隊第 5 格 Zas M21 被清空的機制（`GFChangeInZasM21` 以 `pts[Posi]` 取第 N 個、無 nil 防呆、`GFChangeInSpeGun` 回傳值未檢查），但實際是哪一步造成仍未證實。
- 使用者修正：代理人與 Zas M21 性質不同，不會出現在同一個選人清單／同一頁，且 11 隊與 9 隊頁面樣式不同。→ 「Zas/G11/HK416 選人流程誤選到代理人」這個候選**排除**（先前假設作廢）。
- 剩餘候選：H4（隊伍分頁／隊伍點擊落在 11 隊那種不同樣式的頁面，於該頁做了操作）或未知路徑；目前無直接證據。
- 1016_Wait_RetireOnlyShow.png 已看：為「劊子手-血魘獵狂」角色詳情頁（與 1027、1052 同一頁），不是篩選清單；表示該時段流程已脫離選人清單，進到角色詳情頁，原因未明。
- 待補：11 隊正常時的編隊截圖；08:39／09:53 的 GFChange3Fail 截圖尚未看；三個 H4 UI 問題未答。

## 補充（2026-10-09 17:20 使用者提供畫面）
- 9 隊正常：Zas M21 在第 5 格。11 隊正常：代理人為隊長，樣式與 9 隊不同（左側大立繪＋SF 隊員，非 5 張直式卡）。存證見 runtime/evidence/2026-10-09-team11-leader/MANIFEST.md。
- 選人頁（融合勢力分頁，11 隊那種）：**第一格是「移出梯隊 REMOVE」**，第二列第一格是劊子手-血魘獵狂（與 1016/1027/1052 詳情頁同一角色）。→ 回答 H4 問題 3：是，左下方卡片是劊子手；問題 1：該選人頁就是融合勢力分頁。
- 事實：點到第一格會移除、點到第二列第一格會進劊子手詳情頁。這與「腳本進到 11 隊那種選人頁、用固定座標點擊」相容，但尚無證據證明是哪一步點的；仍為未證實的候選，不是結論。
- 待驗證（只讀）：`GFChangeTeamPOS` 固定座標（含 612+ 列）在 11 隊頁面落在哪；08:39/09:53 3Fail 截圖。

## 補充（2026-10-09 座標計算＋0839/0953 3Fail 截圖）
- 0839、0953 兩張 3Fail 截圖都是 **10 隊頁**（Zas M21 在第 1 格、其餘空）；10 隊本來只放 Zas，所以兩張都**沒有**顯示 11 隊或 9 隊受損，只有 1010 那張顯示 9 隊第 5 格已空。
- `GFChangeTeamPOS(num)` 第二段點擊（RetireOnlyShow 頁，1280x720 遊戲座標）：x=42/241/441/636/831（+0~100 隨機）、y=612~702。對照 17:21 融合勢力選人頁（遊戲座標：卡片欄 x≈32/207/382/557/732/907，寬約 155；第 2 列 y≈415~692）：
  - num=1 → 第 2 列第 1 欄 = **劊子手-血魘獵狂**（與 1016/1027/1052 詳情頁角色一致）。
  - num=5 → x 831~931 跨第 5、6 欄（第 6 欄 = 緹「隊長 12」）。
  - 第 1 格「移出梯隊」在第 1 列（y≈115~390），**不在** y 612~702 範圍，這組座標點不到它。
- 因此：「選人頁停在融合勢力分頁時，ChangeTeamPOS(1) 會點進劊子手詳情頁」座標上成立，可解釋詳情頁截圖；但**不能解釋代理人被移除**（REMOVE 不在座標範圍）。
- 限制：以上是座標與使用者提供的 17:21 畫面對照，非腳本當時畫面；選人頁當時停在哪個分頁、是否捲動過，無截圖證據。

## 補充（2026-10-09 10:05–10:29 Detail log 逐步對照）
時間軸（Detail log）：
- 10:07:20 `Team9` → 10:08:11 `ChangeTeamPOS Click: 5` → 篩選流程 → 10:09:48 `GunChangeTeam10Leader.png` Score 0（not find，未點任何人）→ 10:09:58 仍點 `ChangeTeamCheck` → 10:10:09 `Team9` → 10:10:17 `GFChange3Fail`（截圖 9 隊第 5 格空）→ 10:10:18 Reset。
- Reset：10:10:41 `Team1`/pos5 → HK416 OK；10:12:01 `Team2`/pos1 → G11 OK；10:13:41 `Team9`/pos5（Zas #1，ZasM21 路徑不寫 `ChangeInSpe` 行）；10:15:42 `Team10` → 10:15:47 `ChangeTeamPOS Click: 1`。
- **之後 10:16:01 起不再出現正常篩選流程**，只剩 `Wait_Retire*` 逾時快照（10:16:01–10:27:08，約 4 輪），10:16:17 的快照＝劊子手詳情頁；10:27:44 `Wait_ChangeTeamCheck`；10:29:54 `ChangeQuickBackError`；10:31 起 `GFMissionLongClickFail`。
- 全程**沒有任何 `Team11` 的點擊**；`Team10` 點擊只在 10:15:42 這一次。

對照（同日 `Team10` → `ChangeTeamPOS Click: 1` 且成功的兩次）：08:49:03 與 09:59:17，後面都接完整篩選流程（RetireSearchName…RetireOnlyShowCheck，約 60 秒）→ `ChangeTeamCheck`。10:15:47 這次**沒有**接上這段，是唯一例外。

推得（非直接畫面證據）：
1. 劊子手為融合勢力單位，只會出現在選人頁的「融合勢力」分頁；17:20 使用者畫面的 11 隊頁，點左側隊長大立繪才會開該分頁。`ChangeTeamPOS(1)` 第一段點 (187~227, 260~300) 在 11 隊頁正好落在代理人大立繪（遊戲座標約 x161~446、y127~687）；在 10 隊頁則落在 Zas M21 卡（人形分頁）。
2. 所以 10:15:42 的 `Team10` 點擊很可能實際選中的是 **11 隊**（與 [done-team-tab-click-selects-neighbor.md](done-team-tab-click-selects-neighbor.md) 10-02、10-03 的「點 N 選到 N+1」同簽名：`ChangeTeamPOS Click: 1` 後停在同一張劊子手詳情頁）。
3. 這能解釋詳情頁與之後的篩選流程失敗，也使「腳本在 11 隊頁開了代理人格子」成立；但 **10:15:42–10:16:01 之間沒有截圖**，沒有直接看到被選中的頁籤。
4. **仍未解**：代理人究竟何時、被哪個動作移出（開格子本身不會移除；10:16 之後腳本只在詳情頁與逾時間打轉）。無 11 隊在 10:15 前後的截圖；使用者 15:12 才手動補回。
5. 9 隊第 5 格：10:10 Fail 前已空（Reset 前），機制仍依「選別隊角色→原格空」＋ `GunChangeTeam10Leader` not find 後仍點確認，但**哪一次清空未能定位**。

## 補充（2026-10-10 重現：10:44 同簽名，這次有截圖；腳本自行恢復）

純事實：
- 10-10 10:38:51 `ChangeGunG11in.png` Score 0 → GFTitle 繞行（Rounds 1–9，10:41:55 回標題）→ Team9 pos5 OK → 10:44:10 `Team10` → 10:44:16 `ChangeTeamPOS Click: 1` → 之後**沒有正常篩選流程**，進入約 9 分鐘 `Wait_Retire*` 逾時 → 10:56 `ChangeQuickBackError` → `GFMissionLongClickFail` 重複 → 11:05:46 `TeamClickFail` → 11:06:53 `GFMissionTeamInTimeout` → 11:19 `GFMissionTeamInStartfail`（81n 共 46 分 42 秒）。與 10-09 10:15:42 簽名相同。
- **直接畫面證據（10-09 缺的）**：`Wait_RetireSearchName_1044` 是「融合勢力」選人頁（有「移出梯隊 REMOVE」卡，左下隱約「11」）；`Wait_RetireAssRIFLE_1046` 為同頁開著篩選面板。表示 `ChangeTeamPOS Click: 1` 之後畫面確實在融合勢力分頁，與「`Team10` 點擊落在含代理人的 11 隊頁 → 第一段點擊命中代理人立繪」的 H4 一致（但截圖只是結果頁，未拍到「點 Team10 當下選到哪隊」）。
- 1119 截圖＝主畫面，無「沒有分配隊長」彈窗；11:19 之後腳本正常跑到 12:09（Mission 81 後續、GetReward 等），主 log 沒有 `GFTitleGFExitGame`。**這次未進入隊長缺失卡死；11 隊隊長是否被改動未驗證**（沒看隊伍頁）。
- 因 10-09 與 10-10 兩次同簽名都發生在 Reset 之後的 `Team10` 步驟，頻率從單次變 2 次；仍未知代理人究竟在哪一步被移出。
- 腳本未改；使用者未要求處理。

## 補充（2026-10-12 第三次：02:57 起卡「第11梯隊沒有分配隊長」彈窗，截至 10:17 仍未脫困）
純事實：
- 01:18:29 81n 起，連續三輪換隊鏈：每輪 `GunChangeTeam10Leader.png` Score 0 → 3Fail（01:22、01:50、02:26）→ Reset（Team1 pos5 HK416 → Team2 pos1 G11 → Team9 pos5 → Team10 pos1）。
- 3Fail 畫面：01:22 的 10 隊頁有 Zas M21（預期）；**01:50 與 02:26 的 10 隊頁 5 格全空**。Zas 消失發生在 01:22–01:50 之間（該輪 Reset 後 01:28:02 `Team10`→`ChangeTeamPOS Click: 1` 也沒接上篩選流程、約 9 分鐘 Wait 逾時，01:37 Wait_ChangeTeamCheck）。01:50 那輪 Reset 的 Team10 步驟未逐行查。
- **02:32:00 `Team10`→`ChangeTeamPOS Click: 1` 同簽名**；`Wait_ChangeTeamCheck_0232` 與 02:56 `TeamInStartfail` 截圖＝劊子手-血魘獵狂詳情頁（同 10-09）；02:34:32 `ChangeQuickBackError`；之後 LongClickFail／TeamClickFail 重複，02:57 `TeamInStartfail`（81n 36 分 31 秒）→ GFTitle 空轉。
- 主 log 第一筆 `GFTitleGFExitGame` 約 03:00 起，至 10:15 共 63 筆；10:15 截圖＝「第11梯隊沒有分配隊長，請先配置。」彈窗（同 10-09）。
- 10-11 全日 0 次 3Fail；10-11 23:13 單次 `TeamClickFail`（白色任務，Team12）與此鏈無已知關聯。
- 三次重現（10-09 10:15、10-10 10:44、10-12 01:28/02:32）全部發生在 Reset 末段 `Team10`→`ChangeTeamPOS Click: 1`。10-10 那次自行恢復、10-09 與 10-12 進彈窗。**代理人移出的動作仍未直接拍到；10 隊 Zas 為何在 10-12 01:22–01:50 變空亦未查明。**
- 腳本未改；使用者手動脫困由使用者處理（尚未回報）。

## 補充（2026-10-13 例行檢查：脫困經過與 10-12 夜間再發）
純事實：
- 10-12 02:57 彈窗卡住 → 約 10:46 起畫面變白（`ExitGameFail` 每約 10 分鐘，截圖 2,508 B 全白，共 25 筆）；17:11 仍在 `GFTitle`。**10:15→10:46 之間畫面如何由彈窗變白屏，未查。**
- Nox 行程啟動時間為 10-12 17:18:55 → 17:18 前後 Nox 被重啟（誰重啟：未查，推測為使用者）；之後腳本恢復正常，10-13 至 10:05 無 `GFTitleGFExitGame`、`ExitGameFail`。
- 10-12 23:51:39 起 81n：23:57:16 `GFChange3Fail`（截圖＝9 隊第 5 格空，與 10-09 10:10 同型）→ Reset → 00:12:38 81n 完成（20 分 59 秒），**這輪 Reset 末段 `Team10` 步驟沒有掉進等待；未檢查 11 隊隊長是否完好**。
- 10-12 全日 `GFChange3Fail` 4 次（01:22／01:50／02:26／23:57）。10-13 至 10:05 為 0 次。
- 10-12 23:57 9 隊第 5 格空：與 10-09 同型，仍未查明何時被清空（本日 81n 前一輪的 9 隊狀態沒有截圖）。

## 2026-10-13 20:05 ~ 10-14 00:10（第四次彈窗停滯；純事實）
- 20:05:14 GFChange3Fail 截圖：第9隊第5格空（19:54:09 GunChangeTeam10Leader Score 0.98 找到 → 81n 跑完 → 20:04:15 Score 0）。與 10-12 23:57 同型。
- 20:11:07 Reset 最後 Team10 步驟 → 劊子手詳細頁（Wait_ChangeTeamCheck_2011）→ 20:13 ChangeQuickBackError → 20:36 TeamInStartfail → 20:45:27 起 GFTitleGFExitGame ×25（至 10-14 00:09:27），彈窗「第11梯隊沒有分配隊長」。
- 使用者 10-14 ~00:10 手動補回代理人、第1隊第5位、第9隊第5位，00:10:07 ExitGame end 恢復。
- 三個症狀（11隊隊長／第9隊第5位／第1隊第5位）分開記錄，未證實同因。第1隊第5位：15:17:43 有一次 Team1 ChangeTeamPOS Click:5 → 15:18 載入畫面 → 15:24 ChangeQuickBackError → 15:48 StartFail（主畫面，自行恢復），是否相關無證據。
- 證據：runtime/evidence/2026-10-13-team11-team9pos5-team1pos5/

## 2026-10-14 03:09 ~ 09:23（第五次彈窗停滯；純事實）
- 10-14 00:10 恢復後跑到 02:24 正常；02:28:40 3Fail 後 Reset，02:33:56 Team10 ChangeTeamPOS Click:1 → 02:34 劊子手詳情頁（Wait_ChangeTeamCheck_0234）；此次未造成彈窗（03:02 前恢復，02:57 任務重啟）。
- 03:04:17 GunChangeTeam10Leader 再度找不到，03:05:02 3Fail、Reset；03:09 Team10 步驟同樣掉進劊子手詳情頁（0310）→ 03:10~03:33 Wait_RetireOnlyShowReset 逾時 → 03:24 ChangeQuickBackError → LongClickFail/TeamClickFail → 03:46:59 TeamInStartfail → 03:55:37 起 GFTitleGFExitGame（第11梯隊沒有分配隊長）×49，直到 09:23:29 BackToTitle（使用者手動補回代理人後恢復；停滯約 5.5 小時）。
- 本次 Team10 簽名：10-14 02:33、03:09 兩次（累計第6、7次），2 次中 1 次接彈窗。
- 證據：runtime/evidence/2026-10-14-team10-signature-6th-dialog-0355-0923/

## 2026-10-15 10:10 → 10-16 10:33
11 隊彈窗未再出現；Team10 簽名自 10-14 03:09 後未再出現（3 次 Reset 皆正常）。3Fail 3 次（16:17/17:37/18:48）截圖為 Team9 第 5 格空，後接 Reset，屬設計路徑。


## 2026-12-06 `/game-fix --all GF` 盤點結案。證據（全 log 09-30~12-06，本機＋NAS 共 68 天）：此症狀的特徵（單場／單輪長時間無進展、log 停寫）在 11-23 之後未再出現——逐日最長無 log 間隔只剩 12-02（630 分，另有 todo-nox-process-gone-script-not-reloaded-1202 追蹤）與 12-05（272 分，PC 睡眠 09:37→10:54）；`RemainCheck, Use Time` 自 11-20 起最大 13 分（本 item 當時 251 分）；Mission 52 每日 6 場正常。事件已結束；若未來同型再發，另開新 item。通用防護缺口由 todo-gftitle-no-escape-for-unknown-dialog 追蹤。
