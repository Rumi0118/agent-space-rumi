# 舊 TODO.md 第 575 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 575–582 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[maintenance][Claude] NAS push 假陽性：確認 script 的 fetch 是否已足夠** <haiku>
  Notes:
  原始問題：2026-08-23 session 出現 `git push nas main` 回報 "Everything up-to-date" 假陽性（local tracking ref 提前更新但 NAS ref 實際未更新）。
  2026-08-30 改寫本項：原修法（在 wiki-save SKILL Step 4 的 push 後加 ls-remote 交叉驗證）已失效——Step 4 該日改為呼叫 workflow-backup-git.ps1，不再有裸 git 指令，照原修法會把裸指令請回來。CHANGELOG 已 bump v1.1.0，但是為了 Step 4 改寫，不是本項。
  現況：script 在 push nas 前會跑 `git fetch nas`（lock 協議 step 3），這在結構上就是原修法要手動做的事——刷新 tracking ref。
  2026-08-30 實測一次：local HEAD / nas ls-remote / nas tracking ref 三者完全一致，無假陽性。
  剩餘動作：這只是單次健康狀態觀察，不足以證明不會復發。後續若再遇到 "Everything up-to-date" 但 NAS 實際落後，就在 script 的 push nas 後加一段 ls-remote 比對；若數週未再出現，直接刪掉本項。
