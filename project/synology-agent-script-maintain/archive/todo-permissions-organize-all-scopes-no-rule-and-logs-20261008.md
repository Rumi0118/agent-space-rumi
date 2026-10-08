# 待辦：`/permissions-organize` 沒有涵蓋所有範圍——`[NO RULE]` 高頻 pattern 與 whitelist／deny log 被漏掉

## 現象

2026-10-08 `/close-check-rumi` 步驟 6 的稽核回報「0 項變更」，除了只看 user-wide（已另案 `archive/todo-permissions-organize-misses-project-level-rules-20261008.md` 修正）外，還漏掉下列範圍：

- **一次性 allow（只點「允許一次」）不會進任何 settings 檔**，hook 看不到使用者的選擇，只能以 `execution-log.jsonl`（資料目錄 212 筆）的 `analyze` 輸出作代理指標：`[NO RULE]` 高頻 pattern 就是「反覆被問、卻沒有規則」的候選。`commands/permissions-organize.md` 只寫「判斷 `[NO RULE]` 高頻 pattern」一句，沒要求逐項處理，也沒要求處理不了的落地成待辦，這次實際被略過。
- SKILL §C-3 步驟 6（`whitelist-log-tail`／`whitelist-log-groups`）與步驟 7（`deny-log-tail`）未列入 command 的執行段與回報格式，這次也沒跑。
- 回報格式沒有「`[NO RULE]` 處理結果」與「whitelist／deny log 檢查」欄位，所以漏掉也看不出來。

重驗方式：讀 `commands/permissions-organize.md`，若「執行」段沒有 `whitelist-log-tail`／`deny-log-tail`，或沒有要求 `[NO RULE]` 逐項處理並把不處理者寫成待辦，現象仍成立。

## 為什麼不能直接處理

`commands/permissions-organize.md` 是 slash command 定義（部署到本機），本 session 當時正在執行 `/close-check-rumi`，使用者已要求先記錄再走 `/project-run`，不在收尾時順手改。

## 建議下一步

修改 `agent-space-rumi/commands/permissions-organize.md`，讓固定流程涵蓋所有範圍：
1. `analyze` 的每個 `[NO RULE]` 高頻 pattern 逐項處理：固定 CLI／已有腳本者 `add-rule` 到 user-wide；詞幹為可執行任意內容或破壞性者（沿用既有不合併清單）不加規則；帶動態參數又沒有對應腳本者不在稽核中即興造腳本。凡不加規則者，依三段式（現象／為什麼不能直接處理／建議下一步）寫成待辦，不得只在回報裡提一句。
2. 加入 §C-3 步驟 6（`whitelist-log-tail`、`whitelist-log-groups`）與步驟 7（`deny-log-tail`），並寫明判準以 SKILL 為準。
3. 回報格式新增「`[NO RULE]` 處理」「whitelist-log」「deny-log」欄位，使五個範圍（user-wide、專案層、`~/.claude/settings.local.json`、exec-log `[NO RULE]`、whitelist／deny log）在報告中各有一行。
4. 腳本層的缺口（`analyze` 不看專案層規則）另案：[[todo-permission-lifecycle-analysis-ignores-project-level-rules-20261008]]。

## Tier 判定

Tier 3。風險篩：只改 agent-space-rumi 個人 repo 的單一 command 檔，git 可完整回復；規劃複雜度篩：單一檔案、一步可決定。

## Contract

- 範圍：只改 `commands/permissions-organize.md`（並部署到本機）；不改 `permission-lifecycle` SKILL 與腳本。
- 目標：固定流程涵蓋所有範圍，漏掉時回報格式本身就看得出來。
- **驗收條件**：
  1. 「執行」段要求 `analyze` 的每個 `[NO RULE]` 高頻 pattern 逐項處理，並明訂「加 rule」或「寫成待辦」二選一，不得只回報。
  2. 「執行」段含 `whitelist-log-tail`、`whitelist-log-groups`、`deny-log-tail` 三個 action，且指向 SKILL §C-3 步驟 6／7 的判準。
  3. 不加規則的 `[NO RULE]` pattern 要求寫成三段式待辦（現象、為什麼不能直接處理、建議下一步），並沿用既有不合併詞幹清單。
  4. 回報格式新增 `[NO RULE]` 處理、whitelist-log、deny-log 三欄，加上既有欄位後涵蓋五個範圍。
  5. 邊界段與既有內容（frontmatter、範疇變更記錄、單一定義來源、不硬編碼路徑、寫入只限 user-wide）保持一致，不與前一次修改衝突。
  6. 部署後 `~/.claude/commands/permissions-organize.md` 與 repo 版本內容相同。

## QA（逐項驗收）

| # | 結果 | 證據 |
|---|---|---|
| 1 | PASS | 「執行」段新增「`[NO RULE]` 高頻 pattern 逐項處理，不得只在回報提一句」，明訂加 rule 或寫成待辦二選一、不得留空 |
| 2 | PASS | 「執行」段新增 `whitelist-log-tail`、`whitelist-log-groups`、`deny-log-tail`，註明判準以 SKILL §C-3 步驟 6／7 為準 |
| 3 | PASS | 不加規則者依三段式寫成待辦；詞幹沿用上方既有不合併清單；動態參數無腳本者不即興造腳本 |
| 4 | PASS | 回報格式新增 `[NO RULE]` 處理、whitelist-log、deny-log 三欄；邊界段新增「稽核範圍必須完整」五處清單 |
| 5 | PASS | frontmatter、兩則範疇變更記錄、單一定義來源段、寫入只限 user-wide 的邊界均未動；`diff` 只有新增行與一行改寫 |
| 6 | PASS | `deploy-item -Op create` 後 `diff ~/.claude/commands/permissions-organize.md <clone>/commands/permissions-organize.md` 無差異 |

## State Tracker

- 目前階段：QA 完成，已封存。完成：Contract／Plan／Execute（commit 173c626）／QA。下一步：無。

## Session Log

- 2026-10-08：Tier 3，主 session 直接修改；發布 173c626；本機 clone 快轉並部署；6/6 PASS。
