---
name: feedback-poka-slides-skill-gate
description: "用 poka mcp `slides_*` tools 前先 `Skill poka:slides` 一次；否則第一支 tool 會被 PreToolUse gate 擋住並要求載入"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 7156f4ce-574c-4b05-90a1-ce62669c8c61
  modified: 2026-08-11T08:55:23.642Z
---

用 poka mcp `slides_*` 系列 tool 之前，先 `Skill poka:slides` 一次（每 session 一次即可）。

**Why**：poka mcp 對 `slides_list_slides / slides_read_slide / slides_insert_* / slides_update_* / slides_delete_element / slides_select_slide` 等一票 tool 都掛了 PreToolUse hook：session 內首次呼叫時，若還沒載入 `poka:slides` skill，會直接以 error 回覆並要求載入。載入後 gate 就不再擋。

**How to apply**：
- 開新 session 打算做投影片工作時，第一件事先呼叫 `Skill poka:slides`
- `poka:mermaid` skill 是「recommended（非 blocking）」— session 開始後每個 slides_* 呼叫都會附上「recommended skill(s) not yet consulted」提醒，但 tool 會照跑。只有真的要用 `slides_insert_mermaid` / `common_render_mermaid` 前才載
- gate 錯誤訊息會直接告訴你哪支 skill 需要載、也給出 `Read <full path>` fallback（skill tool 不能用時可用）
- 這條規則不因 `Skill claude` / `Skill Explore` 等其他 skill 已載入而豁免，是 tool 級 hook
