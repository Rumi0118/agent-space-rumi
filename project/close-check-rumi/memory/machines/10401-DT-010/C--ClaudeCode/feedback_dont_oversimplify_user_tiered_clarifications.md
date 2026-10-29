---
name: dont-oversimplify-user-tiered-clarifications
description: 使用者澄清先前被誤記的決策時，常常不是簡單的二元修正，而是帶著更細的分級/階層模型；寫回文件前先完整追問到底，不要把使用者的第一輪澄清直接簡化成二分法就動筆
metadata:
  node_type: memory
  type: feedback
  originSessionId: f7e89113-988f-4082-9945-539e2bb8b38e
  modified: 2026-10-01T07:00:21.014Z
---

2026-10-01（`project-running-maintain` 專案，三階層分級模型 vs 簡化為「輕量化 Plan 與 Execute 兩階段」案例）：使用者澄清 2026-09-30「Contract/Plan/QA 整組退場」是誤記時，第一輪只說「我那時候說要輕量化只有是 plan 和 execute 的部分」，我據此寫入基底文件與 STATE.md 糾錯註記為「輕量化 Plan 與 Execute 兩階段」。使用者緊接著第二則訊息才補上完整原意：這不是對 Plan/Execute 做均一輕量化，而是依任務規模分三個階層（1. 大型仍跑 Plan Agent 多輪討論／2. 中型改用 `/plan` 模式／3. 小型用簡單對話決定），只有 2、3 該用更適合的方法，並非「全部輕量化」。這已經不是第一次：同一個專案的 [[feedback_cp_keyword_match_user_friction]]、[[feedback_dont_infer_rule_direction_from_slug_name]] 都記錄過使用者抱怨先前 agent 誤解他強調過的原意。

**Why**：使用者在糾正「前一個 agent 搞錯了」這類情境時，傾向把完整原始規劃一次說完，但常常分兩三則訊息才講完全貌；若我在第一輪簡化版就動筆寫回永久文件（基底規範、STATE.md 索引），後面補充來了還要再修一輪，而且如果使用者沒有補充，文件就會永久帶著被簡化掉細節的錯誤版本。

**How to apply**：使用者在澄清/糾正先前記錄錯誤時，若給出的說法明顯是「結論性摘要」（例如「只有 A 和 B 需要輕量化」這種還沒講判準/分級方式的句子），寫入永久文件前，先確認這是否已經是完整原意，或等使用者下一句補充分級細節／判準後再動筆；已經動筆的版本如果使用者後續再補充，要整段重寫而不是疊加修正註記，避免文件裡留下「先簡化、後修正」的多層痕跡。
