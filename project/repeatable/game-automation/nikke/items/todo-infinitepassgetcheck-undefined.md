# F2 — `InfinitePassGetCheck()` 從未定義

**狀態**：待辦（defer，使用者 2026-08-29 裁示先記錄不修）
**發現日期**：2026-08-29

## 內容（原 `RESUME.md` F2 逐字保留）

`Nikke.py:246`：**`InfinitePassGetCheck()` 從未定義**（`Nikke.py` + `common.py` 全域搜尋皆無）→ 走到就 `NameError`。觸發條件：245 行 `while not exists("1734404442516.png", 5)` 成立時才進迴圈，所以平常找得到圖就不會爆（近 9 天 0 Exception 佐證）；但它正好在「畫面異常需要復原」時才觸發。

**disposition**：defer（使用者 2026-08-29：先記錄不修）

## 2026-10-06 追加：首次在真實排程觸發（`/game-log-review nikke` 例行檢查）

**10-05 07:20:08**（`Nikke_2026-10-05_Log.txt`，run#1）：`Exception_Exception Error: global name 'InfinitePassGetCheck' is not defined`，緊接 `07:20:08 RemoteRun_lock.txt deleted.`（`finally` 釋放鎖），**沒有 `Nikke_End`**。這是本專案 08-20 起第一次因為這個項目造成的 Exception，**與上方原始預測完全吻合**：

1. `InfiniteEnter()`（`Nikke.py:224-240`）連續 11 輪（`tmp>10`）每輪 4 張導覽圖全部 wait Failed（07:04:59 起，約 15 分鐘），`07:20:01 InfinitePass_enter fail` 後 `break`
2. `InfinitePass()`（`:242-247`）接著 `while (not exists("1734404442516.png",5))` 成立 → 呼叫 `InfinitePassGetCheck()` → `NameError`
3. 例外被 `Nikke.py:1324` 的 `except Exception` 攔到並寫 log，`finally` 釋放鎖，run 結束
4. 排程器 07:24:40 重跑（等了 1 小時 12 分的 semaphore，08:37:02 才拿到鎖），run#2 完整跑完 10:38:17；`InfinitePass` 本身在 run#2 與之後的 run 都正常（`enter check` 都有）

**代價**：run#1 從 04:07:58 跑到 07:20:08（約 3 小時 12 分），`InfinitePass` 之後的 `ExitAPP`／`Balalink`／`CheckDailyFinish`／`Nikke_End` 沒有跑到，被整輪重跑（約 2 小時 1 分）取代。

**`InfiniteEnter` 為什麼 11 輪都失敗**：4 張取樣截圖（07:05:13、07:13:51、07:19:00、07:19:29）全部顯示 Windows「遠端桌面連線」錯誤對話框蓋在遊戲畫面上，細節與時間線見 [[todo-2026-10-05-remote-desktop-error-dialog-covering-game-screen]]（獨立項目，那個問題與本項目的 `NameError` 是兩件事：對話框是觸發情境，`NameError` 是程式碼缺陷）。

**disposition**：維持 defer（使用者 2026-08-29 的裁示沒有被我改動）；但「平常找得到圖就不會爆」這個前提已被一次真實事故打破，**是否現在處理由使用者決定**。可能的方向（僅列選項）：定義 `InfinitePassGetCheck()`、或在 `InfiniteEnter()` 失敗（`:236-238`）時直接回傳失敗讓 `InfinitePass()` 提早離開而不是繼續往下走，兩者都需要先確認「`InfiniteEnter` 失敗後該怎麼收尾」的預期行為（例如是否仍要執行 `Balalink()`），**這部分沒有決定依據，不能自行假設**。


## 2026-10-23 追加（/game-log-review nikke，第二次真實觸發）
**事實**
- 10-23 04:04 run 的主 log 在 07:22:19 再次出現 `Exception Error`：`InfinitePassGetCheck` NameError（同 10-05）。之前 `InfiniteEnter` 連續失敗 7+ 圈（Failed：`1780481418063`／`1734403825996`／`1734403843576`／`1743134065643`／`1780481669791`）。
- 該 run 無 `Nikke_End`；scheduler log 07:26:42 `Nikke finished (PID=15336)` 並重新 `Triggered`（19988），下一輪才續跑。
- 原始碼未改（本次 review 不動手）。
**不能說**
- `InfiniteEnter` 為何連續失敗未判定（本次未開該段截圖比對成因）；NameError 與 InfiniteEnter 失敗的因果未判定。
**待裁示**
- 是否修正 `InfinitePassGetCheck` 未定義（已二度觸發、每次耗掉一輪 run）；是否為 `InfiniteEnter` 失敗另開 item。

## 2026-11-09 /game-log-review nikke 追加（交叉記錄）
**事實**：11-09 早上 InfinitePass 相關 Failed ×3（未開截圖）。是否屬本 item 症狀未查。**待裁示**：無。

## 2026-11-17 追加（使用者問「20:11 那輪為什麼沒結束」，第三次真實觸發）
**事實**
- 11-16 20:11:23 起的那輪：21:49:20 `InfinitePass_Start` → `InfiniteEnter` 連續 11 圈，每圈 4～5 張導覽圖全部 wait Failed（`1780481418063`、`1734403825996`、`1734403843576`、`1743134065643`、`1780481669791`），約 17 分鐘 → 22:06:35 `InfinitePass_enter fail` → 22:06:42 `Exception Error: global name 'InfinitePassGetCheck' is not defined` → 同秒 `RemoteRun_lock.txt deleted.`，無 `Nikke_End`。
- 22:10:11 排程器重跑新一輪（無 `Nikke_Start` 對應的前輪結束），該輪 00:23 的 `InfinitePass` 正常（`enter check`），00:53:02 `Nikke_End`。
- 失敗期間截圖 `220520_P(1780481418063.png`：遊戲在大廳，右上角有「DARK MONK PASS」橫幅與「即將開放……」提示；畫面上沒有 Windows 對話框蓋住（與 10-05 不同）。
- 原始碼 `Nikke.py:274` 仍呼叫未定義的 `InfinitePassGetCheck()`；11-14、11-15 快照同。
**代價**：被中斷的輪跑到 22:06（約 1h55m），`InfinitePass` 之後的 `ExitAPP`／`Balalink`／`Nikke_End` 沒跑，由 22:10～00:53 的整輪重跑取代（約 2h43m）。
**不能說**
- 為什麼這次 `InfiniteEnter` 全失敗但 00:23 成功：只看了 1 張截圖，橫幅狀態（新賽季／即將開放）是否為原因未判定，未比對成功那次的畫面。
- NameError 與 `InfiniteEnter` 失敗是兩件事，分開處理。
**待裁示**：已三度觸發、每次多耗約 2 小時（見長期加速 item 候選 4）。是否現在補上 `InfinitePassGetCheck` 的處理（規則 10：此處 timeout 後的出口目前是崩潰而非復原重試）；`InfiniteEnter` 入口圖失敗另開 item 查成因。

## 裁示結果（2026-11-17）
使用者：「都先記錄成 item」。依此：本條維持 defer，不改程式碼；入口圖整批失敗另開 [[todo-2026-11-16-infiniteenter-all-images-failed]]。上一節的 `待裁示` 標為已裁示（僅記錄）。

## 裁示結果（2026-11-17 第二次）
使用者：「把它排最優先修復」。依此：本 item 由 defer 改為**最優先修復**（`/game-fix` 排序第一，高於其餘 item）；原因：已三度觸發、每次整輪多耗約 2 小時。修法（失敗後的出口該做什麼）見下一節裁示；入口圖整批失敗的成因仍在 [[todo-2026-11-16-infiniteenter-all-images-failed]]，兩件事分開。

## 裁示結果（2026-11-17 第三次，修法）
使用者（回答「進不去該怎麼收尾」）：「先讓它不要當掉，後面再想辦法接著把它修好能成功點擊完成」。依此：**第一階段只止崩潰**——InfiniteEnter 失敗後不再呼叫未定義函式，記失敗後 BackTitle 離開 InfinitePass、讓整輪繼續（Balalink 等不再被整輪重跑取代）。這是使用者明確裁示的暫時放棄（規則 10 的「使用者明確裁示該處可放棄」例外，僅限第一階段）；**第二階段**（進不去時復原重試至能點擊完成）仍開著，入口整批失敗的成因查證見 [[todo-2026-11-16-infiniteenter-all-images-failed]]，第一階段完成不代表本 item 結案。

## 修法進度（2026-11-17 02:15，/game-fix --all 階段 C）
**已改（尚未 live 驗證）**：`Nikke.py` `InfinitePass()` 在 `InfiniteEnter()` 之後加早退：進入確認圖 `1734404442516.png` 5 秒內找不到 → `savelog 'enter fail leave'`、`BackTitle()`、`return`（第一階段，使用者明確裁示的暫時放棄，規則 10 例外）。known-good 快照：`D:\GameKnownGood\Nikke\2026-11-17_0134`（以 11-16 全程 Nikke_End 00:53:02 為依據，`-Force`）。
**Stage 1 單跑（模擬進入失敗，#TMP 換成不存在的圖）沒有拿到結果**：01:38 起跑，`BackTitle()` 時遊戲已被上一輪 ExitAPP 關掉，啟動器的 `RunCMD` 每 80 秒失敗（01:41～02:09 連續 `RunCMD Fail`），01:58 `EnterGame RebootRemote Fail`；截圖 `015945_RebootRemoteByC.png` 顯示遠端桌面當下有人在用（另一個 Claude 視窗），沒有遠端 CMD 視窗。測試被這個已知依賴（見 game-sikulix-index「RunCMD 依賴遠端 CMD 視窗」）卡住，與本次改動無關。
**收拾**：02:10 我自己停掉測試的 java（PID 2300）並刪掉自己的 `RemoteRun_lock.txt`（佔鎖 01:38～02:10 約 32 分鐘）；`#TMP` 已全部還原，`grep "#TMP"` 無輸出；真正的修法行保留。
**不能說**：新早退分支是否實際可跑、是否仍有別處 NameError（`while` 內的 `InfinitePassGetCheck()` 仍在，只是被早退擋在前面）——都沒有 live 證據；不能說已修復。
**待處理（需使用者）**：實跑需要遠端機可用：遠端 CMD 視窗要先開好、且遠端桌面當下沒人在用；或使用者接受「不 live 單跑，等下一次排程自然驗證」。

## 2026-11-17 /game-log-review 追加（11-17 04:07 排程輪）
**事實**：`Nikke_2026-11-17_Log.txt` 04:07:06 `Nikke_Start`～06:25:37 `Nikke_End`（乾淨，無 Exception、無 RebootRemote、無 RunCMD Fail）。`InfinitePass` 06:00:08 起：06:00:52 `enter check`、06:01:33 `check sign`；第二次 `Infinite Enter` 06:01:44 後 `1734403843576`／`1743134065643`／`1780481669791` Failed（06:02:53～06:03:15），06:03:56 再進入、06:04:29 `enter check` 成功，沒有 `enter fail leave`。
**不能說**：新早退分支**沒有被執行到**（入口最終都成功），所以失敗分支仍無 live 證據；正常路徑有走過一次（`enter check`、`ExitAPP_Start` 06:06:36 接續），可當正常路徑回歸的一次佐證，但這是 02:15 修改後的第一次排程輪、單次，不足以說已修復。
**待裁示**：無（仍待失敗分支實際觸發或單跑）。遠端機 04:07 起可啟動遊戲，02:11 的 RunCMD 阻塞已不存在。

## 裁示結果（2026-11-17 11:15，第二階段方向）
使用者：「InfinitePass 要先確定有沒有登入，沒有登入怎麼點都沒有意義」。依此：第二階段（進不去時復原重試至能點擊完成）的第一步要改成**先判定登入狀態**，未登入就先登入、不是一直點導航圖重試。
**現況事實（讀 Nikke.py 251–299）**：`InfiniteEnter()` 只會連點導航圖 11 圈（每圈 `BackTitle()`＋5 張圖 wait），完全沒有登入判斷；`InfinitePass()` 內唯一與登入有關的是 `while` 迴圈裡的 `savelog 'check login'`／`'login not found'`，只印 log、沒有任何登入動作，而且該迴圈目前被 11-17 的早退擋在前面、迴圈內 `InfinitePassGetCheck()` 仍未定義。`1734404442516.png` 在流程中的角色（進入後的確認畫面／登入頁？）尚未用截圖確認。
**不能說**：11-16 22:05 那輪的失敗是否因為未登入——當時截圖是遊戲大廳＋DARK MONK PASS 橫幅，不是登入畫面；「登入」指遊戲內登入還是 InfinitePass 開出來的網頁（levelinfinite）登入，需對照截圖確認。
**待辦**：第二階段設計前先看 `1734404442516.png` 與失敗截圖，定義「已登入」的可觀察判準，再決定登入動作。

## 2026-11-17 11:27 Stage 1 單跑結果（第一階段 live 驗證）
**做法**：`#TMP` 把早退判斷的確認圖換成不會出現的圖，檔尾 toggle 跑 `BackTitle(); InfinitePass(); ExitAPP(); exit(0)`，11:01:56 起單跑（RunCMD 依賴已恢復，遊戲 11:03 啟動成功）。
**事實（`Nikke_2026-11-17_Log.txt`）**：11:06:05 `InfinitePass_Start` → 11:06:52 `enter check`（真圖找到）→ 11:06:58 `InfinitePass_enter fail leave`（假圖 5 秒找不到，早退分支執行）→ 沒有 `Exception`／`NameError`、沒有 `InfinitePassGetCheck` → `BackTitle` 15 分鐘逾時（11:22:34 `BackTitle_WhileForceBreak`，截圖 `112225_BackTitleBreak.png`）→ 11:22:26 起 `ExitAPP`、重啟遊戲 → 11:26:33 `ExitAPP_Start` → 11:26:41 鎖已刪、exit 0。
**畫面**：逾時截圖是已登入的 Level Infinite Pass 網頁（頭像、點數 30,564），遠端 Chrome 蓋住遊戲，所以模擬情境下 BackTitle 找不到標題。這是「進入成功、但我假造失敗」造成的畫面，不是真實失敗畫面；真實失敗時（11-16 22:05 截圖）在遊戲大廳。
**結論（限定範圍）**：第一階段「進不去不再 NameError 崩潰」的早退分支已 live 執行，行程正常收尾（exit 0、鎖釋放）。正常路徑（真圖）04:07 排程輪已走過一次。**不能說**：真實失敗畫面（大廳）下 BackTitle 的耗時——本次沒有驗到；真實排程輪出現 `enter fail leave` 時再看。
**收尾**：`#TMP` 已全拆（`grep "#TMP"` 無輸出；與快照 `D:\GameKnownGood\Nikke\2026-11-17_0134` 的差異僅剩 4 行修法）；4 張測試截圖（015829／015939／015945／112225）已封存 `\192.168.14.14\OldData\game-fix\nikke\2026-11-17\0AutoLog-Detail\`（含 MANIFEST）。6A 重複檢查：InfinitePass 只與既有 `if tmp>10: savelog…break`（284–287 ≈ PVProokie 839–842）重複，使用者既有程式碼，候選抽取只記錄不改。
**狀態**：第一階段修法已 live 驗證早退分支；本 item 仍開著，第二階段（先判定登入、復原重試至點擊成功）未做。

## 2026-11-17 18:20 /game-fix --all 階段 C：第二階段「先判定登入」——資訊不足，先蒐集事實（類⑥）
**事實**：第二階段要定義「已登入」的可觀察判準，但目前手上只有 11-16 22:05 失敗截圖（遊戲大廳＋DARK MONK PASS 橫幅，非登入畫面）與 11-17 11:22 模擬畫面（已登入網頁），沒有「真的未登入」的畫面；`InfiniteEnter` 失敗當下 `enter fail leave` 前沒有截圖（`method="exist"` 探測不截圖）。
**動作（只加截圖，使用者 10-15 規定，不加動作）**：`Nikke.py` `InfinitePass()` 的 `enter fail leave` 分支加 `CapturePic ..._InfPassEnterFail #DBG`。保留理由：只在失敗時才拍；下次真實失敗取得畫面後，才能定義登入判準與登入動作。快照沿用 `D:\GameKnownGood\Nikke\2026-11-17_1236`。
**不能說**：不能說第二階段已設計或已修；「登入」指遊戲內或網頁登入仍未判定。item 仍開著，等下次 `enter fail leave` 出現後看 `_InfPassEnterFail` 截圖。

## 2026-11-22 /game-fix --all 階段 C 第 1 條（只查證，未改碼）
**事實**：第一階段早退分支 11-17 11:06:58 已 live 單跑驗證（見上）。之後 11-17 晚～11-22 全部排程輪（11-17 21:54、11-18 06:12／22:21、11-19 01:27／05:46、11-20 05:45／20:56、11-21 12:26、11-22 06:12／21:08）`InfinitePass` 都是 `enter check`，**沒有任何一次自然觸發 `enter fail leave`**；`Detail` 與 NAS `Record\Detail` 都沒有 `_InfPassEnterFail` 截圖。
**判斷**：第二階段（先判定登入、復原重試）要的素材是「真實失敗當下的畫面」，目前客觀上不存在；沒有畫面就定義不出登入判準，編一個等於憑空猜（規則 1）。這不是逾時跳過，是**無證據可設計**。
**動作**：不改碼。`#DBG` 截圖行保留（只在失敗時才拍，不影響每天流程）。本條在 `--all` 本輪狀態＝「等失敗畫面，已備好取證」；之後 `/game-log-review` 看到 `enter fail leave` 時，取 `_InfPassEnterFail` 截圖，再走第二階段。
**待裁示**：無。

## 2026-11-22 補（initiative 自檢：上一節「無畫面可設計」是放過，已補查）
**補查事實**：開 11-16 22:05 失敗截圖 `220520_P(1780481418063.png`（NAS Detail）與入口樣板 `1780481418063.png`（Nikke.sikuli，2007 bytes，一條只有鈴鐺／信封／格子的**頂部圖示列細條**）。截圖是已登入的遊戲大廳，**頂部資訊列只露出被切掉的一小截**（y≈92～100 的殘影，螢幕上看不到完整頂列），右上角有「DARK MONK PASS／即將開放……」橫幅與「隱藏介面」眼睛鈕；也就是 `InfiniteEnter` 第一步要點的頂列圖示在畫面上**不存在**，11 圈每圈 `BackTitle()` 都把它當「已在大廳」而沒有把頂列叫出來。
**所以**：11-16 的失敗**不是未登入**（推翻 11-17 11:15 的「先判定登入」假設的依據）；是大廳頂列處於收起／被切狀態，樣板找不到。
**不能說**：頂列為何收起（賽季切換動畫／介面隱藏鈕被觸發）；10-05（遠端桌面錯誤框）、10-23 失敗畫面是否同因（10-23 截圖沒有逐張開）。
**可行修法（尚未動手）**：`InfiniteEnter` 在 `1780481418063` wait 失敗後，先點「隱藏介面／顯示介面」眼睛鈕或點空白處把頂列叫出來再重試，而不是 11 圈同樣動作；需另建 `InfiniteEnterNew`（規則 6）並用真實畫面驗證，驗證要先讓遊戲進入同樣的頂列收起狀態。

## 2026-12-04 晉升收尾（/game-fix --all）
- `InfiniteEnterNew`／`InfinitePassNew` 正名為 `InfiniteEnter`／`InfinitePass`，舊版（含 `InfinitePassGetCheck` 的唯一呼叫與 `_InfPassEnterFail` #DBG）移除。NameError 症狀的程式碼已不存在。
- 11-25～12-04 無 `enter fail leave`。正名版單跑 11:27～11:38：兩次 `enter check`、`check sign`、領取 `1738976375315` 7 次與 `1738976445944` 2 次、`ExitAPP`、鎖已刪。
- 仍開著：`enter fail leave` 是重試 11 圈後離開（使用者 11-17 要求的第二階段「先判定登入、復原重試至成功」未做）；等真實失敗畫面（log 出現 `enter fail leave`）。

## 2026-12-12 /game-fix --all 查證
NameError 程式碼已移除；12-05～12-12 無 enter fail leave，第二階段仍等失敗畫面。
