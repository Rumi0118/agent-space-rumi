# obs-20261018-1440 — 派遣對話框改成「畫面狀態迴圈」後的單跑觀察（2026-10-18）

使用者原話：「領取的部分已經改好是 state flow 的模式了嗎」→ 我答「只有形式上的狀態流（9 個 FLOW 的 check 全是 `lambda: False`）」→ 使用者：「要改／現在改」。

## 改動（`GF2.py`，未 commit）
- 新增 `DispatchDialogLoop()`：看到「本週派遣收益」標題才進迴圈（最多 6 輪），每輪依畫面狀態選一個動作：物品詳情彈窗→`DispatchPopupClose`；領取獎勵畫面→`GetRewardClick`；領取鈕→點擊後 `GetRewardClick`；都沒有→捲一次再看；仍沒有→`settled` 結束。
- `LivingRoom()` 的里程碑迴圈改為 2 步 FLOW：`OpenDialog`（check＝對話框標題已在畫面；action＝點里程碑）＋`DialogLoop`（check 固定 False，因為迴圈每輪自己重看畫面）。
- 新樣板 `gf2-dispatch-dialog-title.png`（200×44，自 `114910_DispatchM139.png`〔2026-10-18 較早一輪〕(860,242) 裁切）。
- 改動前後：`GF2.py.before-stateloop`、`GF2.py.after-stateloop`、`stateloop.diff`。

## 離線驗證
- 新樣板：16 張派遣對話框畫面 ≥0.99；其餘非派遣畫面最高 ≤0.66（`out-dlg.txt`、`out-dlg-fp.txt`）。
- stub 測試（`stub-loop.py`）：3 個情境（有彈窗／有領取鈕／全無）行為符合設計。
- Jython 1.1.0 編譯 `COMPILE_OK`（`GF2.py.after-stateloop`）。

## 單跑（toggle `BackTitle()`＋`LivingRoom()`＋`exit(0)`，14:39–14:47；`ExitAPP()` 單跑 14:49:51–14:50:28）
- 主 log：`unknown stage`→`run OpenDialog`→點 M31→`DialogLoop`：`state: scroll`→`state: settled`；M139／M247／M355 偵測為 `OpenDialog`（對話框已開、不再點里程碑）→各自 `scroll`→`settled`。
- **沒有出現** `popup`／`reward`／`claim` 狀態、沒有 `dialog not shown`：本週 5／10／15／25 四列已全是綠勾（`144205/144220/144233/144246_DispatchScroll.png`、`144256_DispatchClaimed.png` 皆顯示四列綠勾、無彈窗）。
- 因此**沒有**重現「領取成功」事件；popup／reward／claim 三個分支只有離線 stub 驗證，沒有實機證據。
- `144256_DispatchClaimed.png`：第 15 列第一個獎勵圖示有白框高亮，與既有 `hover(Location(960,560))` 的位置相符（推論，未做對照實驗）。
- 收尾：`#TMP` 已移除、toggle 還原為註解（`grep '#TMP\|#DBG'` 無輸出；CR=0、TAB=0）；`ExitAPP()` 單跑 log 有 `ExitAPP_Start`、無 Fail，鎖 14:50:28 釋放。
- 第一次啟動 `ExitAPP` 單跑時從 bash 用 `cmd //c GF2.bat` 失敗（bat 未啟動、exit 1），改用 PowerShell `Start-Process` 啟動後正常；失敗那次沒有進遊戲操作，我手動建立的鎖在重跑時沿用。

## 不知道／未驗證
- 下一個可領取的週次，領取鈕／彈窗／領取畫面三個分支在實機上是否照設計走。
- 彈窗為何只在 M355 出現（先前 11:50 那輪）。
- `plans/gf2-livingroom-dispatch-weekly-claim` O3 仍 RED（需要排程完整輪次證據）。
