# 舊 TODO.md 第 781 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 781–789 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[長期任務][Claude] 收集 token 節省方法**（sonnet）
  用途：每次 /close 掃到有 token-saving opportunity 但未達 consolidation threshold（次數太少、還沒重演）時，把觀察 append 到這條下面。累積到同一模式反覆出現時，再決定 consolidate 成 script/SKILL 或 memoize 成 memory。
  收集規則：
  - 一次觀察一個 bullet，帶日期 `- YYYY-MM-DD：<觀察>`
  - 描述「什麼工作被重複做了幾次、如果 consolidate 成什麼形式可省什麼」，不描述解法細節
  - 同模式重複出現時，在原 bullet 後追加日期，不新增 bullet
  觀察：
  - 2026-08-13：從 NAS `<NAS-SMB>\download\ClaudeConfig\latest\...` 拉 skill/command payload 覆寫本機一次完整實例（3 個 asset 平行拉）。若未來高頻重演可 consolidate 成 pull-from-claudeconfig-nas script。
