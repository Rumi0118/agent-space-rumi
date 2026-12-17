# game-fix：擬修法時漏掉規則 18（多步驟函式轉 state flow），構想只寫「用 XxxNew 實作」（2026-12-06）

> 與同日 `todo-single-run-toggle-left-in-production-file-evening-run-lost-20261206.md`（單跑開關殘留）是兩個獨立問題，不合併。
> 與 12-01 使用者「怎麼改game-fix你才會聽話」同一類：規則已寫進 SKILL，卻沒有被我在動手前對到。

## 使用者說法（2026-12-06 20:40）
- 「這種流程類的不是說要用 STATE FLOW 處理嗎？／沒有這麼規劃嗎／為什麼？」
- 「把這個漏掉的問題也要記錄到 game-fix 做成 item／避免下次再犯一樣的錯／不要再漏掉了」
- 「你一下子這邊搞錯那邊漏掉／請小心謹慎規劃寫入」
- 既有規則出處：規則 18（SKILL.md 規則清單第 18 條）；2026-12-01 使用者：「game-fix有要求要改成state flow，怎麼改game-fix你才會聽話」；2026-11-22 使用者原話：「就是把一些步驟都改成用 state flow 下去跑」（`history/requirements-raw.md` 571–575、430）。

## 症狀（證據）
1. nikke item `todo-2026-12-06-launcher-logging-in-state-falls-into-reboot-branch.md` 初版「構想」第 3 條只寫「用 `XxxNew` 實作，單跑最後交付版本（規則 6、7）」，沒有 state flow（該 item 文末「更正」第 4 點已記）。這是使用者問了才補上的。
2. 同日另外兩個 nikke item 的全文沒有 `FLOW`／`run_flow`／`state flow` 字樣（Grep `todo-2026-12-0[56]*.md`，只有 12-05 的三個與 launcher item 命中；`todo-2026-12-06-entergame-gray-crd-idle-loop.md`、`todo-2026-12-06-reboot-clicks-on-local-desktop.md` 都沒有）：
   - gray-crd item 對應已接線的 `RemotePrepRecoverNew`（utility.py:131，一般程式碼，Nikke.py:159 呼叫）。
   - reboot-clicks item 對應已接線的 `RebootRemoteByChromeNew`（utility.py:183，`for attempt in range(3)` 迴圈，RemoteReboot.py:33 呼叫），不是 `run_flow`。
3. 目前 `EnterGame` launcher 這段（Nikke.py 約 146–180）仍是 while＋if/elif，沒有狀態可回頭。

## 根因（原始碼／文件實證）
1. 規則 18 只在 SKILL.md 規則清單（第 18 條）。SKILL.md「流程」表的步驟只有 0、4、6、6A、7、8、9、10，沒有任何一列會讓執行者在「設計改動」時走到規則 18；只要照流程表一步步做，就不會碰到它。
2. `--all` 階段 C 寫的是「每一條都從上面『流程』的步驟 0 走到步驟 10」，一樣不經過規則清單。
3. 歷史：2026-11-22 使用者因 simply-check 無出處而刪掉流程表步驟 3 的「（state flow 版）」括號（requirements-raw 322），12-01 使用者才把它寫成硬規則 18。規則升格後沒有同時在流程裡留下被執行到的位置，12-01 當天的症狀（「寫了不聽話」）因此會重演。
4. 我這次的做法（我自己的說明，不是 log 證據）：寫構想時只對照規則 10（逾時重試）與 `/initiative`，沒有把規則清單從頭到尾對一次。

## 影響
- 12-06 的三個 nikke 修法有兩個已經是一般程式碼並接上線（`RemotePrepRecoverNew`、`RebootRemoteByChromeNew`），之後還要再轉一次 state flow（規則 6、18）。
- 使用者要為同一條規則再提醒一次，第二次重複（12-01、12-06）。

## 構想（每條附出處，指不出出處的不寫，規則 15）
1. **本輪立即做（不改規則）**：把 12-06 的三個 nikke item 的構想逐條對一次規則 6、7、10、18，缺的補進去。launcher item 已補第 3 條。出處：規則 18、使用者 12-01 原話。
2. **已接線的兩個函式要併入 state flow**：`RemotePrepRecoverNew`、`RebootRemoteByChromeNew` 併進 launcher item 的 `EnterGameLauncherNew`（第一個狀態「遠端就緒」含 RemotePrep 與重連；重開機當作最後一個有證據才進入的狀態），不再各自一般程式碼。出處：規則 18「動到的多步驟函式」、規則 6「另建 XxxNew」。
3. **流程缺口（要使用者裁示，依規則 12 放結尾問）**：在 SKILL.md「流程」表加一個指向規則 18 的位置，讓照流程表做事時一定會走到。建議做法：只加指向（例如「設計改動時，多步驟函式依規則 18」），不加新限制、不加新門檻、不加「沒轉不算完成」之類（那些在 CHANGELOG 第 120 行已因無出處被 simply-check 刪過）。出處：使用者 12-01「怎麼改game-fix你才會聽話」。是否採用、放在哪一列，由使用者決定；SKILL／SPEC 的修改需使用者許可，未問前不動。

## 待查（我自己補）
- `LauncherUpdateNew`（Nikke.py:113–117）用了 `run_flow`，但兩個 `check` 都是 `lambda: False`，等於依序執行兩個動作。這算不算規則 18 要的 state flow，要看 `common.run_flow` 的實際行為與 `references/fix-flow-details.md` 的寫法；查完把結論補在這裡，不提早下判斷。
- 查 `common.run_flow` 與 fix-flow-details 範例，確認 launcher item 的 FLOW 每個 `check` 要檢查什麼畫面。

## 2026-12-07 待查結果（第一條）
- `common.run_flow`（common.py:748）：先 `detect_stage(FLOW)` 看 `check`；找不到（`idx == -1`）就呼叫 `recover()` 再偵測，仍找不到就 `range(0, len(FLOW))` 從步驟 0 依序跑 `action`，任一回 False 就整個回 False。
- 所以 `LauncherUpdateNew`（Nikke.py:113–117）兩個 `check` 都是 `lambda: False`、`recover` 是 no-op，實際行為＝依序執行 `ClickUpdate`→`WaitDone`，沒有「判斷目前在哪個畫面」的作用。這是事實記錄；算不算規則 18 要的 state flow，是 Nikke 專案該函式的歸屬問題，不在本 item 下判斷。
- 第二條（`fix-flow-details.md` 對 `check` 的寫法）：該檔只有第 11 行一句「拆步驟…組成 FLOW」，沒有 `check` 要檢查什麼畫面的說明。launcher item 的 FLOW 每個 `check` 要看哪張畫面，要由 Nikke 該 item 實作時依實際畫面決定，本 item 不另定。
- 構想 1、2 是 Nikke 三個 item 與 launcher 函式的實作，歸 Nikke 專案處理（規則 2）；本 item 已完成的只有構想 3。

## 狀態
- 2026-12-06 記錄。構想 1 已部分完成（launcher item），2 隨 launcher item 實作。
- 構想 3：使用者 2026-12-06 答 AskUserQuestion「加指向（建議）」；已在 SKILL.md 流程表加第 3 列（只指向規則 18，無新限制）。本 item 其餘部分未修，不標已修復；第 3 列要等下次 game-fix 實際走到才算有效。
- simply-check 2026-12-06：yes（SKILL.md:24/27/34、SPEC:22,31、使用者原話 12-01、11-22）。

## 2026-12-08 再次漏做（構想 3 的指向沒擋住）
使用者：「如果是 game-fix 漏做再幫我記錄到 game-fix item 修改機制」。

- 事實：ankulua-gf 12-06 的 `GFExitGameNew` 沒轉 state flow 就接進主流程，12-08 使用者問了才查出（ankulua-gf `items/todo-exitgamenew-livingroomgo-not-state-flow-1208.md`）。`GFLivingRoomGo` 也只換了部分段落。
- 成因（我自己的說明，不是 log 證據）：`GFExitGameNew` 是複製舊 `GFExitGame` 再加一個白圖分支，我當成小改動，沒有判斷它是不是多步驟函式，舊結構就照抄過去。
- 缺口：流程表第 3 列只寫「依規則 18」，做沒做、哪幾支要轉，過程中沒有留下任何看得到的東西。

### 機制修改構想（下一輪裁示，未改 SKILL）
在流程表第 3 列（設計階段、寫程式之前）要求：把本次動到的函式逐支列進 item，多步驟的直接寫出 FLOW 狀態表（name／check／action），程式照表寫。複製舊函式做 `XxxNew` 也算動到。
出處：使用者 12-06「避免下次再犯一樣的錯／不要再漏掉了」、規則 18、`/initiative`「在前期把流程做對，不要事後補救」。
註：「逐支列出＋FLOW 狀態表」這個形式是 agent 的設計，使用者原話只要求修改機制、不要再漏；提問時照實說明。
simply-check 2026-12-08：simply-1 | yes（SKILL.md:12,27,34,35,44、initiative.md:7、使用者 12-06／12-08 原話）。

2026-12-08：使用者要求另立 item 供 game-fix 審核 → `todo-review-state-flow-miss-mechanism-20261208.md`，上面「機制修改構想」以該 item 為準。

## 2026-12-11 移交（`/game-fix --all game-fix`）
- 構想 1、2 歸 Nikke（規則 2）：`LauncherUpdateNew` 的 `check` 全為 `lambda: False` 已寫入 nikke `items/todo-2026-12-03-launcher-update-button-reboot-loop.md`；launcher logging-in item 本來就在 nikke。本 item 留的只有構想 3（機制），併入 `todo-review-state-flow-miss-mechanism-20261208.md`，12-11 已加 script 檢查。

## 2026-12-11 結案（第 4 次 `/game-fix --all game-fix`）
- 機制已在位：`work-script\sikulix-flow-check\flow-check.ps1` 存在，game-fix SKILL 流程表第 3 列已寫「寫程式前先跑 flow-check.ps1」，出處為使用者答 AskUserQuestion「加script檢查」（12-11）。本 item 要的「機制，不要再漏」已完成。
- 本輪沒有新增或修改任何多步驟函式，flow-check 的實際輸出留待 `/game-fix` 下次動多步驟函式時由流程第 3 列自然產生，這屬於流程使用，不是本 item 的未完成項。
