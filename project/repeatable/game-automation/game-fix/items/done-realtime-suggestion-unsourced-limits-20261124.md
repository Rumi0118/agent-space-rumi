# todo — agent 即時給的修法建議含無出處限制，規則 15 只靠自律（2026-11-24）

## 事實
- 2026-11-24 使用者貼 Pokecard session 截圖：random 長跑 wheel 失敗 56 次、約 85 分空轉；建議選項 1 含「新函式、舊的保留／沿用 ListSnap/ListMoved／不加時間門檻、不加新樣板圖／失敗樣本離線全判為沒捲動／連續 2 圈清單沒捲動」。使用者：「多了很多多餘的限制，不加樣版圖之類的，這種agent自己額外加的限制應該simply-check要擋下來吧？」
- 我的查證：simply-check 只檢查檔案內規則，擋不到即時建議；「新函式舊的保留」有出處（規則 6），「不加新樣板圖」「連續 2 圈」我在 game-fix 找不到出處（未搜遍整個專案）。「連續 2 圈」本身是計數門檻，與同句「不加時間門檻」矛盾。
- 已處理（文件層）：SKILL.md 規則 15、game-log-review 規則 6（連到 simply-check），simply-check 通過。

## 不能說
- 不能說已解決：規則 15 靠 agent 自己遵守，沒有硬性攔截，沒驗證實際行為。
- 不能說那個 Pokecard 建議錯：沒看該 session 的推理與 wheel 問題本身，wheel 失敗 56 次這個 item 屬 pokecard，尚未開。

## 待處理
- 下次 Pokecard／Nikke 修法建議實際出現時，檢查有沒有逐項附出處；wheel 56 次空轉另在 pokecard 開 item。

## 2026-11-24 使用者裁示：不是本專案的 item 移到負責專案
- wheel 失敗 56 次空轉部分已移到 `pokecard/items/todo-runpool-random-wheeltarget-level-loop-borderline-match-20261113.md`；本 item 只剩規則 15 的實際觀察。

## 2026-12-03 觀察（game-scheduler `/game-fix --all`，觀察清單第 4 項）
- 結果：沒做到。遠端開機紀錄 bat 的做法含無出處內容：遠端另存歷史檔、第二支 `install.bat`、AGENT.md「帳密不由 agent 輸入」。
- 抓到的時間點：做完、裝上遠端之後跑 simply-check 才回 `no`，不是給方案當下自己擋下。
- 同日已刪除三處（見 game-scheduler `items/todo-remotereboot-0400-step-not-confirmed-1129.md`）。

## 2026-12-04 觀察（nikke `/game-fix --all`，檢查 4）
- 結果：沒做到。`/simply-check`（唯讀子代理）回 `simply-1 | no`：已接主流程的 `InterceptionBOSSNew`（3 次）、`FrontlineBaseLevelUpFlowNew`（3 次）、`SimulationRoomQuickRetryNew`（重試 1 次）三個次數上限沒有使用者原話或 SPEC 出處；另「先轉哪些函式」一問可由既有裁示＋「排序由我自己判斷」取代。
- 抓到的時間點：寫完、接進主流程之後才跑 simply-check 才抓到，不是給方案當下自己擋下。
- 處理：多餘提問已刪、不問；三個上限本輪收尾提問裁示。


## 2026-12-05 觀察（`/game-fix --all pokecard`，觀察清單第 4 項）
- 接進正式碼的 `EnterBattleSelfNew`：90 秒沿用原本等「玩法」鈕的時間，相似度 0.80 沿用 `Enter_battle` 既有值。friend_click 構想：「連續 3 次沒變」是使用者裁示，>40 出口是既有值。
- 未逐項核對：`MailRevealDismiss` 的相似度 0.85（本輪只正名、沒改數值）。
- 測試副本的上限（戰鬥 1800 秒、信箱 600 秒）是我自己定的測試框架值，沒有使用者原話或 SPEC 出處；不進正式碼。

## 2026-12-08 ankulua-gf 觀察（清單第 4 項）
- 部分通過：`GFTitleScheduleOpenNew` 的「失敗超過 10 次就重開」沒有使用者原話或 SPEC 出處；依據是同日實測登入後自行恢復的停頓（60～120 秒）與既有 `GFIntoPage` 的重開寫法。已接進主流程，結案回報有講明。

## 2026-12-11 結案（/initiative 自檢後）
- 修法（每個限制要有出處）已是規則：game-fix 規則 15（`SKILL.md`，出處 2026-11-24 使用者原話）與 `game-log-review.md:19`（規則 6）。使用者 12-11：「這些 item 永遠都不可能完成」，以規則在位結案。
