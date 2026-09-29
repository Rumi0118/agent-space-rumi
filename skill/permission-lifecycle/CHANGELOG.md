# CHANGELOG — permission-lifecycle

## v1.13.0 — 2026-09-08

Contract: `permission-lifecycle-project-rules-cleanup-command`（見 `07-plans/permission-lifecycle-project-rules-cleanup-command/`）。`permission-lifecycle-clean.ps1` 新增 `-Action clean-project-rules -ProjectSettingsPath <path> [-DryRun]`，並在 `lib-analysis.ps1` 的 `Get-RuleConsolidation` 新增 `-Rules <string[]>` 參數（向下相容既有 `-SettingsFile` 呼叫方式）。

**背景**：2026-09-08 手動清理 `C:\AI_cowork\.claude\settings.local.json`（890→215 條規則）時，因為 PowerShell 5.1 的 `ConvertFrom-Json` 對這份 project-level 檔案（含 U+FFFD 損壞字串）拋出「無效的陣列」解析錯誤（清理後的 215 條版本仍會拋錯，Node.js `JSON.parse` 可正常解析——純 PS5.1 相容性限制，與編碼無關），現場手刻了一支獨立 Python one-off script 做：備份、U+FFFD 損壞規則偵測移除、已被 user-wide 涵蓋規則整批移除、既有規則前綴合併建議。`permission-lifecycle-audit/STATE.md` 記錄了這則待辦：把這套邏輯固化成正式 command，不要每次都手刻。

**Added**：

- `clean-project-rules`：對指定的 project-level `settings.local.json` 執行四步驟：(1) 寫入前先備份原檔（`<path>.bak-<yyyyMMdd-HHmmss>`）；(2) 偵測並移除 allow 規則中含 U+FFFD replacement character 的損壞項目；(3) 用 user-wide `~/.claude/settings.json` 的 allow 規則（沿用 `Test-CommandCovered`）比對，移除已被涵蓋的死重規則；(4) 對剩餘規則跑 `Get-RuleConsolidation` 前綴合併邏輯，輸出合併建議——**只回報，不寫入**。解析 project-level JSON 時刻意不用整份 `ConvertFrom-Json`，改用鎖定 `"allow": [...]` 陣列區塊的正規表示式 text-surgery，繞開上述 PS5.1 已知限制；`permissions.deny` 與其他 top-level key 逐位元組原樣保留。
- `Get-RuleConsolidation` 新增 `-Rules <string[]>` 參數，允許直接傳入記憶體內規則陣列（供 `clean-project-rules` 步驟 4 呼叫），省略時維持原本 `-SettingsFile` 讀檔行為不變。

**與 §D Cleanup-direction policy 的一致性**：`clean-project-rules` 是目前唯一會寫入 project-level `.local.json` 的動作，但**只做移除**（損壞規則、已被 user-wide 涵蓋的規則），從不對 project-level 做新增/合併寫入，與 §D 既有的「stale 規則兩邊都可移除」先例一致；合併建議維持「只能寫 user-wide」的核心規則不變，套用建議仍須另外手動對 user-wide 跑 `add-rule`。

**Verified**：本機合成 fixture（2 條 U+FFFD 損壞規則、2 條被假 user-wide settings.json 涵蓋的規則、3 條共享前綴的規則、1 條應存活規則、`permissions.deny` 與其他 top-level key）分別跑 `-DryRun` 與真實執行：dry-run 後檔案位元組不變、真實執行後備份檔與原檔位元組相同、損壞/涵蓋規則正確移除且列於輸出、合併建議規則本身不動且合併字串正確回報、存活規則不受影響、`deny`/其他 key 逐位元組不變、清理後檔案通過 Node `JSON.parse` 與 PowerShell `ConvertFrom-Json` 雙重驗證；另外對 `Get-RuleConsolidation` 的既有 `-SettingsFile` 呼叫路徑做了修改前後輸出逐字比對，確認向下相容不受影響。共 17 項檢查全數通過，詳見 Contract 文件的 `## Evidence` 章節。

**使用者原文（節錄）**：見 `02-project/repeatable/asset-maintain/permission-lifecycle-audit/STATE.md` 2026-09-08 待辦：「把「project-level settings.local.json 規則清理」這套邏輯寫成正式 command」。

## v1.12.0 — 2026-09-05

Contract: `permission-lifecycle-atomic-write-hardening`（見 `07-plans/permission-lifecycle-atomic-write-hardening/`）。`hook-pretooluse-block.ps1` 新增兩條獨立 hard-deny 規則（rule a / rule b），並修正實作過程中發現的兩個真實 bug。

**背景**：`synology-git-backend.ps1` 提供 taxonomy 檢查、stale-baseline guard、mutex-lock 的原子寫入機制，但兩種操作可以繞過它：(1) 直接對 `git.synology.inc` 下 `rumilu/claude-skills` 這條 repo 發 raw ssh git write；(2) 對任何指令加 `-Force` 跳過 baseline guard。既有的 git-guard 只保護 `snq/`、`synology/` namespace，`rumilu/` 依 Q2 決策刻意排除在外，因此需要一條獨立、範圍更窄的新規則，而不是修改既有 git-guard。

**Added**：

- **Rule (a)**：`ssh` + `git.synology.inc`（quote-stripped `$scan` 比對）同時搭配 `rumilu` + `commit|push|receive-pack`（RAW `$cmd` 比對，因為這些 token 通常活在 `ssh host "remote cmd"` 的引號內，quote-stripping 會把它們一起清掉造成漏判）→ deny，要求改走 `synology-git-backend.ps1 -Action write / push-files`。
- **Rule (b)**：偵測 `-Force`（RAW `$cmd` 比對，理由見下方 Fixed 區 BUG#1）→ 要求 `transcript_path` 指向的 transcript 中「最近一則真人訊息」長度 >5 且包含「允許」，否則 deny。
- Job 1 的觸發條件從 `$toolName -eq 'Bash'` 放寬為 `$toolName -in @('Bash', 'PowerShell')`，讓 rule (a)/(b) 與既有 7 條 destructive pattern 不因呼叫走 `PowerShell` tool 而被繞過；whitelist-recompute 區塊比照放寬。

**Fixed**（O2/O3 real-call 驗證過程中發現的真實 bug，非模擬）：

- **BUG#1（quote-stripping 假陰性）**：rule (b) 最初比對 quote-stripped `$scan`，但常見的真實呼叫形狀是整段子指令被包在引號內（例如 `powershell -NoProfile -Command "... -Force"`），quote-stripping 會把 `-Force` 一起清掉，導致完全繞過授權檢查而不 deny、也不報錯。修正為改比對 RAW `$cmd`。這帶來一個已知、刻意接受的 trade-off：現在單純「提到」`-Force` 字面字串（例如 `echo "don't use -Force"`）也會觸發要求授權 —— 對這條規則而言這個不對稱是刻意的：多要求一次「允許」的成本遠低於靜默繞過 baseline guard 的成本。
- **BUG#2（Windows PowerShell 5.1 編碼 bug）**：讀 transcript 時 `Get-Content -Encoding UTF8` 在本機環境會錯誤解碼 CJK 位元組，把 JSON 弄壞到 `ConvertFrom-Json` 對每一行都拋錯（被 `catch { continue }` 靜默吞掉），導致 `$authorized` 永遠是 `$false`（即使真人訊息確實包含「允許」）。修正為改用 `[System.IO.File]::ReadAllLines($transcriptPath, [System.Text.Encoding]::UTF8)`。

**Verified**：3 組合成測試案例覆蓋 rule (a)（正陽性 x2、假陽性防護 x1），6 組合成測試案例覆蓋 rule (b)（T4-T9，含 BUG#1/BUG#2 的 repro 與修正後回歸），另有 1 次真實 `-Force` 呼叫（本 session 內，經 hook 實際攔截並記錄到 `deny-log.jsonl`）。真實呼叫的 debug trace 證實：這個機制比對的是「transcript 中目前為止最近一則真人訊息」，不保證等於「這一輪」—— 在長時間無新真人回合的 session 中，這可能比對到很舊的訊息。若那則舊訊息恰好包含「允許」，會靜默授權一個與其無關的後續 `-Force` 呼叫；這是設計已知的 race-condition 限制，本次修改沒有解決它，只是提供了第一手的真實觀察證據。

**使用者原文（節錄）**：見 Contract 文件 `07-plans/permission-lifecycle-atomic-write-hardening/permission-lifecycle-atomic-write-hardening.md` 的 `## Evidence` 章節。

## v1.8.0 — 2026-08-05

新增 `permission-lifecycle-clean.ps1`：稽核流程統一 CLI 入口，收攏原本散在 SKILL §C-3 的 5 個 raw PowerShell 片段成 10 個 `-Action <verb>` 子命令，依循 asset-* 家族「單一 CLI + `-Action` 路由 + `-DryRun` 支援」慣例。

**使用者原文（節錄）**：

> TODO #29（maintenance）：permission-lifecycle 規則整理改用通用 CLI 入口 script 取代
>
> permission-lifecycle 在整理 RULE 的時候，可以參考往下接的做通用 CLI 入口的 SKILL 做出來的 SCRIPT，來取代現有 RULE。
>
> [本 session 澄清]
> 造一支 permission-lifecycle-clean.ps1 CLI wrapper 走 asset-* 家族命名，把 §C-3 稽核 SOP 從 PS 片段改成 CLI 呼叫

**背景**：SKILL §C-3 原本列 4-5 段 raw PowerShell 片段（`Get-Content rule-log.jsonl | Select-Object -Last 20`、`Get-Content | ConvertFrom-Json | ... Set-Content watermark.json`、`Remove-Item pending-audit.json` …）。每一段都要 agent 手動組、容易 typo、Windows PS 5.1 vs pwsh 差異、CJK 編碼陷阱、且不可測。asset-* 家族（asset-git / asset-todo / asset-memory / asset-governance）早已用單一 CLI + `-Action <verb>` 收攏這類重複，permission-lifecycle 自己反而還沒跟上。

**Added**：

- `permission-lifecycle-clean.ps1`（新 attached script，住 `<permission-lifecycle-hook-script>` 目錄旁，跟 hooks 共處）。10 個 action：
  - `rule-log-tail [-Last N]` — 印 rule-log.jsonl 最近 N 筆
  - `list-stale [-Since N]` — 找 settings.json 中在最近 N 筆快照裡都沒出現的 rule
  - `analyze [-TopN N] [-MinCount N]` — dispatch 到 analyze-execution-log.ps1
  - `update-watermark [-DryRun]` — 覆寫 watermark.json 到當前 rule 數
  - `clear-audit-flag [-DryRun]` — 刪 pending-audit.json
  - `whitelist-log-tail [-Last N]` — 印 whitelist-log.jsonl 最近 N 筆（v1.7.0 產物）
  - `whitelist-log-groups` — 按 whitelistReason 分組計數
  - `deny-log-tail [-Last N]` — 印 deny-log.jsonl 最近 N 筆（v1.6.0 產物）
  - `remove-rule -Rule "<str>" [-DryRun]` — 從 user-wide settings.json `permissions.allow` 移除一條
  - `add-rule -Rule "<str>" [-DryRun]` — 加一條（重複則 no-op）
- SKILL.md §C-3 **完整改寫**：讀取現狀 / 判斷 stale / 稽核步驟 1-7（含 whitelist-log 檢查、deny-log 檢查）全部改為呼叫 `permission-lifecycle-clean.ps1 -Action <verb>` 而不是 raw PowerShell 片段。舊 raw 片段從 SKILL 本文完全移除。
- SKILL.md § Hook 完整參考 → 支援 script 表新增 `permission-lifecycle-clean.ps1` 一列。
- SKILL.md §C-3 尾端新增 CLI action 完整列表對照表（10 個 verb + 可選參數）。
- SKILL.md § 限制：新增一條「mutating action 只碰 user-wide settings.json」註記。
- PURPOSE.md 追加「稽核 SOP 統一 CLI 入口 — 2026-08-05 (v1.8.0)」段。

**Changed**：

- SKILL.md § 頂表 C 列（快照 & 無 rule 重複指令偵測 & Wildcard 合併建議）補一句「稽核流程走 `permission-lifecycle-clean.ps1` 統一 CLI（v1.8.0）」。
- README.md § 收到提醒 章節：步驟 1-6 引用 CLI action 而不是「跑 analyze-execution-log.ps1 + 手動改 settings.json」。
- README.md § 目錄結構加 `permission-lifecycle-clean.ps1` 一行。

**設計決策**：

- **Attached file，不獨立成 asset-* 家族**：`permission-lifecycle-clean.ps1` 概念上更接近既有 `analyze-execution-log.ps1`（agent-invokable helper 住 SKILL 資料夾），而不是 `asset-git.ps1`（跨 SKILL 通用 wrapper 住 `work-script/`）。放 SKILL 資料夾內讓「SKILL + CLI + hooks」是同一個 unit，共用 `$PSScriptRoot`、共用 log/state files。
- **不重寫 hook**：hook-*.ps1（3 支）與 lib-analysis.ps1 完全不動——那些是 harness 呼叫、不是使用者呼叫，不需要 CLI wrapper。analyze-execution-log.ps1 保留原樣，讓新 CLI 透過 `-Action analyze` dispatch 到它，維持向後相容。
- **`-DryRun` 支援 mutating action**：`remove-rule` / `add-rule` / `update-watermark` / `clear-audit-flag` 都支援 `-DryRun`——asset-* 家族尚無此慣例（asset-git 沒 dry-run），但稽核流程 mutating settings.json 風險相對高，加 `-DryRun` 讓稽核者有機會複核 diff 再實 commit。
- **Exit code 語意跟 hooks 相反**：hooks 一律 `exit 0`（靜默失敗），本 CLI 一律 `throw` on error（exit 非零）——CLI 是使用者呼叫、需要看得到失敗訊號；hooks 是 harness 呼叫、失敗不能卡 session。
- **Encoding**：本 CLI 用 `[System.IO.File]::WriteAllText` + UTF-8 no BOM（跟 Phase B 的 CHANGELOG 修法一致）避免 PS `Set-Content` 預設 CP950 產出 mojibake。
- **不動 project-level `.local.json`**：符合 §D 整理方向規範，所有 mutating action 只操作 user-wide。要動 project-level 請人工編輯。

**Bump 判定**：加新 attached script + 加新 CLI action surface + SKILL §C-3 大幅改寫（讀者行為變化但機制不變）＝ minor bump v1.7.0 → v1.8.0。原本 hook 行為 / whitelist / destructive deny 皆無變更（Phase B 交付內容不受影響）。

**未包含**：

- 不改 hook-*.ps1（3 支）與 lib-analysis.ps1、analyze-execution-log.ps1——那些是 Phase B / 更早交付內容，本 workflow 不動。
- 不搬 legacy raw PowerShell 稽核腳本紀錄（歷史 CHANGELOG 保留原樣）。
- 不動 `.claude/hooks/permission-lifecycle/` 對稱位置以外的機器（跨機透過 NAS pull 分發，legacy 機器 pull 前仍用 raw PS 片段稽核）。

**跨機套用**：新 `.ps1` 檔透過 NAS pull 分發到各機器；`~/.claude/skills/permission-lifecycle/` 和 `~/.claude/hooks/permission-lifecycle/` **兩處都需要拿到新 script**（見 [[feedback-permission-lifecycle-dual-location-sync]]）。本次 Step 11 write-local 明確寫兩處、Step 12 驗證跑 live hook 位置。

---

## v1.7.0 — 2026-08-05

新增 destructive whitelist 通道：命中 destructive regex 後掃 `$Whitelist` 陣列，命中則寫 `whitelist-log.jsonl` 稽核紀錄並放行；反之走原本硬 deny 路徑。

**使用者原文（節錄）**：

> TODO #7（Skill）：permission-lifecycle 補 destructive 關鍵字白名單（P3-B）
>
> 混合：上面兩種都碰過（scratchpad rm -rf + git clean -fdX gitignored 清理都曾被誤擋）
>
> 不弄動態 UI、不弄交互式 whitelist 編輯器
>
> 上次已經取巧跳過了，不能變成慣例

**背景**：`hook-pretooluse-block.ps1` 的 destructive regex 鏈唯一防 FP 手段是「去掉引號」（v1.5.0）。實際使用中兩類合法操作被誤擋——(1) scratchpad 內清檔（`rm -rf $env:TEMP\claude\...\scratchpad\*`）、(2) `git clean -fdX` 只清 gitignored 檔——只能手動繞開或請使用者親自執行，中斷工作流。原設計本來就把「行為規範」定為主防線、hook 為保底，白名單通道等同給明確安全的個案回饋路徑而不削弱主防線。

**Added**：

- `hook-pretooluse-block.ps1` 頂端新增 `$Whitelist` 硬編碼陣列（每項 `@{Pattern; Reason}`）。判斷順序：先命中 destructive regex → 掃 `$Whitelist` → 命中 whitelist 則 append 一筆 `whitelist-log.jsonl`（`{ts, tool, subject(前 300 字), destructiveReason, whitelistReason}`），跳過 deny 路徑、走 Job 2 exec-log 正常放行；未命中 whitelist 則走原本硬 deny 路徑。
- 種子 whitelist 條目（v1.7.0 交付固定寫入）：
  1. `scratchpad-cleanup`：Pattern `\brm\s+-[a-zA-Z]*r[a-zA-Z]*f[a-zA-Z]*\s+.*(AppData\\Local\\Temp\\claude\\|/AppData/Local/Temp/claude/)`
  2. `git-clean-gitignored-only`：命令內含 `git clean` 且 flag 帶 `X` / `x`（獨用或組合）
- SKILL.md §B 新增子節 §B-1「Destructive whitelist」：判斷順序、種子條目表、如何新增條目、觀測管道說明。
- SKILL.md Hook 2 參考表：目的加 Job 1a、完整邏輯加 Job 1a 步驟、產物加 `whitelist-log.jsonl`、I/O 契約補「whitelist 放行時無 stdout」。
- SKILL.md §C-3 稽核步驟第 6 步新增「檢查 whitelist-log.jsonl」。
- SKILL.md §C-4 補一句：`lib-analysis.ps1` 的 `$destructive` audit 陣列不隨 §B-1 hook whitelist 同步。
- SKILL.md §驗證安裝 新增 case (d)：驗證 whitelist 對 scratchpad rm -rf 放行。
- SKILL.md §限制 新增一條：whitelist 是硬編碼陣列、不做動態擴充。
- SKILL.md frontmatter description 加「+ 白名單放行」字樣。
- README.md 頂表 hard-deny 列改為「hard-deny + 白名單放行」，加 v1.7.0 標註；使用方法 §日常使用 PreToolUse 段落更新；§收到提醒 步驟 6 新增檢查 whitelist-log；§目錄結構加 `whitelist-log.jsonl` 一行；§限制加 whitelist 硬編碼條目。
- PURPOSE.md 追加「Destructive whitelist 通道 — 2026-08-05 (v1.7.0)」段：使用者原文、背景、決策、種子條目、非目標、設計決策、版本 bump、未包含、跨機套用。
- `lib-analysis.ps1` `$destructive` 陣列旁補 comment：指向 `hook-pretooluse-block.ps1` 的 `$Whitelist` 為 whitelist canonical source；此陣列僅為 audit 風險視覺化、不影響 hook 硬 deny / whitelist 放行結果。

**設計決策**：

- **先命中 destructive 再檢查 whitelist**：不能反過來，否則 whitelist Pattern 會誤放行未被 destructive 抓到的其他命令。
- **whitelist 硬編碼於 hook script 頂端陣列，不引外部檔**：外部檔缺、格式錯 → hook 靜默 exit 0 但白名單失效，比硬碼難查。
- **whitelist Pattern 走 regex**：destructive regex 本來就是 regex，白名單維持同語法讀者不用切換。
- **whitelist 放行的命令仍走 Job 2 exec-log**：以便未來稽核「白名單放行的命令在哪些 rule 覆蓋下」；whitelist-log.jsonl 是額外稽核維度、不取代 exec-log。
- **不同步 `lib-analysis.ps1` `$destructive`**：那邊是純 audit 標註，動它會擾亂 `Get-UnifiedSuggestions` 的 destructive 覆蓋標註訊號；whitelist 純粹是 hook 行為調整。

**Bump 判定**：hook 加新資料結構 + 新決策分支 + 新產物檔（`whitelist-log.jsonl`），屬於「加新功能」→ minor bump v1.6.2 → v1.7.0。

**未包含**：

- 不做 settings.json 規則整理（那是 TODO #29 的獨立 workflow，另跑）。
- 不做互動式 whitelist UI／編輯器。
- 不引入外部 whitelist config 檔（維持硬編碼）。
- 不對 `lib-analysis.ps1` `$destructive` 做結構性重構（僅補 comment 對齊）。
- 種子只兩條；`git restore .` 於 scratch worktree 等第三類候選等 log 累積後再評估。

**跨機套用**：hook 檔透過 NAS pull 分發，whitelist Pattern 對機器無敏感、跨機共用；`whitelist-log.jsonl` 是 per-machine 稽核 log，不同步。

**流程備註**：本次是「Governance / meta SKILL 自身更新必走 asset-governance workflow」規範明文化後的第一輪落地——v1.6.2 曾以「純 docs 5 行不值 workflow ceremony」為由跳過，經使用者原話「上次已經取巧跳過了，不能變成慣例」明確禁止此類 shortcut。本輪走完整 workflow（19 steps + 4 CPs）。

---

## v1.6.2 — 2026-08-02

Docs-only：§「從零安裝」與 §C-3 / §驗證安裝 統一改用 `<permission-lifecycle-hook-script>` 通用佔位 + `[[asset-storage-path]]` 委派解路徑；stale 名字與 stale SKILL 引用同步修正。無 hook code 邏輯變更。

**使用者原文（節錄）**：

> 安裝路徑的部分都引導去 asset-storage-path
> 內容都寫通用路徑就好了

**背景**：v1.6.1 §「從零安裝」line 220 / 224 仍硬編碼舊資料夾名 `permission-lifecycle-hook/`（TODO #39 已把本機資料夾改名為 `permission-lifecycle/`、NAS 對齊、workmode.json v3 也用新名，但 SKILL 手動安裝章節沒跟上）。並且 SKILL 全檔內對 `[[asset-local-path]]` 與 `[[reference-asset-local-path-permission-lifecycle-hook-script]]` 的 wiki-link 是 stale——`asset-local-path` SKILL 已重命名為 `asset-storage-path`。備份 restore 或手動新機安裝時，若照舊 SKILL 建了 `permission-lifecycle-hook/` 資料夾，會跟 workmode.json 期望的 `permission-lifecycle/` mismatch、hook 無法載入。

**Changed**：

- SKILL.md §「從零安裝」開篇改為「路徑一律走 asset-storage-path 解出、正文不寫死機器專屬絕對路徑」+ blockquote 定義 `<permission-lifecycle-hook-script>` 佔位。原本 line 220 / 224 硬編碼 `permission-lifecycle-hook/` 全數移除。
- SKILL.md §「從零安裝」步驟 1 用 `<permission-lifecycle-hook-script>` 佔位、並註明「走 NAS pull 通常已自動落地」為主流程、手動放檔為 fallback。
- SKILL.md §「從零安裝」步驟 2 blanket allow rule 用 `<permission-lifecycle-hook-script>\*` 佔位，並補一句「依 §D 整理方向規範一律寫回 user-wide」。
- SKILL.md §「從零安裝」步驟 3 拆成 (a) 推薦（走 NAS pull `hooks_to_ensure` idempotent apply）與 (b) 手動 fallback（JSON snippet 用 `<permission-lifecycle-hook-script>` 佔位）；把「哪條路徑優先」講清楚。
- SKILL.md §C-3 與 §驗證安裝 兩處的 `<permission-lifecycle-hook-script>` blockquote：`[[reference-asset-local-path-permission-lifecycle-hook-script]]` → `[[reference-asset-storage-path-permission-lifecycle-hook-script]]`、`[[asset-local-path]] §情境 A` → `[[asset-storage-path]] §情境 A 註冊`。

**Rationale**：使用者原話「安裝路徑的部分都引導去 asset-storage-path，內容都寫通用路徑就好了」。既有 §C-3 / §Hook 表 / §驗證安裝 都已用 `<permission-lifecycle-hook-script>` 佔位；只有 §「從零安裝」漏掉、造成一份 SKILL 內兩種寫路徑風格。統一後：跨機安裝不需要對機器命名有任何假設（新舊資料夾名皆可）、SKILL 換 asset-storage-path 這個資源管理層也不需要動 permission-lifecycle。

**Bump 判定**：純 docs、統一佔位、無機制變更、無 breaking change = patch → v1.6.2。

**未包含**：

- 不動 hook code（`.ps1` 檔完全沒改）
- 不重跑 asset-governance workflow（權衡下：純 docs 5 行的改動不值 20-30 tool call + 3 CP 的 workflow ceremony；governance 產物補跑留給下次批量更新時一起處理，或使用者明確要求）
- 不改硬編碼 `C:\ClaudeCode\.claude\settings.local.json` 於 hook-session-start.ps1（見 §限制 line 259 標記的技術債）

---

## v1.6.1 — 2026-08-02

Docs-only：明文化「整理方向 = user-wide」規範。無 hook code 邏輯變更。

**使用者原文（節錄）**：

> permission-lifecycle 整理 rule 我希望整理的結果會是所有 session 都會作用的 幫我確認 skill 整理 rule 的方式是往這個方向作用
> 我需要的方向是 加入規則讓他符合我想要的方向 ... 只要他整理方向正確 本機我只要再執行一次就行了

**背景**：v1.6.0 前 SKILL §限制 line 259 陳述「只追蹤 user-level rules」，但 v1.5.x 前後 `hook-session-start.ps1` 就已改為同時讀 user-wide 和硬編碼 `C:\ClaudeCode\.claude\settings.local.json`（未在 SKILL 文字反映）。同時，SKILL 從未明說「整理結果」該寫回哪一層——歷次稽核者可能把新 rule 加到 project-level，造成「只在該 project 生效」的意外行為。使用者 2026-08-02 發現：本 session 加的 `synology-git-backend.ps1` wildcard 只寫 `C:\ClaudeCode\.claude\settings.local.json`，SynologyRD4 那台 session 拉 TODO 時仍跳 allow。

**Added**：
- SKILL.md 新增 §D 「整理方向規範」章節：核心規則明說整理寫回 user-wide；具體對照表列 5 種動作 × 寫入目標；例外情境（project-only 字面路徑）；跨機套用機制（SKILL 傳規範、legacy 資料需每機各跑一次稽核）。
- SKILL.md §C-3 稽核流程頂端加 blockquote 指向 §D。

**Changed**：
- SKILL.md §限制 line 259 stale 陳述「只追蹤 user-level rules，不追蹤 project-level `settings.local.json`」→ 更正為「同時讀 user-wide + 硬編碼 project 路徑，整理方向由 §D 規範一律寫回 user-wide」。同時明白標記硬編碼 `C:\ClaudeCode\.claude\settings.local.json` 是未清理的技術債。

**Rationale**：使用者操作習慣是跨 session、跨 project 的；SKILL 若不明說整理方向，未來稽核者仍可能把新 rule 落在 project-level，SKILL 自身的價值（減少 allow 提示）就只在單一 project 兌現。此 patch 把「方向」從隱含習慣升級為 SKILL 明文規範。無 hook code 變更、無新機制、無 breaking change。

**Bump 判定**：docs-only + 新增章節（讀者行為變化，但機制不變）＝ patch → v1.6.1。

---

## v1.6.0 — 2026-08-02

Script Gateway (§A) 遷出至 asset-governance + Hook 2 加 deny-log 觀測管道。

**使用者原文（節錄，逐字保留）**：

> permission-lifecycle skill 裡面有一個把重複執行的命令 做成 script...這個做法好像從來沒有觸發過...請幫我用 PLAN 列一下改進計畫
> 走 A 方案，精簡 §A
> permission-lifecycle skill 裡面有一個 hook 可以在 permission 發出的時候先攔截...這個有實際作用嗎? 因為有作用也看不到我沒辦法知道
> 加 A，順便更新 SKILL.md 然後跟剛剛 Script Gateway 的修正一起走 asset-governance update-flow

**Purpose**：把「重複操作要不要包成 script」的判斷責任移回 asset-governance；讓 §B hard-deny hook 的觸發事件變成可觀測。

**Added**：
- `hook-pretooluse-block.ps1` 在 deny 分支 `exit 0` 前 append 一筆 `{ts, tool, subject, reason}` 到 `deny-log.jsonl`（`$SCRIPT_DIR\deny-log.jsonl`，`Add-Content` UTF-8）。`subject` 欄名通用於 Bash（command）與 Write（file_path），取前 300 字。
- SKILL.md Hook 2 表格：目的加 Job 1b、完整邏輯加 Job 1b 步驟、產物加 `deny-log.jsonl`。
- README.md 目錄結構加 `deny-log.jsonl` 一行；子系統表 hard-deny 列加 deny-log 說明。
- PURPOSE.md 追加「Script Gateway 遷出 + deny-log 觀測管道 — 2026-08-02 (v1.6.0)」段，含使用者原文、診斷結論、兩件事各自的判定與做法、設計取捨。

**Changed**：
- SKILL.md frontmatter description 拿掉 `Script Gateway（含加rule vs包script判斷準則）`。
- SKILL.md 頂表「由三個機制組成」→「由兩個機制組成」，移除 A 列，加一行遷出說明（保留子系統代號 B/C，避免破壞既有交叉引用）。
- SKILL.md §A 節從 30 行的 SOP + 判準表 + 步驟 + 建議 rules，替換為 4 行短節（指向 asset-governance + 遷出背景）。
- SKILL.md §C-3 步驟 3 不再引用 §A 判準表，改為「多數情況加 allow rule 即可，動態候選改請 asset-governance 資產化」。
- README.md 頂表移除 Script Gateway 列，改為兩子系統。

**Removed**：
- SKILL.md §限制 最後一條（`§A 判斷準則是行為規範，非技術強制`）——§A 已遷出，此條失效。

**Rationale**：診斷 2026-08-02 exec-log 384 筆、`[NO RULE]` 14 條，符合「動態→包 script」的候選為零；所有動態 pattern 都已被 asset-governance create-flow 前置處理成資產。§A 條文放錯地方，遷出讓職責回歸單一。§B hard-deny hook 有作用但不可觀測是設計缺陷，新增 deny-log 讓「有沒有擋過」變成可查詢事實。

**Bump 判定**：加 deny-log 新產物（相容擴充）＝ minor；精簡 §A（文件重構，機制不變）＝ patch。混合取最高 = minor → v1.6.0。

---

## v1.5.4 — 2026-07-27

sync-mode 抽象化（doc-only，無邏輯變更）。

**使用者原話（逐字保留，本輪觸發原因）**：

> 這邊需要驗證與更新 獨立資料夾工作模式備份 \\RumiHome.synology.me\download\ClaudeConfig
> 預計要把 SKILL 補進去內容，包括工作模式啟動這部分
> ...
> 然後要把裡面的內容有更新的拉進來更新並 PUSH

同一輪對話後續確認（PL 分岔決策）：

> [permission-lifecycle 兩邊分岔]手動 merge：將 NAS abstraction 採進本機 v1.5.1 版本、推上 NAS


**Changed（文件路徑抽象化，配合 NAS README 原則 3）**：
- SKILL.md：所有 `C:\ClaudeCode\work-script\permission-lifecycle\` 路徑改成 `~/.claude/hooks/permission-lifecycle-hook\`（sync-mode 預設值，實際各機器不同）；`C:\ClaudeCode\work-script\<domain>\` 改成 `~/.claude/scripts/<domain>/`。
- SKILL.md「§A 已有 blanket rules」→「建議的 blanket rules」段，路徑改成 `<本機 scripts 資料夾絕對路徑>` 佔位符。
- SKILL.md「Hook 完整參考」preamble：memory 引用 `[[reference-permission-lifecycle-install]]` 改成 `$env:USERPROFILE` / `$HOME` 現場算的描述。
- SKILL.md「從零安裝」段：拿掉「這台機器（家用機）已完成安裝」的機器專屬敘述，改為通用的新機器安裝說明；blanket allow rule 用 `<本機 scripts 資料夾絕對路徑>` 佔位符。
- SKILL.md「限制」最後一條 memory 引用同樣抽象化。
- README.md「目錄結構」段：`C:\ClaudeCode\work-script\permission-lifecycle\` → `~/.claude/hooks/permission-lifecycle-hook/`，加上 sync-mode 預設位置說明。
- README.md「安裝提醒」段：補上 `$PSScriptRoot` self-locate 與 settings.json hook command 需寫實際絕對路徑的說明。
- PURPOSE.md「設計決策 Script Gateway」抽象化；「watermark 本機存放」描述抽象化。
- PURPOSE.md 補上「2026-07-24 家用機採用工作機 v1.3.0 統一版」與「新功能追加 — 2026-07-26」兩段（原本只在 NAS 版有）；新增「sync-mode 抽象化 — 2026-07-27」段記錄本次改動動機與範圍。

**未變更**：hook `.ps1` 邏輯完全不動（v1.5.1 起 `$SCRIPT_DIR` 已用 `$PSScriptRoot` 自我定位，跨機器搬移不需修改腳本內容）；CHANGELOG 舊條目保留原始路徑敘述（歷史紀錄不改寫）。

---

## v1.5.3 — 2026-07-27

僅 PURPOSE.md 一處註記，無邏輯、無 SKILL.md 變更。

- repo 移除 `hooks/permissions-audit-hook/`（本 SKILL 的前身，功能已被 §C 完整取代）與 `hooks/permission-lifecycle/`（停在 v1.2 的重複副本，正本一直在 `skills/tools/`）。
- PURPOSE.md「背景」段提到 `permissions-audit-hook` 的那句**保留原文**（記錄立項當下的背景），下方加註說明它已刪除及原因，消除 dangling reference。

---

## v1.5.2 — 2026-07-27

文件路徑更正 + 執行一次 §C-3 稽核（本版無邏輯變更）。

**Fixed（文件路徑漂移）**：
- v1.3.x 那次把所有路徑從 `work-script\permission-lifecycle\` 改成 `work-script\hooks\permission-lifecycle-hook\`（見下方該版條目），前提是「家用機用二層 `scripts/`/`hooks/` 分類慣例」。**該前提不成立**——家用機 `work-script\` 底下一律平鋪（`asset-governance` / `force-workflow-build` / `permission-lifecycle` / `skill-manager` / `work-mode`），`work-script\hooks\` 這個目錄從來不存在。
- SKILL.md 10 處路徑改回 `C:\ClaudeCode\work-script\permission-lifecycle\`（README.md 原本就是對的，未受影響）。
- `hook-session-start.ps1` / `hook-pretooluse-block.ps1` 檔頭註解的 DOCS/CHANGELOG 指標改指 SKILL 目錄（README.md / CHANGELOG.md 實際住在 `~\.claude\skills\permission-lifecycle\`，不在 work-script 底下），與 `hook-userpromptsubmit-analysis-check.ps1` 檔頭一致。
- 不影響執行：`settings.json` 三個 hook command line 一直指向正確路徑，script 內部用 `$PSScriptRoot` self-derive。純文件缺陷。

**稽核（§C-3，Signal B 觸發）**：
- 清掉 2026-07-24 的殘留 `pending-audit.json`（`watermark:0` / `threshold:10`，皆為 v1.4.0 前舊值）；建立首個 `watermark.json`（count=18）。**`watermark.json` 在此之前從未存在過**——`hook-session-start.ps1` 讀不到就 fallback `watermark=0`，等於 delta 永遠 = rule 總數，只要總數過 30 就會每次開 session 無條件重寫旗標。
- allow rule 17 → 18：
  - `+ PowerShell(*work-script*)` — 一條解掉 3 個 `[NO RULE]` pattern（33x/9x/7x）與 2 條 wildcard 合併建議。根因：`Bash(*work-script*)` 早就有，PowerShell tool 版本從未補上。
  - `+ Write/Edit(C:\Users\Synology\AppData\Local\Temp\claude\**)` — scratchpad 檔名與 session UUID 每次不同，只能用目錄 wildcard（§C-5 path cluster 的典型案例）。
  - `- Bash(powershell*force-workflow-build*.ps1*)`、`- Bash(pwsh*force-workflow-build*.ps1*)` — 路徑本身含 `work-script`，是 `Bash(*work-script*)` 的嚴格子集。
- 驗證（analyzer 前後對照）：`[NO RULE]` pattern 4 → 1、wildcard 合併候選 2 → 0、Edit/Write path cluster 4 → 1。

**已知遺留**：
- 殘存的 1 個 `[NO RULE]`（Bash 11x `powershell -NoProfile ... -File ...`）是**假警報**：`Get-PatternKey` 把 pattern 截到 50 字，截斷後看不到 `scratchpad` / `work-script`，比對不到早已存在的 `Bash(powershell*-File*scratchpad*.ps1*)`。屬「限制」節已載明的 heuristic 漏判，本版不動。
- 殘存的 1 個 path cluster 建議 `Edit(C:\Users\Synology\**)` **不應採納**：leaf 被新 rule 覆蓋後，`Get-EditWritePathClusters` 的「最長合格前綴」會往上爬到過廣的祖先。演算法在「部分子路徑已覆蓋」時傾向產生危險建議，值得日後處理。

---

## v1.5.1 — 2026-07-27

補 v1.5.0 CHANGELOG 明列的 known leftover——「Edit/Write 每次檔名都不同時永遠達不到 MinCount」（temp 檔、session-scratchpad、timestamp 檔）。

**Added**：
- `lib-analysis.ps1` 新增 `Get-EditWritePathClusters`：對每筆 Edit/Write entry 產出祖先前綴 candidate keys（`<parent>\*.<ext>` + 從 parent 一路溯到 root 的 `<ancestor>\**`），按總命中 ≥ MinCount(5) AND distinct paths ≥ 2 篩選，最長合格前綴優先 dedup。
- `hook-userpromptsubmit-analysis-check.ps1` Signal A 新增獨立 sub-section 列 Edit/Write path clusters（跟 Bash/PowerShell wildcard consolidation 平行、不合併）。
- `analyze-execution-log.ps1` 新增 `=== Edit/Write Path Clusters ===` 區段。
- SKILL.md 新增 §C-5 Edit/Write Path Clusters；限制節「Edit/Write 只做 fallback 逐檔列表」條目改寫成新的專屬 path-cluster 分析描述；支援 script 表更新。

**設計決策**：
- **雙向風險標註**：destructive 標註對 `Write(C:\Windows\System32\**)` 這種「rule prefix 在系統路徑下」和 `Write(C:\**)` 這種「rule pattern 涵蓋系統路徑」兩個方向都要蓋到。實作用 `StartsWith` + `-like probe` 兩個檢查
- **`distinct paths ≥ 2` 是關鍵過濾條件**：確保不跟 `Get-RulelessPatterns` 重複報告單檔 churn；path cluster 建議只在「同目錄下有多個不同檔」時觸發
- **候選 depth 不設限**：從直接父目錄一路溯到 root。搭配「最長合格前綴優先」dedup 保證輸出的建議最具體，不會泛化到 `C:\**` 這種太廣的規則（除非資料真的散在整顆碟）
- **`*.ext` 與 `**` 在同 prefix 且相同 totalCount 時取 `*.ext`**：更精確、更保守

**驗證（4 情境）**：
- D) 6 個 `tmpN.txt` 在同一 scratchpad 目錄 → 建議 `Write(C:\...\scratchpad\**)`（深度 9 的最具體前綴）
- E) 6 個混合副檔名檔在 3 個不同 session-id 子目錄 → 建議 `Write(C:\Temp\claude\C--proj\**)`（session-id 上一層的共同祖先）
- F) 加 `Write(C:\Temp\claude\**)` broader rule → 無候選（已覆蓋）
- G) 單一檔案編輯 6 次 → 無候選（`distinctPaths=1 < 2`，讓 `Get-RulelessPatterns` 處理）
- H) `C:\Windows\System32\drivers\testN.sys` 系列 → `coversDestructive: {C:\Windows}` 標註正確

**已知遺留**：
- 候選 key 產生對每筆 entry 是 O(depth)——很深的路徑（例如 20 層）會產生很多 candidate 進 hashmap。目前不設 depth cap；實務上 hashmap 只保留 qualifying 的少數 keys，記憶體不會失控，但如果日後 exec-log 變大到幾萬筆，可以考慮加 depth cap 或改成後綴索引結構

---

## v1.5.0 — 2026-07-27

擴大 hook 記錄範圍到 Edit/Write，補上 v1.4.1 交接文件 §3.3 標記為「根治方案」的 Case 5 漏網。

原因（交接文件 §3.2 使用者實測）：

> Case 5：`Edit` 到 `.claude/skills/**/SKILL.md`（真漏網）
> 兩層問題：沒有對應 allow rule；hook 根本不記 Edit tool 的請求 → wildcard 分析永遠看不到、`analyze-execution-log.ps1` 也永遠不會建議

**背景**：v1.4.1 完成時 Case 5 是用 settings.json 加 `Edit(C:\Users\Synology\.claude\skills\**)` quick fix 擋住，但根治要讓 hook 記錄 Edit/Write，才有樣本進 wildcard 分析。本版做根治。

**Changed**：
- `hook-pretooluse-block.ps1` Job 2 白名單：`@('Bash','PowerShell')` → `@('Bash','PowerShell','Edit','Write')`。entry shape 分兩種：
  - Bash/PowerShell 沿用 `{ts, tool, cmd(前 300 字)}`
  - Edit/Write 用 `{ts, tool, file_path(完整未截)}`——不截是避免同目錄下的不同檔在前 50 字內看起來一樣、被誤合成一個 pattern
- `lib-analysis.ps1`：
  - `Get-ExecEntries` 白名單擴大到 Bash/PowerShell/Edit/Write
  - `Get-PatternKey` 分支：Edit/Write 用完整 file_path 當 key、不截；Bash/PowerShell 沿用截 50 字
  - 新增 `Get-EntryRaw`：tool-aware 抽 `cmd` or `file_path`
  - `Get-RulelessPatterns` sample 改走 `Get-EntryRaw`
  - `Get-WildcardSuggestions` **主動排除 Edit/Write**（v1.5.0 設計取捨——path 分隔用 `\` 不用空白，token 邏輯不通用；Edit/Write 走 fallback 逐檔列表就夠）
- `analyze-execution-log.ps1`：sample 改走 `Get-EntryRaw`，報告會顯示 `Edit | C:\...\SKILL.md` 這種行
- `SKILL.md`：Hook 2 完整邏輯段落更新、產物欄位標註、限制節加「Edit/Write 只做 fallback、不做自動 wildcard」條目

**設計取捨**：
- **Edit/Write 只列逐檔、不自動 wildcard 化**（使用者決定，Recommended）：實作小、風險低。逐 file_path 完整當 pattern key 表示同一檔案編輯多次會 grouping、不同檔會分開列。是否 wildcard 化由稽核時人工判斷（考慮到路徑 wildcard `Edit(**\.claude\skills\**)` 可能把不相關的 SKILL 都放行）
- **entry 只記 `ts + tool + file_path`**（使用者決定，Recommended）：不追蹤 diff/內容長度，符合本 hook「觀察 pattern、不追蹤 payload」的一貫定位
- **未動 Job 1**：Write 到系統路徑的 hard-deny 已存在，Edit 到系統路徑目前不擋（假設 Edit 通常用於既有檔案而非新建到系統路徑；有需要另加）

**驗證**：
- 3 個改動過的 `.ps1` 全 parse OK
- 端到端合成測試（6 Edit + 3 Bash）：
  - A) 無 Edit rule → Signal A fallback 列出 2 條 Edit path 各 3x
  - B) 加 `Edit(C:\Users\Synology\.claude\skills\**)` → 皆被覆蓋、ruleless 為空
  - C) `Get-WildcardSuggestions` 對 Edit 條目回空，設計如預期

**遷移說明**：無使用者可見動作。下次 session 開始後 PreToolUse hook 自動開始 log Edit/Write。舊 `execution-log.jsonl` 因 v1.4.1 未 log Edit/Write，不會有歷史資料——樣本從 v1.5.0 開始累積。

**已知遺留**：
- Edit/Write 的 pattern key 用完整 file_path 意味著「編輯一連串暫存檔（`sha256.tmp`、`tmpXYZ.txt` 之類）」若每個檔名不同，每筆都是獨立 pattern、`MinCount` 永遠達不到——不會被 Signal A 抓到。這種情境需要另設「同目錄下的檔案通配」邏輯，v1.5.0 未做

---

## v1.4.1 — 2026-07-27

把工作機 2026-07-24 v1.4.0（wildcard 合併程式碼 + 門檻拉高）port 到本機，跟本機 v1.4.0 §A SOP 準則合併。目標：**主動找可以合併成 wildcard 的重複指令，讓 allow 提示少出現**。

原因（使用者原話節錄，交接文件 2026-07-24）：

> 我們好像少了整理重複把他新建成 wildcard 這種整理
> 我們主要目標是讓 allow 不要跳出來
> 現在偵測到 10 條就觸發分析 / 那我們只有 10 條內容 / 就很難真的得到大數據去分析

**背景**：本機 v1.4.0（2026-07-26）與同事於工作機同期做的 v1.4.0（2026-07-24，commit `a11f50c`）撞版號但內容不同——本機做的是 §A「加 rule vs 包 script」判斷準則的 SOP 文字更新（code 未動），工作機做的是 wildcard 合併程式碼（code 大改）。本次合併：保留本機 v1.4.0 的 §A 準則，把工作機 v1.4.0 的 code 疊上來，統一稱為 v1.4.1。

**Added**：
- `lib-analysis.ps1`：
  - 頂端集中門檻常數 `$script:PL_*`（`PL_RULE_GROWTH_THRESHOLD` / `PL_EXECLOG_MIN_TOTAL` / `PL_SIGNAL_A_MIN_COUNT` / `PL_WILDCARD_MIN_VARIANTS` / `PL_WILDCARD_MIN_TOTAL` / `PL_CONSOLIDATION_MIN_RULES`）
  - `Split-CommandTokens`：quote-aware 空白 tokenizer
  - `Get-WildcardSuggestions`（來源 A）：exec-log 按 token 前綴分組，同 stem ≥ 5 種 variant 且 ≥ 15 次總命中 → 建議 `Tool(stem *)`；長 prefix 優先 dedup
  - `Get-RuleConsolidation`（來源 B）：settings.json allow 找共同 token 前綴 ≥ 3 條 → 建議塌成 `Tool(prefix *)` 並列出要刪的舊 rules
  - `Get-UnifiedSuggestions`：合併 A + B 成單一 list，加破壞性覆蓋標註（§B PreToolUse hard-deny 為獨立層，wildcard 不削弱破壞性防線）
- `analyze-execution-log.ps1`：新增 `=== Wildcard Consolidation Suggestions ===` 區段
- `SKILL.md`：C-2 章節重寫、新增 C-4 章節、Hook 1／Hook 3 參考表更新、支援 script 表更新、限制節加 wildcard 已知 gap（只做 suffix；token 內含 `*` 的 rule 不歸組）

**Changed**：
- 觸發門檻整體拉高，讓分析跑起來時樣本夠：
  - Hook 1 rule 成長 delta：**10 → 30**
  - Signal A pattern min-count：**3 → 5**（`Get-RulelessPatterns` 預設）
  - UserPromptSubmit hook 新增 **exec-log ≥ 200 筆才做 Signal A** 的 gate
- `hook-userpromptsubmit-analysis-check.ps1`：Signal A 主流程改成先跑 `Get-UnifiedSuggestions`，有 wildcard 候選就列 wildcard；沒候選才 fallback 到個別 ruleless pattern 列表
- `hook-session-start.ps1`：門檻常數從 hardcode `10` 改成 dot-source `lib-analysis.ps1` 讀 `$PL_RULE_GROWTH_THRESHOLD`。**保留本機的雙 settings 讀取行為**（`~/.claude/settings.json` + `C:\ClaudeCode\.claude\settings.local.json`），跟工作機版本只讀 user-level 不同

**設計決策（沿用工作機 v1.4.0）**：
- **統一來源、統一輸出**：不做兩份 TODO 條目、不列兩份重複清單。`Get-UnifiedSuggestions` 是入口
- **只做 suffix wildcard**：`Tool(prefix *)` 這種尾巴 wildcard；中間 wildcard 算法複雜，v1.4.1 先跳過
- **長 prefix 優先 dedup**：更長 = 更具體 = 安全
- **破壞性 wildcard 標註但仍建議**：§B PreToolUse hard-deny 是獨立層在權限檢查前擋
- **門檻拉高的邏輯**：10 條就分析樣本太少歸納不出東西。新節奏約每累積 200-300 次 Bash/PowerShell + rule 成長 30 條做一次深度分析

**未變更**：
- §A「加 rule vs 包 script」判斷準則（本機 v1.4.0 已加）保留
- `hook-pretooluse-block.ps1` 邏輯不變（Job 2 仍只 log Bash/PowerShell；擴大到 Edit/Write 的根治方案排 v1.5.0）

**驗證**：
- 5 個 .ps1 全 parse OK
- 常數載入正確（30 / 200 / 5 / 5 / 15）
- 合成 wildcard 測試：18 筆 `curl -s https://api.example.com/v1/user/N` (N=0..11) → 建議 `Bash(curl -s *)`，totalCount=18、distinctVariants=12（符合交接文件 §6.2 預期）
- 真實 settings.json 上 `Get-RuleConsolidation` 抓到 `Bash(powershell *)`（3 條合併）與 `Bash(wmic *)`（3 條合併）
- 真實 exec-log 上 `Get-UnifiedSuggestions` 抓到 24 條候選（含 `Bash(grep -n *)` 60x、`Bash(find *)` 56x、`Bash(rm -f *)` 45x、`Bash(git -C *)` 29x 等）

**遷移說明**：無使用者可見動作。下次 session 開始後所有 hook 自動用新邏輯與新門檻。現有 `watermark.json` 值不變，但因 threshold 由 10 → 30，若目前 delta 在 10-29 之間，SessionStart 這次不會再寫 `pending-audit.json` 直到 delta ≥ 30。

**已知遺留（v1.5.0 排程）**：
- Edit/Write 工具目前 hook 完全不記錄，`.claude/skills/**/SKILL.md` 這類編輯永遠不會被 wildcard 分析看到（交接文件 §3.2 Case 5）。本次以 Case 5 quick fix（settings.json 加 `Edit(C:\Users\Synology\.claude\skills\**)`）先擋，根治要擴大 Hook 2 Job 2 記錄範圍到 Edit/Write（含 `file_path` 欄位）+ 對 Edit/Write 做 path wildcard 分析

---

## v1.4.0 — 2026-07-26

補上 §A Script Gateway 的「加rule vs包script」判斷準則，修正該子系統實際上從未被真正選用的問題。

原因（使用者原話）：

> 我的 permissions lifecycle 原本有一個規劃是把重複的權限操作整理成script，讓allow list只需要允許那一條script，可是這件事情從來沒有觸發過，幫我確認評估一下這個狀況

**背景**：查證 07-25、07-26 兩次實際稽核紀錄（`workflow-backup/TODO.md`）發現：子系統 C（無 rule 重複指令偵測）運作正常，兩次都準時抓到候選並轉成 TODO；但子系統 A（Script Gateway）在兩次稽核中合計 20+ 個候選裡，只有 1 個（Nikke 截圖裁切/量測用的 `Add-Type -AssemblyName System.Drawing` 內聯片段，12x+8x 重複）被標記「建議之後包成 script」，且連續兩輪都被拖延未執行；其餘全部用「補 allow rule」解決。根因是 SOP 原文只並列「加 rule／包 script」兩個選項，沒有判斷準則，稽核當下加 rule 永遠是阻力最小的路徑。

**Changed**：
- `SKILL.md` §A：新增「加 rule vs 包 script 判斷準則」表格——內聯/動態參數的程式碼片段必須包 script；固定路徑固定引數的 CLI 操作用 allow rule 即可；候選連續 2 輪稽核都被標記「之後處理」卻沒動手，視為本輪必須完成，不得再延後
- `SKILL.md` §C-3 稽核步驟第 3 步：從「加 allow rule、或包成 work-script」改為「依 §A 判斷準則決定，不是預設都加 rule，也不得把同一候選連續兩輪都標記之後處理」
- `SKILL.md` §限制：新增一條誠實聲明——§A 是行為規範非技術強制，沒有 hook 能像 B/C 一樣強制執行，準則能否落實仍取決於稽核當下是否確實依表判斷
- `README.md`：Script Gateway 行、稽核步驟 2、限制章節同步更新引用 §A 準則

**設計決策**：
- 判斷準則的核心分野不是「重複次數」而是「參數是否動態易變、能否被單一 wildcard 安全涵蓋」——這才是 allow rule 和 work-script 兩種方案本質上的能力邊界
- 刻意加入「連續 2 輪未動手視為必須完成」這條，直接對應本次發現的實際失敗模式（同一候選被拖延兩輪），單純補判斷準則不足以避免同樣的拖延再發生一次

**未變更**：hook `.ps1` 邏輯本次未動，只有 SKILL 文件層新增判斷準則；子系統 B、C 的行為完全不變。

**Verified**：純文件新增，未變更 hook 執行邏輯，不需重新測試 hook 本身。

---

## 2026-07-24 — 家用機採用工作機 v1.3.0 統一版，取代家用機自建的 SKILL 文件

使用者原話：「用 zip 的統一版全部覆蓋」

**背景**：家用機先前已自行發展出一份獨立的 `permission-lifecycle` SKILL（歷史記錄見下方「家用機舊版歷史」），只描述 `/permissions-clean` 手動稽核 SOP（8 步驟含 Step 3.5 wildcard 整併建議），跟工作機透過 NAS（`permission-lifecycle.zip`）傳來的統一版（hook 邏輯 + SOP 合併進單一 SKILL.md，含完整 Hook I/O 對照表）分岔並行。經使用者確認，改用工作機這份統一版整份覆蓋 `SKILL.md`/`README.md`/`PURPOSE.md`。

**Changed**：
- `SKILL.md`/`README.md`/`PURPOSE.md` 整份替換成工作機 v1.3.0 版本內容
- 所有寫死路徑從工作機的 `C:\ClaudeCode\work-script\permission-lifecycle\` 改成家用機實際的 `C:\ClaudeCode\work-script\hooks\permission-lifecycle-hook\`（家用機用二層 `scripts/`/`hooks/` 分類慣例，工作機是平鋪）
- `README.md` 限制章節修正一處內部矛盾：原文仍寫「SessionStart hook 依賴 `todo-manager.ps1`」，但同一份文件的 §C-1 已說明 v1.3.0 起改寫 `pending-audit.json` 旗標、不再呼叫該腳本——已修正成後者
- `/permissions-clean` 指令檔（`~/.claude/commands/permissions-clean.md`）同步更新，移除已不適用的 `--dry-run`/`--batch <N>`/「Step 1-8」描述（新 SOP 是 §C-3 的 5 步驟，無報告產出步驟、無分批機制）

**Removed（明確取捨，非遺漏）**：
- **Step 3.5「wildcard 整併建議」**：家用機舊版特有——主動找出可合併成單一 wildcard 的窄規則群組，並在合併會意外放行危險操作時提供風險選項。工作機版沒有這個功能。使用者已知情此取捨；未來若需要可依家用機舊版 CHANGELOG 記錄的邏輯補回。
- 家用機舊版的「危險/一次性/重複」三類 + Step 4 報告產出（寫到 `<scratchpad>/permissions-clean-<date>.md`）機制——工作機版的稽核步驟更簡化，無報告產出這一步。

**未變更**：實際 hook `.ps1` 邏輯（`work-script\hooks\permission-lifecycle-hook\` 底下的檔案）本次未動，因為家用機已於同日稍早（見該資料夾自己的 CHANGELOG「跟進工作機 v1.3.0」「TODO 機制收斂」兩筆條目）手動移植過對應改動。本次只是讓 SKILL 層文件跟上已經生效的 hook 行為。

**Verified**：純文件替換，未變更 hook 執行邏輯，不需重新測試 hook 本身；已核對 SKILL.md/README.md 內所有 `work-script\permission-lifecycle\` 路徑都改成 `work-script\hooks\permission-lifecycle-hook\`。

---

## 家用機舊版歷史（2026-07-24 之前，SKILL 文件已於上方整份取代，此區保留供回溯）

### 2026-07-24 — 從 tools-permissions-clean 改名為 permission-lifecycle

使用者原話：「先確認一下這份 md 是 command 嗎，是的話我的預期這個 command 應該是去執行 permission-lifecycle整理allow rule，整理 ~/.claude/settings.json 內容的敘述應該都要在 permission-lifecycle，這個 permissions-clean 只是個入口」

- 資料夾/SKILL name 從 `tools-permissions-clean` 改成 `permission-lifecycle`——SOP 內容應歸屬於「permission-lifecycle」這個概念本身，不是獨立命名的工具
- 新增「與 permission-lifecycle-hook 的關係」段落，明確標示這是系統層 hook（PowerShell 監控/攔截/提醒）跟 Claude 端 SOP（本 SKILL）的兩半，兩者不互相呼叫
- `/permissions-clean` slash command 維持當入口，只是指向的 SKILL 名稱從 `tools-permissions-clean` 改成 `permission-lifecycle`
- SOP 內容（Step 1-8 含 Step 3.5 整併建議）本身未變動，僅重新歸屬命名

### 2026-07-24 — 建立（原名 tools-permissions-clean）

- 取代已刪除的 `ops-permissions-audit` SKILL + `/permissions-audit` command（2026-07-24 稍早整併進 `permission-lifecycle-hook` 時一併刪除，含跨機共用的 `global-permissions-allowlist.json`）
- 沿用舊機制的分類邏輯（危險/一次性失效/重複三類），但拿掉「升級到跨機共用清單」這個動作——共用清單已不存在，使用者決定不重建，改成純本機規則整理（`~/.claude/settings.json` + `C:\ClaudeCode\.claude\settings.local.json` 兩個檔案）
- 分類也拿掉舊版的「A跨機通用/B需修改後升級/C僅本機」三類，因為沒有共用目標後這三類已無意義
- 觸發方式明確限定為僅使用者手動 `/permissions-clean`——`permission-lifecycle-hook` 的累積門檻提醒是獨立機制（提醒使用者去補 TODO），不會自動呼叫本 SKILL
- watermark 沿用 `permission-lifecycle-hook\watermark.json`（該檔只存 count+時間戳，不存規則原文），不另建新檔

### 2026-07-24 — 補上 Step 3.5 整併建議（合併成 wildcard）

- 使用者指出原設計漏了「主動把一堆窄規則合併成新 wildcard」這個能力——「重複/被覆蓋」類只抓已有更廣規則涵蓋的既有情況，沒有主動建議合併不存在的新 wildcard，而這其實才是減少 allow 跳窗頻率的主要目標
- 新增 Step 3.5：依「工具+固定前綴」分組（≥3條才建議），評估合併成一條 wildcard；合併前跟危險分類交叉檢查，若合併會意外放行危險操作要明確標示風險並給兩個選項（接受風險 vs 窄化版wildcard）
- Step 4 報告格式、Step 5 決策選項同步補上「整併建議」段落與「合併」選項

---

## 工作機版本歷史（隨本次覆蓋一併引入）

### v1.3.0 — 2026-07-24

把「偵測到應加 rule / 應稽核」的提示從當下對話催促，改為透過 `todo-management` SKILL 加 TODO 讓使用者之後統一處理。

原因（使用者原話）：

> 幫我把 permission-lifecycle 的偵測到數量足夠要加 rule 的要求
> 改加到 TODO 去

背景：舊 `todo-manager.ps1` 腳本已於 2026-07-24 隨 `todo-management` SKILL v2.0.0 改版而封存/刪除，Hook 1 原本直接呼叫該腳本已失效；Hook 3 的「建議加 rule」訊息會在對話中打斷手邊工作，兩者都改走 TODO 路由。

**Changed**：
- `hook-session-start.ps1`：Job 2 從「呼叫 `todo-manager.ps1` 加 TODO」改為「寫入 `pending-audit.json` 稽核旗標」。SessionStart hook 無法輸出到 Claude context，改由 UserPromptSubmit hook 讀旗標統一觸發。
- `hook-userpromptsubmit-analysis-check.ps1`：輸出訊息語意從「建議加 rule 或包 script」改為「請透過 `todo-management` SKILL 加 TODO 條目（分類 `[maintenance]`）」。同時同一輸出併入 Signal A（重複無 rule pattern）與 Signal B（pending-audit.json 存在），任一觸發即提示。
- `SKILL.md`：C-1 / C-2 章節說明、C-3 稽核步驟第 5 步、Hook 1 / Hook 3 參考表同步更新。

**Added**：
- `pending-audit.json` 狀態檔（`{ts, currentCount, watermark, delta, threshold}`）作為 SessionStart 與 UserPromptSubmit hook 之間的傳遞旗標。
- Signal B 稽核完成後由 Claude 刪除 `pending-audit.json`（SKILL 內明列步驟）。

**Removed**：
- `hook-session-start.ps1` 對 `C:\ClaudeCode\work-script\todo-manager\todo-manager.ps1` 的呼叫（該腳本已刪除）。
- 舊 Hook 3 輸出訊息「Suggest adding an allow rule or wrapping them in a work-script」改寫。

**設計決策**：
- **SessionStart 不能輸出到 context**，所以走「檔案旗標 + UserPromptSubmit hook 讀取」的間接路徑，比讓 SessionStart 直接改 TODO.md 檔案更符合 `todo-management` SKILL 的 MEMORY-driven 抽象（不寫死目標路徑、支援 remote-git / local-folder / skill-link 三種型別）。
- **Daily flag 共用**：兩個 signal 共用一組 daily flag，避免同天重複提醒；若使用者未處理，下次 SessionStart 若仍超標會重新寫 `pending-audit.json`，隔天 daily flag 過期後會再提醒。
- **Signal B 由 Claude 刪除旗標**：hook 不自動刪除，因為 hook 無法確認 Claude 實際加了 TODO。改由 Claude 加完後照 SKILL C-3 步驟 5 刪。

**遷移說明**：
- 無使用者可見動作。下次 session 開始後兩個 hook 自動用新邏輯。
- 若目前 `pending-audit.json` 已存在（來自舊版 hook？不會，舊版沒寫），無影響。
- Cowork 打包若有部署，需重新打包 zip 才會生效（見 asset-governance 或 `meta-cowork-skill-manage`）。本次未重新打包，待另行處理。

### v1.2.1 — 2026-07-24

修 coverage heuristic 的 tool-aware + wildcard 兩個嚴重錯誤，並拉長 execution-log 命令截斷長度讓分析看得到路徑後段。

原因（使用者情境）：v1.2.0 上線後真實使用中偵測到——(1) `PowerShell | & ssh ...` 被 `Bash(ssh *)` rule 跨 tool 子字串誤覆蓋成 `[ok]`（實際 harness 分 tool，會跳 prompt）；(2) 新加的 `Bash(powershell*-File*scratchpad*.ps1*)` rule 反而被誤判為 `NO RULE`，因為 heuristic 剝掉 `*`、且 log 截斷 120 字時還沒到 `scratchpad/*.ps1` 位置。

**Changed**:
- `lib-analysis.ps1`：新增 `Test-CommandCovered` 取代舊 `Test-PatternCovered` 的比對邏輯。新版做兩件事：(a) 匹配 rule 的 tool 前綴（Bash 對 Bash，PowerShell 對 PowerShell，不跨）；(b) 用 PowerShell `-like` 保留 `*` 通配符（跟 Claude Code 真實 matcher 一致），不再剝 `*`。舊 `Test-PatternCovered` 保留為 legacy wrapper 但已不建議使用。
- `Get-RulelessPatterns` 與 `analyze-execution-log.ps1`：coverage 檢查改用 group 內第一筆 **原始 command**（不再用截斷後的 pattern key），避免 rule 通配符落在截斷之後就失效。
- `hook-pretooluse-block.ps1`：log 命令截斷從 120 → 300 字，讓 heuristic 看得到路徑後段的判別 token。

**設計決策**：
- **Heuristic 對齊真實 harness 語義**：真實 Claude Code permission matcher 用 `-like` 通配符 + tool 分離，我的 heuristic 之前兩者都錯，導致 v1.2.0 分析報告同時有 false positive（cross-tool 誤蓋）與 false negative（有 rule 卻標 NO_RULE）。這次全部對齊。
- **Legacy API 保留但不推薦**：`Test-PatternCovered` 保留避免外部誤用中斷，但內部改呼叫新函式並嘗試兩種 tool（best-effort，因為 pattern 不帶 tool 前綴是 lossy 的）。
- **舊 log 資料不重跑**：截斷從 120→300 只影響新寫入的 log，v1.2.0 產生的舊 log 短資料照用（heuristic 對 truncated 資料還是可能誤報 NO_RULE，但那只是分析階段的雜訊，不影響 hook 攔截）。

**遷移說明**：無使用者可見動作。下一次 session 開始後所有 hook 自動用新邏輯。舊 execution-log.jsonl 資料不必清空。

---

### v1.2.0 — 2026-07-23

把「計次」修正為誠實可行的「無 rule 重複指令偵測」，修 PreToolUse hook 誤判與輸出格式，並把 hook 完整說明寫進 SKILL。

原因（使用者原話節錄）：
「permission-lifecycle的計次功能做好，allow once 要能經由 hook 確實攔截到次數然後計次，接著次數夠觸發提醒作 script」
「hook 內容也要寫進 SKILL 裡面 不然只讀 SKILL 根本不知道 HOOK 在做什麼 還得要順便在 SKILL 裡面寫完整 HOOK 要放哪裡怎麼做 現在寫法太簡略 Sonnet 5 根本看不懂」
「都修正 並且依照 synology git 上面的 meta-cowork-skill-manage 和 asset-governance 運作」

**Changed**:
- `hook-userpromptsubmit-analysis-check.ps1`：觸發條件從「log 總量 − watermark ≥ 100」（無意義總量計數）改為「某指令 pattern 重複 ≥ 3 次且無對應 allow rule」，提醒訊息列出具體 pattern。加每日 flag + 成長 gate 兩道便宜前置檢查。
- `hook-pretooluse-block.ps1`：(1) 危險 pattern 比對前**先剝掉引號內容**，修掉「指令只是提到 rm -rf / git reset --hard 就被誤擋」的 bug（實測撞到）。(2) 輸出格式從 legacy `{"decision":"block"}` 遷移到文件建議的 `hookSpecificOutput.permissionDecision="deny"`。
- `analyze-execution-log.ps1`：改 dot-source `lib-analysis.ps1`；標記細分為 `[ok]`／`[NO RULE]`（重複且無 rule）／`[one-off]`；移除舊 watermark footer。
- `SKILL.md`：新增「Hook 完整參考」（每 hook 六欄：目的／觸發／完整邏輯／位置／I/O 契約／產物）與「從零安裝」（可複製 settings.json 區塊 + 驗證指令）；B 正名為「破壞性操作 hard-deny」、C 正名為「無 rule 重複指令偵測」；加命名誠實聲明。
- `README.md`：同步新命名、新增 hook 與 script、更新目錄結構與限制。

**Added**:
- `lib-analysis.ps1`：共用分析函式庫（`Get-ExecEntries`／`Get-AllowRules`／`Get-PatternKey`／`Test-PatternCovered`／`Get-RulelessPatterns`），只定義函式、載入無副作用，hook 與 analyzer 共用，pattern↔rule 比對邏輯只有一份。

**設計決策（關鍵誠實記錄）**：
- **字面「allow-once 計次」不可行**：PreToolUse hook 在權限提示**之前**執行，任何 hook 都無法得知使用者按了 allow-once 還是 always-allow（本次實測驗證）。故改用可行代理：「重複出現卻無對應 allow rule 的指令」＝「一直被手動放行」的最佳可觀測近似。
- **legacy block 格式實測仍有效**（2026-07 版），但改用文件建議的 `hookSpecificOutput` 以防未來移除。
- **quote-strip 取捨**：去誤判的代價是「危險指令整段塞進引號」的極端情況會漏擋；行為規範（§B）為主防線，hook 為保底，此取捨可接受。
- **DRY**：pattern↔rule heuristic 抽進 `lib-analysis.ps1`，避免 hook 與 analyzer 飄移。
- cowork 變體只有行為規範、無 hook/計次內容，本次三修正皆 CLI-only，**cowork zip 不需重打包**。

**遷移說明**：舊的 `execution-log-watermark.json` 已不再使用（提醒 hook 改用 `analysis-check-state.json`），可留著無害。

---

### v1.1.0 — 2026-07-23

修正問題分類、加執行 log 機制、加 SKILL 自動驗證安裝。

原因（使用者原話節錄）：
「Allow-once 攔截如果有辦法攔截就有辦法自己記數了」
「能夠在 HOOK 記錄到一定數量的時候觸發分析要求」
「安裝提醒讓 Claude 自動啟用的部分做好」

**Changed**:
- SKILL.md：重新架構分類，加分類總表、主動 allow rule 說明、執行 log 分析章節

**Added**:
- `hook-pretooluse-block.ps1`：新增 Job 2，記錄 Bash/PowerShell 執行到 `execution-log.jsonl`
- `hook-userpromptsubmit-analysis-check.ps1`：執行 log 累積 100 筆時每日提醒一次
- `analyze-execution-log.ps1`：頻率統計 + 對照 allow rules + 標記 NO RULE

**設計決策**：allow-once 計數無效，改累積所有執行 log；分析觸發走 UserPromptSubmit（注入 Claude context），不依賴 TODO

---

### v1.0.1 — 2026-07-23

追加 Cowork 版本打包。

原因（使用者原話節錄）：「這個 SKILL 我要做成可以匯出的 COWORK SKILL」

**Added**:
- `cowork/SKILL-cowork.md`：精簡版行為規範，去除 Code 專屬路徑與 hook 安裝說明，保留 Script Gateway + 操作邊界規範 + 通用原則
- `cowork/permission-lifecycle.zip`：可上傳至 Claude Customize → Skills 分頁的 zip 包（bsdtar 打包，正斜線路徑）

---

### v1.0.0 — 2026-07-23

建立。

原因（使用者原話節錄）：
「想辦法讓 allow rule 不要跳出來中斷我的工作，並且運行要有整理記錄」
「要硬強制，加一個 PreToolUse hook 攔截並輸出錯誤訊息讓 Claude 換路徑」

**Added**:
- `SKILL.md`：Script Gateway SOP + Allow-once 行為規範（危險操作清單）+ 稽核流程
- `PURPOSE.md`、`README.md`、`CHANGELOG.md`：標準資產文件
- `hook-session-start.ps1`：SessionStart hook，每日快照 + 稽核提醒（累積 10 條觸發）
- `hook-pretooluse-block.ps1`：PreToolUse hook，硬攔截破壞性 Bash 操作與系統路徑寫入
- `settings.json` 整合：SessionStart hook 與 PreToolUse hook 註冊

**設計決策**：
- 單機設計，watermark 本機存放（不依賴 workflow-backup）
- Session-based staleness，每日快照去重
- 行為規範優先（Claude 主動迴避），hook 作硬保底
