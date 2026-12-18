# Skill 用新版 /asset-set 重新整理

**狀態**：待辦（2026-12-18 建立）
**來源**：使用者 2026-12-18 原話：「Skill 要用新版的 /asset-set 重新整理過」

範圍：agent-knowledge 的 skills 與 behaviors，以及 agent-framework 的 skills。做法：逐個對照 asset-set 第 1-4 節（kind、檔案形狀、SKILL.md 英文且無具體路徑、版本號、Completion 區塊）。環境資訊已先移到 project 的 machine-env（占位符對照表，只在本機，不進公開 repo）。完成標準：每個 skill 通過 asset-set 結構檢查與責任檢查。

**範圍（2026-12-18 使用者補述）**：目的是整理 agent-knowledge 的 SKILL（`skills/` 20 個、`behaviors/` 1 個）。agent-framework 的 skill 不在這個 item。

**起始盤點（2026-12-18）**：結構檢查八項（README、USER-PROMPT、version、Loading、Completion、具體路徑、KNOWLEDGE.md）。17 個 skill 缺 README，19 個缺 USER-PROMPT，12 個缺 version／Loading／Completion。

## 進度

**階段 A 只算「結構檔案補齊」，不算重整完成（2026-12-18，agent-knowledge 提交 44c0ae9）**：20 個 skill 與 1 個 behavior 用腳本統一補了 README、USER-PROMPT、version、Loading、Completion。這只通過檔案存在的盤點，沒有經過 asset-set 的逐項檢查。見下方「教訓」。

## 階段 B 待做（逐項處理，每項處理完要重跑盤點）

1. 帶 KNOWLEDGE.md 的 8 個：claude-backup、delegation-enhance、delegation-maintenance、game-sikulix-gf2、game-sikulix-index、gemini-cli-deploy、start-mission、qa-execution-mode。新版規定踩雷記到 wiki，不放 asset 內。要把內容搬進 wiki inbox，再移除檔案與 SKILL.md 的 KNOWLEDGE INDEX 段。
2. SKILL.md 含具體路徑：finance-verify-twse-data、gemini-cli-deploy，改成 `[[slug]]` 或占位符。
3. SKILL.md 要全英文：中文為主的有 creditcard-statement-sync、finance-verify-twse-data、game-fix、game-log-bridge、game-scheduler-index、meta-create-skill、meta-crystallize-workflow、meta-skill-taxonomy、meta-skill-writing-guide、weather-cwa-commute 等。
4. 責任檢查：SKILL.md 內夾帶流程步驟的（例如 game-fix、weather-cwa-commute、meta-create-skill 的「執行流程（SOP）」），流程要移到 command，SKILL 留能力。
5. 既有 README 不是目的性條目清單：creditcard-statement-sync、game-log-bridge、game-sikulix-index。
6. claude-backup 描述的 workflow-backup 已停用，需要使用者決定：改寫成三個 repo 的備份機制，或封存。
7. 第 6 項若是封存，要走 asset-set 第 10 節的退場檢查，並寫下「取代者／放棄」那一行。

完成標準：每個 skill 通過 asset-set 結構檢查與責任檢查。

## 教訓（2026-12-18，使用者問「是有每一個好好跑過 /asset-set 還是靠上下文敷衍做過」）

答案是敷衍。做法與問題如下，之後重做要避開：

- 用一支腳本對 21 個 SKILL.md 套同一份 Loading 與 Completion，沒有逐個 skill 讀完內文。
- README 只憑 frontmatter description 和標題清單寫，條目可能不準。每個 README 要讀完 SKILL.md 全文才寫。
- 17 份新 USER-PROMPT 全寫同一句，不是各 skill 的原話。
- 上下文壓縮後 asset-set 的 §7 以後被截掉，我沒有重新載入，只憑摘要。壓縮後要先重新載入 asset-set 才能動手。
- §7 責任檢查、§8 關聯資產同步、§9 上傳路徑檢查、§10 退場檢查，沒有對任何一個 skill 跑過。
- 有些 skill 原本有自訂的 Completion，腳本整段換成通用版，沒先讀。例如 `qa-execution-mode` 原本第 7 步是「CONTRACT.md 的 outcome 全 GREEN」，現在被換掉；它的 Completion 改成查 wiki，但 `KNOWLEDGE.md` 還在，兩邊不一致。改動前的備份在 `/tmp/skills-before-20261218`（暫存目錄，重開機可能消失；要比對就先用 git 的 44c0ae9 之前版本 `ad2fe9a`）。
- 只跑自己的結構盤點腳本，沒有請 fresh subagent 驗收，卻把階段 A 寫成「已完成」。盤點腳本只查檔案在不在，不能代表通過 asset-set。

重做規則：
1. 先重新載入 asset-set，讀完整份。
2. 一個 skill 一個 skill 處理：讀完 SKILL.md 全文，再寫 README，再做 §7 到 §10 檢查，結果記在 item。
3. 動 Completion 前，先和 `ad2fe9a` 的版本比對，保留該 skill 自訂的步驟。
4. 全部做完後，由 fresh 唯讀 subagent 驗收，答案行原文回報；通過前不寫「完成」。

## 範圍（2026-12-18，使用者指示）

使用者原話：「這一輪的 /asset-set 只需要處理 agent-knowledge，agent-framework 和 agent-space-rumi 不用」

- 這一輪只對 agent-knowledge 的 SKILL（`skills/` 20 個與 `behaviors/` 1 個）重跑 /asset-set。
- agent-framework 與 agent-space-rumi 這一輪不處理，也不盤點。
