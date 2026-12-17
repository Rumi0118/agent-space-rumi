# TODO — `/game-fix --all pokecard` 又沒有推進「縮短總時間」長期 item（2026-11-22；11-21 已問過一次同樣的事）

## 事實（本 session 對話、檔案與 transcript，非推測）

- 2026-11-22 `/game-fix --all pokecard` 收尾回覆的總表，沒有列 `pokecard/items/todo-longterm-total-runtime-reduction.md`，本輪沒有量測、沒有輪次紀錄。使用者問「增進效率減少時間消耗的沒有做嗎」，我才回頭去讀、重跑 `parse_runs.ps1`。
- 這個 item 檔頭寫明「每次 `/game-fix --all`、`/game-log-review` 都必須推進一輪（量測→找→記錄），沒推進就是漏做，不得歸為『等待中』」。
- 我在 2026-11-17 的 Stage A 已把它分到「⑥ 資訊不足」，理由寫「需有活動日才能量 pool50」；同日另一則狀態表寫「第 1 輪只量 pool50 拆解，要有 live 輪次的資料」。之後各輪沒有再重新判斷。
- 該 item 的 11-16 裁示結果是「第一輪只量測 pool50 細項」。pool50 只有「有限時活動」的日子才長；11-13～11-22 的完整 run 裡 pool50 都是 2～5 分（9 筆，中位 2），所以那個範圍在這段期間拿不到樣本。item 的其他量測（`start→fc`、`friend_click`、`mail_receive`）不需要活動日，隨時可量。
- 補量結果（`parse_runs.ps1 -From 2026-11-13`，`full_run` n=9）：總時間中位 142 分；`friend_click` 中位 35（固定塊）；`mail_receive` 中位 33、範圍 6–58（基線 11-16 前中位 10）；`start→fc` 中位 58。11-22 15:30 那輪 `mail_receive` 58 分，其中 17:02:07 到 17:13:05 兩帳號各輪詢約 27 次 `unknown stage`（約 11 分）才第一次 `mail_receive timeout -> recover and retry`。這些只是量測事實，尚未寫進該 item 的輪次紀錄。
- 同一個疏漏已發生過：`skills/game-fix/CHANGELOG.md:60` 記「`--all` 限制新增：item 不得不動…… 起因：11-20 兩輪漏做 GF2 長期加速 item」；`history/requirements-raw.md` 記 2026-11-21 使用者原話：「縮短執行時間的item進度到哪裡 / 為什麼game-fix --all 沒有做」。這次是第二次被問。
- 現行 `skills/game-fix/SKILL.md` 與 `--all` 相關的只有一句：「留在本輪的 item 不得不動，除非有使用者明確裁示『本輪不用動』」（SKILL.md:57）。「長期 item 每輪必須推進」這句不在 SKILL.md（`grep` 推進／長期 無命中）；CHANGELOG 記 2026-11-22 第三次 simply-check 後「長期 item 句改引使用者 11-16 原話」，現行檔內沒有該句。要求只存在於 pokecard 那個 item 的檔頭。
- 使用者 2026-11-22 另有一句指示：「像每日次數用完這個應該要加偵測 讓他偵測到沒有次數就不跑了 這個是減少時間消耗的 item 要做的事情」，已追加在該 item 末段，標明尚未實作。本輪也沒有處理，只在收尾回覆裡沒提。
- 2026-11-10 使用者對效率類 item 的裁示是「這輪不處理，標為效率類、之後再說」，只管那一輪（SKILL.md:57 的一輪效力）。

## 不能說

- 不能說漏做的單一原因。上面三件事（Stage A 把它歸「資訊不足」且不重判；範圍被收窄成只量 pool50；要求只在 item 檔頭、SKILL 沒有）都是事實，但哪一個、或是否互相加成，沒有證據可分。
- 不能說「SKILL.md 缺那句」就是主因：11-20 時 SKILL 有「item 不得不動」一句（CHANGELOG:60），仍漏做。
- 不能說 11-22 收尾的總表是刻意略過：沒有證據顯示當時有判斷「這輪不推進」。
- 不能說 `mail_receive` 變慢是包裹畫面造成：這次只量到分段耗時，沒有逐段對照。
- 不能說「次數用完偵測」已有任何實作或效益。

## 待裁示

- 是否要在 `skills/game-fix/SKILL.md` 的 `--all` 補一句讓 Stage A 與收尾總表每次都列出「長期 item」與本輪推進了什麼（候選；需有使用者原話出處，11-16、11-21 的原話已在 `history/requirements-raw.md`，補了要過 simply-check）。使用者目前只要求「記錄原因」，未裁示補規則。

## 處理結果

- 2026-11-22：本 item 建立，只記錄。同日已補量一輪數字（見事實），已寫進 `pokecard/items/todo-longterm-total-runtime-reduction.md` 的「第 1 輪」節（只量測、沒改任何程式碼、無效益宣稱）。

## 相關

- `../../pokecard/items/todo-longterm-total-runtime-reduction.md`
- `../../../../../skills/game-fix/CHANGELOG.md`（第 60、67、69 行）、`../../../../../skills/game-fix/history/requirements-raw.md`（2026-11-16、11-21、11-22 各段）
- 2026-11-22 使用者裁示（答「要不要加長期 item 每輪列出」）：根因是卡在「資訊不足」就放過、沒積極補資訊，與提問前不查證不建議是同一個問題；已改在 SKILL.md `--all` 階段 A 加「item 卡在資訊不足不得因此放過，要自己補足資訊」（原話逐字在 requirements-raw.md），不另加「每輪列出」句。
- 2026-11-24 `/game-fix --all pokecard` 本輪：長期效率類 item 本輪沒有新增量測、沒有改任何效率相關程式碼；本輪實際動手的只有兩個 mail_receive 畫面辨識修法（OK 提示框、空白禮物盒清單），都是「在畫面出現當下辨識並復原」，不是調 timeout／時間門檻（依 `/initiative`、規則 15）。兩者都待自然事件，不宣稱效益。本輪狀態表見 `pokecard/items/todo-phase-b-round2-active-plan-20261110.md` 的 2026-11-24 節。

## 2026-12-01 確認事件（nikke）
- 12-01 nikke `/game-fix --all`：改善效率 item `nikke/items/todo-2026-11-16-runtime-speedup-longterm.md` 新增「2026-12-01 /game-fix --all nikke 成效與執行時間」節（排程場時間、單跑時間、停滯成因、PVPSpecialNew 增加每日時間、GetDailyMissionNew 待 5 日量測）。nikke 的這項確認；其他專案仍待。

## 2026-12-03 觀察檢查（/game-fix --all game-scheduler）
- game-scheduler 沒有改善效率 item（使用者 11-26 裁示不建），本次不適用。

## 2026-12-04
- 本輪 /game-fix --all nikke 有推進效率 item（回首頁逐圈分析，見 nikke `todo-2026-11-16-runtime-speedup-longterm.md`）；結案總表要列此項，列出後本檢查效率部分即通過。

## 2026-12-05 pokecard 觀察（`/game-fix --all pokecard`，觀察清單第 3 項後半）
- 本輪推進效率 item `pokecard/items/todo-longterm-total-runtime-reduction.md`：selfPVP 進場失敗等待量測、`EnterBattleSelfNew`、friend_click 到底偵測 `_process_friend_queue_new`（單跑拖曳 82→47，約 12 分／輪為估算）。結案總表列出效率項。通過。

## 2026-12-08 ankulua-gf 觀察（清單第 3 項後半）
- 通過：本輪有推進效率 item（`ankulua-gf/items/todo-longterm-speedup-total-runtime.md`「結案成效」12-08），結案總表列出。

## 2026-12-11 結案成效（game-fix 專案，規則 16）
- game-fix 專案本身的效率問題＝「觀察中 item 沒進度」：`observation-check.ps1` 讓 `--all` 階段 A 一次算出各觀察 item 的天數；本輪宣告 Nikke 6、GF2 4 項，其中 Nikke 4 項已滿 5 日、可晉升（晉升要改 Nikke.py，改走排程 log 驗證、不單跑）。
- 各遊戲專案的效率 item（nikke／gf2／ankulua-gf 的 `longterm-speedup`、pokecard `longterm-total-runtime-reduction`）本輪未動，屬各專案自己的 `--all`。

## 2026-12-11 晉升 4 項的前置條件（第 4 次 `/game-fix --all game-fix`）
- 現況（讀 `Nikke.py` 實測）：`FrontlineBaseLevelUpFlowNew`（:1168，舊 `FrontlineBaseLevelUp` :1128、`FrontlineBaseLevelUpNew` :1148 都沒有呼叫者）；`PVPSpecialNew`／`BalalinkLoginNew` 沒有同名舊函式；`RemotePrepNew` 在共用的 `libs/utility.sikuli/utility.py:110`，呼叫者只有 `RemotePrepRecoverNew`（utility.py:143）與 `Nikke.py:173`。
- 規則 0 快照被擋：`known-good.ps1 -Action snapshot -Script Nikke` 回「Nikke_2026-12-11_Log 沒有完成標記」。最近一份 known-good 是 12-09 09:13，早於 12-11 10:18 的 `Nikke.py` 修改。不用 `-Force` 繞過。
- 觸發條件（可由腳本判斷，不是等自然事件）：當天 `Nikke_<日期>_Log.txt` 出現 `_Nikke_End` 且無 Traceback → 跑 snapshot → 再做晉升。
- 晉升做法：先封存舊函式到 OldData，再 `XxxNew` 去掉 New（含 `savelog` 事件名與 `RetryUntilDoneNew` 的 name 參數），最後把 `observation-check` 的宣告改成新事件名或移除。事件名一改，該項的觀察紀錄從新名重算，所以改完要看隔日排程 log 出現新名才算驗證（規則 7）。

## 2026-12-13 結案
- 各遊戲效率 item 已在 nikke／pokecard／ankulua-gf 的 --all 觀察到有列出；SKILL 規則 16 在位。Nikke 晉升前置條件已移到 nikke `todo-2026-11-16-runtime-speedup-longterm.md`。
