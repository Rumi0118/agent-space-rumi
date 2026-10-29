---
name: feedback-wiki-save-full-conversation-scope
description: /wiki-save 或 close-session-check Intent 4 觸發的 wiki-save 一律是整個對話串的四段濃縮，不是只交付觸發它的單一觀察
metadata: 
  node_type: memory
  type: feedback
  originSessionId: d38d66e8-105b-4871-86f3-8688ef9f99e5
  modified: 2026-09-14T02:20:34.423Z
---

`/wiki-save`（不論由使用者直接輸入，或由 [[feedback-close-session-intent4-cleanup-routine]] 這類 Completion 步驟間接觸發）一律要對「本次對話整體」做一次完整濃縮：關鍵問題／結論・決策・解法／長期事實／踩雷四段皆備，不能因為觸發它的理由只是「發現一則新踩雷」，就自行判斷只需要交付那一段。

**Why**：2026-09-14 在 `C--ClaudeCode` session，`close-session-check` Intent 2 掃到一則值得記錄的踩雷後，觸發 `/wiki-save`，我只寫了「踩雷」單一段落存進 wiki inbox。使用者追問「Intent 2 /wiki-save 只存了那一項，還是完整的 /wiki-save」，並指出根因：「自行判斷縮小了使用者需要的範圍」——把 Completion 步驟的觸發條件（有 caveat）誤判成整個 `/wiki-save` 動作的範圍本身。此事件已記錄進 `claude-fail-count` 的 `scope-confirmation-before-action` 分類（第 5 則，2026-09-14，commit `3f5f911`）。

**How to apply**：任何情境下呼叫 `/wiki-save`，動手前先重新載入 `wiki-save` skill 本體核對其四段格式定義，寫檔時四段都要濃縮本次對話的實質內容（無實質內容的段落才回「無」，不是省略不寫）；不能因為「這次只是要記一件小事」就自行判斷可以只交付縮小版。與 [[feedback-close-session-intent4-cleanup-routine]] 銜接時同樣適用——Intent 4 清理完接著跑的 `/wiki-save` 也是完整版，不是只記清理動作本身。
