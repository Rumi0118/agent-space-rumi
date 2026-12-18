# 三份Contract O3全部真實驗證GREEN + 新發現handle_daily_get()同款確認閘bug + 跨帳號飢餓機制首次確認

**狀態**：已完成
**記錄日期**：2026-09-13（三續）

## 內容

19:11-19:43真實情境給出重大突破證據：`pokecard-daily-reward-taskpage-nav-fix`/`pokecard-friendclick-page-flow`/`pokecard-friendclick-completion-timing`三份Contract的O3全部從RED改判GREEN，account2首次完整跑完整條每日任務鏈路。

同一輪發現**新問題**：`handle_daily_get()`撞到跟`handle_friend_click()`修復前完全相同的「成功後單次確認閘」bug——`daily_get()`內部19:25:25已成功，但緊接著第二次`BackTitle(acc)`確認失敗，account1最終19:35:56逾時退出，距status_time已772秒、遠超600秒`SECONDARY_TIMEOUT`。這次額外確認一個獨立疊加的複合因素：account2同時段的`friend_click()` 40-loop佔用單執行緒主迴圈近10分鐘，讓account1完全沒被tick到——這正是`pokecard-friendclick-queue-drain-timeout`Contract當初明確稽核過但刻意排除在外的風險，今天第一次真實觸發。

這是「跨帳號長呼叫佔用主迴圈」這個通用觀察的第一個跨帳號真實案例（後續升級進`sikulix-maintain-method`），也是「成功後單次確認閘」Pattern的第二個確認案例（daily_get）。

## 已搬至（2026-12-05 領域規則掃描）

- agent/PROJECT.md §11（重複出處）
