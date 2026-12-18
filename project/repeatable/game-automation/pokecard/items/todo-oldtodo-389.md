# 舊 TODO.md 第 389 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 389–408 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[遊戲點擊][Claude] PokeCard: account2 分頁疑似被廣告帶到不相關頁面，觸發整體 reboot** <sonnet>
  Notes:
  2026-09-13 01:15 真實案例：`daily_reward` 全部領取修復（commit 95e5ed9）
  部署後第一次真實排程，account1 `friend_click` 40-loop 成功完成（`011503_
  account1FCDone.png`）、`BackTitle()` 約12秒內正確帶回首頁——這兩份對應
  Contract（`pokecard-backtitle-no-reverify`／`pokecard-daily-chain-state-
  refactor`）的 O3 第一筆正面證據。但同時 account2（右側視窗）的瀏覽器
  分頁列出現 4 個分頁，前景停在 Google Play 商店頁面推薦不相關遊戲
  「仙劍奇俠傳」，不是 PokeCard 畫面（`011503_account1FCDone.png`／
  `011515_BackTitle_timeo.png`／`011543_RebootRemote.png` 三張截圖右側
  皆同一頁面，未隨時間變化）。懷疑是 MuMu Android Device 串流過程中
  廣告被誤點、開新分頁搶走前景焦點。`01:15:43_find_games TIMEOUT:
  expected 2 but got 1` 觸發既有 `WhileForceBreak_Reboot` 保底機制、
  執行 `Reboot.bat`——保底機制有正常運作、自我修復，但這輪因此提前
  中止，account1/account2 都沒機會走到 `daily_get`/`daily_reward`，
  `daily_reward` 修復的 O3 這次依然沒被驗證到。只有一次樣本，未深入
  查（需即時連線才能確認廣告內容/點擊來源，成本高），待觀察是否反覆
  發生同一種症狀，若重複出現再另開 Contract 處理。
  詳見 `project/repeatable/game-automation/pokecard/runtime/RESUME.md`。
