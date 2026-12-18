# 已完成（O3 待觀察）— `BackTitle()`／`home` 逾時處理統一：先關窗重開、過久才重開機、不跳 `STATUS_EXIT`

**日期**：2026-10-04
**Contract**：[`plans/pokecard-backtitle-home-recover-unify`](../../../../../plans/pokecard-backtitle-home-recover-unify/pokecard-backtitle-home-recover-unify.md)（Contract commit `344bd06`）
**狀態**：O1、O2 GREEN（game-automation repo commit `cbdda75`，父 `eb38844`，已 push origin+nas）；**O3 真實驗證待觀察（RED）**。

## 摘要

使用者裁示：`BackTitle()` 和 `home` 處理統一——有問題先關窗重開、過久才重開機、不要跳 `STATUS_EXIT`，且最小幅度。實作（不新增函式）：`BackTitle(acc, force=False)` 的 escalation 成為階梯——`force`（`handle_home` 逾時）且 `recover_count==0` 先 `ExitAPP(strict=True)` 關該帳號視窗、`region=None` 交給下一 tick 的 `not region` → `EnterGame()` 重開；其餘（第二次以後、關窗失敗、非 `force` 的 15 分鐘 `RunningCheck()` 失敗）走原本的 `RebootRemote()`；刪除 `reboot_count>3 -> STATUS_EXIT` 與 `handle_home` 的 `STATUS_EXIT`＋`secondary_timeout`。`force` 繞過 `not region` 分支，使 `EnterGame` 一再失敗時階梯仍會前進到整機重開。`ExitAPP` 新增 `strict`（`region` 為 None 不用標準錨點、最多 5 次、僅「點過且之後找不到」回 True）。

驗證：`compile()`；離線 stub 測試 47 項 PASS（account1／account2 輪流作呼叫者）；QA 變異測試 32 個全數被抓到；QA 計畫審核 2 輪、執行後審核＋複審核准。

## 誠實的涵蓋範圍

- **涵蓋**：account2 卡在對手個人檔案頁的 `home timeout` 類（10-03 共 6 筆，標準錨點對該畫面匹配，走第一階）。
- **不涵蓋（維持 `RebootRemote()`，defer）**：MuMu 商店放大視窗（`003333`，00:34:01）、Google Play 放大視窗（`154942`，15:50:12）、零視窗／CRD 不在畫面（`155542`，15:56:33）。三筆歷史 `WhileForceBreak_Reboot` 沒有一筆被新階梯第一階涵蓋。
- **風險（使用者裁示接受）**：不再有 `STATUS_EXIT` 終點，復原一再失敗時帳號停在 `home` 並重複整機重開，期間持有 `RemoteRun_lock`。`handle_exit` 內 `reboot_count>3` 與 `retry ENTER` 兩個分支因此不可達（死碼保留）。

## 已完成的 commit

HEAD 快照隔離 commit 並 push（origin＋nas，2026-10-04 使用者授權）：`eb38844`（EnterGame，見 [done-entergame-detect-per-account.md](done-entergame-detect-per-account.md)）→ `cbdda75`（本項），兩次皆僅含 `PokeCard.py`，使用者 WIP 逐字未變（`diff -U0` 的 147 行 +/- 內容行逐行相同）。

## 未完成

- **O3 真實驗證待觀察**：下次排程出現 `home timeout` 且 log 依序出現 `home timeout -> recover` → `BackTitle recover: close window` → `EnterGame launching <缺窗帳號>` → `EnterGame OPEN`。觀察項：重啟單一實例後視窗位置（`[DetectWindows] Save Region`）、第二階 `RebootRemote` 是否被觸發。

## 2026-10-04 09:35 實跑狀況

同日第一次實跑在 `RunSelfPVP` 啟動後 33 秒就因 `EnterGame` 前段的 `WaitWindows` `all()` 例外終止（見 [done-entergame-detect-per-account.md](done-entergame-detect-per-account.md)），**尚未跑到本項的 `BackTitle`／`home` 階梯**，O3 沒有任何真實樣本。

## 已搬至（2026-12-05 領域規則掃描）

- agent/AGENT.md 規則 16
