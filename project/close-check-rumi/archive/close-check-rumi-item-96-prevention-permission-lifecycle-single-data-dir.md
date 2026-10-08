# item 96：【預防方向】permission-lifecycle 資料目錄單一化並將 runtime 產物排除於版控

**優先權**：中

來源：2026-10-08 逐條處理 items/ 時的「先想怎麼讓問題不要出現」步驟，彙整 item 69、76、80、87、88、91、93 的共同根因。

## 現象

hook 目錄、repo skill 目錄、junction 三處各有一份資料／腳本，DATA_DIR 以 $PSScriptRoot 父目錄解析在 junction 下會指到 clone；watermark.json 這類 runtime 產物未被 .gitignore，造成 /space-verify 長期 DIRTY；Signal B 計數口徑（user-wide vs 聯集）不一致導致 pending-audit 每次誤報。

## 為什麼 agent 不能直接處理

修腳本與 hook 屬 governed asset，需 /asset-set；.gitignore 的 watermark.json 項目是低風險，本輪已處理。

## 建議下一步

預防方向：
1. 資料目錄固定為 `~/.claude/hooks/permission-lifecycle/`，腳本以環境變數或明確路徑解析，不依賴 $PSScriptRoot 父目錄。
2. runtime 產物（watermark.json、rule-log、pending-audit.json）一律列入 .gitignore。
3. 規則數計算抽成單一函式，update-watermark 與 SessionStart hook 共用。
4. 暫存目錄路徑的候選 rule 在 analyze 階段直接過濾。

---

## Contract（2026-10-08，使用者裁示照 1~4 四點全做；Tier 1：改治理資產 permission-lifecycle）

**Tier 判定**：Tier 1。理由：改 governed asset（SKILL.md／hook／CLI 腳本）並動 user-wide settings.json hook 註冊，屬影響共用治理檔且難以還原。

**範圍**：`agent-space-rumi/skill/permission-lifecycle/`（SKILL.md、README.md、USER-PROMPT.md、hooks/、script/、tests/self/）、`agent-space-rumi/.gitignore`、`install/space-install.md`、`commands/permissions-organize.md`（若有路徑引用）、本機 `~/.claude/settings.json` 的 permission-lifecycle hook 註冊與 `~/.claude/hooks/permission-lifecycle/` 內的舊程式碼副本。

**不在範圍**：PreToolUse `hook-pretooluse-block.ps1` 目前未註冊於任何 settings（硬擋失效、execution-log 自 2026-09-30 停寫）——只記錄，是否重新註冊另請使用者裁示；item 88/76 的 8 個高頻 pattern 是否包成 work-script 的決定不在此項。

**決策**（為使 criteria 可驗）：
- 規則數口徑定為「僅 user-wide `~/.claude/settings.json`」（與 SKILL §D、README「只追蹤 user-level」一致），推翻 Limitations 第一條的聯集計數；專案層級只作偵測用途不計入。
- 資料目錄＝`$env:PL_DATA_DIR`（測試覆寫用，未設則）`$env:USERPROFILE\.claude\hooks\permission-lifecycle`；程式碼只有一份，住在 skill 目錄（`hooks/`、`script/` 兩個子目錄），資料目錄只放資料。

**Acceptance criteria**：
  1. [data-dir] `lib-analysis.ps1` 提供 `Get-PLDataDir`；hooks／script 內任何腳本都不再以 `$PSScriptRoot` 或其父目錄推導資料位置（pretooluse hook 為效能不載入 lib，內嵌同一行規則，由測試斷言兩者結果一致）。從 junction 式路徑（skill 目錄）執行 `permission-lifecycle-clean.ps1`，讀寫的資料檔全落在 `PL_DATA_DIR` 內，skill 目錄不產生任何資料檔。
  2. [single-copy] skill 目錄只含 `hooks/{hook-session-start,hook-pretooluse-block,hook-userpromptsubmit-analysis-check}.ps1` 與 `script/{lib-analysis,analyze-execution-log,permission-lifecycle-clean}.ps1`；根目錄無任何 `.ps1`、無 `watermark.json` 等資料檔；`~/.claude/hooks/permission-lifecycle/` 內無程式碼副本（`.ps1`／SKILL／README／CHANGELOG／PURPOSE／archive／cowork 已移到 `C:\ClaudeCode\tmp\.trash\20261008\`，資料檔原封不動）。
  3. [gitignore] `.gitignore` 涵蓋 `skill/permission-lifecycle/` 下 `watermark.json`、`rule-log.jsonl`、`execution-log.jsonl`、`deny-log.jsonl`、`whitelist-log.jsonl`、`pending-audit.json`、`analysis-check-state.json`、`analysis-reminded-*.flag`，且 `git check-ignore` 對每一項回報 ignored。
  4. [count] `lib-analysis.ps1` 提供 `Get-PLRuleCount`（user-wide only）；`update-watermark` 與 `hook-session-start.ps1` 都呼叫它；測試以 fixture settings（user-wide N 條、專案層級 M 條）驗證兩者結果都 = N，且 SessionStart 不因專案層級規則產生 audit flag。
  5. [scratch-filter] `Get-EditWritePathClusters` 排除暫存路徑（路徑片段 `\tmp\`、`\tmp_*`、`\scratchpad\`、`\staging\`、`\.trash\`、`\Temp\`）；測試：暫存路徑候選 0 筆，非暫存（如 `...\commands\*.md`）仍出現。
  6. [docs] SKILL.md 升版 v1.17.0，且 Full Hook Reference、From-Zero Install、Verify install、§C-3 呼叫路徑、Limitations（刪除「兩份副本」與「聯集計數」條，新增資料目錄與口徑說明）與實際一致；README.md 同步（刪「兩處分離副本」bullet）；USER-PROMPT.md 附加使用者原文；`install/space-install.md` 的 add-rule 路徑改指 `skills\permission-lifecycle\script\`，`permissions-organize.md` 無過時路徑；`check-references.ps1` 對異動路徑的關聯檔逐一確認。
  7. [deploy] 本機 `settings.json` 的 SessionStart、UserPromptSubmit hook 指向 `skills\permission-lifecycle\hooks\`；實機執行兩支 hook 與 CLI（`update-watermark`、`list-stale`、`analyze`）皆成功且資料落在 `hooks\permission-lifecycle\`；`analyze` 輸出不含暫存路徑候選。
  8. [tests] `tests/self/` 每個 criterion 1~5、7 至少一支可重跑自測，全數 PASS；自測腳本純 ASCII。
  9. [close-out] item 96、69、91、93 搬 archive 並於 STATE.md 標已解決；item 76、88 補註已解決部分與仍待裁示的 pattern 決定（不歸檔）；`check-state-items-consistency.ps1` exit 0；變更經 NAS 端單次 commit+push，三層一致。

## Plan（2026-10-08，Tier 1；Reuse：沿用既有 hooks/、script/ 子目錄與 lib-analysis.ps1，不新建資產）

**分支切法**（execute-division，依序執行）：

- **b1-lib-scripts**（skills：permission-lifecycle, execute-item, tdd）：改 `lib-analysis.ps1` 新增 `Get-PLDataDir`（`PL_DATA_DIR` 優先，否則 `$env:USERPROFILE\.claude\hooks\permission-lifecycle`）與 `Get-PLRuleCount`（user-wide only）；`Get-EditWritePathClusters` 加暫存路徑過濾（`\tmp\`、`\tmp_*`、`\scratchpad\`、`\staging\`、`\.trash\`、`\Temp\`）；`permission-lifecycle-clean.ps1` 的 `update-watermark` 改呼叫 `Get-PLRuleCount`、所有資料路徑改走 `Get-PLDataDir`，移除 `$PSScriptRoot` 推導；`hook-pretooluse-block.ps1` 內嵌同一行資料目錄規則；`hook-userpromptsubmit-analysis-check.ps1` 改用 `Get-PLDataDir`；把根目錄的 `hook-session-start.ps1` 與 `analyze-execution-log.ps1` 搬進 `hooks/` 與 `script/`（`git mv`），`hook-session-start.ps1` 改呼叫 `Get-PLRuleCount` 並去掉聯集計數。測試放 `tests/self/`（純 ASCII）：`test-data-dir.ps1`（criterion 1，含 pretooluse 內嵌規則與 lib 結果一致斷言、從 skill 目錄執行不產生資料檔）、`test-rule-count.ps1`（criterion 4，fixture settings user-wide N／專案 M）、`test-scratch-filter.ps1`（criterion 5）。每支先 RED 再 GREEN。
- **b2-layout-gitignore**（skills：permission-lifecycle, asset-set, execute-item）：刪除 skill 目錄根的舊重複 `.ps1` 與 `watermark.json`（criterion single-copy：根目錄無 `.ps1`、無資料檔，只留 `hooks/` 3 支與 `script/` 3 支）；`.gitignore` 加 `skill/permission-lifecycle/` 下 `watermark.json`、`rule-log.jsonl`、`execution-log.jsonl`、`deny-log.jsonl`、`whitelist-log.jsonl`、`pending-audit.json`、`analysis-check-state.json`、`analysis-reminded-*.flag`；測試 `tests/self/test-layout.ps1`（criterion 2 的 skill 目錄部分）與 `tests/self/test-gitignore.ps1`（`git check-ignore` 逐項回報 ignored）。
- **b3-docs**（skills：permission-lifecycle, asset-set）：`SKILL.md` 升 v1.17.0（Full Hook Reference、From-Zero Install、Verify install、§C-3 呼叫路徑、Limitations 刪「兩份副本」與「聯集計數」條並新增資料目錄與口徑說明）；`README.md` 刪「兩處分離副本」bullet；`USER-PROMPT.md` 附加使用者原文；`install/space-install.md` 的 add-rule 路徑改指 `skills\permission-lifecycle\script\`；檢查 `commands/permissions-organize.md` 無過時路徑；對異動路徑跑 `check-references.ps1`，逐一確認關聯檔。
- **b4-deploy**（skills：permission-lifecycle, execute-item）：本機 `~/.claude/settings.json` 的 SessionStart、UserPromptSubmit hook 改指 `skills\permission-lifecycle\hooks\`；把 `~/.claude/hooks/permission-lifecycle/` 內 `.ps1`、SKILL、README、CHANGELOG、PURPOSE、archive、cowork 舊副本移到 `C:\ClaudeCode\tmp\.trash\20261008\`（資料檔不動）；實機執行兩支 hook 與 CLI（`update-watermark`、`list-stale`、`analyze`），確認資料落在 `hooks\permission-lifecycle\`、`analyze` 輸出不含暫存路徑候選；測試 `tests/self/test-deploy.ps1`（criterion 2 資料目錄部分與 criterion 7）。
- **b5-close-out**（skills：asset-set, project-run）：item 96、69、91、93 搬 `archive/` 並於 `STATE.md` 標已解決；item 76、88 補註已解決部分與仍待裁示的 pattern 決定（不歸檔）；`check-state-items-consistency.ps1` 跑到 exit 0；NAS 端單次 commit+push，本機鏡像 `git merge --ff-only`，三層一致。`tests/self/` 全數重跑 PASS（criterion tests）。

**工作方式**：在 `C:\ClaudeCode\tmp` 複本開發與跑 PowerShell 測試，完成後上傳 NAS 單次 commit+push。

### Plan 修訂 R1（Plan QA Gate 第 1 輪回應；改 Plan 的是 Plan 作者）

- **b1 補強**：
  - 暫存路徑過濾作用在「輸入 entry」（Edit/Write 與 Bash 皆然），於 `Get-EditWritePathClusters`、`Get-RulelessPatterns`、`Get-UnifiedSuggestions` 共用的入口 helper 內過濾，因此暫存檔不會灌進父層 key（如 `C:\ClaudeCode\**`）；`test-scratch-filter.ps1` 加三組斷言：單檔暫存路徑 0 筆、Bash 帶 `\tmp\` 候選 0 筆、父層 key 計數不含暫存 entry。
  - `Get-PLRuleCount` 與 `hook-session-start.ps1` 可注入 settings 來源：`Get-PLRuleCount -SettingsPath`，hook 以 `$env:USERPROFILE` 解析 user-wide settings（測試覆寫 `USERPROFILE` 指向 fixture）；移除寫死的 `C:\ClaudeCode\.claude\settings.local.json` 讀取。`test-rule-count.ps1` 用 fixture 驗 user-wide N、專案 M 時兩處都 = N 且不產生 audit flag。
  - `analyze-execution-log.ps1`、`lib-analysis.ps1` 同納入資料路徑改走 `Get-PLDataDir`；`test-data-dir.ps1` 對 `hooks/` 與 `script/` 全部 6 支腳本做靜態掃描，斷言無 `$PSScriptRoot`／`Split-Path ... -Parent` 推導資料位置的殘留。
  - 每支測試純 ASCII，`tests/self/test-ascii.ps1` 對 `hooks/`、`script/`、`tests/self/` 全部 `.ps1` 掃非 ASCII 位元組；b2、b4 的測試同樣先 RED 再 GREEN。
- **b2 補強**：`git ls-files` 檢查資料檔（`watermark.json`、`rule-log.jsonl`、`execution-log.jsonl`、`deny-log.jsonl`、`whitelist-log.jsonl`、`pending-audit.json`、`analysis-check-state.json`、`analysis-reminded-*.flag`）是否已被追蹤，已追蹤者 `git rm --cached`；`test-gitignore.ps1` 同時斷言 `git check-ignore` 全回報 ignored 且 `git ls-files` 對這些檔案 0 筆。
- **b3 補強**：SKILL.md 全文掃過並修正過時敘述：`$DATA_DIR = Split-Path`／`$PSScriptRoot` 自定位敘述、Hook 1 Full logic、C-1 allow list 口徑、`<permission-lifecycle-hook-script>` placeholder 的解析目標改為 skill 目錄 `script/`（含 MEMORY 引用說明）、From-Zero Install Step 2 的 blanket allow rules 路徑、Limitations 的 `$PSScriptRoot` 與 v1.10.0 跨機手動步驟條、`workmode.json hooks_to_ensure` 與 sync bucket 的說明；同步更新 skill 目錄 `CHANGELOG.md`（若不存在則依 asset-set 慣例以 git 為準並在 SKILL 註明）。在 Limitations 記錄「PreToolUse 硬擋 hook 未註冊、execution-log 自 2026-09-30 停寫，重新註冊待使用者裁示」。
- **b4 補強**：
  - 盤點 `~/.claude/hooks/permission-lifecycle/` 的 `archive`、`cowork`、`PURPOSE` 是否含獨有內容，移到 `C:\ClaudeCode\tmp\.trash\20261008\`（可還原，不刪除）。
  - 處理 settings.json 的 `Read`/`Write`/`Edit`/`Bash` blanket allow：確認目前 allow 規則涵蓋 `skills\permission-lifecycle\**`，缺則新增，避免 CLI 與 hook 再觸發詢問。
  - 檢查 `workmode.json hooks_to_ensure` 與 sync bucket，必要時改指新路徑，避免 NAS-pull 寫回舊路徑；若屬 shared governance 另案處理則註記於 item，不在本輪動手。
  - `test-deploy.ps1` 加負向斷言：`settings.json` 的 PreToolUse 未新增 `hook-pretooluse-block.ps1`。
  - 重跑 `update-watermark` 後檢查既有 `pending-audit.json` 是否為聯集口徑遺留的過期誤報，並清理。
- **b5 補強**：歸檔 item 69、91、93 前逐項對照其現象已由本輪何項修復並留證據於 item；80、87 已於先前歸檔，註記即可。regression：執行 `tests/self/` 全部既有與新增測試。
- **工作環境**：`C:\ClaudeCode\tmp\work96\` 為 NAS repo 的 `git clone`（含 `.git`），`git mv` 在此執行；最後以 NAS 端為準單次 commit。
- **決策揭露**：規則數口徑（僅 user-wide）為 Contract 內已宣告的決策，結案時回報使用者可推翻。

### Plan 修訂 R2（Plan QA Gate 第 2 輪回應）

- **b1 前置步驟 b1.0（先於任何刪除）**：對根目錄與 `hooks/`、`script/` 的同名檔（`hook-pretooluse-block.ps1`、`hook-userpromptsubmit-analysis-check.ps1`、`lib-analysis.ps1`、`permission-lifecycle-clean.ps1`）逐檔 `diff`，以 `hooks/`、`script/` 為基底，把根目錄獨有內容合入：`hook-pretooluse-block.ps1` 的 `git-clean-gitignored-only`（`git clean -X`）白名單、`lib-analysis.ps1` 兩份差異（`script/` 版有 `-Rules` 參數為較新，保留並確認根目錄無獨有內容）、`permission-lifecycle-clean.ps1` 約 190 行差異（逐段判斷獨有內容），資料路徑寫法統一改走 `Get-PLDataDir`。差異清單與合併決定記入 item 的 Session Log；測試（`tests/self/test-merge-content.ps1`）斷言 `git clean -X` 白名單與 `-Rules` 參數仍在。b2 刪根目錄舊 `.ps1` 必須在 b1.0 通過後才進行。
- **test-layout.ps1 範圍**：只檢查 skill 目錄根的 `.ps1` 與資料檔；`archive/` 內已追蹤的歷史 `.ps1` 為明訂例外。`test-data-dir.ps1` 靜態掃描範圍明訂為 `hooks/` 與 `script/`，不含 `archive/`。

### Plan 修訂 R3（Plan QA Gate 第 3 輪 PASS 的 Minor 併入）

- b1.0 盤點範圍擴大為 skill 目錄根的**所有** `.ps1`；`hook-session-start.ps1`、`analyze-execution-log.ps1` 搬移前先確認 `hooks/`、`script/` 無同名檔，有則比照 diff。`permission-lifecycle-clean.ps1` 約 190 行差異的 diff 輸出留存於 Session Log 作證據。執行順序：b1.0 → b1 → b2 → b3 → b4 → b5。

**Plan QA Gate**：機械檢查 GREEN；qa-coverage-verifier 第 3 輪 PASS（共 3 輪，未超過 5 輪上限）。

## State Tracker
- 目前階段：QA 完成並結案（已歸檔）
- 已完成：Contract、Plan＋Plan QA Gate、Execute（673aa4a、0314c22）、QA（1a018a0）、b5 結案（69、91、93、96 歸檔；76、88 保留）
- 下一步：無
- 阻塞／待裁示：規則數口徑（user-wide only）與 PreToolUse 硬拒絕 hook 是否重新註冊，已回報使用者

## Session Log
- 2026-10-08 Plan 三輪 QA：R1（過濾入口、注入點、追蹤檔、文件清單）、R2（根目錄與子目錄分歧檔先合併）、R3（盤點範圍）
- 2026-10-08 Execute：b1.0 差異盤點（clean.ps1 約 190 行差異已合併，pretooluse 的 git-clean-gitignored-only whitelist 併入）；根目錄 6 個 .ps1 git rm；資料目錄固定 ~/.claude/hooks/permission-lifecycle/（PL_DATA_DIR 可覆寫）；Get-PLRuleCount 共用函式（update-watermark 與 SessionStart 同源，count=55）；Get-ExecEntries 暫存目錄過濾；.gitignore 8 行；tests/self 10 個測試（含 test-deploy）run-all ALL: PASS
- 2026-10-08 b4 部署：settings.json 的 SessionStart/UserPromptSubmit 改指 skills\permission-lifecycle\hooks\；舊碼移 .trash；update-watermark/SessionStart/list-stale/analyze/UserPromptSubmit 實跑 OK；過期 pending-audit.json（delta 2861 為聯集口徑遺留誤報）已 clear-audit-flag，SessionStart 重跑未再標記；allow 規則已含 Read/Write/Edit(**/.claude/skills/**) 與 Bash(powershell.exe ... -File *)，不需新增；workmode.json 無 permission-lifecycle 條目
- 2026-10-08 QA：check-references 無需修正的關聯；consistency 檢查 exit 0；qa-coverage-verifier 判 criteria 1-5、7、8 PASS、6 PARTIAL：SKILL.md／README.md 內 	mp 與 run-all 的跳脫字元損毀為控制字元、SKILL.md 對 git-clean-gitignored-only whitelist 敘述與實作矛盾，皆已修正（1a018a0），並在 test-docs 加控制字元斷言
- 2026-10-08 b5：69、91、93、96 歸檔並於 STATE.md 標已解決附證據；76、88 加註保留
