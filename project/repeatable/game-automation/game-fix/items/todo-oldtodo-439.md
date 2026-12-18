# 舊 TODO.md 第 439 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 439–465 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[遊戲點擊][Claude] sikulix-maintain-method：確認 daily_get 是否撞到「成功後單次確認閘」pattern，累積案例供未來SKILL化** <sonnet>
  Notes:
  使用者裁示（2026-09-13）：`friend_click`的`handle_friend_click()`修復
  （`plans/pokecard-friendclick-completion-timing/`，commit `0fb9a1b`）
  過程中發現一個通用bug pattern——「成功後單次確認閘」（函式內部工作
  已成功，但緊接著單次`BackTitle(acc)`確認若剛好沒趕上視窗，成功被整個
  丟棄、帳號被舊計時器誤殺；若該函式是佇列驅動一次性設計，這是唯一一次
  推進機會，單純延後計時器沒用，需要有界重試這唯一一次確認）。已建立
  獨立專案`project/repeatable/game-automation/sikulix-maintain-method/`（2026-11-02 已轉為 skill `skills/game-fix/`，專案目錄已刪）
  沉澱這個pattern（症狀/根因/診斷法/修法原則），目前只有1個確認案例。
  **已解決（2026-09-13晚間，精確log時序核對）**：`handle_daily_get()`
  確認是同一個pattern的第二個確認案例（非單純排程時機問題——但確認過程
  中同時發現排程飢餓也是真實、獨立疊加的因素，見下方新待辦）。已升級
  進`skills/game-fix/references/patterns-and-methods.md`Pattern 1正式案例清單。
  修復（`handle_daily_get()`第二次`BackTitle(acc)`改有界重試，比照案例1
  fix pattern）已完成`/project-run` Contract流程，O1+O2 GREEN、QA執行後
  審核APPROVED，commit`2253264`已push origin+nas
  （`plans/pokecard-dailyget-completion-timing/`）。O3（真實情境驗證）
  尚未發生，待下次真實排程確認`daily_get()`成功後狀態機真的推進到
  `STATUS_DAILY_REWARD`。
  **新待辦**：跨帳號長呼叫佔用單執行緒主迴圈、排擠另一帳號的
  SECONDARY_TIMEOUT判定，是獨立於「成功後單次確認閘」的第二種通用觀察
  （2個真實案例：`pokecard-friendclick-queue-drain-timeout` F4同帳號版
  ＋本次跨帳號版），已記在`skills/game-fix/references/patterns-and-methods.md`
  「觀察」區，尚未達正式pattern收錄門檻，也還沒有共識修法方向，累積中。
  **使用者原話**：「之後要整理出來儲存進SKILL」——累積更多確認案例後
  考慮正式SKILL化，目前專案定位是暫存/累積用途。
