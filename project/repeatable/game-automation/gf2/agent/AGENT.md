# AGENT — 新 session 進入點

> 接手 GF2 專案時，**這份第一個讀**。

---

## 1. 讀取順序

1. 本頁（硬性規則）
2. `../STATE.md` — 現在進行到哪、下一步是什麼（2026-09-17 起取代 `runtime/RESUME.md`，完整敘事在 `../items/*.md`）
3. 要動手改碼時才讀 `PROJECT.md`
3a. 要動手修／查某個功能前讀 `../runtime/OPERATION-DETAILS.md`（運作細節常駐文件）
4. 遊戲自動化全系統背景不清楚時：`Skill("game-sikulix-index")`

---

## 2. 動手前的必檢清單

| # | 檢查 | 指令 | 不通過怎麼辦 |
|---|---|---|---|
| P1 | GF2 是否正在跑 | 見下方指令 | **正在跑就不要改 `GF2.py`、不要重打包 `.skl`**，等這輪結束 |
| P2 | 有無空白 SikuliX IDE（無 `-r`） | 同下 | 會造成打包衝突＋點擊失準；**要殺必須先問使用者** |
| P3 | 工作區有無別人的未 commit 變更 | `git status` | 只 add 自己這次動到的檔 |

```powershell
Get-CimInstance Win32_Process -Filter "Name='java.exe' or Name='javaw.exe'" | Select-Object ProcessId, CreationDate, CommandLine
```

判讀：命令列**有** `-r` = 腳本正在執行中；**沒有** `-r` 的 `javaw.exe -jar ...sikulix.jar` = 空白 IDE，是已知問題。

---

## 3. 硬性規則（違反會出事）

1. **禁止 `git add -A` / `git add .`**
   work-tree 是活的遊戲資料夾，`git status` 永遠有一堆無關變更（別的遊戲的圖、`utility$py.class` 等）。只 add 本次真正改到的檔案。

2. **`GF2.py` 檔尾的任務切換註解區塊不要「修正」**
   那是使用者手動註解切換今天要跑哪些任務的地方，git diff 顯示它變動是**正常的**，不是資料損毀。

3. **`pic_click()` 是唯一點擊入口**
   舊一代 `WaitClickRandom` / `ExistClickRandom` 等已於 2026-07-20 全數刪除。生產腳本**不准寫死** `click(Location(x,y))`——`pic_click` 是在比對到的區域內隨機取點。

4. **不要用即時探測腳本連遠端驗證**
   semaphore 只保護「誰在操控畫面」，不保護「同時寫檔到 Detail 資料夾」。正確驗證方式：部署後被動等真實排程跑，事後查 log。

5. **`common.py` 是四支腳本共用的**
   改它會影響 Nikke / PokeCard。GF2 專案內只讀不改；要改先升級到全系統層。

6. **現在沒有 git（使用者 2026-10-23 裁示：已把 git 連線斷開／刪除）。**
   不要再 push／fetch／commit，也不要為 commit 詢問使用者；所以 SOP 裡的 known-good「git 快照」「pathspec commit」步驟改成：改任何東西前先手動複製備份（`known-good.ps1` 或 Copy-Item），沒有 git 可回復。舊 commit 記錄（如 `5a6d077`）只是歷史。

9. **沒有使用者允許，不准改使用者的程式碼（`GF2.py`、`libs/*`、樣板 PNG 等）。**
   要試任何東西，只能在原程式碼**以外另外建函式／另建檔案**來試（例如 `XxxNew`、一次性測試腳本，見 `sop-run-validate.md` 情境 A），原函式與正式流程維持原樣；測試通過後，要取代原函式必須先經使用者同意。
   — 來源：2026-10-23 使用者裁示。

7. **宣稱某功能「修復」「驗證通過」之前，要有遊戲畫面上的實際狀態證據**（文字、數值、狀態標記），不能只憑 `pic_click(...) Found`／點擊成功的 log 就下結論。`Found` 只證明「畫面上比對到那張圖、點擊動作有執行」，**不證明點擊真的觸發了預期的遊戲行為**（例如購買完成、任務達成、狀態轉換、`LimitEvent` 真的拿到獎勵）。沒有等效截圖／畫面證據時，只能寫「log 顯示流程走完，結果未確認」，不能升級成「已驗證」「修復成功」。
   — 來源：2026-09-08 Nikke 專案教訓（憑 `Found` log 就宣稱「Buy 系列全部成功」，被使用者當場糾正，回頭查證只有一半有實際截圖佐證），完整判準已寫入 `commands/game-shared-change-guard.md` §C，跨全部遊戲腳本適用，GF2 沒有例外。

8. **`method="wait"` 的 `pic_click` Failed 都是真的問題，不是雜訊，禁止改成 `method="exist"` 迴避**
   `wait` 是流程作者認定「一定會發生」的確定連續步驟才會用的方法（相對於 `exist` 這種本來就允許找不到、用來做分支判斷的用法）。任何 `[pic_click][wait] Failed` 代表流程本身跟畫面實際狀態對不上，必須查根因、補判斷邏輯，讓 Failed 趨零——**不允許直接把它改成 `method="exist"`**，那只是讓「找不到」不再被記成失敗，問題還在，只是不報而已，是自欺欺人的做法。
   每次查 log 時，把新出現的 Failed 事件記進 `runtime/wait-click-fails.md`（含位置、log 前後文、截圖根因判讀、處理狀態），這是逐步累積的長期追蹤清單，不是一次性任務。
   — 來源：2026-09-09 使用者定調。

10. **實際動手修改／改良 GF2 的函式或樣板圖之前，先讀 `game-fix` skill（`/game-fix`）的修改規範**（2026-10-25 補入口指標；2026-11-02 專案 sikulix-maintain-method 轉為 skill `skills/game-fix/`，以下路徑從 workflow-backup 根目錄起算）。
    - 逐條核對表：`C:\ClaudeCode\workflow-backup\commands\sikulix-maintain-checklist.md`（11 組，不是只看有印象的幾條）
    - 預設修函式流程：`skills/game-fix/SKILL.md`
    - known-good 快照：`skills/game-fix/references/sop-known-good-snapshot.md`
    - 執行驗證 SOP：`skills/game-fix/references/sop-run-validate.md`
    - **優先序：本頁規則 6（現在沒有 git，改手動複製備份）與規則 9（未經使用者允許不改程式碼，試驗另建函式）優先於 `sop-default-fix-flow` 的 git 快照／直接改函式／toggle 步驟。**


11. **MissionPVP 的 OCS 掃描標準（領域規則，使用者 2026-11-05）**：實兵演練每場先掃左邊第一位、不合格再掃第二位，戰力 ≤20000 才打（第二位標準「跟第一位一樣」），兩位都不合格才刷新列表。使用者明說「想不到方法判斷『今天兩場有沒有打完』，就先不做了」→ 不要為「沒打滿兩場」改完成檔邏輯。來源：`items/done-missionpvp-ocs-scan-second-slot-1105.md`。

12. **已裁示「不改、有再發生再開案」的現象（不要因為在 log 看到就動手）**（使用者 2026-11-11 `--all` 階段 B）：①`BackTitle()`／`GetRewardClick()` 的 `sec=0` 呼叫鏈＝預防性觀察，出現實際失敗才重新開案（`items/done-sec0-exist-audit-pointer.md`）；②遠端桌面錯誤對話框蓋住遊戲 PC 畫面（`items/done-remote-desktop-error-dialog-covers-screen-1005.md`）＝不動程式，看到 Fail 截圖順便記有沒有該對話框；③F10 0913 hang、F11 0930 4 小時靜默 hang＝「無再現，封存」，再發生重新開案（`items/done-f10-*`、`done-f11-*`）。
13. **PAGE-based FLOW/STATE（`common.run_flow()`＋`detect_stage()`）寫 check 的規則（領域規則，2026-09-18 使用者定方向、PokeCard 實戰經驗）**：①check 圖借用 action 自己已用的「到達確認」判準，不另選語意相近的圖；②負向／不存在不能當 check（「找不到」在不相干畫面也為 true），沒有正向完成標記時 check 寫死 `False`、完成判斷放進 action；③`GF2.py` 的 `BackTitle()`／`GetRewardClick()` 恆回傳 `None`，不能用 `and` 串進 action lambda。來源：`items/done-market-weekfree-flow-check-regression-fix.md`。
---

## 4. 收工前

- 有進度 → 更新 `../STATE.md`，新 finding/待辦另建 `../items/done-*.md` 或 `../items/todo-*.md`（見 `STATE.md`「新項目如何記錄」）
- 這個 session 做了什麼 → append `../runtime/PROCESS_LOG.md`
- 踩到新的雷 → 寫進 `PROJECT.md` 的「已知陷阱」
- 使用者講了新需求 → verbatim append `../USER-PROMPT.md`
