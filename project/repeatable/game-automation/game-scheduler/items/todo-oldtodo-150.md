# 舊 TODO.md 第 150 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 150–157 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[遊戲點擊][Claude] Semaphore卡死缺乏自動釋放機制**
  原文：
  處理semaphore會卡太久這個幫我加入 todo，我希望他有更聰明的運作機制。

  背景：2026-07-24發現 `RemoteRun_lock.txt` 卡了11小時未釋放（前一天17:27建立至今），導致每輪 RebootV4 迴圈對 Nikke/GF2 的 `check_project_need_start` 都因為鎖檔存在直接 `return False`，遊戲完全沒被觸發執行。懷疑根因是 `RebootV4.py` 的 `ClearDesktop()`：while 迴圈裡 `tmp` 初始化後從未遞增，`if tmp>30: break` 永遠不會觸發，只要卡在等待畫面上某張圖消失就會無限迴圈，`restartNox()` 因此卡死，semaphore 永遠走不到 `finally` 的 release。

  待設計方向（尚未定案）：例如 semaphore 檔案加上建立時間戳、`Semaphore("wait")` 的 while 迴圈加上超時上限並強制釋放+記log警示、或先修好 `ClearDesktop()` 本身的 break bug 讓它不會無限卡住。相關SOP見 `game-sikulix-skl-deploy` SKILL。
