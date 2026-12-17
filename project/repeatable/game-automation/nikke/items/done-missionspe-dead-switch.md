# F1 — `MissionSpe` 開關是死的

**狀態**：待辦（defer，使用者 2026-08-29 裁示先記錄不修）
**發現日期**：2026-08-29

## 內容（原 `RESUME.md` F1 逐字保留）

`Nikke.py:37` + `:927` + `:929`：**`MissionSpe` 開關是死的**：37 行 `MissionSpe = True` 被 927 行 `def MissionSpe():` 覆蓋，929 行守門條件 `if MissionSpe and ...` 取到的是函式物件（永遠 truthy）→ 把它改成 `False` **不會**關掉活動，只有 `MissionSpeEndDate` 真的在擋。

**disposition**：defer（使用者 2026-08-29：先記錄不修）

## 裁示結果（2026-11-06，/game-fix 檢查可收尾 item）
- 使用者原話：「現在修」（推翻 08-29 的延後）。核對現行 Nikke.py：開關 `MissionSpe = True`（:38）被 `def MissionSpe()`（:1221）同名覆蓋，`if MissionSpe and ...`（:1223）永遠為真。下一步走 /game-fix 實作。

## 實作記錄（2026-11-06，/game-fix）
- 快照：`D:\GameKnownGood\Nikke\2026-11-06_1153`（改前）。
- 改動（共 2 行，diff 對快照正好這兩行）：Nikke.py:38 `MissionSpe = True` → `MissionSpeEnable = True`；Nikke.py:1223 `if MissionSpe and ...` → `if MissionSpeEnable and ...`。呼叫處 :1787 `MissionSpe()` 不動。
- 驗證：Jython 編譯 COMPILE_OK；全 repo grep，`NikkeRecon4.py` 有自己一份 `MissionSpe = True`，與 Nikke.py 無引用關係，未動。
- 未驗：尚未 live 跑；改名前後在 `MissionSpeEnable = True` 時行為相同（原本變數被 def 蓋成函式物件，恆為真），所以正式排程行為不變；改成 False 時是否真的跳過，要等下次需要時切換或 live 看 `MissionSpe_skip` 才算驗到。MISSION 段仍由 `MissionSpeMissionEndDate` 暫停，使用者未允許 live 跑 MISSION。

## 2026-12-04 收尾（/game-fix --all nikke）
11-06 改名後每日排程照常執行活動段（True 分支）。False 分支（跳過活動）未 live 驗過，下次需要關閉活動時看 `MissionSpe_skip`。結案。
