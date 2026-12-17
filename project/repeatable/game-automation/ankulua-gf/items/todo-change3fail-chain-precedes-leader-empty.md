# 換隊（Change Team）失敗鏈：3Fail → Reset 與其後的卡死（整理版）

**狀態**：open——設計與程式流程已釐清；**第一次失敗的原因未知**，尚未修
**發現日期**：2026-10-03　**整理日期**：2026-10-17
**規範**：不改使用者的 Lua（除已授權的診斷快照）；Reset 是防呆補救，不是正常路徑，目標是前面的換隊就處理好、不進 Reset。

---

## 1. 現況（一句話）
81n（Team 9/10 的 Zas）與關卡 52（Team 1/2 的 HK416/G11）的「換人」步驟，從 10-08 起開始間歇失敗；失敗後多半連續失敗直到進 `GFChange3Fail`→`Change Team Reset`。第一次為什麼 not find 沒有證據；已確認的只有失敗後的連鎖樣態。

## 2. 設計（使用者說明，為準）
- Team 9 第 5 位的 Zas M21，每一場與 Team 10 第 1 位的 Zas M21 對換。每場 Team 10 先補滿彈藥口糧，下一場換去 Team 9 才有資源戰鬥。Team 1、2 在關卡 52 同理。
- 對換動作：點第 5 個位置 → 第 9 隊該格變空 → 列表把第 10 隊第 1 位補進第 9 隊第 5 位的空格 → 按確認 → **遊戲內建**把原第 9 隊第 5 位移到第 10 隊第 1 位，完成互換。互換由遊戲做，腳本只做「清空 → 選人 → 確認」。
- 所以換人本身就是還原；Team 10 平常一定有 Zas，`not find` ＝換人前 Team 10 沒有可選的 Zas（或選不到）。Team 2、10 預期只有隊長一人（梯隊 2、10 本來就有 4 個空格）。

## 3. 程式事實（`GirlsFrontlineChangeTeam.lua`、`GirlsFrontlineMission.lua`；已讀）
- 81n：`GFMissionAutoGo81n` → `GFChangeQuick(9,10,"ChangeGunZasM21.png")` → `GFChange3`。關卡 52 走 `RetireATT.png` 版。
- `GFChange3`：`GFChangeTeamPOS(5)` → `GFChangeInSpeGun(type, TeamLeaderItem[10])`（找 `GunChangeTeam10Leader.png`＝「編隊中 10」的 Zas）→ 點 `ChangeTeamCheck.png` → 回該隊頁，若 `exists("ChooseGunIn.png")`（仍有空格）→ `Snapshot("GFChange3Fail")` 並無條件 `GFChangeReset()`。
- `GFChangeInSpeGun`：`GetmatchScore<0.86` 只記 `ChangeInSpe not find` 與快照 `GFChangeInSpeGun_<Gun>_fail`，**不重試**，仍會繼續按確認。該快照原本**檔名無時間後綴、每次覆寫**；2026-10-17 起已改為帶時間後綴（見下方「Lua 變更紀錄」）。
- `GFChange3Fail` 偵測的是「有空格」，不是「換隊操作失敗」；選中 Team 2／10 時空格本來就存在，不能單靠它判斷換隊成功與否。
- `GFChangeReset`：隊 1 第 5 格←HK416、隊 2 第 1 格←G11、隊 9 第 5 格←Zas（左，`GFChangeInZasM21(1)`）、隊 10 第 1 格←Zas（右，`GFChangeInZasM21(2)`）；不碰隊 11。兩隻 Zas 以 X 座標排序（`pts[Posi]`）。
- 10-07 ~ 10-14 之間 Lua 沒被改（僅 10-14 的兩個授權診斷快照）；三個樣板圖 mtime 為 2020-01-18／2021-12-10／2026-04-30，期間沒變。**Lua 與樣板都不能解釋 10-08 的退化。**

## 4. 觀察到的症狀（分開記錄，不合併成單一因果）

| # | 症狀 | 事實 | 因果 |
|---|---|---|---|
| A | 81n 的 Zas 週期失敗 | 找到→not find→（Fight error）→not find→3Fail→Reset→（Reset 後第一次找到）重複；失敗週期的 team 9 部署頁第 5 格為「未裝備人形」（戰力 23947 vs 成功 25168，4 人出戰）；任務常以 `Fight error, force end.` 收場，81n 不計數。19:47 這類 not find 也可能不進 Reset 而自己恢復 | 第一次 not find 原因未知 |
| B | 關卡 52 的 Team 1/2 同型失敗 | `GunChangeTeam2Leader` not find→3Fail→Reset；10-17 11:05 `GFChange3Fail_1105` 畫面為第 1 隊第 5 格空。Reset 內 G11 步驟連 3 輪 not find（最後一張畫面為 EM-2 角色詳情頁）→BackToTitle→`ChangeQuickBackError`→`TeamInStartfail`，4 輪約 2h20 才復原，Mission 52 `today: 1/6` 不前進 | G11 步驟為何點到詳情頁未知 |
| C | 「Team10 簽名」 | Reset 最後一步 Team 10 的 `ChangeTeamPOS Click: 1` 落在劊子手-血魔獵狂詳情頁，約 9~25 分鐘 `Wait_Retire*` 逾時→`ChangeQuickBackError`→`TeamInStartfail`。最後出現 10-14 03:09；10-15 三組（已看）與 10-17 六組（已看 11:14 一組）`ResetTeam10Tab/PosClick` 快照全部正常（10-16 的 3 次 Reset 快照已封存，未查） | 機制未證實 |
| D | 「第 11 梯隊沒有分配隊長」彈窗 | 使用者回報 09-30、10-03、10-14 等；11 隊預期不會變動，被改到是某步驟按錯。劊子手**不是** 11 隊隊長（使用者更正）；Reset 不碰 11 隊 | 11 隊被改的流程未知 |
| E | 10-13 全天 Fight error | 約 35 次，每 ~12 分鐘一次，期間完全沒有 `ChangeInSpe` | 與 Zas 週期分開，原因未查 |

## 5. 逐日統計（log 事實）

| 日期 | Change 結果 |
|---|---|
| 10-04 ~ 10-07、10-11 | 每約 13 分鐘一次，全部 found，無 not find、無 Fight error（10-04 13:18 found 後 55 秒有 1 次 Reset） |
| 10-08 | 3 Reset、3 Fight error |
| 10-09 | 約 6 次 not find／Reset |
| 10-10 | 4 Reset |
| 10-12 | Change 全部 not find（01:22、01:49、02:25、23:56） |
| 10-13 | 見 E |
| 10-14 | 2 Reset（02:28、03:05；03:09 Team10 簽名） |
| 10-15 | 3Fail 3（16:17、17:37、18:48），各 Reset；每個週期：Reset 後找到→Score 0→Score 0→3Fail |
| 10-16 | 3Fail 3（14:17 隊 2、18:03、19:03） |
| 10-17 | 3Fail 6（11:05、11:45、12:44、13:26 為關卡 52；16:24、17:15 為 81n） |

另：部分 Reset 緊接在 found 之後約 50 秒（10-04 13:18、10-08 07:40、10-14 02:27），表示「found 但仍進 Reset」也存在。

## 6. 假設（未證實，標明為假設）
- **H1（失敗鏈）**：若 `GFChangeInSpeGun` not find，腳本仍按確認 → 第 9 隊第 5 格被清空、原 Zas 無隊伍、沒互換、第 10 隊 Zas 仍在；下一輪該格已空，若選到第 10 隊的 Zas 放進去，遊戲無原住民可移回第 10 隊 → 第 10 隊變空、徽章找不到 → 連續失敗到 3Fail→Reset。與 3Fail 畫面第 9 隊第 5 格空、18:48 選人畫面（一隻帶 9 徽章、一隻無徽章）、3Fail 需連續失敗才觸發一致。
- **H2（第一次 not find 的原因，候選，皆無證據）**：(a) 選人列表滑動 3 次沒滑到；(b) 徽章模板因 Zas 狀態（例如 10-17 11:14 看到的「重創」HP 11/121）而 Score<0.86。
- **驗證缺口**：第一次 not find 的選人畫面。快照檔名無時間後綴，同一條鏈後面的失敗會覆蓋，只剩鏈末那張。

## 7. 已撤回／更正的說法（不要再引用）
1. 「3Fail→Reset 是設計路徑」——不是，Reset 是防呆補救（使用者 10-15 更正）。
2. 「梯隊 10 只剩 Zas M21 是換隊失敗的中間狀態」——是預期結果（使用者 10-04 更正）。
3. 「Team10／Team11 數字樣板互相誤認」——離線量測相關係數 0.473，不支持。
4. 「劊子手-血魔獵狂是 11 隊隊長／Reset 偏到 11 隊」——使用者 10-05 更正，作廢。
5. 「Zas 離開 Team 10 後沒有程式碼還原所以下次必失敗」與「方向 (b)：成功後加還原步驟」——不成立：換人本身就是還原，且 10-04~07、10-11 連續成功與之矛盾。
6. 「目標格空則不互換」——與使用者說明（先清空再補仍會互換）不一致，不採用。
7. 「Reset 最後一步失敗 ⇒ 卡死」——10-04 的 9 次 Reset 對照否定。

## 8. 仍未知
- H1 的第一個觸發（見 H2）。
- 10-08 起退化的原因：Lua 與樣板都沒變，剩下遊戲端狀態或其他腳本動到編隊（尚未查 GunRestore／Retire／Skill Up Coalition／Equip Powerup 等每輪腳本）。
- 症狀 B 的 G11 步驟點到詳情頁、症狀 C、症狀 D 的機制。
- 為什麼 3Fail 只在第二次連續失敗才觸發（第一次失敗的確認後檢查未偵測到空格）。
- Reset 後任務有時計數有時不計（10-15 C3 計、C6/C9 不計）的差別。


## Lua 變更紀錄（使用者授權；僅截圖命名，不影響運行流程）
- 2026-10-14：`GirlsFrontlineChangeTeam.lua` 加 `Snapshot("ResetTeam10Tab",false,true)` 與 `GFChangeTeamPOS(1,"ResetTeam10PosClick")`（可選快照參數）；`GirlsFrontline.lua:214` 加 `Snapshot("GFTitleGFExitGame",true,true)`。備份 `.bak_1014`（scratchpad）。
- **2026-10-17**（使用者：「不影響運行／截圖部分可以修改」）：`GirlsFrontlineChangeTeam.lua` 兩行 `Snapshot` 第三參數 `false`→`true`（加時間後綴）：
  - `:107` `GFChangeInSpeGun_<Gun>_fail`
  - `:237` `ChangeQuickBackError`
  - 備份 `GirlsFrontlineChangeTeam.lua.bak_1017`（scratchpad）；`diff` 只有這兩行；檔案大小 −2 bytes（`false`→`true` 各少 1 字元）；編碼與換行未變。
  - 之後這兩種快照檔名變成 `…_fail_HHMM.png`、`…ChangeQuickBackError_HHMM.png`，不再互相覆寫（路徑仍為 `Detail`，因 Alert=false）。
  - **未驗證**：新檔名是否真的在下一次載入腳本後出現（需等腳本重載並觸發一次 not find 才能確認）。正在運行的腳本是否已載入舊版，預期為是（無法由 log 確認）。

## 9. 待使用者決定（未動手）
1. （已於 2026-10-17 經使用者同意改為帶時間後綴，見「Lua 變更紀錄」；等下一次失敗鏈即可拿到第一次 not find 的畫面。）
2. 是否唯讀查 `GunChangeTeam2Leader` 的 52 路徑與其他每輪腳本。
3. `GFTitle` 對「系統 UI 沒有回應」與「11 隊」彈窗的處理（另兩個 item）。

## 10. 證據索引
- `runtime/evidence/2026-10-15-resetteam10-snapshots-first-fire/`（10-15 三組 Reset 快照、3Fail、GFTitleGFExitGame）
- `runtime/evidence/2026-10-16-team9-4person-vs-5person/`（team 9 四人 vs 五人部署頁）
- `runtime/evidence/2026-10-17-mission52-reset-chain/`（關卡 52 Reset 鏈）
- `runtime/evidence/2026-10-04-log-review-pm/MANIFEST.md`
- 相關 item：`done-team-tab-click-selects-neighbor.md`、`done-team11-leader-missing-stuck-1009-1052.md`、`done-mission52-today-counter-stays-1-of-6-1013.md`

---

# 附錄：時序記錄（原文，按時間追加，保留以供追溯；含已撤回說法，以上方整理版為準）


**狀態**：待辦（open）——**目前只有時序關聯，沒有機制證據**
**發現日期**：2026-10-03

### 失敗鏈（5 個步驟，每次出現的順序一致）

`Change Team ChangeQuick` → `ChangeInSpe: Gun…Leader.png`（或 `not find`）→ `Snapshot Alert GFChange3Fail_HHMM` → `Change Team Reset` → `ChangeInSpe: ChangeGunHK416in.png`／`ChangeGunG11in.png` → …（約 30~40 分鐘後）`GFMissionTeamInStartfail_HHMM`

### 跨事件對照（log：主 log 與已封存的備份副本；除註明者外為 log 事實）

| 日期 | 換隊失敗 `GFChange3Fail` | 隨後 `TeamInStartfail` | 任務 | 結果 |
|---|---|---|---|---|
| 09-30 | 01:31、02:02、02:42、**03:20** | 03:16、**04:02** | 81n | 04:02 起 GFTitle 無出口約 34 小時（使用者回報：team 11 缺隊長）；其餘 3 次失敗鏈未見卡死 |
| 10-01 | **12:34**（12:33 `GunChangeTeam2Leader` not find） | **13:15** | 52 | 彈窗「第2梯隊沒有分配隊長」（截圖證實），卡 416 分鐘 |
| 10-02 | 01:13（`GunChangeTeam10Leader`） | 01:45 | 81n | 自行恢復，**沒有觀察到卡死**（0113／0145 截圖未看） |
| 10-03 | **00:16**（`GunChangeTeam10Leader`） | **00:46** | 81n | GFTitle 卡 8 分 42 秒；使用者回報 team 11 缺隊長（彈窗**未**被截到） |

- 4 天內 `GFChange3Fail` 共 7 次（09-30×4、10-01×1、10-02×1、10-03×1）；其中 **3 次之後發生缺隊長卡死**（粗體者）；其餘 4 次沒有（或沒被觀察到）。
- 任務：卡死 4 次中有 3 次是 **Mission 81n**，1 次是 Mission 52。
- 00:16 失敗畫面（已看）：換隊中途，某一隊只剩 1 人（Zas M21）、4 格空；這與 `GirlsFrontlineChangeTeam.lua` 內 `GFChangeInZasM21`（:116）／`ChangeGunZasM21.png` 處理同名角色有關**聯想**，**未讀函式內文，不下結論**。

### 與使用者回報的不一致（未釐清）

- log 中失敗的是 `GunChangeTeam10Leader.png`（10 隊隊長），使用者說缺的是 **11 隊**隊長；10-01 則 log 是 `GunChangeTeam2Leader`、彈窗也是第 2 隊。兩者對應關係（隊號是否有位移、「11 隊」是否指另一組編成）**未釐清**。

### 更正（對先前說法）

- 10-02 例行 review 我寫「10-01 12:33 的 `not find` 很可能是孤立事件」。現在看，**`not find` 本身是孤立的，但 `GFChange3Fail` 失敗鏈不是**——它一直在發生（7 次／4 天），只是多數沒有 `not find` 字樣。

### 未做（要證明因果需要）

- 讀 `GFChange3`（`GirlsFrontlineChangeTeam.lua:240`）、`GFChangeInSpeGun`（:96）、`GFChangeReset`（:267）全文，確認失敗後 `Reset` 是否會把某隊隊長移除。
- 看 09-30 其餘三次與 10-02 01:13 的 `GFChange3Fail` 截圖，比較是否同一種中途狀態。
- 查缺隊長的是哪一隊，與失敗鏈處理的是哪一隊是否一致。

**disposition**：open。

### 待使用者決定

- 要不要先做程式碼閱讀（上面第 1 項）？這是目前最有機會找到根因的方向；之前提出的 `GFTitle` 防護（做法 A~D）只是「卡了怎麼辦」，這項才是「為什麼會空」。

### 補充（2026-10-04 review，10-03 全天）

- 10-03 `GFChange3Fail`：**00:16**（→ 00:46 `TeamInStartfail` → 卡 8 分 42 秒，已記錄）、**00:59**（之後 **未**出現 `TeamInStartfail`，也沒有後續卡死）。10-04（至 10:00）0 次。
- 累計：5 天 8 次換隊失敗鏈、3 次後續缺隊長卡死（件數與前表一致）。**10-03 18:55 起的卡死不是這條鏈引起**（畫面全白，見 [todo-nox-white-screen-exitgamefail-since-1003-1855.md](todo-nox-white-screen-exitgamefail-since-1003-1855.md)）。

### 補充（2026-10-04 下午；NAS 封存截圖已看，證據：[runtime/evidence/2026-10-04-log-review-pm/MANIFEST.md](../runtime/evidence/2026-10-04-log-review-pm/MANIFEST.md)）

- **`GFChange3Fail` 的畫面一致**：10-02 01:13 與 10-03 00:16 都是「梯隊編成」，**只有 Zas M21 一人、其餘 4 格空**；左側頁籤底部「梯隊 10」呈淺色（看起來選取的是**梯隊 10**，與 log 的 `GunChangeTeam10Leader` 一致）。→ 換隊失敗時，梯隊 10 被留在「只剩一人」的中間狀態。
- **`TeamInStartfail` 的畫面也一致，但結果不同**：10-02 01:45（**自行恢復**）與 10-03 00:46（**使用者補隊長才脫困**）的快照是**同一張人形詳細資料頁**（劊子手-血魔獵狂 NO.175）。→ 這張畫面**本身不能區分**「會卡死」與「會自行恢復」；差別在別處（10-02 當時是否也缺隊長：**未知**）。
- 10-04 13:19 又一次 `GFChange3Fail_1319`，之後 13:36 `Mission 81n` 正常完成（21min 42sec），**無卡死**。累計：**5 天 9 次換隊失敗鏈、3 次後續缺隊長卡死**。
- 09-30 四次換隊失敗的截圖**不在 NAS**（見 MANIFEST），無法回頭比對。

### 更正與程式碼閱讀（2026-10-04 晚）——使用者指出「梯隊 10 僅剩 Zas M21 是合乎預期的結果」

> 使用者原文：「梯隊10僅剩Zas M21是合乎預期的結果」（見 `USER-PROMPT.md`）

**撤回**：我前面（10-03、10-04 下午）把 `0016`／`0113` 截圖的「梯隊 10 只剩 Zas M21、4 格空」解讀為「換隊失敗留下的中間狀態」——**該解讀撤回**，那是預期結果，不是失敗證據。連帶地，MANIFEST 與本 item 先前「換隊失敗時，梯隊 10 被留在只剩一人的中間狀態」一句**不成立**。

**程式碼事實（已讀 `GirlsFrontlineChangeTeam.lua:240-288`、`GirlsFrontlineMission.lua:454-541`）**：
- `GFChange3Fail` 快照的觸發條件只有一個：換完隊、`GFChangeChooseTeam(MTeamChange)` 之後 `exists("ChooseGunIn.png")`（`:259-262`）。`ChooseGunIn.png` 是「＋選擇角色」**空格樣板**（已看圖）→ 條件＝「被選中的那隊還有空格」。它**不是**偵測「換隊操作失敗」，而是偵測「有空格」。
- 條件成立時，**先拍快照、再無條件呼叫 `GFChangeReset()`**（`:260-261`）。所以「`GFChange3Fail`」這個名字與快照畫面只代表「進入 Reset 路徑」，**不代表有東西壞了**。
- `GFChangeReset()`（`:267-288`）依序改寫：梯隊 1 第 5 格←HK416、梯隊 2 第 1 格←G11（`GFChangeTeamPOS(1)`＝隊長位）、梯隊 9 第 5 格←Zas M21 #1、梯隊 10 第 1 格←Zas M21 #2；每步以 `WaitClickRandom("ChangeTeamCheck.png",0)` 確認。**Reset 會動到梯隊 1、2、9、10 的隊長／成員，不含梯隊 11。**
- `GFChangeQuick` 是例行路徑：`GFMissionAutoGo52e`（`RetireATT.png`）與 `GFMissionAutoGo81n`（`ChangeGunZasM21.png`）**每次執行都會呼叫**。

**統計（log 事實；09-30 與 10-01～10-02 取自 NAS／備份副本，其餘本機）**

| 日期 | `ChangeQuick` 呼叫 | 其中觸發 `GFChange3Fail`（＝進 Reset） | 81n／52 啟動 | 卡死 |
|---|---|---|---|---|
| 09-30 | 7 | 4 | 8／0 | 04:02 起（team 11，使用者回報） |
| 10-01 | 8 | 1 | 0／7 | 13:15 起（team 2 彈窗） |
| 10-02 | 12 | 1 | 6／6 | 無 |
| 10-03 | 12 | 2 | 6／6 | 00:46（team 11，使用者回報；8 分 42 秒） |
| 10-04（至 17:14） | 11 | 1 | 5／6 | 無 |
| 合計 | **50** | **9（18%）** | | **3 次，全部發生在某次進 Reset 之後 30~42 分鐘內** |

- 其餘 41 次 `ChangeQuick`（未進 Reset）之後**沒有出現缺隊長卡死**。若卡死與 Reset 無關，3 次卡死恰好都落在那 9 次之後的機率約 `C(9,3)/C(50,3) ≈ 0.4%`（粗估，假設各次呼叫等可能）。→ **時序關聯變強，但仍是關聯**：沒有直接證據顯示 Reset 的哪一步留下空隊長。
- 同一個觸發條件在 52（`RetireATT.png`）與 81n（Zas）兩條路都會成立；為何「81n 每天 5~8 次呼叫、只有 1~2 次進 Reset」未查（可能與換隊前該隊的狀態有關）。

**對照使用者回報的不吻合（待釐清）**
- 10-01 彈窗是「第 2 梯隊沒隊長」→ **與 Reset 會改寫梯隊 2 隊長位（G11）吻合**。
- 09-30、10-03 使用者回報是「**11 隊**缺隊長」→ **Reset 不碰梯隊 11**；log 中 81n 實際進場的是 Team9／Team10（`TeamIn: Team9.png`、`Team10.png`），白圖是 Team9／Team11。→ 這兩次「11 隊缺隊長」是哪個流程改動了 11 隊，**未知**。

**待使用者決定／回答**
- 11 隊隊長是被哪個流程指派／會被哪個流程動到？（若白圖任務會改 11 隊，它與 Reset 是否同一路徑？）
- 要不要下一步：逐步讀 `GFChangeInSpeGun`／`GFGFChangeInTypeCheck`（`:6-114`）與白圖流程（`GFSpeMissionWhiteStep`）對隊長位的操作，找出哪一步可能留下空位。

### 使用者補充（2026-10-04 晚）：梯隊 2 與梯隊 10 預期都只有隊長一人

> 使用者原文：「梯隊10和梯隊2這邊預期都只有隊長一個人」（`USER-PROMPT.md`；領域知識已寫入 `agent/PROJECT.md §7`）

- **含意（推得，非使用者原話）**：梯隊 2、10 在**正常狀態**下就有 4 個空格，所以 `GFChange3`（`:259`）的 `exists("ChooseGunIn.png")`（空格樣板）在選中這兩隊時**一定成立**，無法區分「換隊成功」與「換隊失敗」。
- **未驗證**：9 次進 Reset 時，選中的隊分別是哪一隊。已看的 3 張：10-02 `0113`、10-03 `0016`（選中梯隊 10，預期狀態）；10-01 `1234`（梯隊 1，4 人＋第 5 格空，屬 Mission 52 路徑，不在「僅隊長」的 2／10 之內）。其餘 6 次**未看**（09-30 四次截圖已不存在；10-03 `0059`、10-04 `1319` 未開）。
- **仍然成立的事實**：3 次缺隊長卡死都落在某次進 Reset 之後 30~42 分鐘內（見上表）；Reset 會改寫梯隊 1／2／9／10 的隊長位；「第 N 梯隊沒有分配隊長」＝該隊連隊長位也是空的（梯隊 2／10 就是整隊沒有人）。
- **仍不吻合**：09-30、10-03 使用者回報「11 隊」缺隊長，而 Reset 不動梯隊 11；梯隊 11 的預期編成、被哪個流程指派／改動——**未知**（已列為待使用者回答）。
- **規範**：使用者再次要求**不要改 code**；本 item 僅記錄與規劃，不動手。

### 使用者說明與新證據（2026-10-04 晚）：「11 隊預期不會變動，被改到是某步驟按錯」

> 使用者原文：「11隊預期上不會變動／他會被改到就是哪裡步驟按錯去改到他了」（`USER-PROMPT.md`；已寫入 `agent/PROJECT.md §7`）

**1. 「最後一步失敗」不是卡死的共同點（已用 9 次 Reset 驗證，否定了我先前的想法）**——整理 `Change Team Reset` 之後 12 分鐘內的 Detail（頁籤點擊序＋異常標記）：

| Reset 起點 | 頁籤點擊序 | 異常標記 | 之後 |
|---|---|---|---|
| 09-30 01:31 | 1,2,9,10,9,10 | 無 | 無卡死 |
| 09-30 02:02 | 1,2,9,10 | 無 | 無卡死 |
| 09-30 02:42 | 1,2,9,10 | NotFind、ChangeTeamCheck 逾時、BackError | 無卡死 |
| **09-30 03:20** | 1,2,9,10 | **無** | **04:02 卡死** |
| **10-01 12:34** | 1,2,9,10 | **無**（`not find` 發生在 Reset 之前） | **13:15 卡死** |
| 10-02 01:13 | 1,2,9,10 | **RetireOnlyShow 缺、ChangeTeamCheck 逾時、BackError** | 自行恢復 |
| **10-03 00:16** | 1,2,9,10 | **RetireOnlyShow 缺、ChangeTeamCheck 逾時、BackError** | **00:46 卡死** |
| 10-03 00:59 | 1,2,9,10,9,10 | 無 | 無卡死 |
| 10-04 13:19 | 1,2,9,10,9,10 | 無 | 無卡死 |

- 10-02 01:13 與 10-03 00:16 的失敗簽名**完全一樣**，只有後者卡死；另兩次卡死（09-30 03:20、10-01 12:34）窗口內反而**乾淨**。→ 「Reset 最後一步失敗 ⇒ 卡死」**不成立**。
- log 只記**樣板檔名**（`WaitClickRandom: Team10.png`），所以點擊實際落在哪個頁籤無法從 log 判斷；9 次 Reset 的 log 都**看不到 `Team11.png`**。

**2. 「Team10／Team11 數字樣板互相誤認」不被支持（離線量測）**：`Team10.png`（49×66）對 `Team11.png`（43×69）影像的最佳正規化相關係數＝**0.473**（±3px 位移；`Team10` 對 `Team12`＝0.625；對 `Team9`＝0.221），遠低於全域相似度 0.85。**限制**：只比樣板本身，沒含實機頁籤底色／選取狀態，是粗略測試。

**3. 位元組完全相同的截圖（md5 已驗證）——目前最強的線索**
- 10-02：`Wait_ChangeTeamCheck_0119`（log 01:20:02）＝`GFMissionTeamInStartfail_0145`（01:45:23）；10-03：`Wait_ChangeTeamCheck_0021`（00:21:41）＝`GFMissionTeamInStartfail_0046`（00:46:41）。
- 也就是**兩天各自在 Reset 最後一步（梯隊 10）逾時之後，畫面一直停在同一個人形資料頁（劊子手-血魔獵狂 NO.175）長達 ~25 分鐘**（10-03 00:23 的 `ChangeQuickBackError` 也是這頁，跑馬燈位置不同，畫面是活的）。這段期間出現 `GFMissionLongClickFail` 連發（10-02：13 次；10-03：至少 8 次）——**地圖長按點在資料頁上自然全部失敗**。
- 程式碼對照：Reset 最後一步＝`GFChangeChooseTeam(10)` → `GFChangeTeamPOS(1)`（點第 1 格，座標 `187+rand40,260+rand40`）→ `GFChangeInZasM21(2)`。正常時點第 1 格會進入選人清單（`RetireOnlyShow`）並寫 `ChangeTeamPOS Click: 1`；這兩次**都沒有**，而是跳出**劊子手-血魔獵狂**的資料頁。**梯隊 10 第 1 格的人是 Zas M21，不是劊子手**。

**推論（強線索，未證實）**：點下去的那一格，**屬於另一個第 1 格是劊子手-血魔獵狂的梯隊**——也就是 `GFChangeChooseTeam(10)` 之後實際被選中的**不是梯隊 10**。若劊子手-血魔獵狂正是使用者所說的**11 隊隊長**，則吻合「某步驟按錯、改到 11 隊」。此推論**尚未被使用者確認**，且 10-02 同樣簽名卻自行恢復（當時 11 隊隊長是否也被動到：未知）。

**待使用者回答**
- **劊子手-血魔獵狂是不是 11 隊的隊長？**（這一題能直接確認或推翻上面的推論。）
- 10-02 01:20~01:45 那段，你有沒有發現 11 隊隊長也被動過？

**下一步（唯讀，不改 code，等你同意）**：逐行讀 `GFChangeChooseTeam`（`:196-211`）的「選梯隊」邏輯，列出在哪些條件下「`exists(ChooseTeam[10],3)` 成立但實際選中的不是梯隊 10」（它以 `Team<6／>6／>9` 的捲動滑動後再點樣板）。

### 更新（2026-10-04 深夜）——核心發現已獨立成項

- `GFChange3Fail` 的三次「Zas 隊畫面」其實是**點 `Team9` 卻選到 `Team10`** 造成的假失敗（頁籤灰底為證）；Reset 最後一步疑似同樣偏到 11 隊。詳見 [done-team-tab-click-selects-neighbor.md](done-team-tab-click-selects-neighbor.md)。
- 先前「3 次卡死都落在某次進 Reset 之後」與「梯隊 10 只剩 Zas M21 是預期」兩點仍成立；「換隊失敗」的名稱容易誤導——**Fail 有兩種成因**：真的沒補滿（10-01 12:34、10-03 00:59）與選錯頁籤（10-02 01:13、10-03 00:16、10-04 13:19）。

### 更正（2026-10-05）

使用者說明劊子手-血魔獵狂**不是** 11 隊隊長；先前「Reset 最後一步偏到 11 隊、點到 11 隊隊長」的推論作廢（見 [done-team-tab-click-selects-neighbor.md](done-team-tab-click-selects-neighbor.md)「更正」節）。「Reset 後 30~42 分鐘內卡死」的統計關聯仍成立，**但 11 隊隊長被改動的機制目前未知**。

### 2026-10-15 16:00–18:55 週期事實（使用者指示：Reset 是防呆補救，希望前面就處理好、不要進 Reset）
- 更正我先前把 3Fail→Reset 稱為「設計路徑」的說法：Reset 是防呆補救，每次進 Reset 都代表前面的換隊沒處理好。
- 10-15 Change Team 的 `GunChangeTeam10Leader.png` 結果序列（Detail/主 log）：15:39 找到(0.98)→16:00 Score 0→16:16 Score 0→**3Fail→Reset**→16:47 找到→17:09 Score 0→17:37 Score 0→**3Fail→Reset**→18:03 找到→18:25 Score 0→18:48 Score 0→**3Fail→Reset**。三個週期一致：Reset 後第 1 次成功，接著連 2 次 Score 0，再 3Fail。
- 18:48 失敗截圖（Detail/…InSpeGun_…_fail.png，覆寫式檔名只剩最後一張）：選人清單有 2 張 Zas M21，其中 1 張標「編隊中 9」，另 1 張無編隊標記；下方被編輯的隊伍 4 人、第 5 格空。沒有標 10 的 Zas。
- 未證實（推論）：成功那次把 Zas 從第 10 隊移到第 9 隊第 5 格，之後沒有步驟把 Zas 放回第 10 隊，所以下一次 Change 找不到「第 10 隊隊長」樣板。需讀 GirlsFrontlineChangeTeam.lua 的 GFChangeGoTeam 流程確認，尚未做。
- 注意：`GFChangeInSpeGun_<Gun>_fail` 截圖檔名無時間後綴，會被覆寫；若要逐次比對需改 Lua（未授權）。

### 2026-10-16 讀 Lua 結果（唯讀，未改 code）
程式事實（GirlsFrontlineMission.lua:511-523、GirlsFrontlineChangeTeam.lua:224-266、268-290）：
- 81n 部署：`GFChangeQuick(9, 10, "ChangeGunZasM21.png")` → `GFChange3`：點第 9 隊第 5 格 → 在選人清單找 `TeamLeaderItem[10]`（= `GunChangeTeam10Leader.png`，第 10 隊的 Zas）→ 找到就點、確認；`GetmatchScore<0.86` 就只記 `not find`（不重試、不補救）並**照樣繼續**點 `ChangeTeamCheck`。
- 之後再回第 9 隊頁，若 `ChooseGunIn.png` 存在（第 5 格仍空）→ `GFChange3Fail` → `GFChangeReset()`。
- Reset 的最終狀態：第 9 隊第 5 格 = 清單左邊的 Zas（`GFChangeInZasM21(1)`），第 10 隊第 1 格 = 右邊的 Zas（`GFChangeInZasM21(2)`）；也就是「有一隻 Zas 掛第 10 隊」。
- 全程沒有任何步驟在任務後把 Zas 放回第 10 隊（程式內只有 Reset 會設定第 10 隊）。
對照 log 事實：Reset 後第 1 次 Change 找得到（badge 10 的 Zas 存在），找到點選後該 Zas 離開第 10 隊 → 下一次 Change 找不到（18:48 截圖：一隻 badge 9、一隻無標記）→ 連 2 次 Score 0 → 第 2 次後 pos5 為空 → 3Fail → Reset。週期 3 次一致。
Score 0 的那次 Change：部署路徑與成功那次不同（16:02–16:04：「No Team, swipe down」×2、CancelSet2 出現、GFMissionTeamIn 1m53s，成功那次 52s），之後任務仍啟動；16:10 又 Mission Start 且 today 仍 1/5（15:53 也是 1/5）。這些是時序事實，其成因（那次任務是否有效執行）未查。
未證實的推論：根因是「樣板用 badge 10 找 Zas，但 Change 本身會讓它消失，沒有還原步驟」。待驗證：Reset 後第 1 次成功時，第 9 隊第 5 格換成哪隻 Zas、第 10 隊是否變空（需要成功那次的 Change 前後截圖；目前沒有）。
可能的方向（僅規劃，不動手）：(a) 找不到 badge-10 的 Zas 時，改用 `ChangeGunZasM21in.png` 位置法（Reset 已用，但位置法依 X 排序，本身有 pts[Posi] 風險）直接選，避免 Reset；(b) 成功後補一步把另一隻 Zas 放回第 10 隊。兩者都需先確認「第 9 隊要的是哪一隻 Zas、第 10 隊在 81n 需不需要有人」。

### 2026-10-16 補查（唯讀，未改 code）：逐日 Change 結果與前述推論的修正

**事實（log 逐日統計，來源：NAS Record 與本機主 log 的 `ChangeInSpe`／`Change Team Reset`／`Fight error`）**
- 10-04 ~ 10-07、10-11：每輪約 13 分鐘一次 Change，全部 found（`GunChangeTeam10Leader.png`），無 `not find`、無 Fight error。唯一例外 10-04 13:18:49 found 後 55 秒出現 1 次 Reset。
- 10-08 起退化：10-08 有 3 次 Reset＋3 次 Fight error；10-09 約 6 次 not find／Reset；10-10 4 次 Reset；10-12 的 Change 全部 not find（01:22、01:49、02:25、23:56）；10-14 兩次 Reset（02:28、03:05，後者為 Team10 signature）。
- 10-13 另一種症狀：全天約 35 次 `Fight error, force end.`（每 ~12 分鐘一次），期間完全沒有 `ChangeInSpe` 行，直到 19:54 才出現 found。與 Zas 週期分開記錄。
- 部分 Reset 緊接在 found 之後約 50 秒（10-04 13:18→13:19、10-08 07:40→07:41、10-14 02:27→02:28），表示「found 但之後仍進 Reset」也存在。
- 樣板圖 mtime：`GunChangeTeam10Leader.png` 2020-01-18、`ChangeGunZasM21.png` 2021-12-10、`ChangeGunZasM21in.png` 2026-04-30。10-04 ~ 10-16 期間沒有被改過。
- Lua 在 10-07 ~ 10-14 之間沒有被改（只有 10-14 我加的兩個快照）。
- 失敗週期（15:47~16:04 類）team 9 部署頁第 5 格為「未裝備人形」、戰力 23947；成功週期（15:41）有 Zas M21、戰力 25168。證據：`runtime/evidence/2026-10-16-team9-4person-vs-5person/`。

**修正**：先前推論「Zas 離開 team 10 後沒有任何程式碼恢復，所以下一次 Change 必失敗」與 10-04 ~ 10-07、10-11 連續 5/5 found 且無 Reset 的事實矛盾，不能成立為單獨解釋。遊戲端是「換位置」還是「清空原格」仍未證實。

**仍未知（無證據，不下因果）**：10-08 起為何改變；樣板圖與 Lua 都未變，剩下的變數是遊戲端狀態（例如 Zas 編隊／帳號資料）或另一支腳本動到編隊；尚未查其他腳本。

### 2026-10-17 log review（10-16 10:33 → 10-17 22:53）

**事實**
- 81n 隊10 Zas 週期：10-16 17:34~20:13（found→not find→Fight error→not find→3Fail 18:03→Reset；18:28→18:49→3Fail 19:03→Reset；19:24、19:35 found，19:47 not find 後 19:58、20:13 又 found）、10-17 16:03~17:56（3Fail 16:24、17:15 各 Reset，Reset 後都 found）。與 10-15 同型；19:47 not find 沒進 Reset 就自己恢復，是「not find」不等於連鎖失敗的第二個例子。
- 新出現：「GunChangeTeam2Leader」（Mission 52 隊1/隊2 的 HK416 slot）也有同型 not find→3Fail→Reset（10-16 14:17；10-17 11:05、11:45、12:44、13:26）。10-17 11:05 的 `GFChange3Fail_1105` 畫面為第 1 梯隊，第 5 格空（4 人，其餘為維爾德Mk II／索米／MP41／二階堂咲）。
- 10-17 11:05 之後的 Reset 之後，G11 步驟 not find（11:08、11:48、12:47）；最後一次（12:47）的 `ChangeGunG11in.png_fail` 畫面是 EM-2 的角色詳情頁，不是選人畫面。Reset 在 11:11 `BackToTitle`、11:14 的 `ResetTeam10Tab`／`ResetTeam10PosClick` 都正常（team 10 pos 1 為 Zas M21「重創」HP 11/121，PosClick 後畫面沒變）。
- 之後 11:18 `ChangeQuickBackError`（畫面為主畫面，編成 14）→ 11:40~11:41 `TeamInTimeout`/`TeamInStartfail_1141`（Mission 52 use time 42min）→ 11:45 再進 3Fail。4 輪共約 2h20（11:05→13:29），第 4 輪（13:26）Reset 的 G11 才 found 並恢復。
- `ChangeQuickBackError.png`、`ChangeGunG11in.png_fail.png` 檔名無時間後綴，只留最後一次（12:47/12:58）；證據複製於 `runtime/evidence/2026-10-17-mission52-reset-chain/`。

**未證實／無證據不下因果**
- 為什麼 Reset 的 G11 步驟會點進 EM-2 詳情頁（與既有 team-tab-click-selects-neighbor item 的「點到鄰近」可能相關，無證據）。
- 隊1 第 5 格為什麼會空。此輪 ResetTeam10 快照沒有再出現 Team10 簽名，故未驗證它與 Reset 末段的關係。

### 2026-10-17 使用者說明的設計意圖（使用者原話為準）
- Team 9 第 5 位的 Zas M21，每一場都會與 Team 10 第 1 位的 Zas M21 對換。
- 每一場的 Team 10 會先補滿彈藥口糧；下一場換去 Team 9，才有資源戰鬥。
- Team 1、2 在關卡 52 是同樣道理（隊 1/2 的 HK416 slot 與對應隊伍互換）。

**對先前說法的影響**
- 「換人」本身就是還原機制：每場結束後 Team 10 的人與 Team 9 互換，所以 Team 10 平常一定有 Zas。先前「沒有程式碼還原 Zas」的推論不成立（已在 10-16 段更正），也不需要方向 (b)「加還原步驟」。
- `GunChangeTeam10Leader.png` 是找「編隊中 10」的 Zas，在這個設計下它應該一直存在。not find 代表換人前 Team 10 沒有 Zas，即前一次換人沒有真的對換，或 Team 10 / Team 9 被清空。
- 與 10-14 早期發現「選已在別隊的人形會清空原格」的關係：可能是「目標格有人才互換、目標格空則原格被清空」，無證據，僅為與兩個觀察一致的假設。若成立，第一次失敗（team 9 第 5 格空）會使下一次換人時 Team 10 的 Zas 被搬走卻沒人補回，造成連續失敗。
- 10-15 18:48 的選人畫面：2 隻 Zas，一隻帶 9 徽章、一隻無徽章，與「Team 10 沒有 Zas」一致；未證實為單一原因。

### 2026-10-17 對換動作（使用者說明；與 `GFChange3` 對照）
使用者原話整理：點擊第五個位置 → 第九隊該格變空 → 列表中把第十隊第一位補進第九隊第五位的空格 → 按確認後，遊戲內建會把原本第九隊第五位移到第十隊第一位，完成互換。

與程式碼對應（`GirlsFrontlineChangeTeam.lua`）：`GFChangeTeamPOS(5)`＝點第 5 格並使其變空；`GFChangeInSpeGun(type, TeamLeaderItem[10])`＝在列表找「編隊中 10」徽章的 Zas 並點選；`ChangeTeamCheck.png`＝確認，之後由遊戲完成互換。互換不是由腳本做的，腳本只負責「清空第 5 格 → 選人 → 確認」。

**推導（假設，未證實）**：
- 若 `GFChangeInSpeGun` 沒選到人（not find，只記 log、不重試），腳本仍會按確認。結果：第 9 隊第 5 格被清空、原 Zas 無隊伍、沒有人被放進去，也沒有互換；第 10 隊的 Zas 仍在。
- 下一輪第 9 隊第 5 格已空，若此時選到第 10 隊的 Zas 放進去，因為該格沒有原住民，遊戲沒有人可移回第 10 隊，第 10 隊變空、Zas 仍無隊伍。之後第 10 隊沒有 Zas，「編隊中 10」永遠找不到，連續失敗直到 `GFChange3Fail`→Reset（Reset 把左右兩隻 Zas 重新放回 9 與 10）。
- 這與已觀察到的事實一致：3Fail 畫面第 9 隊第 5 格空；18:48 選人畫面 Zas 一隻帶 9 徽章、一隻無徽章（無隊伍）；3Fail 需連續失敗後才觸發；Reset 後恢復。
- 這個推導的**第一個觸發**（為什麼第一次 not find，而第 10 隊那時其實有 Zas）仍無證據。候選：選人列表滑動 3 次沒滑到、或徽章模板 `GunChangeTeam10Leader.png` 因該 Zas 狀態（例如 10-17 11:14 畫面中的「重創」HP 11/121）而 Score<0.86。兩者都沒證據。
- 驗證方法：第一次 not find 的選人畫面。但 `GFChangeInSpeGun_<Gun>_fail` 檔名沒有時間後綴，會被同一鏈後面的失敗覆蓋，目前只留下鏈末的那張。需要使用者裁示是否加時間後綴（Lua 修改）。

**修正**：10-17 前一段「目標格空則不互換」的假設與使用者此處說明（先清空再補、仍會互換）不一致，不採用。

---

## 追加 2026-10-18 12:13（/game-log-review，10-17 22:53 → 10-18 12:12）
**事實**
- 腳本仍未重載（10-18 無 `Script Load End`；快照 log 仍是 `Snapshot: …_fail` 無時間後綴），所以新命名尚未驗證。
- 0 次 `Change Team Reset`、0 次 `GFChange3Fail`、0 次 `ChangeQuickBackError`。Mission 52 08:11~11:45 跑完 6/6，7 次 `ChangeInSpe: GunChangeTeam2Leader.png` 全 found（只 08:21 一次 Fight error），無鏈。
- 81n 11:45 起：11:49 found → 12:04:14 **第一次 not find**（`GunChangeTeam10Leader.png`）→ 12:07 team 9 以 4 人出隊（第 5 格空）→ 12:11:08 Fight error → 12:12:35 重試。截至 12:12 尚未進 3Fail／Reset。
- **首張 not-find 選人畫面**（`runtime/evidence/2026-10-18-first-notfind-picker/1204_notfind_picker.png`）：挑人列表只有 2 隻 Zas M21，兩隻都在畫面內，標籤為「編隊中 9」與「編隊中 1」；team 9 第 5 格為空。
- 對照 11:51（found 之後）：team 9 為 5 人（Zas 彈糧 20/20 滿）；team 10 分頁只有 G11（1/4），沒有 Zas。
- 其他（未深查）：ExitGame end 7、GFMoniQuickError 2、GunPowerupError 2、TeamInStartfail 1（05:36，Mission 66）。
**對假設的意義（仍屬推論，標明）**
- H2「挑人列表沒捲到」：此次證據不支持（兩隻 Zas 都在第一頁）。
- 較符合的是「樣板 `編隊中 10` 對不到，因為列表上沒有標 10 的 Zas」（狀態不符）；標籤「1」可能是 team 1，也可能是「10」被裁切——**無法從單張圖分辨**，不下結論。
- 11:51 team 10 內是 G11 而非 Zas，與設計描述（team 10 只放 Zas）不符；G11 本應在 team 2（Reset 流程）。與 `done-team-tab-click-selects-neighbor.md`、症狀 B（G11 步驟落在 EM-2 詳情頁）可能有關，**未證實**。
- 12:07:45 的 `Team10.png` 快照檔時間仍是 11:51（未被覆寫），待查是否未寫入。
**待驗證**：待使用者重載腳本後，看 `_fail_HHMM` 是否出現；並看這輪 81n 後續是否進 3Fail／Reset 以及 12:04 之後 team 10／team 1 實際內容。


## 2026-10-18 12:12 → 23:34 追加（/game-log-review，10-19）
- 12:17:47 `ChangeInSpe not find: GunChangeTeam10Leader.png`（score 0）→ 12:17:56 新快照 `GFChangeInSpeGun_GunChangeTeam10Leader.png_fail.png` 出現（腳本 12:34 才載入，故這是 10-17 授權改動首次在今天的 log 中出現；本次未開圖）。
- 13:48:14 同圖 find（score 0.98）→ 13:48:19 `ChangeTeamCheck` → 13:48:52 `Team9.png` → 13:49:01 `Change Team Reset` ＋ `GFChange3Fail_1348`（Alert）→ 13:49:46／13:50:33 `ChangeTeamPOSClickError` ×2 → 13:53:13 `ResetTeam10Tab_1353`、`ResetTeam10PosClick_1353`（10-14 加的快照）→ 13:55 起 Team9／Team10 重新 TeamIn。**今天第一次 Reset 鏈**（12:12 之前的結論「10-18 無 Reset／3Fail」僅到 12:12）。
- 注意：本鏈發生時，這次 find 成功（0.98），3Fail 不是 not-find 路徑；與 H1（not-find 仍 confirm）不是同一型態，兩種觸發路徑都有紀錄。未開 `GFChange3Fail_1348` 與 ResetTeam10 兩張圖，待下一步。
- 此時跑的是 12:34 載入的舊碼（Reset 仍點 tab 1/2），ChangeTeam.lua 的 7/8 修改尚未被執行過。

## 2026-10-22 追加：08:54 GFChange3Fail → Change Team Reset

### 事實
- 10-22 08:54:14 出現 `Snapshot Alert with time: GFChange3Fail_0854`，緊接 `Change Team Reset`。前面：08:53:29 `GunChangeTeam10Leader.png` 0.982 → `ChangeInSpe` → `ChangeTeamCheck.png`；08:54:06 `WaitClickRandom: Team9.png`。
- Reset 後依序：08:54:15 Team7 → POS 5 → `ChangeGunHK416in.png` 0.99999；08:55:33 Team8 → POS 1 → `ChangeGunG11in.png` 0.988；之後 Team9／Team10（08:57–09:03）。Reset 結束後 09:25 81n 最後一場 Result 1，10:03 起 Mission 52 六輪全 Result 88（見 [done-team-reassignment-1018.md](done-team-reassignment-1018.md)）。
- 10-22 全天 `GFChange3Fail` 僅此 1 次。

### 不能說
- 不能說 Reset 之後的編成「正確」，只有 52 的 Result 88 與 Team7/8Sel 分數作旁證；未開 08:54 截圖逐項核對。
- 不能說 3Fail 的成因（未取證）。

### 待裁示
- 是否打開 `GFChange3Fail_0854` 截圖確認當時畫面。

## 2026-10-23 追加（review 10-22 12:54 → 10-23 09:39）：08:18 GFChange3Fail

**事實**
- 10-23 08:13:53 `Mission Start: 81n, today: 0/5` → 08:15:20 `Change Team ChangeQuick` → 08:18:37 `Change Team Reset` → `Snapshot Alert: GFChange3Fail_0818`；08:20:07 `WaitClickRandom: Team8.png`（Reset 的換位）→ 08:24 `ResetTeam10Tab`／`ResetTeam10PosClick`。
- 截圖 `GFChange3Fail_0818.png`（已開）：梯隊 9 編成頁，4 人（53式、春田、SCAR-H、SCAR-L），第 5 格為「選擇角色」空位。
- 之後 08:26 起 81n 正常進場，5 輪（08:13–09:30）都完成。
- 本窗只有這 1 次 GFChange3Fail（10-22 08:54 那次見先前節）。

**不能說**
- 不能說 5 格空是因為上一輪 Zas 換位沒回；不能說與 10-22 08:54 同因（先前也是 Reset 之後才恢復，這次截圖是 9 隊第 5 格空，10-22 那次需對照該節）。

**待裁示**
- 無。

## 2026-10-24 追加（review 10-23 09:39 → 10-24 01:42）：01:22 GFChange3Fail

**事實**
- 10-24 01:18:20 `MissionRemainCheck tmp: 14, Result: 1`（81n 今日第 1 次完成）→ 01:22:43 `Snapshot Alert: GFChange3Fail_0122` → 01:22:44 `Change Team Reset` → 01:33:58 `Fight error, force end.`、`MissionRemainCheck tmp: 0, Result: 89`。
- 截圖 `GFChange3Fail_0122.png`（已開）：梯隊編成頁，左側選取為梯隊 10；梯隊 10 只有 Zas M21 一人在第 1 格，第 2–5 格為「選擇角色」空位。（與 10-23 08:18 那次 9 隊第 5 格空的畫面不同隊號。）
- 累計 GFChange3Fail：10-22 08:54、10-23 08:18、10-24 01:22。

**不能說**
- 不能說 Reset 之後的 `Fight error, force end` 由 GFChange3Fail 造成（只有時間先後）。
- 不能說 10 隊只剩 Zas 是異常（Zas 換位設計見專案記載，該時點 10 隊狀態未對照）。

**待裁示**
- 無。
## 2026-10-31 追加（使用者回報「第九隊沒有隊長」，查 10-31 09:42–13:36）

**事實**
- 遊戲彈窗「第9梯隊沒有分配隊長，請先配置。」（前往編成／自動編成）：`GFTitleGFExitGame_1225.png`、`_1331.png`（主畫面被擋住）、`ChangeQuickBackError_1149.png`（編成頁被擋住，左側選取為梯隊 10）皆有。
- **第一個不能推進的點：11:49:54** `GFMissionTeamClick` + `ChangeQuickBackError_1149`（彈窗首張截圖）。此前 11:39:47 `GFChange3Fail_1139` → `Change Team Reset`（11:39:49–11:47:59：Team7 pos5 換 `ChangeGunHK416in`、Team8 pos1 換 `ChangeGunG11in`、Team9 pos5 搜尋流程、Team10 pos1 點擊，11:47:59 `Back.png`）→ 11:49:54 彈窗。
- 其後：11:51–12:11 `GFMissionLongClickFail` 約 13 張（每 ~1.5 分）、`TeamClickFail`×2、12:13:31 `GFMissionTeamInStartfail_1213`／`Mission 52 Use Time: 40min 36sec` → 12:13:46 起 `GFTitle Round` 迴圈 → 12:25:30 起 `GFTitleGFExitGame` 約每 7–10 分一張（至 13:31 共 9 張），截至 13:36:16 Detail 仍在 `GFTitle Round`。
- 今日 52 流程 `GFChange3Fail` 共 8 次（08:04、08:31、08:47、09:26、09:42、10:51、11:08、11:39），皆接 `Change Team Reset`；10:50／11:08／11:39 的前一行為 `ChangeInSpe not find: GunChangeTeam8Leader.png`（10:50 截圖：Team7 第 5 格選角畫面，列表中第 1 格 AS Val 顯示「編隊中 2」，下方已選 4 人、第 5 格空）；10:51 `GFChange3Fail_1051`：梯隊 7 只有 4 人，第 5 格空。
- 09:42 那次 Reset 起 `ChangeGunHK416in` 找不到（Score 0），之後 Team8／Team9／Team10 流程照跑，9:49 `Team9.png` 進場仍成功（當時未出現彈窗）。
- `ResetTeam10PosClick_1056`、`_1146`：梯隊 10 只有 Zas M21 在第 1 格（Zas Lv100，生命 121/121），第 2–5 格空。

**不能說**
- 不能說彈窗成因是 Reset 的哪一步（Team9 pos5／Team10 pos1 的實際換位結果沒有截圖，Team 9 編成畫面未拍）。
- 不能說「Team 9 沒隊長」就是 Zas 換位造成：未對照 Team9 第 1 格該時點的內容。
- 不能說 11:49:54 之前 Team9 就已沒隊長（09:49 同樣流程無彈窗，11:39 這輪才有證據）。
- 不能說 10-31 的 Change3Fail 8 次與先前 10-22 至 10-24 的 3 次是同一成因。

**待裁示**
- 目前遊戲停在「第9梯隊沒有分配隊長」彈窗，腳本持續 GFTitle／ExitGame 迴圈；使用者手動復原（前往編成補 Team9 隊長）後，是否要在 Reset 後補一張 Team9 編成頁截圖，以便下次確認換位結果？
### 10-31 補充：第七隊第五格也空（使用者回報）

**事實**
- `GFChange3Fail_1051.png`、`GFChange3Fail_1139.png`（皆已開）：梯隊 7 同樣 4 人（維爾德Mk II、索米、MP41、二階堂咲），第 5 格「選擇角色」空位，兩張人員與數值相同。
- `GFChange3Fail_0804.png`（已開）：停在梯隊 10，只有 Zas M21 第 1 格，其餘 4 格空，不是梯隊 7。
- 10:50／11:08／11:39 `ChangeInSpe not find: GunChangeTeam8Leader.png`，其所對應的畫面是 Team7 第 5 格選角列表（10:50 截圖，已開）；Reset 於 11:41:07 對 Team7 pos5 點 `ChangeGunHK416in`（Score 0.968，found），但 11:49 後使用者回報第 7 隊第 5 格仍空。

**不能說**
- 不能說 11:41:07 的 HK416 點選沒有生效（Reset 後沒有 Team7 編成頁截圖，使用者回報的空位時間也未知）。
- 不能說 Team7 第 5 格空與 Team9 沒隊長同因。

**待裁示**
- 與上段合併：Reset 後是否補拍 Team7／Team9 編成頁。
### 10-31 改動記錄（使用者裁示：Reset 後補拍 Team7 和 Team9 編成頁）

- 使用者 2026-10-31 明確要求；只動 `GirlsFrontlineChangeTeam.lua` 的 `GFChangeReset()`，加 2 行：第 275 行 `Snapshot("ResetTeam7Done",false,true)`（Team7 `ChangeTeamCheck` 之後）、第 284 行 `Snapshot("ResetTeam9Done",false,true)`（Team9 `ChangeTeamCheck` 之後）。其餘 Lua 未改，檔案 12642 → 12722 bytes。
- **尚未驗證**：Lua 要重載後下一次 `GFChange3Fail` → Reset 才會產生 `ResetTeam7Done_*.png` ／ `ResetTeam9Done_*.png`；兩張畫面是否真的拍到 Team7／Team9 編成頁，要等實跑。
- 風險：Snapshot 本身會多花一次截圖時間；快照在 `ChangeTeamCheck` 後 8–10 秒等待之後拍，若彈窗已出現會拍到彈窗而非編成頁。

## 2026-11-02 追加（run 11）

事實
- Change3Fail 次數：10-28 ×3（07:54／08:33／08:48）、10-29 ×1（01:37）、10-30 ×3（01:30／01:48／02:24）、10-31 ×8（已記）、11-02 ×1（01:21）。10-28～10-30 的 Reset 只有 `ResetTeam10Tab`／`ResetTeam10PosClick` 兩張快照（當時尚無 Team7／Team9 補拍），各次之後 log 無第九隊無隊長對話框的證據（未逐次開截圖）。
- **補拍首次實跑（11-02）**：01:21:09 `GFChange3Fail_0121`（截圖：第十隊只有 Zas M21 在第 1 格，其餘 4 格空）→ 01:22:38 `ResetTeam7Done_0122`（截圖：第七隊 5 人齊，第 5 格 HK416 在）→ 01:25:54 `ResetTeam9Done_0125`（截圖：第九隊 5 人齊、Zas M21 在第 5 格、有隊長）→ 01:26:04 `ResetTeam10Tab`、01:26:12 `ResetTeam10PosClick`。之後該輪正常進行，未見 GFTitle 循環。
- 10-31 13:41 腳本重載後，15:50 Round finish 起恢復正常輪次（使用者手動處理後）。

不能說
- 只有一次 Reset 的補拍樣本，且該次結果正常；不能據此說 10-31 第九隊無隊長／第七隊第 5 格空的成因已排除或不會再發生（那次沒有補拍）。
- 10-31 之前 Change3Fail 的共同成因未判定。

待裁示
- 無（維持觀察；下次 Change3Fail 的 Reset 補拍截圖到手再比對）。

## 2026-11-06 追加（run 12：使用者回報「第七隊第五位是空的」）

**事實**
- 11-05 10:02:59 `GunChangeTeam10Leader.png` 找不到（Team9 剩 4 人）→ 10:04 Change3Fail（截圖 `GFChange3Fail_1004` Team9 第 5 位空）→ 進入 Reset。
- Reset 的 Team7 pos5 步驟 10:05:47 `ChangeInSpe: ChangeGunHK416in.png`（score 0.99983）。其後 `Detail\ResetTeam7Done_1006.png` 顯示 Team7 第 5 位為空（「選擇角色」）。
- 同一步驟在 09:17–09:19 的 `ResetTeam7Done_0919` 是補滿的（Team7 full）。09:19 到 10:04 之間 Team7 未被動過，10:06 之後沒有再 Reset，Team7 因此維持空位。
- `ResetTeam9Done_1010` Team9 為滿。10-31 的 Team7 第 5 位空是同一症狀。

**不能說**
- 「Reset 的 HK416in 點擊會把已就位的槍換出（非冪等）」目前只是假設：10:06 前 Team7 的實際內容沒有截圖，無法判定該次點擊之前第 5 位是滿的還是空的。
- 不能說空位與 Team9 缺人（10:02）有因果；兩者同時出現，沒有直接證據連起來。

**待裁示**
- 是否在 Reset 的 Team7 步驟加「先判斷第 5 位是否已有人、有人就不點 HK416in」（改程式，要你授權並走 `/game-fix`）。候選：先只加一張 Reset 前的 Team7 截圖，取得「Reset 前第 5 位是滿還是空」的證據再決定。

**裁示結果（2026-11-06）**：使用者選「先補拍一張」——Reset 開始時多拍一張 Team7 編成頁（只加截圖、不改邏輯）。待裁示已裁示；下一步 defer 到 /game-fix，本 review 不改程式碼。


**改動記錄（2026-11-06，/game-fix，使用者授權只加截圖）**
- known-good 備份：`evidence\known-good-2026-11-06\`（兩個 Lua 改前原檔）。
- `GirlsFrontlineChangeTeam.lua` `GFChangeReset()`：`GFChangeChooseTeam(7)` 後、`GFChangeTeamPOS(5)` 前加 `Snapshot("ResetTeam7Before",false,true)`（只截圖，Detail 資料夾）。
- `GirlsFrontline.lua` `GFTitle()`：`GFExitGame()` 後加 `Snapshot("GFTitleAfterExit",false,true)`；`tmp = tmp + 1` 後加 `if tmp == 10 then Snapshot("GFTitleLoop10",false,true) end`（每圈最多 1 張，約每 6 分鐘）。
- 這三張是使用者要求長期保留的觀測截圖，不屬測試碼，不拆。
- **狀態：未實跑驗證**。Reset 與 ExitGame 迴圈只能由正式排程在 Nox 內觸發，本次沒有操作 Nox／排程器。待下次正式 Reset／ExitGame 後確認 Detail 出現 `ResetTeam7Before_HHMM`、`GFTitleAfterExit_HHMM`、`GFTitleLoop10_HHMM` 且 log 有對應 `Snapshot` 行，才能說截圖生效。


## 追加（2026-11-14）使用者問「第三隊第五個人怎麼會不見」

**事實**
- Team3 只跑後勤 Mission 2；Reset／Change 程式只編輯 Team7～10，沒有任何路徑點到 Team3。Detail 內沒有任何 Team3 編成頁截圖，Team3 第 5 位何時變空沒有證據。
- 11-13 Reset 的 Team7 截圖（皆在 Reset 改第 5 位之前）：09:28 第 5 位空（選擇角色）、同次 Done_0929 第 5 位已是 HK416（Reset 補上成功）；16:48、17:53 同樣第 5 位空。
- 11-13 16:51 `ResetTeam7Done` 不是編成頁，是 EM-2 角色詳情頁（前一分鐘 16:50 有 `GFChangeInSpeGun_ChangeGunHK416in.png_fail`），Reset 該次結束時停在角色詳情。
- 11-13 Change3Fail→Reset 發生於 09:28、11:10、16:48、17:53；Team7 第 5 位每次 Reset 前都空。

**不能說**
- 不能說使用者看到的是 Team3：目前所有證據都是 Team7，Team3 無任何畫面。
- 不能說 Team7 第 5 位是被哪一步拿走（Reset 前即空，Reset 之前的 Change3 流程沒有編成頁截圖）。
- 不能說 Team3 與 Change3 流程有關；Change 流程若 `GFChangeChooseTeam` 沒選到分頁（tmp>3 即 break）而繼續操作，會改到當前顯示的隊，這只是假設，無證據。

**待裁示**
- 你看到空位的是 Team3 還是 Team7、大約什麼時間？
- 是否加觀測截圖（只截圖不改邏輯，走 `/game-fix`）：GFChange3 開始處拍一張當前編成頁，並在 `GFChangeChooseTeam` 選隊失敗（tmp>3 break）時拍圖。

**裁示結果（2026-11-14）**：使用者答「某一次動作切錯隊了」（不確定是哪一隊），並補充「第四隊的第五個人也不見了」（Team3、Team4 第 5 位皆空；Team3 / Team4 為後勤隊）。加觀測截圖：選「加」（GFChange3 開始處拍當前編成頁＋`GFChangeChooseTeam` 選隊失敗 tmp>3 break 時拍圖，只截圖不改邏輯）→ 下一步走 `/game-fix`，本 review 未改程式碼。
- 事實：使用者回報 Team3、Team4、Team7 第 5 位都空；三者皆為第 5 位。
- 不能說：「選錯隊」是使用者的推測，尚無截圖或 log 證明哪一次動作改到 Team3／Team4；Team3／Team4 空位的時間點沒有證據。

**改動記錄（2026-11-14，/game-fix，使用者授權只加截圖）**
- known-good 備份：`evidence\known-good-2026-11-14\`（改前 GirlsFrontlineChangeTeam.lua）。
- `GFChangeChooseTeam` 的 `tmp>3` break 前加 `Snapshot("GFChangeChooseTeamFail_T"..Team,false,true)`（選隊沒選到）。
- `GFChange3` 進入 `ChangePosi` 後加 `Snapshot("GFChange3Start_M"..MTeamChange,false,true)`（換隊開始時當前編成頁）。
- 只加截圖、不改邏輯；屬長期觀測截圖，不拆。
- **狀態：未實跑驗證**（不操作 Nox／排程器）。待下次正式換隊後確認 Detail 出現 `GFChange3Start_M*_HHMM`，選隊失敗時出現 `GFChangeChooseTeamFail_T*_HHMM`；才能說截圖生效。

## 追加（2026-11-18 run 15）新截圖實跑結果

**事實**
- 11-14 加的 `GFChange3Start_M<隊>` 已實跑產生：11-17 08:29～09:33（M9）、10:56～12:55（M7）、11-18 01:14～02:18（M9）、08:16～09:36（M7，共 16 張；log 有 `Snapshot with time: GFChange3Start_M*`）。
- `GFChangeChooseTeamFail_T*` 11-17、11-18 本機 Detail 與 log 皆為 0 筆；`Change3Fail` 0 筆；`Reset` 11-17 只有 13:29 一次 `Wait_RetireOnlyShowReset`（不是 Change3Fail 觸發）。
- `GFChange3Start_M7_0816`（11-18）開頭畫面：Team7 選取，5 個位置齊全（第 5 位 G11）。
- Team3 在 11-17 10:20、11-18 04:35 log 有 `Team :3 Run Mission: 2`（後勤任務有正常派出）。
- Team3／Team4 的編成頁截圖仍然沒有；M9 的 `GFChange3Start` 顯示的是 Team9 視角，本輪未逐張開。

**不能說**
- 不能說 Team3／Team4 第 5 位空位是否仍存在或何時發生：本輪沒有它們的編成頁畫面。
- 選隊失敗截圖 0 筆只代表這兩天沒有觸發 tmp>3，不能推論過去的空位與選隊無關。

**待裁示**
- Team3／Team4 第 5 位現在還空嗎？（要你看一眼或給我時間點，才知道是否持續發生）

**裁示結果（2026-11-18）**：使用者答「當時我手動補回了，現在看兩隊五個人都還在」。Team3、Team4 第 5 位已由使用者手動補回，現況五人齊全；`待裁示`（Team3／Team4 現況）已裁示。下一步 defer：維持 `GFChange3Start`／`GFChangeChooseTeamFail` 觀測截圖，下次再有隊伍空位時對照截圖找是哪一次動作；不改程式碼。空位發生的時間點與原因仍無證據，不能說。
## 2026-12-08 收尾
- 本日（至 14:52）GFChange3Fail 0、Change Team Reset 0、ChangeInSpe not find 0；ChangeInSpe 換人 1 次（13:27:40）。近 7 天 GFChange3Fail：12-02 4、12-03 1，之後 0。

## 2026-12-09 追加（進關單跑前看到）：01:14 GFChange3Fail
**事實**
- 01:13:57 `GunChangeTeam10Leader.png` 0.982 找到 → 01:14:02 `ChangeTeamCheck` → 01:14:56 `GFChange3Fail_0114` → `Change Team Reset`。
- Reset 中 01:18:13 `Wait_ChangeTeamCheck.png_0118`（Team8／G11 步驟）→ `GFTitle` 到 Round 10（`GFTitleLoop10_0122`，3 分 41 秒回首頁）→ 01:22:53 從 Team9 接續重置 → 01:26:44 Team10 確認完成 → 01:28 `ChangeQuickBackError_0128`（畫面為首頁灰階）。
