# Skill 用新版 /asset-set 重新整理

**狀態**：待辦（2026-12-18 建立）
**來源**：使用者 2026-12-18 原話：「Skill 要用新版的 /asset-set 重新整理過」

範圍：agent-knowledge 的 skills 與 behaviors，以及 agent-framework 的 skills。做法：逐個對照 asset-set 第 1-4 節（kind、檔案形狀、SKILL.md 英文且無具體路徑、版本號、Completion 區塊）。環境資訊已先移到 project 的 machine-env（占位符對照表，只在本機，不進公開 repo）。完成標準：每個 skill 通過 asset-set 結構檢查與責任檢查。

**範圍（2026-12-18 使用者補述）**：目的是整理 agent-knowledge 的 SKILL（`skills/` 20 個、`behaviors/` 1 個）。agent-framework 的 skill 不在這個 item。

**起始盤點（2026-12-18）**：結構檢查八項（README、USER-PROMPT、version、Loading、Completion、具體路徑、KNOWLEDGE.md）。17 個 skill 缺 README，19 個缺 USER-PROMPT，12 個缺 version／Loading／Completion。

## 進度

**階段 A 已完成（2026-12-18，agent-knowledge 提交 44c0ae9）**：20 個 skill 與 1 個 behavior 補齊 README（17 份新寫）、USER-PROMPT（17 份新建，內容為使用者原話「Skill 要用新版的 /asset-set 重新整理過」）、version（缺的補 v1.0.0，有改的升 patch）、Loading、Completion。重跑結構盤點，只剩下列階段 B 的項目。

## 階段 B 待做（逐項處理，每項處理完要重跑盤點）

1. 帶 KNOWLEDGE.md 的 8 個：claude-backup、delegation-enhance、delegation-maintenance、game-sikulix-gf2、game-sikulix-index、gemini-cli-deploy、start-mission、qa-execution-mode。新版規定踩雷記到 wiki，不放 asset 內。要把內容搬進 wiki inbox，再移除檔案與 SKILL.md 的 KNOWLEDGE INDEX 段。
2. SKILL.md 含具體路徑：finance-verify-twse-data、gemini-cli-deploy，改成 `[[slug]]` 或占位符。
3. SKILL.md 要全英文：中文為主的有 creditcard-statement-sync、finance-verify-twse-data、game-fix、game-log-bridge、game-scheduler-index、meta-create-skill、meta-crystallize-workflow、meta-skill-taxonomy、meta-skill-writing-guide、weather-cwa-commute 等。
4. 責任檢查：SKILL.md 內夾帶流程步驟的（例如 game-fix、weather-cwa-commute、meta-create-skill 的「執行流程（SOP）」），流程要移到 command，SKILL 留能力。
5. 既有 README 不是目的性條目清單：creditcard-statement-sync、game-log-bridge、game-sikulix-index。
6. claude-backup 描述的 workflow-backup 已停用，需要使用者決定：改寫成三個 repo 的備份機制，或封存。
7. 第 6 項若是封存，要走 asset-set 第 10 節的退場檢查，並寫下「取代者／放棄」那一行。

完成標準：每個 skill 通過 asset-set 結構檢查與責任檢查。
