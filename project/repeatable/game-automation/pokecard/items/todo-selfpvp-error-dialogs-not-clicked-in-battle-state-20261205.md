# TODO — self_pvp 對戰狀態遇到「配對錯誤」／「錯誤 102-383-014」框沒點掉，空轉到 30 分鐘逾時（2026-12-05）

## 現況（純事實，log＋截圖）

- 2026-12-05 排程輪（15:52 觸發）。17:20 兩帳號停在「正在尋找對戰對手……」（`Detail\172010_battle_not_foun.png`）；17:28 仍是（`172837_battle_not_foun.png`）。
- 17:35 起（`173504_battle_not_foun.png`、`175803_battle_not_foun.png`）：
  - account1：框「配對錯誤／沒有找到對戰對手。請確認應用程式是否已更新至最新版本。」＋「OK」
  - account2：框「錯誤／錯誤代碼：102-383-014／發生連線異常。請確認網路連線或訊號狀態。」＋「再試一次」
- 兩個框一直沒被點，17:58:40／41 兩帳號 `battle timeout -> STATUS_HOME`。之後恢復，18:25 `WIN TARGET REACHED 5/5`。
- 兩個框同時出現，沒有證據說其中一個造成另一個。

## 程式碼對照

- `handle_battle` 只認「即將結束先前未正常結束的對戰」框（`pvp_unfinished_battle_dialog_text.png`），沒有這兩個框的分支。

## 相關

- [todo-selfpvp-matchmaking-searching-opponent-30min.md](todo-selfpvp-matchmaking-searching-opponent-30min.md)：配對一直找不到對手本身（成因未知）。
- [todo-backtitle-matchmaking-error-dialogs-not-dismissed-20min.md](todo-backtitle-matchmaking-error-dialogs-not-dismissed-20min.md)：`home` 狀態的同類框，另一條路徑。

## 建議做法（待使用者裁示：框無法隨時重現，接入前沒辦法 live 驗證）

- 另建 `handle_battle_new2`：對戰狀態先看這兩個框；看到就點框上的鈕，狀態回 `STATUS_HOME` 重新進自我對戰（重試，不跳過）；沒看到就走原本的 `handle_battle_new`。
- 樣板圖從 `175803_battle_not_foun.png` 裁。
- 下次自然出現時以 log＋截圖確認，確認前不寫已修復。

## 使用者裁示（2026-12-05）

- AskUserQuestion「要加處理嗎？」答：「加並接進主流程（建議）」。選項說明：沒出現框時流程不變，離線比對通過才接。

## 接線（2026-12-06）

- 4 張樣板（`pvp_matchmaking_error_text.png`／`_ok_btn.png`、`pvp_conn_error_text.png`／`_retry_btn.png`）從 `175803_battle_not_foun.png` 裁，已放進 `PokeCard.sikuli\`。
- `handle_battle_new2` 接進 `STATUS_HANDLER[STATUS_BATTLE]`；沒看到框就原樣呼叫 `handle_battle_new`。
- 離線比對（相似度 0.70，同腳本預設）：掃過 1,017 張截圖，文字樣板命中 234 張，全部是 12-05 卡住時段的錯誤框畫面，同畫面對應按鈕也找得到；其餘 784 張（含 351 張正常對戰畫面）誤中 0。180523／180535／180613 三張沒有另外肉眼看。
- **沒查**：另外 752 張（含 GirlsFrontline 等其他遊戲截圖）沒掃完，照目前速度要一小時以上，停掉了。
- 模擬測試（假 region，不碰畫面）：配對錯誤→點 OK、狀態 home；連線錯誤→點再試一次、狀態 home；沒有框→呼叫舊函式。`COMPILE OK`，重複片段輸出行數前後相同。
- 框沒辦法隨時重現，**live 尚未遇到，不能說已修復**。確認事件：log `battle error dialog ... -> click, STATUS_HOME`，之後流程接續。

## 2026-12-08

- 框清單改成共用常數 `ERROR_DIALOG_PAIRS`（`BackTitle` 也用），文字樣板門檻統一 0.85（配對錯誤、連線異常在來源截圖 173504／175803 都是 1.000）。live 仍未遇到。

## 2026-12-08 23:40–23:52 單跑
- 含本次改動的 `BackTitle`（`ERROR_DIALOG_PAIRS`、`PlayGamesCancelNew`）兩帳號跑完無例外。錯誤框／Play Games 框這次沒跳出，點擊本身仍待自然發生。

## 2026-12-15 /game-fix --all pokecard：配對錯誤框 live 確認

- 00:10:20 account1、00:10:25 account2 `battle error dialog P(pvp_matchmaking_error_text.png) -> click, STATUS_HOME`；截圖 `001020_account1BattleE.png`／`001025_account2BattleE.png` 是「配對錯誤」框，之後同一輪打到 7/7、`RunSelfPVP COMPLETE`。
- 只確認配對錯誤框；連線異常框還沒自然出現，item 保留，`#DBG` 截圖保留。
