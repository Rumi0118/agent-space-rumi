---
name: feedback-plan-archive-on-completion
description: EnterPlanMode 產生的 plan 檔完成後要壓縮歸檔到 08-archive/plans/，不留在本機 ~/.claude/plans/ 也不進 07-plans/（那是進行中的 plan）
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 81710acd-42de-42f3-be0a-97acad4739c8
  modified: 2026-08-07T17:48:10.301Z
---

**規則**：每一個透過 EnterPlanMode 產生的 plan 檔（`~/.claude/plans/<random-name>.md`），執行完畢後要：

1. 壓縮成 `<sensible-name>-archived-YYYYMMDD.tar.gz`
2. 上傳到遠端 `08-archive/plans/<sensible-name>-archived-YYYYMMDD.tar.gz`
3. 刪除本機 `~/.claude/plans/<random-name>.md`

**Why：**
- 2026-08-08 使用者原話：「完成的 plan 檔要 upload 但是要壓縮 archive → 以後都這麼做」——直接建立這條規則。
- 情境：`~/.claude/plans/synthetic-giggling-owl.md` 是 EnterPlanMode 隨機命名的 plan file。執行完後只留本機造成兩個問題——(a) 跨機器/跨 session 找不到，(b) 本機 plans/ 塞越多越亂。
- 為什麼不留 `07-plans/`：那目錄的定位是**進行中的 plan** + 執行中的 evidence。完成後留在那會跟「還在推進」的 plan 混淆。歸檔就是「這個 plan 這一輪任務結束」的明確標記。
- 為什麼要壓縮：與其他歸檔資產（SKILL、tar.gz）一致；plans 常帶 evidence 子目錄，壓縮把整組打包。單一 .md 檔也一律走 tar.gz 保持統一。
- 為什麼刪本機：git history + tarball 已雙重保險；本機 plans/ 應該只留「未收尾」的 plan，滿了難以判斷哪些還活著。

**How to apply：**

**權威實作在 `/close` 命令的 §先做 C**（`04-commands/close.md`，2026-08-08 加入）——完整的判斷 / 命名 / 命令模板 / 例外處理都寫在那裡。本 memory 只保留設計理由，具體 SOP 以 `/close` 為準。

觸發時機：
- `/close` 掃描時自動處理（不再問）——這是主要路徑
- 使用者說「plan 做完了 / 這個計畫收尾」→ 手動執行同樣的歸檔動作
- session 結束、plan 未歸檔 → 至少提醒

（命名慣例、命令模板、例外處理見 `/close` §先做 C；此處不重複，避免兩份 truth drift。）

**相關**：
- [[feedback-delete-no-archive]] 說「刪檔不建 archive 副本」——那是針對「一般刪除」，這裡是「plan 完成專屬」的明確 archive 慣例，不衝突（08-archive/plans/ 是刻意的 canonical 位置）
- taxonomy `08-archive/plans/[A-Za-z0-9._-]+\.tar\.gz` 已在 TAXONOMY.rules.json allow list
