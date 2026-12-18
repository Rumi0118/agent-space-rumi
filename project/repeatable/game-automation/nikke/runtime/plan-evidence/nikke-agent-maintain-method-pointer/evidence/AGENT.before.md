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
   —— 但**它的架構數字已過期**，衝突時以 `llm-wiki/wiki/game-automation-system.md` 為準（使用者 2026-08-29 裁決）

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

semaphore 檢查：`Test-Path "<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\RemoteRun_lock.txt"`

---

## 3. 硬性規則（違反會出事）

1. **禁止 `git add -A` / `git add .`**
   work-tree 是活的遊戲資料夾，`git status` 永遠有一堆無關變更（別的遊戲的圖、`utility$py.class` 等）。只 add 本次真正改到的檔案。

2. **`Nikke.py` 檔尾的任務切換註解區塊不要「修正」**
   `#GetDailyMission()` / `#Balalink()` / `#MissionSpe()` / `#exit(0)` 那一段是使用者手動註解切換今天只跑某一項用的，git diff 顯示它變動是**正常的**，不是資料損毀。

3. **`pic_click()` 是唯一點擊入口**
   舊一代 `WaitClickRandom` / `ExistClickRandom` 等已於 2026-07-20 全數刪除，`Nikke.py` 內**已無本地重複定義**（2026-08-29 源碼複查確認）。生產腳本**不准寫死** `click(Location(x,y))`——`pic_click` 是在比對到的區域內隨機取點。

4. **不要用即時探測腳本連遠端驗證**
   semaphore 只保護「誰在操控畫面」，不保護「同時寫檔到 Detail 資料夾」。正確驗證方式：部署後被動等真實排程跑，事後查 log（見 `Skill("game-sikulix-run-validate")`）。

5. **`common.py` 是四支腳本共用的**
   改它會影響 GF2 / PokeCard / GF。本專案內只讀不改；要改先升級到全系統層。
   熱編輯 `common.py` 會讓 24hr 常駐行程一次性 crash（記憶體裡是舊版），watchdog 會自動復原，但要主動查一輪 log。

6. **改動要 commit / push 前先問使用者。**（2026-10-23 起遊戲 repo 已無 `.git`，見規則 9。）

9. **現在沒有 git（2026-10-23 使用者裁示）**
   遊戲 repo `Sikulix-new` 與 `<CLAUDECODE-ROOT>` 的 `.git` 都已被使用者刪除（`workflow-backup` 的 `.git` 仍在，只做備份、不 push）。遊戲腳本沒有 `git diff`／`git checkout` 可回復，任何誤改都只能靠 `known-good.ps1` 快照；不要再假設可以用 git 看差異或還原。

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

---

## 4. 收工前

- 有進度 → 在 `../items/` 新建或更新對應 `done-*.md`/`todo-*.md`，並更新 `../STATE.md` 的索引表（2026-09-17 起取代舊 `runtime/RESUME.md` 的角色）
- 這個 session 做了什麼 → append `../runtime/PROCESS_LOG.md`（維持原位不變，跟 `items/` 的「現況」視角不同，是「時間順序上發生過什麼」）
- 踩到新的雷 → 寫進 `PROJECT.md` 的「已知陷阱」
- 使用者講了新需求 → verbatim append `../USER-PROMPT.md`（2026-09-17 起取代舊 `requirements-raw.md`）
- 函式有增刪／搬移 → `PROJECT.md` §3 CODE INDEX **整表重生**，不要手改個別行號
