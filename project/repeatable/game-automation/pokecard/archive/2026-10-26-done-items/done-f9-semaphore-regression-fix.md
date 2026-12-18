# F9：common.py原子鎖修復自身造成的回歸 + 架構性重構

**狀態**：已完成，2026-09-07 13:41真實情境確認修復生效
**記錄日期**：2026-09-07

## 內容

使用者回報`RunSelfPVP(25)`第2場開戰瞬間卡死。追出`handle_battle_self_ready()`每場開戰呼叫`CheckDailyFinish('battle_self_start',"lock")`，但這個標記檔只在`RunSelfPVP()`開頭清一次——2026-09-06把`Semaphore("lock")`改成原子性獨佔建立後，round 2起這個檔案永遠不會被清除，每場開戰都撞`EEXIST`，卡進無窮重試迴圈——**是前一天自己的修復造成的回歸**。

第一版修法（`lock`後補對稱`release`，commit`18a186f`）被使用者否決治標：「semaphore不應該跟進入戰鬥有交葛」。改為架構性修正：`CheckDailyFinish()`完全脫離`Semaphore()`，自己直接實作全部5個action（commit`141b5e4`）。使用者追問「另外寫一個一樣的機制是不是很蠢」後，再次收斂重構成共用`_marker_*`工具（commit`26f6253`），只保留有獨佔語意的`lock`動作各自獨立。

2026-09-07 13:41真實情境確認：`RunSelfPVP(15)`完整跑完15場，零筆`lock race`，`RunPool`正常完成`GREEN LIGHT complete run`——**F9 confirmed fixed**。

**驗證標準更新（2026-09-08）**：Nikke session轉達使用者糾正「憑log就宣稱全部成功」的先例，定調新標準寫進`sikulix-game-automation/agent/AGENT.md`規則3與本專案規則8：宣稱驗證通過要有遊戲畫面實際狀態證據，例外是被驗證對象本身就是腳本/檔案系統機制。依此標準回頭下修F9「15場全部真的打贏」這句過度宣稱，lock race部分維持confirmed（log是直接證據）。

## 已搬至（2026-12-05 領域規則掃描）

- agent/PROJECT.md §11
