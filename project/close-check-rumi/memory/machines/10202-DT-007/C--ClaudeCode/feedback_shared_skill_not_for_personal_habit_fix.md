---
name: feedback-shared-skill-not-for-personal-habit-fix
description: 提議把「個人習慣性檢查點」寫進共用 SKILL.md（如 close-session-check）被使用者拒絕——共用資產的規則要對所有使用者通用，不能為了修正自己的執行疏漏就加進去
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 7ac73465-5f3b-4a41-9bab-cb9c6206b0ae
  modified: 2026-09-12T18:01:04.960Z
---

不要把「這是我這次沒做到，所以以後在共用 SKILL 裡加一步強制檢查」當成 consolidation 建議提給使用者，如果那個 SKILL 是共用資產（例如 `close-session-check`，不是使用者專屬工具）。

**Why**：使用者明確說「這是我個人的習慣，不能寫進 SKILL 會影響到別人」。共用 SKILL/command 的規則變更會影響所有使用它的人或 session，不能因為這次是「我（執行者）忘了套用 KNOWLEDGE INDEX 裡已寫的規則」就順手提議在共用資產裡加一道強制步驟——那是把個人執行紀律的缺失，錯誤地轉嫁成對所有使用者都要遵守的新規則。

**How to apply**：Intent 2（token-saving）觀察到「規則存在但執行時沒套用」這類失敗時，正確路由是記到 `claude-fail-count`（已有 `memory-directive-not-executed` 分類）當作個人執行紀律的教訓，而不是提案修改共用 SKILL.md 本體去加檢查點。只有當使用者自己主動說「這個規則本身有問題／該調整」時，才進入 asset-set 修法流程；不要在 close-session-check 的 Intent 2 輸出裡，把「我這次沒做到」包裝成「這個共用資產需要改」的建議。

**2026-11-19 補充**：「git 排隊」表與 synology-git-backend 是使用者個人用的，不要把個人用與公用的規則混雜——跟它們有關的新規則（例如「出錯三處都要記」）放個人版資產（close-check-rumi、sgb 自己的 item），不放共用 close-session-check。
