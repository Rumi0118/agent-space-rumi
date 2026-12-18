# daily_reward/friend_click收取失敗全鏈路——四份Contract（PAGE化前置工作）

**狀態**：已完成（四份O1+O2 GREEN，四份O3皆RED）
**記錄日期**：2026-09-12～09-13

## 內容

`/project-run 處理每日任務收取失敗的問題，兩個帳號都確認收取成功才算完成`。使用者明確指示「依照流程一次處理一個問題，其他都先記錄到待辦」。

依序完成：(1) F10續修根因確認——`friend_click()`成功後`BackTitle()`動作不重新驗證是否真的回到標題，帳號多等近10分鐘才被逾時攔下；使用者要求把「找到根因就收斂」固化成`commands/game-shared-change-guard.md`「D. 診斷收斂紀律」（commit`e0a1c2e`）。(2) `plans/pokecard-backtitle-no-reverify/`：`BackTitle()`動作序列後補10秒有界重新驗證（commit`3525416`）。(3) 使用者提出PAGE設計批評，要求`daily_reward`/`mail_receive`比照`friend_click`/`daily_get`「一步一個PAGE」慣例重新設計。(4) 一次即時偵察一度誤判「已修復」，QA抓到證據矛盾逼出重新檢視，真正根因是`_claim_all_reward_tracks()`從未點擊「全部領取」按鈕；`plans/pokecard-daily-reward-taskpage-nav-fix/`補上這行點擊（commit`95e5ed9`）。

同時查證使用者「是不是改壞了東西」的質疑：`PersonalEnterLimit`/`Enter_battle`/`WheelToTarget`卡住迴圈排除跟本session的關聯，使用者裁示不回復舊版本。

四份Contract部署後兩次真實排程都在走到`daily_reward`之前就先卡住（account2疑似廣告分頁劫持、兩帳號同時卡friend_click逾時具體機制未查），已記錄TODO，依診斷收斂紀律不深入查。新目標確立：`friend_click()`也要比照PAGE-based FLOW重新設計。

## 已搬至（2026-12-05 領域規則掃描）

- agent/AGENT.md 規則 17（重複出處）
