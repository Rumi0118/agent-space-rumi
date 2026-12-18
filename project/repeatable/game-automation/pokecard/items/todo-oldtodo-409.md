# 舊 TODO.md 第 409 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 409–438 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[遊戲點擊][Claude] PokeCard: friend_click() 改成 PAGE-based FLOW／STATE 設計** <sonnet>
  Notes:
  使用者裁示（2026-09-13）：跟先前 `daily_reward`/`mail_receive` 被指出
  「FLOW 概念跑掉了」同一種批評，`friend_click()`（PokeCard.py:739-823）
  也要比照 `PersonalEnterSelfPVP()`「一步一個 PAGE」慣例重新設計（check＝
  該頁面被動識別標記，action＝從上一頁進到這一頁的單一點擊）。
  **重新設計時務必一併查清楚以下兩個 2026-09-13 真實觀察到、機制尚未查證
  的卡點**（不要只做架構重構、不解決實際卡點）：
  1. 00:57-01:15：account2 瀏覽器分頁疑似被廣告帶到不相關 Google Play
     頁面，導致 `find_games` 偵測失敗觸發整體 reboot（見上一條 TODO）。
  2. 11:09-11:52：**兩帳號同時**卡在 `friend_click()` 逾時退出
     （`11:32:14_account2 friend_click timeout`、`11:52:27_account1
     friend_click timeout`），具體卡在哪個子步驟未查——跟既有三份
     GREEN Contract（`pokecard-friendclick-queue-drain-timeout`／
     `pokecard-daily-chain-state-refactor`／`pokecard-backtitle-no-
     reverify`）修過的機制是同一種復發、還是全新第六種，需要重新查
     detail log／截圖才能判斷。
  完整時間軸、log 時間戳、截圖檔名已詳細記錄於
  `project/repeatable/game-automation/pokecard/runtime/RESUME.md`
  最上方區塊，重新設計前先讀那裡，不要重複調查。
  **另記**：同一時段使用者也查證過 `RunPool(limit,50)` 期間的
  `PersonalEnterLimit`／`Enter_battle` 卡住迴圈是否為本 session 修復
  造成——已排除（該函式 08-25 後 19 天未改動），使用者裁示不回復舊版本
  （舊版本沒有失敗偵測，回復只會讓失敗變靜默，風險更高），不在本項
  範圍內處理，僅供對照參考。
  **狀態更新（2026-09-13 稍晚）**：PAGE-based FLOW 重構已完成並經QA核准
  （`plans/pokecard-friendclick-page-flow/`，commit `ced16ac`）；上述兩個
  卡點後續各自另開Contract處理（account2廣告分頁劫持記錄待觀察未修復；
  兩帳號同時逾時追出全新根因「成功後單次確認閘」，見下一條TODO）。
