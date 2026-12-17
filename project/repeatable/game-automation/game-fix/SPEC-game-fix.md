# SPEC — /game-fix 規格

> 範圍：只寫 `/game-fix`（修／改良 Nikke／GF2／PokeCard／ankulua-gf 函式的標準流程）。`/game-log-review` 見 `SPEC-game-log-review.md`；專案目的、檔案地圖、共通維護慣例見 `SPEC.md`。
> 整理日期：2026-11-22。使用者原話見 `skills/game-fix/history/requirements-raw.md`、本專案 `USER-PROMPT.md`。

## 1. 最基礎運作想法

每天排程的正式流程能進行是一切前提；測試不得影響每天排程；正式執行環境只留最後做法（SKILL.md 開頭，使用者 2026-11-22 原話在該處）。

## 1.5 積極度通則

通則本文在 slash command `/initiative`（`commands/initiative.md`），SKILL.md「積極度通則」只連結過去讀：卡關自己查證、補資訊、給建議，不放過不草草結案；規則沒涵蓋的情況照此判斷；每次 `AskUserQuestion` 提問前與收尾前自檢有無只記錄或放過而未解決的卡關點。出處：使用者 2026-11-22 原話（requirements-raw.md 530-538 行）；「每次提問前」時點為 2026-12-01 三句原話（requirements-raw.md 584-588 行）。

## 2. 規則總表（SKILL.md「硬性規則」，編號沿用 SKILL.md，缺 5、9、14、17：5、9 為歷史刪除，14 併入 8(c)、17 併入 13，2026-12-01 使用者裁示）

| # | 規則重點 | 出處（使用者原話所在） |
|---|---|---|
| 1 | 每個 pattern 要能回指原始碼位置與真實 log／截圖；純推測不寫 | requirements-raw.md |
| 2 | 不越權改其他專案；掃描到歸屬其他專案的 item，搬到負責專案的 `items/`。game-fix 專案的 `items/` 只放 game-fix 機制本身的 item；修改遊戲內容的 item 一律放到各遊戲專案的 `items/`，由各專案處理 | requirements-raw.md、2026-12-01、2026-12-13 |
| 3 | `common.py` 四支共用，動之前要先取得使用者裁示 | 2026-11-22 裁示，requirements-raw.md |
| 4 | 動手前先讀 `Skill("game-sikulix-index")` | requirements-raw.md |
| 6 | 下 `/game-fix` 即授權改碼（不改時使用者用 `/game-log-review`）；試新點子另建 `XxxNew`；`XxxNew` 實跑成功直接接進主流程不再問；轉 state flow 也是另建 `XxxNew`；上實機與接入前的檢查見 §3 流程行 | 2026-10-22、2026-11-16、2026-12-01、2026-12-09 |
| 7 | 不說「已修復」除非 live 實跑看到確認事件；**確認事件必須來自最後交付的那一版**，之後改過碼要再單跑；新增或修改「已完成／略過／沒得做」的判斷時，該略過的會略過、不該略過的不會略過，兩邊都要有證據 | 2026-11-22「game-fix 裡面應該要有要求這樣做」、2026-12-12 |
| 8 | 收尾清理：(a) java 自己處理（修的當下排程已排好的預期必卡住舊版輪次，結束其等鎖行程）；(b) 舊版／舊圖／用不到的檔先複製到 `\\192.168.14.14\OldData` 核對後才刪；(c) 沒有 `ExitAPP()` 就不能放鎖 | 2026-08-23、2026-11-01、2026-11-09、2026-11-22、2026-12-02（requirements-raw.md 595-598） |
| 10 | 逾時只能重試不能跳過；跳出的依據必須是「確實沒辦法完成」的證據，不能用嘗試次數規定；把跳過改成重試時，迴圈要保有「卡住一定時間 → ExitAPP 重開再繼續」的出口，且不被內層計時重設而失效 | 2026-11-12、2026-10-03、2026-12-04、2026-12-11 |
| 11 | `XxxNew` 接入後進觀察期：連續 5 個排程日（週／月功能連續 2 次）看到確認事件，才舊版移除、新函式正名、測試內容拿掉 | 2026-11-16；`--all` 階段 A 以 work-script/sikulix-observation-check/observation-check.ps1 掃每日功能的觀察天數（2026-12-11 使用者：「想辦法用script檢查來解決」） |
| 12 | 要使用者裁決的事只在開頭或結尾集中問，中途不問，用 `AskUserQuestion`，口語化；**每次只問一個事件，一條一條分開問**；**問之前先查過往記錄與現況，附建議，不草草結案** | 2026-11-17、2026-11-22 |
| 13 | 規則、判斷、裁示只記專案常駐文件，不寫進 `.py` 備註；修完／查完的運作細節同樣整理進常駐文件，不能只存 item；處理某功能時發現 SPEC 或使用者指示散在多處，就在這一次一併整理進常駐文件 | 2026-11-21、2026-11-22、2026-11-27（requirements-raw.md 568-569）、2026-12-13 |
| 15 | 給修法或方案時，每個限制、門檻、條件都要有出處，指不出來的刪掉 | 2026-11-24 |
| 16 | 最後結案報告要特別為該專案改善效率的 item 整理成效 | 2026-11-24，requirements-raw.md 558 |
| 18 | 動到的多步驟函式一律轉成 state flow（FLOW＋recover，`common.run_flow`） | 2026-12-01，requirements-raw.md 571-573；做法 2026-11-22 原話 430 |
| 19 | `force break`／放棄出口若讓完成檔不建立或當天內容整輪重跑，視同逾時跳過，依規則 10 處理 | 2026-12-02，requirements-raw.md 590-593 |

## 3. 流程（SKILL.md 流程表）

0 known-good 快照 → 1 開頭先跑 `/game-log-review`（2026-12-11 使用者要求） → 3 改完程式後跑 `work-script/sikulix-flow-check/flow-check.ps1`（2026-12-11 使用者答「加script檢查」），flow-check、`/initiative` 自檢、simply-check 三者都在上實機前完成（含改已接入的函式），simply-check 回答行記在該遊戲 item 尾端再單跑（2026-12-06、2026-12-11）；加前置或復原時先判斷屬遠端機層還是某遊戲層，遠端機層接在共用入口（`OpenRemote`／`RunCMD`），不接在出事的那支腳本（2026-12-14，requirements-raw.md 2026-12-14 節） → 4 單跑該函式 → 6 沒成功回 3 改、再跑 4，自己迴圈到實跑成功 → 6A 重複片段檢查 → 7 跑完 `ExitAPP()`（依規則 8(c)）→ 8 拿掉測試碼 → 9 清測試截圖與測試在遠端機開出的東西（2026-12-02「這個不應該殘留／Game-fix應該有要求處理乾淨」，requirements-raw.md 2026-12-02「遠端殘留」節）→ 10 不談 git／commit。

ankulua-gf（Lua）：SikuliX 寫法的步驟照 `skills/game-fix/references/sop-ankulua.md` 對照做；指令裡 `gf`、`ankulua` 指 `ankulua-gf`、`gf2` 指 GF2（requirements-raw.md 2026-12-04～05「Ankulua 納入」節）。開跑前取鎖用 `work-script/sikulix-lock-holder/hold-lock.ps1`（§4 第 4 項；手動建的鎖會被 game-scheduler 清掉，2026-12-04 21:43:36 實測）。

`--all` 模式：只處理對話串正在處理的那一個專案（item 涵蓋多專案時只處理屬於該專案的部分）；A 盤點（開頭先跑 `work-script/sikulix-observation-check/observation-check.ps1`，2026-12-11；item 卡在資訊不足不得放過，要自己補足資訊）→ B 一口氣裁示 → C 一次一條串行處理 → 收尾總表。限制：留在本輪的 item 不得不動（效力一輪）；連續失敗 3 輪要換解法；`ankulua-gf`、`game-scheduler` 也在範圍內。

## 4. 完成標準（「game-fix 修改完才算完成」）

使用者 2026-11-22：「Game-fix修改過後還需要通過 /simply-check 才能算完成」。檢查項目：

使用者 2026-11-22 原話：「前面我的要求幫我整理一個 game-fix-maintain-check 的的檢查，第一項先是已經有寫在專案的通過simply-check檢查，然後第三個要檢查結束要放鎖，第二個檢查結束要exitApp」；第 4 項：「也加到檢查」。2026-11-22 又裁示：「把 game-fix-maintain-check 刪除／把該規定的事項記錄到SPEC」——獨立指令已刪（封存在 `\\192.168.14.14\OldData\commands-retired\`），四項改以本節為準。

1. 已通過 `/simply-check game-fix`
2. 結束有 `ExitAPP()`
3. 結束有放鎖
4. 開跑前有取鎖

## 5. 現況與已知落差（校對時優先看這裡）

- **simply-check 第 5 輪 FAIL 的 13 項＋game-log-review 項已逐項處理完（2026-11-22）**：無原話的整段已搬到 `runtime/PROCESS_LOG.md`（或 nikke 專案 `runtime/limited-event-recapture-SOP.md`），老 skill 已刪並封存。`/simply-check game-fix` 已通過（2026-12-01 規則整併後複驗）；各輪結果記在 `items/todo-simply-check-not-passed-20261122.md`。

## 6. 校對方式

逐條對照第 2 節「出處」欄去 requirements-raw.md 找原話；找不到＝該條應刪或補原話。要驗整體就逐項回答第 4 節四項。
