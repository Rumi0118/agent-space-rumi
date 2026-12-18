# 舊 TODO.md 第 307 行（已完成）

- 來源：舊備份 repo 的 `TODO.md` 第 307–344 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [x] **[遊戲點擊][Claude] F9：battle_self_start 標記檔補逐場 release**（2026-09-07 lock race 部分 confirmed；2026-09-08 依新驗證標準下修過度宣稱）
  Lock race 本身已由 log 驗證（log 是被驗證對象本身，非代理指標，符合規則）：11:43:57 啟動的
  RunSelfPVP(15) 完整跑完全部 15 場、零筆 `Semaphore lock race, retrying...`。
  **2026-09-08 更正**：「15 場全部真的打贏、GREEN LIGHT 完成」這個更廣的陳述沒有遊戲畫面
  佐證，屬於過度宣稱，已下修為「腳本流程走完，遊戲端實際結果未獨立確認」。勾選維持（TODO
  本來就針對 lock race 這個具體 bug），過度宣稱的部分詳見
  `project/repeatable/game-automation/pokecard/runtime/RESUME.md`。
  Notes（歷史記錄）:
  使用者原文：「他從一點到現在跑不完，我剛剛手動停止了，為什麼跑不完，25場卡在第幾場」
  查明：PokeCard `RunSelfPVP(25)`，02:12:46 啟動，兩帳號都完成第 1 場（win count: 1/25），
  第 2 場開戰瞬間卡死，main log 從 02:31:55 起完全沉默（因為卡住訊息是 detail-only），
  detail log 顯示 `Semaphore lock race, retrying...` 每分鐘一次、連續 326 筆（02:31:56~07:54:02，
  使用者手動停止為止）。
  根因（獨立 subagent review 判 CONFIRMED）：`handle_battle_self_ready()`（PokeCard.py:896-899）
  每場開戰呼叫 `CheckDailyFinish('battle_self_start',"lock")`，但這個標記檔只在 `RunSelfPVP()`
  開頭 release 一次，不是逐場。舊版 `Semaphore("lock")` 盲寫覆蓋無害；2026-09-06 為修
  Nikke/PokeCard 搶 `RemoteRun_lock.txt` 改成 `os.open(O_CREAT|O_EXCL)` 原子性獨佔建立後，
  round 2 起這個檔案早已存在、永遠不會被清除，每場開戰都撞 EEXIST，卡進無窮重試迴圈——
  是我自己 2026-09-06 那個修復造成的回歸。review 額外確認：這個標記檔全專案沒有任何地方
  讀取其存在與否（write-only、無 gating 作用），release 安全；全專案其他 `CheckDailyFinish
  (...,"lock")` 呼叫點都有前置 `"exists"` 守衛，只有這一處沒有。
  第一版修法（commit 18a186f）：`lock` 呼叫後立即補上對稱的 `release`——使用者指出
  這只是治標：「semaphore不應該跟進入戰鬥有交葛，他們處理完全不同事情，之後也是這樣」。
  改為架構性修正（commit 141b5e4，已 push origin+nas）：`common.py` 的 `CheckDailyFinish()`
  完全不再呼叫 `Semaphore()`，自己直接實作 exists/lock/release/get/increase，`"lock"`
  永遠無條件覆寫；`Semaphore()` 收斂回只服務 `RemoteRun_lock.txt`。移除 18a186f 補丁。
  獨立 subagent review 判 CORRECT：逐一核對 Nikke/GF2/PokeCard 全部呼叫點無人依賴
  舊的原子語意，get/increase 邏輯無 copy-paste 落差，PokeCard.py revert 正確。
  asset docs（SKILL.md v1.4.0/KNOWLEDGE.md/CHANGELOG.md，commit be0af60）已同步記錄。
  使用者追問「另外寫一個一樣的機制是不是很蠢」——141b5e4 把 exists/release/get/increase
  整段複製到 CheckDailyFinish 確實多餘，這幾個操作沒有獨佔語意可言，不會被連坐影響，
  已重構成共用 `_marker_*` 工具（只有「lock」寫入動作本身保持兩邊各自獨立實作），
  行為完全不變，commit `26f6253`，已 push origin+nas。
  **尚未驗證**：等下次 `RunSelfPVP` 跑到第 2 場，查 detail log 確認不再出現
  `Semaphore lock race, retrying...`，且正常繼續往下走，才能勾掉。
  流程備註：本次先加 TODO → 走 project/repeatable/game-automation/pokecard 的 agent/AGENT.md 讀取順序 →
  派獨立 subagent 驗證假設 → 才動手修，全程照使用者 2026-09-07 指示的順序進行。
