# 已處理（靜態驗證完成，O3 待觀察）— `Game_run()` 守衛：`region` 為 None 時不進需 region 的 handler

**日期**：2026-10-06
**Contract**：[`plans/pokecard-morning-run-completion-regression`](../../../../../plans/pokecard-morning-run-completion-regression/pokecard-morning-run-completion-regression.md)（含 `evidence/o1-audit.md` 119 單位審計）
**對應待辦**：[todo-friendclick-region-none-exception-after-reboot.md](todo-friendclick-region-none-exception-after-reboot.md)
**狀態**：O1 GREEN；O2 GREEN（QA 執行後審核核准、暫存檔已清除）：**已隔離 commit `a3c16bc`（基底 `cbdda75`，+6 行）並 push origin+nas（2026-10-06 使用者授權）**；**O3 真實驗證待觀察（RED）**。不得寫「已修復」。

## 背景

使用者 2026-10-06：「早上這一輪是失敗的／本來前幾天都可以完整收完的現在又改壞了／用 /project-run 處理」。Contract 的 O1 先審計歸因（不預設答案）。

## O1 歸因結論（逐項回答「本 session 的 commit 是否導致」：E1–E4 全部為「否」）

- **E1 08:49:51、E2 09:32:10 兩次整台重開機**：環境（MuMu 商店視窗蓋住遊戲視窗，來源未知）。觸發路徑（`BackTitle` 逾時→`RunningCheck`→`RebootRemote`）在 `6f132ef` 即存在；同型事件 10-04 00:34:01 早於 `eb38844`／`cbdda75` 進入工作區（≥10-04 09:35）。
- **E3 09:38:48 `'NoneType' … 'exists'` 例外終止**：**現行程式碼缺陷**——`Game_run` 對 `acc["region"] is None` 沒有守衛，8 個 status 的真實 handler（`friend_click`／`daily_get`／`daily_reward`／`mail_receive`／`battle`／`battle_end`／`battle_self_ready`／`enter`）在 region 為 None 時都丟同一例外（`idle`／`home`／`exit` 不丟）。`acc["region"]=None` 一行在 `6f132ef` 即存在。為何 E1 同型事件沒崩：E1 被清 region 的是 `home` 狀態的帳號（`BackTitle` 的 `not region` 分支可處理並重啟遊戲，E1 恢復約 6 分鐘），E3 被清的是 `friend_click` 狀態的帳號；14 次重開機中只有 E2 是這種情況。
- **可達性**：HEAD／`6f132ef` 的 `handle_friend_click` 有 13 分鐘出口（低於 `BACKTITLE_TIMEOUT` 15 分鐘），使 `friend_click` 狀態下 `BackTitle` 逾時重開機不可達；使用者**未 commit 的 WIP** 刪除該出口（自 09-30 16:48:59 的 log 就已在跑，friend_click 階段 24～208 分鐘，`friend_click timeout` 全期間 0 次），10-06 09:32 是「視窗被蓋住」「friend_click 超過 15 分鐘」「`BackTitle` 逾時時 `RunningCheck` 失敗」三者第一次同時發生。
- **E4 account1 `friend_click` 近 1 小時**：重開機打斷（E1 約 12m41s、E2 約 6m）＋遊戲內流程本身耗時，直接原因是 E3 例外；「無 E1／E2 能否約 09:30 前完成」無法判定。
- `eb38844` 的 `WaitWindows` `all()` 缺陷造成的 10-04 09:35 例外已由工作區修復；`cbdda75` 的 force 階梯與 `handle_battle` 出口在 10-06 早上未被觸發；與 10-06 失敗無關。

## 修改

`Game_run()` 內 `status = acc["status"]` 之後、呼叫 handler 之前，新增 6 行（含 1 行註解）：`acc["region"] is None` 且 `status` 不在 `(STATUS_IDLE, STATUS_HOME, STATUS_EXIT)` → 寫 `<name> region missing in <status> -> STATUS_HOME`、轉 `STATUS_HOME`、重設 `status_time`、`continue`。**ENTER 不豁免**（QA 實測 `handle_enter` 在 region 為 None 時四種 target 都丟例外）。不新增函式、不改常數、不改其他邏輯。

驗證：離線 stub 測試（真實 `detect_stage`／`run_flow` 取自 `common.py`）1–6 對工作區與隔離 blob（HEAD＋同一組 6 行）ALL PASS，對修改前版本 FAIL；E3 重現（修改前、`6f132ef`、HEAD 皆丟，守衛後不丟）；13 個變異全被抓到；兩條 sha256 雜湊等式成立。QA 計畫審核 3 輪。

## 要如實記錄的限制與行為變更

- **本修復只防止整輪被例外終止，不保證早上 run 能完整收完**：E1／E2（商店視窗蓋住→重開機）與 E4（friend_click 耗時）都沒處理，修完後同情境會變成「重開機＋重啟＋再走一輪 friend_click」。
- **行為變更**：`daily_get`／`daily_reward`／`mail_receive` 的逾時判斷在使用 region 之前，region 為 None 時原本是「逾時→`STATUS_EXIT`（`secondary_timeout=True`）」；守衛先攔截後變成 `home`→`enter`→`friend_click` 整個 secondary 鏈重跑，`SECONDARY_TIMEOUT` 出口在 region 為 None 期間被繞過。
- **`home_since` 刻意不重設**：重開機當下已設，轉 HOME 後 `HOME_TIMEOUT` 自重開機起算；`EnterGame` 不保證重設 region（錨點被蓋住時仍 None，靠 `HOME_TIMEOUT` 升級，region 為 None 時 `ExitAPP(strict)` 回 False，直接再整機重開機）。
- 重開機後另一帳號的 stale region（E3 同時刻 account2 在舊 region 上 `daily_get` 空轉約 30 秒）、`handle_exit` 在 region 為 None 時 `ExitAPP` 用 SCREEN 找圖可能點到另一帳號視窗、`BackTitle` 在 CRD 未開時每輪 `Failed`＋`CapturePic`：皆為既有行為，不在本次範圍。
- **commit 注意**：隔離 commit 以 HEAD `cbdda75` 為基底，新增區塊在 HEAD 上可執行（不引用 WIP 名稱）；與 `handle_battle` 出口、`WaitWindows` 修復（皆未 commit）互不依賴。

## 待使用者裁示（O1 預先寫定 defer，O2 不處理）

1. `FRIEND_CLICK_TIMEOUT`／13 分鐘出口（使用者 WIP 已刪除）→ [todo-friendclick-no-timeout-exit-breaks-secondary-invariant.md](todo-friendclick-no-timeout-exit-breaks-secondary-invariant.md)。
2. MuMu 商店／Google Play 視窗蓋住（7 筆，無可歸因的程式碼動作）→ [todo-mumu-store-window-covers-account2-startup-reboot.md](todo-mumu-store-window-covers-account2-startup-reboot.md)。
3. 是否 commit 使用者 WIP 的 41 個 hunk（friend_click 重寫、模板切換、BATTLE 常數、MAIN `else` 分支改 `RunPool(target="random")` 等）。
4. `reboot_count>3` 出口被移除（重開機次數無上限）是否接受（16 個 run 中從未觸及）。

## 未完成

- **O3**：下次排程出現 `region` 為 None 而狀態不在 idle／home／exit 時，需觀察 `region missing in` log，且至同一 run 結束無 `'NoneType' object has no attribute` 例外；頻率不可控，可能長期 RED。
- （已完成）隔離 commit `a3c16bc` 並 push origin+nas。

## 2026-11-13 補註（O3 觀察）
- 11-13 17:16:30 又出現 `'NoneType' object has no attribute 'exists'`，位置 `Enter_battle:537`（`PersonalEnterSelfPVP` 內，region 在 handler 執行途中被 `BackTitle` 清掉）。`Game_run` 防呆本身沒有被觸發（沒有 `region missing in` 行），所以不構成對防呆的 live 驗證或否定。詳見 [todo-friendclick-region-none-exception-after-reboot.md](todo-friendclick-region-none-exception-after-reboot.md) 11-13 節。O3 仍未達成。

## 已搬至（2026-12-05 領域規則掃描）

- agent/PROJECT.md §9
