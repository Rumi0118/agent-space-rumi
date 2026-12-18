# rulings（使用者逐字裁示；2026-11-01 E1 AskUserQuestion）

- R1（呼叫點 handle_daily_reward ~1399 的 daily_reward_v2）：使用者選「保留 v2 呼叫」
  - 問題原文：「PokeCard.py 的 handle_daily_reward（約 1399 行）目前呼叫的是我 11-01 00:50 沒經你逐字允許就換成的 daily_reward_v2。這個呼叫點要怎麼處理？」
  - 答案原文：「保留 v2 呼叫」
- R2：尚未取得（E3 以具體 diff 詢問）
- R3（驗證做不出來時可標未驗證並寫 unverified.md）：答案原文「可以標未驗證（Recommended）」
- R4（無直接證據成因的症狀只記錄、擱置；題目已寫明「可能一行程式都不改」）：答案原文「可以擱置，可能不改任何程式（Recommended）」

注意：以上為使用者在 AskUserQuestion 的答覆，非 subagent 轉述。R2 未取得前，PokeCard.py diff 必須為 0。
