# 舊 TODO.md 第 537 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 537–545 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[maintenance][Claude] 正規化 8 份平鋪 plan 的 Contract 標題** <sonnet>
  Notes:
  TAXONOMY 規定 plans/ 採目錄形式（plans/<name>/<name>.md）；目前有 8 份舊格式平鋪在 plans/ 根下。
  NAS hook 的規則 5 用 case "plans/*/*.md" 比對，平鋪檔進不去，所以現在不受影響。
  但任何一份被遷移成目錄形式的那天，非標準的 Contract 標題就會觸發 fail-closed 硬擋。
  已知至少 plans/skill-registry-migration-plan.md:248 是 "## Contract        <- 執行前寫定..." 這種形式。
  做法：標題改為正好 "## Contract"，註解移到下一行；遷移前先做。
  驗證：grep -c "^## Contract[[:space:]]*$" 每份都要等於 1。
