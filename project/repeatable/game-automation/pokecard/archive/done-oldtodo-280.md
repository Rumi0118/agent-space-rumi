# 舊 TODO.md 第 280 行（已完成）

- 來源：舊備份 repo 的 `TODO.md` 第 280–306 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [x] **[遊戲點擊][Claude] PokeCard: self_pvp handle_exit 卡死缺乏夥伴斷線恢復** <sonnet>
  Notes:
  2026-09-06 事故：account2 於 03:01 因 BackTitle 連續 20 分鐘失敗觸發 HOME_TIMEOUT → STATUS_EXIT，
  handle_exit()（PokeCard.py:967-970）對 target=="self_pvp" 一律轉 STATUS_IDLE，未區分「win_target
  已達成」vs「逾時被迫退出」兩種情況。account2 永久卡在 idle，account1 因 self_pvp 需雙帳號同時
  處於 BATTLE_SELF_READY 才能開戰（PokeCard.py:889-902），單獨在 ENTER↔HOME 間無效循環，
  從 03:03 到使用者 08:36 手動介入，卡死 5.5 小時零進度，系統無任何 watchdog 偵測到此狀態。
  方案 A 已實作（2026-09-06，commit 29885df，已 push origin+nas）：handle_exit() 的 self_pvp
  分支改為只在 win_count>=win_target 時進 IDLE，否則回 STATUS_ENTER 重試。新增 log 訊號
  `<account> self_pvp EXIT before win_target -> retry ENTER` 供驗證。asset docs（SKILL.md
  v1.2.0/KNOWLEDGE.md/CHANGELOG.md，commit b54daa3）已同步記錄。
  獨立 subagent review 判 CORRECT-BUT-INCOMPLETE，抓到兩處遺漏並已修正（commit 4766f34）：
  (a) 沒分辨 reboot_count>3（連線真的不可恢復的終點）跟其他退出，回 ENTER 會變無窮迴圈——
  reboot_count>3 時改維持進 IDLE；(b) 回 ENTER 沒重置 secondary_timeout，導致真的打完也會
  被誤判不鎖 daily_reward——已加上重置。
  **2026-09-27 真實情境驗證通過**：account2於15:25:26觸發`home timeout -> STATUS_EXIT`
  （這次上游原因是`EnterGame retry missing`，不是原始事故的BackTitle連續失敗，但走的是同一條
  handle_exit分支），15:25:45正確印出`account2 self_pvp EXIT before win_target -> retry ENTER`，
  隨後15:26:05起連續多輪`account2 enter`——確認帳號真的回ENTER重試、沒有停在idle，方案A的
  驗證訊號如預期出現。詳見`project/repeatable/game-automation/pokecard/items/todo-home-timeout-entergame-retry.md`
  （該項記錄了這次事件的完整log但未意識到跟本項是同一個修復的驗證案例，事後對照才發現）。
  次要待查（本項驗證範圍外，未解決）：account2一開始為何觸發`home timeout`（這次是
  `EnterGame retry missing`，2026-09-06原始事故是BackTitle連續失敗，兩次上游原因不同，
  不假設同一根因）。
  方案 B（保險網，未實作）：偵測「夥伴已 idle 但自己 win_count 未達標」超過 N 分鐘 → 強制雙帳號
  一起 BackTitle/EnterGame 重跑——方案A已驗證通過，暫不評估是否需要加方案B。
