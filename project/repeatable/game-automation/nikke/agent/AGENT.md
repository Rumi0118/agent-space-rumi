# AGENT — 新 session 進入點

> 接手 NIKKE 專案時，**這份第一個讀**。

---

## 0. 跨 session 協作（2026-09-06 建立）

Nikke 跟 GF2/PokeCard/Ankulua 共用同一台遠端桌面 + 同一個 semaphore + 同一份 `common.py`，遇到牽涉別支腳本或排程層的問題時，照 `commands/game-shared-change-guard.md` 的協作規範走（找對應 session 交接/協作查證，不要自己越界查，也不要單憑自己判斷就下定論）。

## 1. 讀取順序

1. 本頁（硬性規則）
2. `../STATE.md` — 現在進行到哪、下一步是什麼（2026-09-17 起取代舊 `runtime/RESUME.md`；索引＋連結，完整敘事在 `../items/*.md`）
3. 要動手改碼時才讀 `PROJECT.md`
4. 遊戲自動化全系統背景不清楚時：`Skill("game-sikulix-index")`
5. 查某段流程的實測運作細節：`../runtime/OPERATION-DETAILS.md`
6. 判斷關鍵功能有沒有完成（log 字串對照）：`LOG-COMPLETION-MARKERS.md`

---

## 2. 動手前的必檢清單

| # | 檢查 | 不通過怎麼辦 |
|---|---|---|
| P1 | Nikke 是否正在跑 | **正在跑就不要改 `Nikke.py`**，等這輪結束（每日 04:00 起跑，約 2 小時） |
| P2 | 有無空白 SikuliX IDE（無 `-r`） | 會搶焦點造成點擊失準；**要殺必須先問使用者**（見 RESUME F5） |
| P3 | PokeCard 是否同時在跑 | **不可清 `RemoteRun_lock.txt`**，見下方 §3 規則 7 |
| P4 | 工作區有無未 commit 變更 | 目前**有**（RESUME F4），只 add 自己這次動到的檔 |

```powershell
Get-CimInstance Win32_Process -Filter "Name='java.exe' or Name='javaw.exe'" | Select-Object ProcessId, CreationDate, CommandLine
```

判讀：命令列**有** `-r ..\Nikke.sikuli` = Nikke 正在執行中；**沒有** `-r` 的 `javaw.exe -jar ...sikulix.jar` = 空白 IDE，是已知問題。

semaphore 檢查：`Test-Path "D:\Dropbox\ImageShare\Dropbox\Game\Ankulua\0AutoLog\RemoteRun_lock.txt"`

---

## 3. 硬性規則（違反會出事）

1. **禁止 `git add -A` / `git add .`**
   work-tree 是活的遊戲資料夾，`git status` 永遠有一堆無關變更（別的遊戲的圖、`utility$py.class` 等）。只 add 本次真正改到的檔案。

2. **`Nikke.py` 檔尾的任務切換註解區塊不要「修正」**
   `#GetDailyMission()` / `#Balalink()` / `#MissionSpe()` / `#exit(0)` 那一段是使用者手動註解切換今天只跑某一項用的，git diff 顯示它變動是**正常的**，不是資料損毀。

3. **`pic_click()` 是唯一點擊入口**
   舊一代 `WaitClickRandom` / `ExistClickRandom` 等已於 2026-07-20 全數刪除，`Nikke.py` 內**已無本地重複定義**（2026-08-29 源碼複查確認）。生產腳本**不准寫死** `click(Location(x,y))`——`pic_click` 是在比對到的區域內隨機取點。

3a. **限時活動（MissionSpe）兩個日期時限不同**（2026-11-21 使用者糾正）   `MissionSpeMissionEndDate`（只管 MISSION 快速戰鬥段）＝**下一個週四**；`MissionSpeEndDate`（挑戰、簽到等其他段）＝**活動結束日隔天**。判斷式 `game_day < 該日才跑`。完整準則：`~/.claude/skills/game-fix/references/sop-nikke-limited-event-recapture.md`「日期填法」。規則只記文件、不寫進 `Nikke.py` 備註（game-fix 規則 13）。

3c. **限時活動 MISSION 快速戰鬥要打第 11 關**（2026-11-27 使用者：「應該要打11關的,結果打了第九關」）。細節：`runtime/limited-event-recapture-SOP.md`「MISSION 快速戰鬥要打哪一關」節。**Nikke 運作細節：`runtime/OPERATION-DETAILS.md`（game-fix 規則 13）。**
3b. **限時活動挑戰段：「快速戰鬥 → 進行戰鬥」中間有沒有確認框，依活動而異**（2026-11-22 使用者告知：「有些活動在這兩個步驟中間會多一張圖要多一次點擊，有些活動不用」）。new challenge 分支 `1778204322415.png` wait Failed，在該活動沒有確認框時是預期現象，不是樣板壞掉；換新活動偵察挑戰頁要實際走一次快速戰鬥確認。細節：`~/.claude/skills/game-fix/references/sop-nikke-limited-event-recapture.md`「挑戰段」節；來源 item `items/todo-missionspe-enddate-f6.md`（2026-11-22 裁示結果）。
3d. **活動商店不做自動兌換**（2026-11-22 使用者：「不要做」）。來源 `items/done-missionspe-event-shop-auto-exchange.md`。
3i. **限時活動右上角「任務」有每日任務與成就，兩者都有單項獎勵和累積獎勵要領**（2026-12-08 使用者告知）。來源 `items/todo-2026-12-08-missionspe-event-task-reward-claim.md`。
3j. **Mission Pass 在首頁右上角；同時有多個 pass 時，左邊的回轉圖示點開可看全部。每個 pass 先領任務再領獎勵**（任務累積夠才能領獎勵）。目前最多看過同時 3 個，可能更多（2026-12-08 使用者告知）。來源 `items/todo-2026-12-08-multiple-mission-pass-claim.md`。
3k. **Pass 活動常常更換，換了之後可能要重新抓圖；要有變更提醒與換圖機制**（2026-12-08 使用者：「pass 會常常變換／換了之後可能就要重新抓圖／這個活動變更提醒跟換圖機制也是要列入規劃」）。認不得新版型時「跳過那個並提醒」、其他 pass 照領（2026-12-08 使用者裁示）。提醒＝log `MissionPass_pass popup not recognized, recapture needed`（/game-log-review 依 `LOG-COMPLETION-MARKERS.md` 列異常）；換圖步驟見 `../runtime/limited-event-recapture-SOP.md`「Mission Pass 換活動」。
3l. **Launcher 停在「正在登入遊戲…」滿 15 分鐘就關掉 launcher 重開，不重開機**（2026-12-08 使用者裁示：「滿15分鐘就關掉重開（建議）」）。關法用工作列啟動器圖示右鍵→結束（登入中點視窗 X 沒反應）。細節：`../runtime/OPERATION-DETAILS.md` 的 `EnterGameLauncherNew` 節。
3m. **任務視窗要領的是三頁：每日任務、週任務、成就**（2026-12-13 使用者：「任務有三頁要領／每日 每周 成就」）。**有東西沒領時，點進任務視窗會自己跳到有東西可領的那一頁**（同日使用者：「如果有東西沒有領，點進來他會自己跳到有東西可以領的那一頁」），所以開窗停在哪一頁不固定，每一頁都要自己點分頁切過去。各分頁紅點與分頁中心的相對位置不同（每日分頁取樣偏 20px 曾漏領），領不領看「全部領取」鈕亮或灰。來源 `items/todo-2026-12-13-daily-mission-tab-never-claimed.md`。
3e. **查遠端筆電安全事件不用網友提供的檢查工具**（2026-11-05 使用者指示：危險），只用自己的 SikuliX／CRD 唯讀檢查；k2f 事件的遠端清理動作使用者已裁示「不做了」（2026-11-22）。來源 `items/done-2026-11-05-nikke-pc-launcher-compromise-k2f-ioc-check.md`。
3f. **Balalink 是否已簽到／任務完成幾次，看首頁右側「福利任務」的實際次數**，不用「找不到簽到鈕」推定（2026-11-18 使用者：「不要用猜的」）。來源 `items/done-1778550144057-context-mismatch.md`。
3g. **判讀：log 整段停住但 java 還活著** → 先看執行用的 cmd 主控台是否進入「選取」模式（QuickEdit，點到視窗就暫停）。來源 `items/done-cmd-selection-mode-hang.md`。
3h. **OpenBox 技能盒 1／2 數量本來就可能是 0**（2026-11-09 使用者：「有可能本來就是 0」），對應的略過 log 不當異常。來源 `items/done-openbox-item-check-fail.md`。

4. **不要用即時探測腳本連遠端驗證**
   semaphore 只保護「誰在操控畫面」，不保護「同時寫檔到 Detail 資料夾」。正確驗證方式：部署後被動等真實排程跑，事後查 log（見 `Skill("game-sikulix-run-validate")`）。

5. **`common.py` 是四支腳本共用的**
   改它會影響 GF2 / PokeCard / GF。本專案內只讀不改；要改先升級到全系統層。
   熱編輯 `common.py` 會讓 24hr 常駐行程一次性 crash（記憶體裡是舊版），watchdog 會自動復原，但要主動查一輪 log。

6. **改動要 commit / push 前先問使用者。**（2026-10-23 起遊戲 repo 已無 `.git`，見規則 9。）

9. **現在沒有 git（2026-10-23 使用者裁示）**
   遊戲 repo `Sikulix-new` 與 `C:\ClaudeCode` 的 `.git` 都已被使用者刪除（`workflow-backup` 的 `.git` 仍在，只做備份、不 push）。遊戲腳本沒有 `git diff`／`git checkout` 可回復，任何誤改都只能靠 `known-good.ps1` 快照；不要再假設可以用 git 看差異或還原。

10. **沒有使用者允許，不准改使用者的程式碼；要試，在原程式碼以外另建函式試（2026-10-23 使用者裁示）**
    - 未經使用者明確許可，不得修改 `Nikke.py`（及其他遊戲腳本）內任何既有程式碼，包含「小幅修正」「順手」「toggle 檔尾註解」。
    - 要驗證構想，只能在原程式碼以外另外建立函式（例如獨立的 `XxxNew` 測試函式／獨立測試腳本）來試，正式流程與既有函式維持不變；使用者許可後才可取代既有函式。
    - 這條優先於 `sop-default-fix-flow.md` 步驟 3「直接改該函式」的選項：在使用者另行許可前，一律走「另建並存函式」。

7. **PokeCard 在跑時停 Nikke，不清鎖**
   清 `RemoteRun_lock.txt` 會讓 PokeCard 失去 semaphore 保護。正確做法只 kill Nikke 自己的 PID：
   ```powershell
   Get-CimInstance Win32_Process -Filter "Name='java.exe'" |
     Where-Object { $_.CommandLine -like '*Nikke.sikuli*' } |
     Select-Object ProcessId, CommandLine
   ```

8. **讀 `Nikke.py` 要指定 UTF8**
   `Get-Content $p`（不帶 `-Encoding UTF8`）會把中文註解讀成亂碼，容易誤判成檔案損毀。

11. **實際動手修改／改良 Nikke 的函式或樣板圖之前，先讀 `game-fix` skill（`/game-fix`）的修改規範**（2026-10-25 補入口指標；2026-11-02 專案 sikulix-maintain-method 轉為 skill `skills/game-fix/`，以下路徑從 workflow-backup 根目錄起算）。
    - 逐條核對表：`C:\ClaudeCode\workflow-backup\commands\sikulix-maintain-checklist.md`（11 組，不是只看有印象的幾條）
    - 預設修函式流程：`skills/game-fix/SKILL.md`
    - known-good 快照：`skills/game-fix/references/sop-known-good-snapshot.md`
    - 執行驗證 SOP：`skills/game-fix/references/sop-run-validate.md`
    - **優先序：本頁規則 9（現在沒有 git，改用 known-good 快照／手動備份）與規則 10（未經使用者允許不改程式碼，試驗另建函式）優先於 `sop-default-fix-flow` 的 git 快照／直接改函式／toggle 步驟；sop 內的實跑／toggle／git diff 步驟若與本頁規則 2、4、9、10 衝突，一律以本頁規則為準。**

12. **競技場商店（`BuyPVP`）餘額不足時整批不買，是原設計（2026-12-04 使用者裁示：「維持整批不買」）**
    確認樣板要求「消耗資金 13,000」，湊不齊就 `Buy check fail`、不買任何一項；不要當 bug 修。

---

13. **次數式放棄出口：找到正確解法前保留（2026-12-05 使用者裁示：「在找到正確解法之前先不要拿掉次數／拿掉次數前 item 不算完成」）**
    目標仍是放棄要靠「確實沒辦法完成」的證據（12-04 裁示）；在那之前不要自行拿掉次數。追蹤：`items/todo-2026-12-05-game-window-frozen-moneybuy-missed.md`。

14. **鑽石是使用者抽卡用的，任何地方都不准花（2026-12-09 使用者：「鑽石是我抽卡用的／千萬不要花掉了／其他商店也是／這件事情幫我記錄起來」）**
    適用所有商店、商店重置、快速殲滅、任何帶 💎 的確認彈窗。寫或改這類流程時，按下確認前要看到「這次不花鑽」的正面證據（免費標、鑽石總額 0、非鑽石貨幣）；「沒比到付費圖」不算證據，看不到正面證據就不按。

15. **特殊競技場一場有 3 個 ROUND（2026-12-10 實測）**：每個 ROUND 結束都回到對戰預覽彈窗，要再按「進入戰鬥」。`PVPSpecialPlayBattle()` 按下後輪詢結果圖，預覽彈窗的「進入戰鬥」再出現就再按並重算 240 秒（log `PVPSpecial_next round`）。證據：`Detail\074630_PVPspecial_resu.png` 停在 ROUND 03 預覽。「再按」分支還沒在 live 出現過，見 item `todo-2026-12-10-pvpspecial-new-season-result-template-not-found`。

16. **快速殲滅 `GetRewardQuickNew` 是 state flow（2026-12-10）**：Defense→Dialog→Sweep，flow 失敗由 `BackTitleNew` 復原後重試，沒有次數上限、不跳過（規則 10：出口要靠「確實做不到」的證據，不靠次數）；免費判定仍是取消鈕與殲滅鈕間距，不吻合就不按（不花鑽石，規則 14）。log 標記 `GetRewardDefense_GetResourceQuick`。

## 4. 收工前

- 有進度 → 在 `../items/` 新建或更新對應 `done-*.md`/`todo-*.md`，並更新 `../STATE.md` 的索引表（2026-09-17 起取代舊 `runtime/RESUME.md` 的角色）
- 這個 session 做了什麼 → append `../runtime/PROCESS_LOG.md`（維持原位不變，跟 `items/` 的「現況」視角不同，是「時間順序上發生過什麼」）
- 踩到新的雷 → 寫進 `PROJECT.md` 的「已知陷阱」
- 使用者講了新需求 → verbatim append `../USER-PROMPT.md`（2026-09-17 起取代舊 `requirements-raw.md`）
- 函式有增刪／搬移 → `PROJECT.md` §3 CODE INDEX **整表重生**，不要手改個別行號
