# 舊 TODO.md 第 521 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 521–529 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[工具][Claude] 修 ask-chatgpt-web State B selector 失效** <sonnet>
  現象：`ask-chatgpt-web.ps1` 偶發 `FAIL / page state unknown`（exit 6）。2026-08-27 的 7786 股票查詢中連續三次重現，DIAG 簽章與 2026-08-09 首次樣本完全相同（`prompt_textarea: null` / `contenteditables_total: 0` / `textareas_visible: 1` / `dialog_count: 5`）。
  證據門檻：資產 KNOWLEDGE.md § `exit-6-flake-observed` 原要求「先補第二筆 State B DIAG 再修」，現已累積 4 筆一致樣本，門檻達成，該節已更新。
  候選修法（KNOWLEDGE.md 已寫好，不要臆測性擴充）：
    - `textarea[name="prompt-textarea"]:visible`
    - 偵測 >=3 個 role=dialog 先關閉再 race
  注意：caller-retry 不是可靠 workaround（三次連續都落在 State B）；open.js 固定無痕匿名視窗是設計，不要改成登入模式。
  資產路徑：<WORK-SCRIPT>\ask-chatgpt-web\
