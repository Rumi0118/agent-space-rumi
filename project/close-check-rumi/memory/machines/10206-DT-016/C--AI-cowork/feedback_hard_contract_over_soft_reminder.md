---
name: feedback-hard-contract-over-soft-reminder
description: Sonnet 反覆同樣錯誤時，優先走「契約層硬拒絕」而不是「規範層軟提醒」；SKILL/文字提示對 LLM 的 drift 沒有可靠約束力
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 81710acd-42de-42f3-be0a-97acad4739c8
  modified: 2026-08-07T17:37:21.601Z
---

**規則**：當 Sonnet 在同一類事情上反覆犯錯（例如反覆創錯目錄、反覆選錯路徑、反覆忽略同一個檢查），治理方案要走**契約層硬拒絕**，不能只靠 SKILL / 規範 / 提示這種軟性層次。

**Why：**
- 2026-08-08 taxonomy 重整（plan `synthetic-giggling-owl`）的直接觸發：使用者強調「請確實處理到 sonnet 都不會搞亂的程度」「我受夠一直整理資料夾了，應該十次有了」——就是這個規則的原話。
- 根因：LLM 在 decode 時優先執行使用者當下指令，主動增加「檢查步驟」屬於 increment cost，會被 drop。這是**注意力經濟學**，不是紀律問題。加 SKILL 提醒沒用，會 drift。
- 反例：舊 `meta-manage-skill-repo` SKILL 已經寫得清清楚楚「哪類資產放哪」，Sonnet 還是照樣犯 `09-archived/`、root 掛 SKILL 等錯——因為 SKILL 只是「載入時看一眼」，沒有執行時強制。
- 正例：`synology-git-backend` v2.0.0 加 taxonomy rule engine——每次 write 從 remote `cat TAXONOMY.rules.json`，違反直接 REFUSE、fail-closed。Sonnet 無論帶不帶 flag、有沒有 read 過、上一步做了什麼都繞不過。

**How to apply：**
- 觀察「同一類錯誤重複 N 次」的 pattern（用戶說「我受夠了」「N 次了」是強訊號）
- 判斷該錯誤是否可以在**契約層**（backend script、hook、settings.json、PreToolUse）機械化檢查
- 如果可以 → 優先走契約層硬拒絕（deny + hint 引導修正）；SKILL/規範只是輔助說明
- 如果契約層無法檢查（純判斷題）→ 才回到 SKILL 層，但要明說「這只是提醒，會 drift」
- **避免的反模式**：「我在 SKILL 加一句『請注意 X』」——這對重複性錯誤基本無效
- **配套原則**：契約層硬拒絕要有清楚的 hint 訊息（Cause / Impact / Fix，QA rule #14），否則 Sonnet 只知道「被擋了」不知道「怎麼修」

**設計哲學**：把「路徑正確性」「格式正確性」「配置正確性」從 LLM 判斷力（易 drift）搬到契約層（確定性）。相關：[[feedback-permission-lifecycle-hard-deny]]（destructive 操作走 PreToolUse hard-deny，不靠 SKILL 自律）。
