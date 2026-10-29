---
name: pasted-frontmatter-is-destination-not-new-asset
description: 使用者貼一份帶 frontmatter 的文件、上下文是「改 X / 更新 X / rewrite X」時，那份 frontmatter 描述的是要寫入的 destination asset 的新樣貌，不是要新建 sibling asset。動手前必須確認 destination。
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 745aa955-19e6-40dc-a460-76de0f7f7ef6
  modified: 2026-08-19T06:19:07.291Z
---

當使用者貼一份帶 `name: xxx` / `version: v1.x.x` frontmatter 的文件，且上下文有「改 X」「更新 X」「rewrite X」「幫我依照下面修改」等指令：frontmatter 描述的是 **X 這個既有 asset 的新樣貌**，不是要 create sibling asset。

**Why**: 2026-08-19，使用者原意是把 v1.1.0 執行標準內容整個替換掉 `execute-item/SKILL.md`。我看到貼上的文件 frontmatter 是 `name: execute-item-enforcement version: v1.1.0`（且脈絡談的是「execute-item 的執行標準」），我卻建了一個 sibling skill 資料夾 `skills/execute-item-enforcement/`，又順手起了 plan file + execute-target 3 個產物、還準備 delegate 給 sub-agent。使用者當場說：「我不是叫你改 execute-item 嗎」「你看，這就是沒有經過檢驗的後果 都得重來 更耗 TOKEN」。全部作廢重寫。

**How to apply**:

1. 使用者上下文的動詞是判斷的關鍵：「改 X / 更新 X / rewrite X / 幫我依照下面修改」→ destination 是 X，frontmatter 的 `name` 只是文件的內容識別；「新建 Y / 幫我開 Y」→ 才是新 asset。
2. 動手前如果 frontmatter `name` 與明示 destination 不一致，先 AskUserQuestion 或短句確認一次，比事後刪掉 3–5 個檔案便宜。
3. 別把「先直接改 再自我驗證」當成放行 shortcut：「先直接改」本身仍要對正確 destination 動手。搞錯 destination 的直接改造成的重工，比走 [[asset-set]] + [[execute-division]] 完整流程還貴。這條與 [[feedback-governed-asset-edit-via-asset-set-execute-division]] 呼應。
