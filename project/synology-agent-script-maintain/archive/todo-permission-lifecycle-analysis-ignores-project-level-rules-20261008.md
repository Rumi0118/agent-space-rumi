# 待辦：permission-lifecycle 分析腳本只讀 user-wide 規則，專案層已有的規則仍被判為 `[NO RULE]`

## 現象

`~/.claude/skills/permission-lifecycle/script/lib-analysis.ps1` 的 `Get-AllowRules -SettingsFile` 只讀 user-wide `~/.claude/settings.json`（目前 0 條）。呼叫它的地方（約在 `lib-analysis.ps1` 第 190、234、316、416 行、`script/analyze-execution-log.ps1` 第 35 行、`script/permission-lifecycle-clean.ps1` 約第 295 行、`hooks/hook-userpromptsubmit-analysis-check.ps1` 第 78／99／126 行）因此都忽略專案層 `<專案根>/.claude/settings.local.json`（目前 432 條）：

- `analyze` 把專案層規則已涵蓋的 pattern 標成 `[NO RULE]`（誤報），也把已被專案層規則涵蓋的 Edit／Write 路徑再次建議成萬用字元（誤報）。
- Signal A／B 與 UserPromptSubmit hook 的 wildcard 建議（例如曾提示 `Bash(cd /c/ClaudeCode/fw-checks; *)`）同樣不看專案層，規則庫的真實樣貌被低估。
- 另有相關觀察：`settings.json` 的 hooks 同時註冊了舊版（`%USERPROFILE%\.claude\hooks\permission-lifecycle\*.ps1`，舊程式碼）與新版（`skills\permission-lifecycle\hooks\*.ps1`），同一事件會跑兩套；與 `items/todo-permission-lifecycle-hooks-dir-untracked-by-manifest-20261001.md` 同源。

重驗方式：在 `lib-analysis.ps1` 搜尋 `function Get-AllowRules`，若函式只接收一個 `-SettingsFile`（user-wide）、沒有讀專案層檔案的參數或邏輯，現象仍成立。

## 為什麼不能直接處理

這是 permission-lifecycle skill 的程式碼修改（跨 lib、分析腳本、hook、測試與 SKILL 版本），要依 SKILL 的純 ASCII、tests/self 與版本規則執行；舊版 hook 重複註冊的處置牽涉 `settings.json` 的 hook 註冊，需要另行判斷。收尾當下不順手改。

## 建議下一步

1. `lib-analysis.ps1` 新增「有效規則集合」函式（user-wide 加專案層 `settings.local.json`，專案根由參數或環境決定，檔案不存在或 JSON 壞掉時退回只用 user-wide），`Get-AllowRules` 的呼叫端改用它，僅用於「是否已涵蓋」的判斷。
2. 規則**寫入**方向不變：新增與合併仍只進 user-wide（§D），專案層仍只允許 `clean-project-rules` 的移除。
3. 新增 `tests/self` 測試（含專案層規則涵蓋的 fixture），跑 `tests/self/run-all.ps1`；腳本維持純 ASCII；SKILL 版本號 minor 升版並更新說明。
4. 舊版重複 hook 註冊：確認後另列為該 hooks 目錄 item 的補充，不在本項動 `settings.json`。

## Tier 判定

Tier 2。風險篩：改的是 `~/.claude/skills/permission-lifecycle`（agent-space-rumi 的個人 skill，非 agent-framework 共用治理檔），分析為唯讀、git 可回復，不屬 Tier 1；規劃複雜度篩：跨多個檔案，需要書面計畫。

## Contract

- 範圍：`skills/permission-lifecycle`（`script/lib-analysis.ps1`、`script/analyze-execution-log.ps1`、`script/permission-lifecycle-clean.ps1`、`hooks/hook-userpromptsubmit-analysis-check.ps1`、`tests/self/`、`SKILL.md`）。不改 `settings.json`、不改 hook 註冊、不改寫入方向。
- 目標：分析與建議把專案層規則也算入「已涵蓋」，`[NO RULE]` 不再對專案層已涵蓋的 pattern 誤報。
- **驗收條件**：
  1. 新增「有效規則集合」函式，讀 user-wide 加專案層；專案層檔案缺漏或 JSON 損壞時不拋錯、退回 user-wide。
  2. `analyze-execution-log.ps1`、`Get-RulelessPatterns`、`Get-UnifiedSuggestions`、`Get-EditWritePathClusters` 與 UserPromptSubmit hook 的涵蓋判斷都使用有效規則集合。
  3. 寫入類動作（`add-rule`／`remove-rule`／`update-watermark`）與 `clean-project-rules` 的行為與方向不變，`permission-lifecycle-clean.ps1` 的 user-wide 涵蓋檢查語意不被放寬。
  4. 新增 `tests/self` 測試：專案層規則涵蓋的 pattern 不再被標為 `[NO RULE]`；專案層缺檔／壞 JSON 的退回行為；`tests/self/run-all.ps1` 結果不比修改前差（修改前基準先記錄）。
  5. 修改的 `.ps1` 全為純 ASCII（`test-ascii.ps1` 通過）；SKILL.md 版本升版並描述新行為。
  6. 以現況（專案層 432 條）實跑 `analyze`，`[NO RULE]` 清單與修改前相比，被專案層涵蓋者消失，其餘不變。

## Plan

1. 先跑 `tests/self/run-all.ps1` 記基準；實跑 `analyze` 存修改前輸出。
2. `lib-analysis.ps1`：新增 `Get-PLProjectRulesPath`（依 cwd 找 `.claude/settings.local.json`）與 `Get-EffectiveAllowRules -SettingsFile [-ProjectSettingsFile]`（合併、去重、失敗退回）。
3. `analyze-execution-log.ps1`、`lib-analysis.ps1` 內 `Get-RulelessPatterns`／`Get-UnifiedSuggestions`／`Get-EditWritePathClusters` 呼叫端、`hook-userpromptsubmit-analysis-check.ps1` 改用有效規則集合；`permission-lifecycle-clean.ps1` 約第 295 行維持 user-wide。
4. 新增 `tests/self/test-project-rules.ps1`；跑 `run-all.ps1` 對照基準。
5. SKILL.md 升版與說明；實跑 `analyze` 對照修改前。

## QA（逐項驗收）

| # | 結果 | 證據 |
|---|---|---|
| 1 | PASS | 新增 `Get-PLProjectSettingsFiles`、`Get-EffectiveAllowRules`；`test-project-rules.ps1`「effective rules include project-level rule」與「corrupt or missing project file ... does not throw」PASS |
| 2 | PASS | `Get-RulelessPatterns`、`Get-WildcardSuggestions`（經 `Get-UnifiedSuggestions`）、`Get-EditWritePathClusters` 新增 `-ProjectSettingsFile`；`analyze-execution-log.ps1` 與 UserPromptSubmit hook 傳入專案層檔案清單；測試「with project file: mytool no longer ruleless」PASS |
| 3 | PASS | `Get-AllowRules` 仍只讀單一檔；`permission-lifecycle-clean.ps1` 未修改、仍用 `Get-AllowRules -SettingsFile $USER_SETTINGS`（測試斷言）；`Get-RuleConsolidation` 未改；`test-rule-count.ps1` 全 PASS |
| 4 | PASS | 新增 `tests/self/test-project-rules.ps1`（10 項斷言全 PASS）；修改前基準 `run-all` 為 test-deploy 2 個 FAIL，修改後同樣只有該 2 個 FAIL（`PreToolUse hard-deny hook not newly registered`、`no code files in data dir`，與舊版 hook 目錄並存有關，修改前即存在），無新增失敗 |
| 5 | PASS | `test-ascii.ps1` PASS；SKILL.md 升為 v1.18.0 並新增「Coverage judgments see project-level rules too」說明，`test-docs.ps1` 改檢查 v1.18.0 且 PASS |
| 6 | PASS | 自 `C:\ClaudeCode` 實跑 `analyze`：修改前 `[NO RULE]` 5 項，修改後 4 項；消失的是已被專案層規則涵蓋的 `ssh -p 23231 root@rumi725p.synology.me 'cd /home/j...`，其餘 4 項不變 |

實作中發現並一併修正：專案層規則含不合法萬用字元（例如未配對 `[`）時，`Test-CommandCovered` 的 `-like` 會拋 `WildcardPatternException` 中斷整份分析；改為略過該條規則（`try/catch`），並加兩項測試。

## State Tracker

- 目前階段：QA 完成，已封存。完成：Contract／Plan／Execute（commit 13dcace）／QA。下一步：無。舊版 hook 重複註冊仍由 `todo-permission-lifecycle-hooks-dir-untracked-by-manifest-20261001.md` 追蹤，未動 settings.json。

## Session Log

- 2026-10-08：Tier 2；在 `C:\ClaudeCode	mp\pl` 副本修改與測試，轉 LF 後發布到 NAS（13dcace），本機 clone 快轉；6/6 PASS。
