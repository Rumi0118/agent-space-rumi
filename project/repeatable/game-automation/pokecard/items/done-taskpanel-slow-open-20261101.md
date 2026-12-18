# todo-taskpanel-slow-open-20261101 — 任務面板從大廳開啟耗時 6～12 秒（拆自 todo-daily-reward-rerun-20261031 的症狀 1）

> 姊妹 item（症狀 2，獨立記錄）：[done-taskpanel-per-tab-completion-judgement-20261101.md](done-taskpanel-per-tab-completion-judgement-20261101.md)
> 來源 item：[todo-daily-reward-rerun-20261031.md](todo-daily-reward-rerun-20261031.md)（原本把「面板開啟慢」與「分頁完成偵測」合寫，2026-11-01 00:41 節自己留下「是否拆成兩個」的待裁示；本次依 checklist 群組 5 拆開）。
> 證據：`plans/pokecard-claim-completion/evidence/`（`o4/finding_map.md`、`dispositions.md`、`o8/finding_item_map.md`）。

## 事實

來自原 item（2026-11-01 00:00～00:27 DRv4 節）：
- 任務面板從大廳開啟 6～12 秒（Probe9：account1 11 秒、account2 6 秒；DRv4 實跑 00:23:48→00:24:00 約 12 秒）。
- 原流程點完任務按鈕後立刻查 X、沒等；DRv4／`daily_reward_v2` 在點完後 `exists(X, 25)` 等面板，兩帳號從大廳都一次成功（72 秒）。
- 原 log 沒有面板開啟時間紀錄。

本次 Contract `pokecard-claim-completion`（2026-11-01 03:34–03:42，PokeCard.py diff＝0）新增：
- O4a 實跑（經 handler → `daily_reward_v2`）：log `unknown stage` → `DRv2 panel opened=True` 為 11 秒（account1 03:34:29→03:34:40；account2 03:35:41→03:35:51）。
- 唯讀補跑（settle 階段，`PokeCardProbeMail.py`）：面板開啟 9.5 秒（account1）、8.9 秒（account2）。
- O4a 兩帳號 pass0 的 step0、step1 截圖面板空白（無標題、無分頁、無清單）；第一張步驟截圖出現在 `panel opened=True` 後 7 秒（account1）與 8 秒（account2）（F-O4-1、F-O4-9）。
- 同一天的另一個面板（商店兌換處，`daily_get` 用）：探針等待「商店／兌換處」面板樣板，22.8 秒（account2）與 23.8 秒（account1）才出現（兩次單點觀測；探針等待上限 25 秒）。
- 處置（`dispositions.md`）：O2 L1098、L1154（v2 導覽出口）defer（R4）；O1-17（account1 33 tick 後 timeout->STATUS_EXIT）取得同時間點三件套（DRStuck 截圖面板已載入、停在必得分頁，非空白），處置 fix，由既有 `daily_reward_v2` 承接（R1），主 item 為 [todo-daily-reward-rerun-20261031.md](todo-daily-reward-rerun-20261031.md)；該截圖不顯示面板開啟過慢。

## 不能說
- 不能說「面板開啟慢」就是 10-31 16:07–16:10 account1 重複 `OpenRewardTrackPanel` 約 30 圈、14 分鐘逾時的原因（原 item 已記：只是同一症狀的合理對應；本次也沒有同一時間點的截圖＋log＋可證偽預測）。
- 不能說 11 秒／9.5 秒／8.9 秒是常態（本次只有 4 筆，加上先前 3 筆，條件不一）。
- 不能說步驟 0／1 的空白快照與開啟耗時有因果關係；不能說空白是載入中。
- 不能說商店面板的 22.8／23.8 秒與任務面板的開啟時間有關；也不推論商店面板常態。

## 待裁示
- 依 R4（使用者：「可以擱置，可能不改任何程式（Recommended）」）本次擱置、PokeCard.py 未改。是否繼續追：需要「面板開啟逾時而失敗」的同時點截圖＋log 行＋預測，現況沒有這樣的樣本。

## 裁示結果(2026-11-10,/game-fix --all pokecard)
- 使用者選「這輪不處理 (Recommended)」→ 標為「效率類、之後再說」並移出本輪;不改程式碼;待裁示標為已裁示(延後)。


## 2026-12-08 結案

- 11-01～12-08 `DRv2 panel opened=True` 83 次、`False` 0 次。等待是事件式（`exists(...,25)`），面板一開就往下走。
