# 已完成（修復在工作區，待 commit）— 第一次實跑因 `WaitWindows` 的 `all()` 被 SikuliX 全域命名空間覆蓋而失敗（2026-10-04 09:35）

**日期**：2026-10-04
**屬於**：[`plans/pokecard-entergame-detect-per-account`](../../../../../plans/pokecard-entergame-detect-per-account/pokecard-entergame-detect-per-account.md) 的 O3 第 1 個真實樣本（失敗）；詳細記錄見該 Contract `evidence/o2-implementation.md`「事後更正」。
**狀態**：根因確認、修復已寫在工作區（`WaitWindows` 改為 `if set(names) <= running:`），**尚未 commit**；repo HEAD（`cbdda75`）仍含 `all()` 的版本。

## 事件

使用者在 `eb38844`／`cbdda75` push 後手動啟動 PokeCard。主 log：09:35:21 `PokeCard start` → 09:35:22 `RunSelfPVP START win_target=5` → 09:35:24–09:35:50 `OpenRemote`（Chrome 圖示、裝置清單、ASUS-BX303U 皆找到）→ 09:35:54 `ExceptionException Error: all(): expected 0 args; got 1` → `RemoteRun_lock.txt deleted`。整輪 33 秒終止，`EnterGame` 一次 `RunCMD` 都沒發出。

## 根因與為何沒被抓到

- `WaitWindows` 內 `all(n in running for n in names)` 的 `all`，在 `runsikulix -r` 的腳本全域命名空間被 SikuliX 暴露的 0 參數函式蓋掉。同一次呼叫前的 `DetectWindows()`（用 `set()`、`list()`）正常執行。
- 離線 stub 測試與 QA 審核都沒抓到：stub 的 `sikuli` 是自製的最小模組，不含這個覆蓋；單獨 `from sikuli import *`（`java -cp sikulix.jar org.python.util.jython`）也不覆蓋 `all`。

## 修復與驗證

- 修復：`if set(names) <= running:`（`set` 已有實跑證據）。
- 離線驗證：往 namespace 注入 0 參數的 `all` 模擬覆蓋，修復後 25 項 PASS／0 FAIL；對修復前的 `cbdda75` blob 執行同一測試得到 `TypeError: _shadow_all() takes no arguments (1 given)`，與實機錯誤同型。
- 實機驗證：修復版 09:58:41 起實跑，`EnterGame` 兩次完整走過「依序啟動→`EnterGame OPEN`→狀態推進」，整輪 11:31:22 `GREEN LIGHT complete run`（見 [done-entergame-detect-per-account.md](done-entergame-detect-per-account.md)）。

## 預防

- 已寫入 `agent/PROJECT.md` 新增的已知 bug pattern：不要在 `PokeCard.py` 內使用 `all()`／`any()` 等疑似被覆蓋的 builtin；stub 測試須注入同名 0 參數函式模擬覆蓋，並對修復前的 blob 驗證測試會失敗。

## 未完成

- 修復的 commit／push（等使用者授權）。

## 2026-11-12 追加（純記錄）
- game-fix 規則 10 稽核把本項涉及的逾時出口（`WheelToTarget` 3 分鐘 `return False`／`WaitWindows`）列為「逾時後放棄」，未動；是否改成復原重試的 `待裁示` 記在 `todo-find-games-timeout-recurring-20261110.md` 2026-11-12 節。本項原結論不變。

## 已搬至（2026-12-05 領域規則掃描）

- agent/PROJECT.md §12
