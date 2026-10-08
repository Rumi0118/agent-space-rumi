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
