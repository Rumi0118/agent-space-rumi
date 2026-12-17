# 放棄出口要靠證據，不靠嘗試次數（2026-12-04）

- 來源：NIKKE session（`local_8351c040-245d-42de-af9e-5de77ce3662c`）轉達。
- 使用者原話（Nikke 對話）：「剛剛這個處理邏輯／幫忙傳給 game-fix session 叫他把這個處理邏輯記錄成 item 加進去 game-fix」
- 指涉更正（Nikke 對話原話）：「我只有要這一項／主要指的是：放棄出口要靠「確實做不下去」的證據，不靠次數（附上你的原話）。」

## 事件與處理邏輯

- 使用者原話：「要跳出可以／但是要有 "確實沒辦法完成" 的證據／而不是被動的嘗試次數來規定」
- 起因：simply-check 對 Nikke 三個重試次數上限（攔截戰 3、基地升級 3、模擬室重試 1）判 no；agent 沒先做功課就問「保留次數或拿掉」，使用者回「用 /initiative 檢查你的建議，你應該可以做得更好」。
- 處理邏輯：
  1. 拿掉次數上限，失敗就重試（超過 `BackTitle` 原本的 15 分鐘 → `ExitAPP` 重開再試）。
  2. 出口只接在實際看過、畫面上能確認做不下去的情況：維修公告（12-03 看過）；攔截戰原有的 `NEED_MANUAL_WIN` 分支（log 未出現過）。
  3. 基地升級、模擬室沒看過做不下去的畫面 → 不自編條件，重試並留截圖，之後看到再加成證據。
- 實作：`Nikke.py` `RetryUntilDoneNew`。轉達時（12:20）：編譯通過，live 單跑在等鎖，**尚未驗證**；失敗重試分支未驗。
- 規則已寫入（本 item 不另加規則）：skill game-fix 規則 10、`history/requirements-raw.md`「2026-12-04 放棄出口要靠證據，不靠次數」、memory `feedback_timeout_retry_never_skip`。

## 2026-12-04 後續（Nikke session）
- 上面第 1 點括號內的「超過 15 分鐘 → ExitAPP 重開再試」已從 `Nikke.py` 拿掉（重複 `BackTitle` 原有機制、門檻無出處）。
- simply-check（改後版）：`no` — 攔截戰 `attempt()` 多一次無出處的 `BackTitle()`；同日已刪除，改直接傳 `run_flow`。
- 基地升級＋模擬室成功路徑 12:54–13:06 單跑通過（log＋大廳截圖）；重試分支在較早版本實跑觸發過 1 次，最終版未觸發。
- 最終版重試分支 12-04 14:33:23 觸發過 1 次（更正上一行「最終版未觸發」）。
- 14:34:07 放棄出口 `NEED_MANUAL_WIN` 誤判：畫面是 0/5、灰鈕為「挑戰」，樣板只認「進入戰鬥」。教訓：放棄出口的證據要涵蓋同一狀態在畫面上的各種樣子；已補第二張樣板 `InterceptionBOSS_zero_challenge.png`。

觀察檢查：起算=2026-12-11 天數=1 事件=(FrontlineBaseLevelUpFlowNew|SimulationRoomQuick|InterceptionBOSSNew|MissionPassVisitNew|MissionSpeTaskClaimNew)_retry

（宣告出處，2026-12-11 simply-check 後補：事件＝log 實際格式 `HH:MM:SS_<name>_retry`，由 `Nikke.py:1165` 的 `savelog(1,name,'retry')` 與 5 個呼叫處產生；`天數=1`＝game-fix 規則 7「live 實跑看到確認事件」，重試分支的確認事件就是該 `_retry` log，看到一次即為確認（規則 11 的 5 日是整個功能的晉升條件，不是這條分支的）；`起算=2026-12-11`＝最終版 `Nikke.py` 修改時間 12-11 10:18。這是失敗才出現的事件，沒出現就一直不滿——那是「還沒被驗證」，不是通過。）

## 2026-12-13 歸屬
- 自 `game-fix/items/` 移入：內容是遊戲端修改，由本專案處理（game-fix SKILL 規則 2）。
