# Skill 用新版 /asset-set 重新整理

**狀態**：待辦（2026-12-18 建立）
**來源**：使用者 2026-12-18 原話：「Skill 要用新版的 /asset-set 重新整理過」

範圍：agent-knowledge 的 skills 與 behaviors，以及 agent-framework 的 skills。做法：逐個對照 asset-set 第 1-4 節（kind、檔案形狀、SKILL.md 英文且無具體路徑、版本號、Completion 區塊）。環境資訊已先移到 project 的 machine-env（占位符對照表，只在本機，不進公開 repo）。完成標準：每個 skill 通過 asset-set 結構檢查與責任檢查。

**範圍（2026-12-18 使用者補述）**：目的是整理 agent-knowledge 的 SKILL（`skills/` 20 個、`behaviors/` 1 個）。agent-framework 的 skill 不在這個 item。

**起始盤點（結構檢查：README、USER-PROMPT、version、Loading、Completion、具體路徑、KNOWLEDGE.md）**：
- 只有 `game-sikulix-index`、`qa-execution-mode`（behavior）、`claude-backup`、`game-sikulix-gf2` 以外的大多數 skill 缺 README／USER-PROMPT／version／Loading／Completion 其中數項。
- 13 個缺 README 與 USER-PROMPT；12 個缺 version、Loading、Completion。
- 帶 KNOWLEDGE.md 的 8 個：asset-set 新版規定踩雷改記到 wiki，不再放 asset 內。
- SKILL.md 含具體路徑：`finance-verify-twse-data`、`gemini-cli-deploy`。
