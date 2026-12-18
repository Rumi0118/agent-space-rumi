# 舊 TODO.md 第 345 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 345–362 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[遊戲點擊][Claude] F10：account1 每日任務卡在 friend_click（連續 3 天重現）** <sonnet>
  Notes:
  使用者原文（09-08）：「今天account1的獎勵收取還是沒有點到」
  已查證：09-06、09-07、**09-08** 三天，account1 都在 win target 達成後卡在
  `friend_click()`（PokeCard.py:711-730），10 分鐘 SECONDARY_TIMEOUT 後被迫 EXIT，
  `daily_reward NOT locked`——09-08 這輪：`16:58:36 WIN TARGET REACHED 5/5` →
  `17:12:13 friend_click timeout -> STATUS_EXIT`，跟前兩天訊號序列完全一致。
  同一輪 account2 都成功走完整條每日任務鏈路——確認是 account1 特有、連續三天
  可重現的問題，不是模板圖全域失效（這是 log 可佐證的部分，非過度宣稱）。
  detail log 顯示 account1 每次嘗試都對 `1780562075422.png`/`1780562096236.png`
  回報 Not Found，接著卡在 `region.exists("1780562135525.png", 30)` 反覆等待。
  **根因仍未查出**（log 看不到畫面實況，依新驗證標準不能只憑 log 猜）。
  原計畫手動觸發+人工監看截圖，經跟 Nikke/GF2 確認後改案：人工監看是已知雷
  （會搶 Detail 資料夾寫入鎖、易切走 CRD 焦點截到本機桌面）。已改成腳本自己
  在 `SECONDARY_TIMEOUT` 觸發時呼叫 `CapturePic` 自動截圖（commit `44b2ae7`，
  已 push origin+nas），純被動等下次卡住時自動留證據，不用人力監看。
  詳見 `project/repeatable/game-automation/pokecard/runtime/RESUME.md` F10。
