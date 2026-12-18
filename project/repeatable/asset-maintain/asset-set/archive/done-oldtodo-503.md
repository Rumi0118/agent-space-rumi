# 舊 TODO.md 第 503 行（已完成）

- 來源：舊備份 repo 的 `TODO.md` 第 503–511 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [x] **[工具][Claude] ask-gemini-web asset 建置完成**（2026-08-13）
  完成：仿 `ask-chatgpt-web` 建立 `ask-gemini-web`（Playwright + CDP 驅動 Gemini 網頁 UI），透過 `/execute-item` TDD 全部 7 個 items 已 GREEN，資產在 `<WORK-SCRIPT>\ask-gemini-web\`
  Live E2E 對真實 Gemini 帳號驗證兩次連續成功（PASS + 回答 + 實際刪除新對話）
  過程中發現並修正三處與原設計不同的地方（詳見資產 KNOWLEDGE.md）：
    - Gemini 需要真實登入的持久化 Chrome profile（不能像 ChatGPT 那樣用一次性 incognito）
    - 貼上內容要用 `execCommand('insertText')`，Gemini 的 Quill 編輯器不吃 ClipboardEvent 貼上
    - 刪除機制放棄側邊欄 diff（渲染時機不穩定常常誤判 skip），改用 Gemini 自己對話標題列的「刪除」選單，只對目前分頁開著的那則對話下手，更簡單也更安全
  用法：`ask-gemini-web.ps1 -Prompt "<文字>"` 取得 PASS/FAIL + 回答；多輪對話見 SKILL.md
