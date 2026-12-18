# O1 (4) findings
findings 清單（逐條，m＝5）：F-0、F-1、F-2、F-3、F-4。

| id | 描述 | 證據 | disposition |
|---|---|---|---|
| F-0 | 此待辦的確認工作已完成：S1 24 單位與 S2 7 單位皆已判定且有證據（O1_plan_claims.md 表尾 units=24；O1_todo_claims.md units=7） | 兩表 | **fix**（驅動 O2：只改 `TODO.md` 標題行） |
| F-1 | 計畫「共用」第三條 Semaphore deadlock（U15）部分落地：現況僅 `KNOWLEDGE.md:46` 一句提到「2026-08-08 semaphore deadlock 修復」（主題為 Bahamut finish_path）；「scheduler 端移除先寫鎖」「改由 process tracking 管理」兩個要素在 `skills/_inbox/game-automation-ops/` 零命中 | O1_plan_claims.md U15 與其 grep | **defer**：沒有任何未完成待辦承接（`grep -n 'game-automation-ops' TODO.md` 全檔無此項，見 O1_other_mentions.md）；依 Contract 不新增 TODO 項目，於最終回報使用者 |
| F-2 | 計畫目標路徑 `~/.claude/skills/game-automation-ops/`（U24）未落地：該路徑不存在；4 檔在 `skills/_inbox/game-automation-ops/`，SKILL.md frontmatter 缺 `name`／`description`，Skill 工具叫不到 | O1_plan_claims.md U24；O1_todo_claims.md 命令輸出 | **accept**：已被未完成待辦承接。`TODO.md:617`「`- [ ] **[maintenance][Claude] 4 個 skill frontmatter 損壞，停放在 _inbox 待修** <sonnet>`」；涵蓋原句 `TODO.md:619`「game-automation-ops、game-sikulix-gf2、game-sikulix-nikke：frontmatter 只有 version，缺 name 與 description。」與 `TODO.md:622`「修好後要重新 promote 回正式區並加回 registry 卡片。」 |
| F-3 | TODO Notes「在 skill list 出現」（T2）與現況不符（同 F-2 的現象：SKILL 停放） | O1_todo_claims.md T2 | **accept**：承接同 F-2（`TODO.md:621`「現況：已移到 skills 的 _inbox，registry 卡片已移除，Skill 工具叫不到（兩層深不被掃描）。」） |
| F-4 | TODO Notes「計畫文件：workflow-backup/plans/game-automation-ops-skill.md」（T7）路徑過時：該檔已於 `96f22ae` 刪除，封存於 `work-script/_retired/plans-2026-08-20/` | O1_todo_claims.md T7；plan_history.txt | **defer**：無未完成待辦承接；TODO 項目的 Notes 為歷史描述、依 Contract 逐字不動，完成註記改指向本案目錄（O2 固定範本）以提供現行入口 |
