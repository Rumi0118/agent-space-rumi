# 舊 TODO.md 第 705 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 705–711 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[maintenance][Claude] permission-lifecycle audit — allow rule 數量超出 watermark** <sonnet>
  Notes:
  2026-08-27 SessionStart hook Signal B 觸發：allow rule 總數 424、watermark 115、delta 309（threshold 30）。
  處理方式：載入 permission-lifecycle SKILL Section C，跑 audit flow，跑完更新 watermark.json。
  待確認的落差：本 session 實測 settings.json permissions.allow 是 112 條、settings/global-permissions-allowlist.json 是 103 條，與 hook 回報的 424 不一致，audit 時要先釐清 hook 的計數口徑（可能跨多個 settings 來源或含 deny/ask）。
  hook 協定要求：新增本項後刪除 <USER-HOME>\.claude\hooks\permission-lifecycle\pending-audit.json，下次 SessionStart 才會在仍超標時重新標記。
