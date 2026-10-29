---
name: feedback-scope-narrowing-not-a-casual-choice
description: 面對 QA/coverage 相關的範圍縮小決定，不可用多選題輕描淡寫地丟給使用者選；要嘛維持原範圍，要嘛拿出具體理由與證據
metadata:
  type: feedback
  originSessionId: 0a2fd8e3-02ae-4381-a756-386040632aaa
  modified: 2026-08-28
---

在 CONTRACT enforcement 缺口補強 plan（[[project-contract-enforcement-gap-remediation]]）啟動討論時，我用 AskUserQuestion 把「Agent Context Protocol 是否縮小範圍」包成一個選項式問題（"縮小"/"不處理"）。使用者反應：「沒有要收斂，不要隨便縮小我的範圍，測試範圍能隨便縮小嗎，你又在侮辱 QA」。

同一 session 更早，使用者已明確教過一次類似原則：「Coverage-pass 編個理由跳過是對 QA 工作的侮辱」（[[feedback-qa-mode-plan-before-action]] 同源脈絡）。這次的錯誤是把同一個原則的變體（縮小驗證/追蹤範圍）又用一個「感覺很輕鬆」的多選題形式重新犯了一次。

**Why**：QA 情境下，「範圍」（coverage scope、追蹤 scope、驗證 scope）本身就是產出品質的核心保證。把「要不要縮小範圍」設計成 A/B 選單，等於預設縮小是一個和「不縮小」同等重量的選項——但對 QA 工作而言，縮小範圍需要的是具體理由 + 證據支持，不是一次點選就能決定的偏好題。用選單包裝，本質上是在誘導使用者用最低努力的方式同意降低覆蓋率，這正是使用者定義的「侮辱 QA」。

**How to apply**：
- 遇到任何「是否縮小 scope / 是否跳過某個檢查點 / 是否放寬驗證範圍」的決策，不要用 AskUserQuestion 的選項並列方式呈現，除非每個選項都附完整理由與證據，讓使用者做的是「審核我的分析」而非「選一個看起來比較省事的選項」。
- 預設應該先假設「維持原範圍」，除非使用者主動要求縮小並給出理由。
- 當使用者要求「先列 PLAN 給我看你的覺悟」這類話，代表使用者要看的是實質分析深度（讀 code、列出真實 tradeoff、給具體技術方案），不是選單或摘要。應該去讀對應的原始檔案（CONTRACT.md、CONTRACT.rules.json、hook 腳本等）做真的調查，再產出有根據的書面方案。
- 相關：[[feedback-qa-mode-plan-before-action]]（QA 三段式，動手前先給使用者背書）、[[project-contract-enforcement-gap-remediation]]（本次事件的專案脈絡）
