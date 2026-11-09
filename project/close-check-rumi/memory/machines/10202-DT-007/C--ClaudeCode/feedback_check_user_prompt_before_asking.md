---
name: feedback_check_user_prompt_before_asking
description: 問使用者之前先查專案 USER-PROMPT.md／SPEC 有沒有已答過；synoagentcli 本機可讀 office 文件（含投影片）
metadata:
  node_type: memory
  type: feedback
  originSessionId: 0af1585a-ae08-4102-ae06-b57c316e13fc
  modified: 2026-11-06T02:42:13.203Z
---

ASK 使用者之前，先 grep 專案的 `USER-PROMPT.md` 與 `SPEC.md` 找有沒有已回答過同一類問題；已有答案就照做，並把它寫進對應 item 的執行指示，不要再問。

**Why**：2026-11-06 token-saving review-7 問「簡報視覺檢查拿不到 office 分頁怎麼辦」，使用者回「利用 /home/jenkins/agent-knowledge/synology-office/synoagentcli 處理／這個我回答超多次了／專案裡面沒有寫嗎」。USER-PROMPT.md 2026-10-20 早已寫「有安裝 synoagentcli 的 PC 都可以去讀」，但 slides item 沒寫進執行指示，導致重複詢問。

**How to apply**：
- 讀寫 office.synology.com 文件（投影片、試算表、文件）預設用本機已安裝並登入的 synoagentcli（說明在 agent-knowledge `synology-office/synoagentcli`），不要說「沒有分頁所以做不到」。
- 準備 AskUserQuestion 前，對問題關鍵字 grep 該專案 USER-PROMPT.md；命中就改成寫入 item，不提問。
- 相關：[[feedback_consolidate_blocked_asks_into_one]]
