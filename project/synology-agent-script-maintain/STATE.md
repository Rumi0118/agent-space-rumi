# 現況

## 目的

本檔案是 `synology-agent-script-maintain` 專案（維護 `synology-agent-script` 本地端 agent CLI 與相關
生態系，前身為 `synology-git-tools-maintain` -> `synology-agent-workspace-maintain`，2026-09-04／
2026-09-21 兩次改名見下方索引）的索引檔。依 `[[asset-set]]` 的 index + items 瘦身整理法（範本：
`claude-fail-count` 的 `INDEX.md` + `categories/*.md`），本檔只保留索引與導覽，逐項敘事細節搬進
`items/*.md`，逐字保留原文，不重寫、不摘要化。

## 檔案結構表

| 路徑 | 用途 |
|---|---|
| `STATE.md`（本檔） | 索引：目的／檔案結構／已完成索引表／待辦索引表／Blockers／新項目記錄方式／範疇 |
| `TARGET.md` | 專案運行的基本概念：`synology-git-backend`／`synology-agent-script`／`permission-lifecycle` 三個 asset 的分工架構、邊界與串接範例（2026-10-02 新增） |
| `items/todo-<slug>.md`／`items/todo-backlog-<slug>.md` | 進行中／待辦／未落地事項，逐字保留原文，僅加簡短 header；`todo-backlog-*` 為原「## 待辦」長列表拆分出的子項 |
| `archive/<原檔名>.md` | 已完成／已結案／歷史紀錄事件，`git mv` 自 `items/` 搬移過來、檔名不變（含移入前的 `done-`／`todo-backlog-` 前綴），逐字保留原文（依 `agent-workspace/_template` 的 items/archive 慣例，2026-09-25 起採用；此前完成項目直接原地留在 `items/` 不搬移） |

## 已完成索引表（43 項）

| 日期 | 摘要 | 檔案 |
|---|---|---|
| 2026-10-05 | 2026-10-05 新增待辦並當場完成：`/permissions-organize` 瘦身為僅第一段 permission-lifecycle §C-3 稽核（移除第二段 delegation-maintenance 健康檢查——已併入 `agent-framework/commands/close-session-check.md` Intent 2；移除第三段 MEMORY 同步——使用者裁定不利跨機協作），hook script 路徑改走 permission-lifecycle SKILL 自身的 `<permission-lifecycle-hook-script>` 解法、不再硬編碼單機路徑；新檔落地 `agent-space-rumi/commands/permissions-organize.md`，並在 `install-items.json` 註冊 `type: command` 項目，經 `bootstrap-install.ps1` 驗證本機部署 `MISMATCH -> OK`。全程依 `/project-run` Light path／Tier 2 走 Contract->Plan->Execute->QA，本機未部署 `/contract-check`，改採逐項人工稽核（5/5 PASS，GREEN） | [archive/todo-permissions-organize-stage1-reorg-20261005.md](archive/todo-permissions-organize-stage1-reorg-20261005.md) |
| 2026-09-30（2026-10-04 存查） | 2026-09-30 新增記錄：`bootstrap-install.ps1` pull 階段（`git pull --ff-only 2>&1 | Write-Output`）復發同一 stderr-被誤判 terminating error 的 NativeCommandError bug class，查證後確認 origin 已有修復 commit `902e2c9`（同時修 clone/pull 兩處呼叫點），本機只是 clone 落後尚未拉到；已手動 `pull --ff-only` 繞過並拉到修復本身，disposition 為已解決非開放缺陷；2026-10-04 `/project-run` 盤點確認 frontmatter `status: resolved-by-pull` 與內文 disposition 一致，移入 archive | [archive/todo-bootstrap-install-pull-stderr-abort-20260930.md](archive/todo-bootstrap-install-pull-stderr-abort-20260930.md) |
| 2026-09-08（2026-10-03 完成） | 2026-09-08 新增待辦：本機第四份副本應終局遷移成 Junction，收斂成單一 source of truth。子項1（2026-10-02）：`move`／`Show-ProjectGovernanceReminder` 吸收進兩個 canonical 部署點。子項2（2026-10-03）：Junction 其實已存在，實際只需修正 `%APPDATA%\synology-agent-workspace\config.json` 的 `synologyGitBackendPath` 欄位改指向 Junction 路徑，並把獨立拷貝目錄搬移歸檔至 `_archived-synology-git-backend-fourth-copy-20261003`；5 條 acceptance criteria 全數 PASS，兩個子項均完成，本待辦結案 | [archive/todo-fourth-copy-junction-migration-20260908.md](archive/todo-fourth-copy-junction-migration-20260908.md) |
| 2026-10-01 | 2026-10-01 新增待辦：`synology-git-backend.ps1 -Action publish` 發布後的原生 ssh 複查（HEAD／commit trailer／diff stat 三項比對）目前靠逐次手動組 ssh 指令，可包裝成 `-Action verify-publish` 或獨立小工具；本 session 正是靠此複查手法抓出 `f759fd3` 只做了一半的編輯缺陷。2026-10-02 補充：再次於更新 `CONTRACT-PLAN-EXECUTE-QA-SPEC.md`（commit `74bb5c8`）時完全繞過 wrapper、全程手動原生 ssh/scp+sha256 核對落地，使用者明確要求優先處理，範圍擴大為涵蓋整段寫入→commit+push→複查流程，**Priority 調升 High** —— 已於 2026-10-02 透過 `/project-run` 完成 Contract→Plan→Execute→QA：新增 `native-publish-verify.ps1`（`write-verify-publish`／`verify-publish` 兩個 action），Execute 階段實測發現並修正 3 個真實 bug（`git show --stat` 非互動 ssh 下截斷長路徑誤判不符／`$ErrorActionPreference='Stop'`+`2>&1` 把 benign ssh stderr 誤判成終止錯誤造成假失敗回報／`verify-publish` HEAD 核對原有 fallback 會把「HEAD 未真的前進到預期 commit」誤報成 OK），commit 序列 `a11ec97`→`139b4af`→`232b1ff`→`64c5928`→`1adc8f2`；QA 階段因本機未部署 `contract-check.ps1`（已知缺口，見 `items/todo-framework-manifest-missing-contract-check-20260930.md`）且其 I-1-6／I-1-7 設計假設（branch 相對主線差集／`execute-item` 派工稽核軌跡）與本 item 單分支光路徑流程結構性不符，無法依字面跑 `/contract-check`，改採對 Contract 驗收標準三項逐項人工稽核，如實記錄原因與結論（未虛報 GREEN） | [archive/todo-native-ssh-postpublish-verify-script-20261001.md](archive/todo-native-ssh-postpublish-verify-script-20261001.md) |
| 2026-10-01 | 2026-10-01 新增待辦：把 `close-check-rumi` 步驟 2（四個 repo 三層同步）處理原則中不需要 LLM 判斷的固定動作固化成腳本，分別放進 `synology-agent-script`（本地端）與 `synology-git-backend`（NAS 端），與既有短路機制待辦（`todo-close-check-rumi-redundant-runs-20260930.md`）互補不重疊 —— 已於 2026-10-02 透過 `/execute-division`+`/execute-item`（execute-target `target-20261001-curious-booping-whisper.json`，5 branches）完成：`synology-agent-script` 新增 `git-sync-status`/`git-sync-ff`/`git-sync-upload-ahead`/`git-sync-test-merge`，`synology-git-backend` 新增 `nas-rev-sync`/`sync-upload-ahead`/`nas-commit-native`（18→21 動作），兩資產 SKILL.md/版本號同步收斂至 v2.12.0，並修復 `synology-git-backend/README.md` 於 Branch 5 落地後未同步更新的 3 處過時事實（exec-20261002-git-backend-readme-syncfix） | [archive/todo-close-check-rumi-step2-sync-script-20261001.md](archive/todo-close-check-rumi-step2-sync-script-20261001.md) |
| 2026-09-30 | 2026-09-30 新增待辦：移除 permission-lifecycle hard-deny 對 `git push --force`／`git reset --hard`／`git clean -f` 的攔截（與 `git-guard` hook 整個移除為同一 session 的延伸需求，`git-guard` 部分已在本機直接處理完成）—— 已於 2026-09-30 透過 `/asset-set` 完成三條規則移除、`SKILL.md`/`README.md` 同步、發布 commit `6075b6a` | [archive/done-remove-permission-lifecycle-git-force-hard-clean-guards-20260930.md](archive/done-remove-permission-lifecycle-git-force-hard-clean-guards-20260930.md) |
| 2026-09-04 | 案例改名（2026-09-04） | [archive/done-case-rename-20260904.md](archive/done-case-rename-20260904.md) |
| 2026-09-21 | 案例第二次改名（2026-09-21）：案例目錄同步改名 synology-agent-workspace-maintain → synology-agent-script-maintain | [archive/done-case-rename-2-20260921.md](archive/done-case-rename-2-20260921.md) |
| — | 已完成 | [archive/done-completed-early-list.md](archive/done-completed-early-list.md) |
| 2026-09-02 | 架構決策（2026-09-02，已裁決、待執行） | [archive/done-architecture-decision-20260902.md](archive/done-architecture-decision-20260902.md) |
| 2026-09-06 | 2026-09-06 新增待辦：`background-git-pull` hook 失敗完全靜默（三層消音） | [archive/done-background-git-pull-silent-failure-20260906.md](archive/done-background-git-pull-silent-failure-20260906.md) |
| 2026-09-06 | 2026-09-06 新增待辦：`~/.claude/tools/synology-git-backend/synology-git-backend.ps1` 本機第四份副本仍帶未修復的括號路徑 quoting bug，版本號標示與內容不符 | [archive/done-fourth-copy-quoting-bug-20260906.md](archive/done-fourth-copy-quoting-bug-20260906.md) |
| 2026-09-06 | 2026-09-06 新增待辦：F-O1-1 `synology-agent-workspace.ps1` 的 `skills-delete` 仍為危險三段式呼叫，需重新設計成原子操作 —— 已於 2026-09-07 完成 | [archive/done-skills-delete-dangerous-call-fixed-20260907.md](archive/done-skills-delete-dangerous-call-fixed-20260907.md) |
| 2026-09-03 | 踩雷 / 工具限制（2026-09-03，01-intro 改名任務） | [archive/done-01-intro-rename-pitfalls-20260903.md](archive/done-01-intro-rename-pitfalls-20260903.md) |
| 2026-09-06 | 退役前提盤點（2026-09-06，script-steward-retirement-readiness-audit） | [archive/done-retirement-readiness-audit-20260906.md](archive/done-retirement-readiness-audit-20260906.md) |
| 2026-09-06 | 2026-09-06 併入紀錄：one-shot 專案 `synology-git-tools-knowledge-retire` 完整併入本專案 | [archive/done-knowledge-retire-merge-20260906.md](archive/done-knowledge-retire-merge-20260906.md) |
| 2026-09-06 | script-steward.ps1.retired 處置結案（2026-09-06，script-steward-retired-file-disposition） | [archive/done-script-steward-retired-disposition-20260906.md](archive/done-script-steward-retired-disposition-20260906.md) |
| 2026-09-06 | 2026-09-06 — `07-plans/TODO.md` [tooling]/[maintenance] 4 項 script-steward 相關建議，核對後判定 moot（已刪除，不遷移） | [archive/done-todo-md-4items-moot-20260906.md](archive/done-todo-md-4items-moot-20260906.md) |
| 2026-09-07 | 2026-09-07 — F-O4-1 修復完成、F-O1b-2 裁定 minimal-fix（`~/.claude/tools/synology-git-backend/synology-git-backend.ps1` 第四份本機副本） | [archive/done-fo4-1-fo1b2-fix-20260907.md](archive/done-fo4-1-fo1b2-fix-20260907.md) |
| 2026-09-07 | 2026-09-07 — `07-plans/TODO.md` [長期任務] TOKEN 節省 collector Category A 子項核對（全數已由上方 8 項遷入涵蓋，無新增） | [archive/done-token-collector-categoryA-20260907.md](archive/done-token-collector-categoryA-20260907.md) |
| 2026-09-07 | 2026-09-07 新增待辦：本機 `C:\Users\User\.claude\claude-skills` clone 對 `/home/jenkins/claude-skills` 遠端一律無法直接 `git push`，只能透過 `synology-git-backend.ps1` 寫入 | [archive/done-nonbare-repo-push-restriction-20260907.md](archive/done-nonbare-repo-push-restriction-20260907.md) |
| 2026-09-08 | 2026-09-08 — 本機第四份 synology-git-backend.ps1 補上 publish 的 `-IgnoreNoise`/`-AuditLogPath` CLI 開關（`sgb-local-copy-publish-ignorenoise-expose` Contract 執行完成） | [archive/done-fourth-copy-ignorenoise-cli-expose-20260908.md](archive/done-fourth-copy-ignorenoise-cli-expose-20260908.md) |
| 2026-09-09 | 2026-09-09 新增待辦：`MSYS_NO_PATHCONV=1` 只該包住呼叫 `synology-git-backend.ps1` 的指令，本機 `git clone`/`git mv` 等操作 Windows 本機路徑的指令不要套用同一個環境變數（與上方 2026-09-07 段落互為相反方向的同一根因） ✅ 已於 2026-09-13 透過 `07-plans/sgb-skillmd-drift-and-readme-caveats-consolidate/` Contract 寫入兩份 README.md「呼叫慣例與已知陷阱」章節（commit `d2a8c3e`/`7e8274d`） | [archive/done-msys-no-pathconv-scope-20260909.md](archive/done-msys-no-pathconv-scope-20260909.md) |
| 2026-09-10 | 2026-09-10 新增待辦：`background-git-pull` hook 沒有 canonical 內容來源，導致本機重蹈已知 bug 覆轍 | [archive/done-background-git-pull-canonical-source-gap-20260910.md](archive/done-background-git-pull-canonical-source-gap-20260910.md) |
| 2026-09-11 | 2026-09-11 新增待辦（兩則）：`publish -Paths` 陣列型別誤用、Bash 呼叫 `powershell.exe -Command` 需單引號包住 `$env:` 變數 | [archive/done-publish-paths-array-type-env-quoting-20260911.md](archive/done-publish-paths-array-type-env-quoting-20260911.md) |
| 2026-09-12 | 2026-09-12 新增待辦：`archive-plan` action 從 PowerShell 呼叫時，內建 tar 會誤判 Windows 磁碟機代號路徑為遠端主機語法 | [archive/done-archive-plan-tar-drive-letter-bug-20260912.md](archive/done-archive-plan-tar-drive-letter-bug-20260912.md) |
| 2026-09-12 | 2026-09-12 新增待辦：`synology-git-backend.ps1 -Action read -LocalFile` 給 Bash 風格 `/tmp/...` 路徑時，`scp` 靠 msys 轉譯成功下載、但 PowerShell 原生雜湊計算認不得同一路徑，導致 basehash sidecar 沒寫入、後續 `write` 才報出誤導性的「no baseline recorded」 ✅ 已於 2026-09-13 透過 `07-plans/sgb-skillmd-drift-and-readme-caveats-consolidate/` Contract 寫入兩份 README.md「呼叫慣例與已知陷阱」章節（commit `d2a8c3e`/`7e8274d`） | [archive/done-read-localfile-tmp-path-hash-mismatch-20260912.md](archive/done-read-localfile-tmp-path-hash-mismatch-20260912.md) |
| 2026-09-14 | 2026-09-14 新增待辦：`synology-git-backend.ps1` 呼叫端參數格式錯誤（`-LocalPath` 誤用、陣列 `-Paths`）——本次已直接在 script 端修正，非僅記錄 | [archive/done-localpath-paths-array-fix-20260914.md](archive/done-localpath-paths-array-fix-20260914.md) |
| 2026-09-14 | 2026-09-14 新增記錄：consolidate「Bash `rm` 加遞迴強制參數被 hook 擋下時改試 PowerShell `Remove-Item`」為可直接呼叫的 wrapper | [archive/done-saferm-wrapper-20260914.md](archive/done-saferm-wrapper-20260914.md) |
| 2026-09-17 | 2026-09-17 上游遷移：`claude-skills` 真上游從 `rumilu/claude-skills.git` 改為 `snq/agent-workspace.git` 的 `Rumi` branch | [archive/done-upstream-migration-agent-workspace-20260917.md](archive/done-upstream-migration-agent-workspace-20260917.md) |
| 2026-09-18 | 2026-09-18（續）：diff-paths -Paths 必填說明補記——Revert 後乾淨重做，Product QA Gate 真正 PASS | [archive/done-diff-paths-caveat-revert-redo-pass-20260918.md](archive/done-diff-paths-caveat-revert-redo-pass-20260918.md) |
| 2026-09-21 | 資產改名（2026-09-21）：synology-agent-workspace → synology-agent-script | [archive/done-asset-rename-to-synology-agent-script-20260921.md](archive/done-asset-rename-to-synology-agent-script-20260921.md) |
| — | backend write+publish 本機分支指標不同步，已於2026-09-13解決 | [archive/todo-backlog-backend-sync-mismatch-fixed.md](archive/todo-backlog-backend-sync-mismatch-fixed.md) |
| — | SKILL.md 補git-read CJK mojibake注意事項，已於2026-09-19補上（checkbox未同步勾選） | [archive/todo-backlog-skillmd-cjk-mojibake-note.md](archive/todo-backlog-skillmd-cjk-mojibake-note.md) |
| — | 兩個runtime config死路徑已於2026-08-30修好，納入本case追蹤（tracking-only） | [archive/todo-backlog-runtime-config-dead-path-tracking.md](archive/todo-backlog-runtime-config-dead-path-tracking.md) |
| — | git-list action 壞掉，已修復並驗證（2026-09-01） | [archive/todo-backlog-git-list-action-fixed.md](archive/todo-backlog-git-list-action-fixed.md) |
| — | git-push-files action 已實作並完成端到端驗證（2026-09-01） | [archive/todo-backlog-git-push-files-action-implemented.md](archive/todo-backlog-git-push-files-action-implemented.md) |
| — | 發布驗證封裝成動作，已解決（2026-09-04） | [archive/todo-backlog-publish-verify-action-solved.md](archive/todo-backlog-publish-verify-action-solved.md) |
| — | 分支刪除也是兩跳，已解決（2026-09-04） | [archive/todo-backlog-branch-delete-two-hop-solved.md](archive/todo-backlog-branch-delete-two-hop-solved.md) |
| — | write action 對含空白 RemotePath 誤判「remote file is gone」，已解決 | [archive/todo-backlog-write-action-space-path-solved.md](archive/todo-backlog-write-action-space-path-solved.md) |
| — | 另兩處相同未加引號bug（2026-09-01發現），已解決（2026-09-04 O3/O4 redo） | [archive/todo-backlog-two-more-unquoted-bugs-solved.md](archive/todo-backlog-two-more-unquoted-bugs-solved.md) |
| — | publish noise檢測缺partial-force選項，已解決（2026-09-04） | [archive/todo-backlog-publish-partial-force-solved.md](archive/todo-backlog-publish-partial-force-solved.md) |
| — | 新增「單檔原子讀取-比對-覆寫-commit」動作，防止多session併發改同一檔案的內容衝突，已完成（2026-09-05） | [archive/todo-backlog-atomic-write-commit-action-done.md](archive/todo-backlog-atomic-write-commit-action-done.md) |

## 待辦索引表（87 項）

| 日期 | 摘要 | 檔案 |
|---|---|---|
| 2026-10-03 | 2026-10-03 新增待辦（`/close-check-rumi` 步驟 1 收尾掃描 Intent 2，轉錄自 `project-systematize` 整理 `execute-item-tdd-maintain` 時發現的既有項目，非重新調查）：`execute-item` 的 PreToolUse `allowed_paths` 守門規則從未註冊進 `settings.json`／`settings.local.json`，守門規則只存在於設計文件裡，執行期並無任何攔截在運作；加入本待辦只是記錄動作存在，實際補登 matcher 設定仍待使用者裁示 | [items/todo-execute-item-pretooluse-guard-unregistered-20261003.md](items/todo-execute-item-pretooluse-guard-unregistered-20261003.md) |
| 2026-10-03 | 2026-10-03 新增待辦（`/close-check-rumi` 步驟 1 收尾掃描 Intent 2）：`agent-framework` 本機 clone push 到 NAS 的側分支＋SSH merge workaround（含「主機端 merge 要用側分支裸名稱、不可加 `origin/` 前綴」細節）應固化成腳本 | [items/todo-agent-framework-push-sidebranch-bare-name-20261003.md](items/todo-agent-framework-push-sidebranch-bare-name-20261003.md) |
| 2026-10-02 | 2026-10-02 新增待辦（`/close-check-rumi` 步驟 1 收尾掃描 Intent 2）：`git-sync-status` 六路分類器沒有把「NAS 不可達」當成獨立分類，`nas.reachable=false` 時 ahead/behind 預設 0，若本地也剛好 ahead=0/behind=0 會誤判成 `OK` | [items/todo-nas-unreachable-classification-gap-20261002.md](items/todo-nas-unreachable-classification-gap-20261002.md) |
| 2026-10-02 | 2026-10-02 新增待辦：`agent-space-rumi` 本機 Windows clone `core.autocrlf=true` 且無 `.gitattributes`，導致每次簽出/編輯都把 LF 重寫成 CRLF，產生與 NAS/上游逐位元組相同、但換行符號不同的假性 `M` 噪音，持續污染 `close-check-rumi`／`sync-status.ps1` 的 dirty 判斷；建議二擇一機械式修法（本機 `core.autocrlf false`／`input`，或 repo 根目錄新增 `.gitattributes` 統一 `eol=lf`），是否／由誰執行待使用者裁示；來源 `/close-check-rumi` 本輪步驟 2 診斷 [[item-50-local-clone-reconcile-blocked]] 時發現 | [items/todo-agent-space-rumi-local-clone-autocrlf-noise-20261002.md](items/todo-agent-space-rumi-local-clone-autocrlf-noise-20261002.md) |
| 2026-10-02 | 2026-10-02 新增待辦：`~/.claude/executions/` 累積 1292 個歷史 `execute-item` 執行產物，需要稽核腳本比對 `_audit.log` COMPLETE 紀錄以判斷安全可清理範圍，不應憑單次 session 片面判斷手動刪除；來源 `/close-check-rumi` 本輪 Intent 2 掃描 | [items/todo-executions-dir-audit-cleanup-script-20261002.md](items/todo-executions-dir-audit-cleanup-script-20261002.md) |
| 2026-10-02 | 2026-10-02 新增待辦：`synology-git-backend.ps1` 的 `-LocalFile` 參數應自動正規化 MSYS/git-bash 風格路徑（等同 `cygpath -w` 行為），目前每次從 Bash 呼叫都需人工手動轉換才能避免 baseline/雜湊比對路徑不一致；來源 `/close-check-rumi` 本輪 Intent 2 掃描 | [items/todo-synology-git-backend-cygpath-autoconvert-wrapper-20261002.md](items/todo-synology-git-backend-cygpath-autoconvert-wrapper-20261002.md) |
| 2026-10-02 | 2026-10-02 新增待辦：`deploy-item.ps1 -Op check` 對 `type: command` 的內容比對未正規化換行符號，`agent-framework` 的 `project-run-command` 實測被誤判 `MISMATCH`（去除 `\r` 後逐字元完全相同），來源 `/close-check-rumi` 本輪 `/framework-verify` 步驟 2 | [items/todo-deploy-item-crlf-false-mismatch-20261002.md](items/todo-deploy-item-crlf-false-mismatch-20261002.md) |
| 2026-10-02 | 2026-10-02 新增待辦：bash shell cwd 位於目標目錄樹內時，`archive-move`（`Remove-Item -Recurse -Force`）會失敗且訊息不指路（「項目正在使用中」），需先 `cd` 到目錄樹外才能重試成功；來源 `/close-check-rumi` 本輪清理 `C:\ClaudeCode\tmp` 時實測 | [items/todo-archive-move-cwd-lock-20261002.md](items/todo-archive-move-cwd-lock-20261002.md) |
| 2026-10-02 | 2026-10-02 新增待辦（`/close-check-rumi` 步驟 1 收尾掃描 Intent 2）：`git-sync-status` 等新動作缺少 4 個目標 repo 的集中設定，每次呼叫都要手動帶 RepoName/ClonePath/RemoteRoot/Branch，建議 consolidate 成設定檔查表模式 | [items/todo-repo-registry-config-for-sync-actions-20261002.md](items/todo-repo-registry-config-for-sync-actions-20261002.md) |
| 2026-10-01 | 2026-10-01 新增待辦（原記錄於 `close-check-rumi` 專案 item 10，搬移整併至此，逐字保留原文）：`permission-lifecycle` 實際生效的 hook 副本（`C:\Users\User\.claude\hooks\permission-lifecycle\`）完全不在任何 `install-items.json` manifest 追蹤範圍內，`/space-verify` 回報「6/6 OK」沒有涵蓋它，是結構性缺口（非單次版本落後事實），待使用者裁示處理方向 | [items/todo-permission-lifecycle-hooks-dir-untracked-by-manifest-20261001.md](items/todo-permission-lifecycle-hooks-dir-untracked-by-manifest-20261001.md) |
| 2026-09-30 | 2026-09-30 新增待辦：ssh heredoc（整條指令雙引號包住）內容含反引號時本機 shell 會提前展開，靜默腐蝕遠端檔案內容；已驗證安全替代做法為 Write 本機寫檔＋scp 上傳＋diff 核對 | [items/todo-ssh-heredoc-backtick-silent-corruption-20260930.md](items/todo-ssh-heredoc-backtick-silent-corruption-20260930.md) |
| 2026-09-30 | 2026-09-30 新增待辦：`deploy-item.ps1 -Op check` 缺少批次模式，`/framework-verify`／`/space-verify` 部署層檢查對 manifest 每個項目各自獨立呼叫 PowerShell（19 次），可批次化省開銷 | [items/todo-deploy-item-batch-check-20260930.md](items/todo-deploy-item-batch-check-20260930.md) |
| 2026-09-30 | 2026-09-30 新增待辦：`/close-check-rumi` 今日已連續執行 9+ 次，步驟 2/3/4 每次重跑整套四 repo 三層同步／verify，缺少短路機制 | [items/todo-close-check-rumi-redundant-runs-20260930.md](items/todo-close-check-rumi-redundant-runs-20260930.md) |
| 2026-09-30 | 2026-09-30 新增待辦：agent-framework 的 install-items.json 缺少新資產 contract-check 的 manifest 項目，manifest 全 OK 不代表本機已部署此 capability | [items/todo-framework-manifest-missing-contract-check-20260930.md](items/todo-framework-manifest-missing-contract-check-20260930.md) |
| 2026-09-29 | 2026-09-29 新增待辦：permission-lifecycle-clean.ps1 的 clean-project-rules regex 有截斷 bug（非貪婪 `.*?` 遇陣列內容字面 `]` 提早結束匹配），已在真實 2531 條規則檔上實測重現只抓到 2 條，若無 -DryRun 執行會截斷寫回毀損檔案；本次僅記錄問題，未執行修復（原歸類於已改名前的 permission-lifecycle-audit 專案，one-shot 盤點時歸檔於此） | [items/todo-permission-lifecycle-clean-regex-truncation-fix-20260929.md](items/todo-permission-lifecycle-clean-regex-truncation-fix-20260929.md) |
| 2026-09-29（2026-10-04 第七次重現） | 2026-09-29 新增待辦（索引補登，2026-10-02 由 `check-state-items-consistency.ps1` 的 ORPHANED 掃描發現原檔案缺索引列）：`synology-git-backend.ps1` 對「已 staged 的刪除」pathspec 處理應自動判斷略過 `git add`、直接 `git commit -- <path>`；2026-10-04 `project-running-maintain` 收尾 `todo-track1-track2-review-collector` 時第七次重現，純屬 corroboration 無新資訊 | [items/todo-git-staged-deletion-add-vs-commit-20260929.md](items/todo-git-staged-deletion-add-vs-commit-20260929.md) |
| 2026-09-29 | 2026-09-29 新增待辦（索引補登，2026-10-02 由 `check-state-items-consistency.ps1` 的 ORPHANED 掃描發現原檔案缺索引列）：本機部署 Skill/Command 內容 vs repo canonical 缺乏自動 diff 檢查，已知兩個方向都發生過（`synoagentcli`、`permission-lifecycle-clean.ps1`） | [items/todo-skill-local-deploy-vs-repo-canonical-drift-20260929.md](items/todo-skill-local-deploy-vs-repo-canonical-drift-20260929.md) |
| 2026-09-26 | 2026-09-26 新增待辦：wiki-ingest 多批次收尾驗證，純機械檢查應固化為腳本 | [items/todo-wiki-ingest-batch-verify-mechanical-20260926.md](items/todo-wiki-ingest-batch-verify-mechanical-20260926.md) |
| 2026-09-05 | 踩雷 / 工具限制（2026-09-05，補充） | [items/todo-tar-drive-letter-pitfall-20260905.md](items/todo-tar-drive-letter-pitfall-20260905.md) |
| 2026-09-03 | 踩雷 / 工具限制（2026-09-03，02-project taxonomy 搬遷 publish 階段） | [items/todo-taxonomy-migration-publish-pitfall-20260903.md](items/todo-taxonomy-migration-publish-pitfall-20260903.md) |
| — | Blockers | [items/todo-blockers.md](items/todo-blockers.md) |
| 2026-08-29 | 踩雷 / 工具限制（2026-08-29） | [items/todo-pitfalls-20260829.md](items/todo-pitfalls-20260829.md) |
| 2026-09-02 | 踩雷 / 工具限制（2026-09-02） | [items/todo-pitfalls-20260902.md](items/todo-pitfalls-20260902.md) |
| 2026-09-02 | 執行進度（2026-09-02，本 session） | [items/todo-progress-20260902-session.md](items/todo-progress-20260902-session.md) |
| 2026-09-03 | 執行進度（2026-09-03/04，本 session，Contract: synology-agent-workspace-split-and-path-space-fix） | [items/todo-progress-20260903-04-contract.md](items/todo-progress-20260903-04-contract.md) |
| 2026-09-04 | 執行進度（2026-09-04，本 session，O3/O4 REDO——上一輪 VERDICT: REDO 後的重做） | [items/todo-progress-20260904-o3-o4-redo.md](items/todo-progress-20260904-o3-o4-redo.md) |
| 2026-09-07 | 2026-09-07 — `07-plans/TODO.md` [tooling]/[maintenance] 8 項遷入（含 3 項與既有記錄部分重疊，附核對結果） | [items/todo-todo-md-8items-migration-20260907.md](items/todo-todo-md-8items-migration-20260907.md) |
| 2026-09-07 | 2026-09-07 — `07-plans/TODO/todo-long-term-003.md`（919 行大檔）分類遷入：I1/I3/I4 | [items/todo-todo-long-term-003-i1-i3-i4-20260907.md](items/todo-todo-long-term-003-i1-i3-i4-20260907.md) |
| 2026-09-07 | 2026-09-07 新增待辦：`synology-git-backend.ps1` identity 參數呼叫慣例應 consolidate 成 wrapper | [items/todo-identity-params-wrapper-20260907.md](items/todo-identity-params-wrapper-20260907.md) |
| 2026-09-10 | 2026-09-10 補充：同一問題第二次由 `/close` Intent 2 掃描浮現，仍未落地執行；2026-09-26 第四次復發（`/close-session-check`，`permission-lifecycle-clean-regex-truncation-fix` session） | [items/todo-identity-params-wrapper-recurrence-20260910.md](items/todo-identity-params-wrapper-recurrence-20260910.md) |
| 2026-09-07 | 2026-09-07 — `07-plans/TODO/todo-long-term-003.md` 稽核發現的 8 項未落地案件遷入（來源：`07-plans/20260907-todo-long-term-003-archive-verify` 稽核 finding，Contract：`07-plans/20260907-todo-003-finding-migration/20260907-todo-003-finding-migration.md`） | [items/todo-todo-long-term-003-8items-20260907.md](items/todo-todo-long-term-003-8items-20260907.md) |
| 2026-09-07 | 2026-09-07 — `/close` 檢討：本 session 全程用原始 ssh/scp/git 繞過 script-steward wrapper（來源：`07-plans/20260907-todo-003-finding-migration` 執行 session 收尾檢討） | [items/todo-raw-ssh-scp-bypass-review-20260907.md](items/todo-raw-ssh-scp-bypass-review-20260907.md) |
| 2026-09-07 | 2026-09-07 新增待辦：本機第四份 seed copy 仍缺 `-IgnoreNoise`，導致本輪重複手動 SSH 繞過 noise-guard；另發現 `move`+`-Paths` scoped publish 會把 rename 拆成兩個 commit（來源：`permission-lifecycle-audit-unification-completion` 稽核收尾 session，`/close` Intent 2 掃描） **2026-10-02 補充：已確認 move+publish rename 拆成兩個 commit 的根因（git add/commit 父目錄不存在時 pathspec 失敗），並記錄兩種實測可行補救＋move 加 -Commit 參數的修法建議** | [items/todo-fourth-copy-ignorenoise-move-commit-split-20260907.md](items/todo-fourth-copy-ignorenoise-move-commit-split-20260907.md) |
| 2026-09-07 | 2026-09-07 新增待辦：publish noise-guard 卡關的繞法持續由「各 session 各自摸索手動 SSH」承擔，需要統一做法而非重複各自繞開 | [items/todo-noise-guard-unified-approach-20260907.md](items/todo-noise-guard-unified-approach-20260907.md) |
| 2026-09-07 | 2026-09-07 新增待辦：`synology-git-backend.ps1` 呼叫時若用 Git-Bash 傳 POSIX 路徑，MSYS 會靜默轉成 Windows 路徑並讓 `-Action write` 假成功 ⚠ 部分完成（2026-09-13）：`07-plans/sgb-skillmd-drift-and-readme-caveats-consolidate/` Contract 已把「Git-Bash 需設 `MSYS_NO_PATHCONV=1`」寫入兩份 README.md（commit `d2a8c3e`/`7e8274d`），但**只涵蓋單一環境變數**，未涵蓋本節下方 `MSYS2_ARG_CONV_EXCL="*"` 這個第二變數（避免 `-SshKey` 路徑被誤轉）——該 Contract 執行後審核（Step 4 QA）已將此列為非阻斷 finding，待後續評估是否需要補寫進 README，本待辦不視為完全結案 | [items/todo-msys-no-pathconv-write-fake-success-20260907.md](items/todo-msys-no-pathconv-write-fake-success-20260907.md) |
| 2026-09-08 | 2026-09-08 新增待辦：`synology-git-backend.ps1` write/baseline 呼叫慣例第三次踩坑，評估是否可從工具層根治（延續上方 J1） | [items/todo-write-baseline-third-recurrence-20260908.md](items/todo-write-baseline-third-recurrence-20260908.md) |
| 2026-09-08 | 2026-09-08 新增待辦：`synology-git-backend.ps1 -Action remove` 只刪檔案、不清空目錄本身，需手動 `rmdir` 才算真的清乾淨 | [items/todo-remove-action-empty-dir-20260908.md](items/todo-remove-action-empty-dir-20260908.md) |
| 2026-09-08 | 2026-09-08 新增待辦：noise-guard 對「單一新檔案、全新目錄」與「多檔全新目錄」的 `-Paths` 用法剛好相反，需要在文件裡明確區分 | [items/todo-noise-guard-single-vs-multi-file-20260908.md](items/todo-noise-guard-single-vs-multi-file-20260908.md) |
| 2026-09-08 | 2026-09-08 新增待辦：`publish` 內部 `git pull --rebase origin` 出現 `Cannot rebase onto multiple branches` 時，若本機 commit 已成功且 working tree clean，直接補 `git push` 即可，不必整個重跑或懷疑 commit 失敗 | [items/todo-pull-rebase-multiple-branches-20260908.md](items/todo-pull-rebase-multiple-branches-20260908.md) |
| 2026-09-08 | 2026-09-08 新增待辦：`publish -Paths` 目錄尾斜線寫法不會遞迴收進子目錄檔案，與上方「單一新檔案 vs 多檔全新目錄」是不同維度的同類陷阱 | [items/todo-publish-paths-no-recursive-nested-dir-20260908.md](items/todo-publish-paths-no-recursive-nested-dir-20260908.md) |
| 2026-09-09 | 2026-09-09 新增待辦：Write 工具與 Bash 對同一個 `/tmp/...` 路徑解析不一致，導致 `synology-git-backend` `-LocalFile` 暫存檔操作多繞路 | [items/todo-tmp-path-write-bash-mismatch-20260909.md](items/todo-tmp-path-write-bash-mismatch-20260909.md) |
| 2026-09-09 | 踩雷 / 工具限制（2026-09-09，skills-execution-bucket-migration 執行過程發現） | [items/todo-pitfalls-skills-execution-bucket-migration-20260909.md](items/todo-pitfalls-skills-execution-bucket-migration-20260909.md) |
| 2026-09-09 | 待辦 / 工具化建議（2026-09-09，從上一段踩雷記錄衍生） | [items/todo-utf8-safe-replace-workscript-suggestion-20260909.md](items/todo-utf8-safe-replace-workscript-suggestion-20260909.md) |
| 2026-09-10 | 2026-09-29 補充第三次復發（`$env:` 插值被 Bash 雙引號吃掉），已找到單引號外層 workaround，Priority 調升 High，建議加速落實文件化 | [items/todo-bash-powershell-escaping-20260910.md](items/todo-bash-powershell-escaping-20260910.md) |
| 2026-09-10 | 2026-09-10 新增待辦：`03-skills/tools/synology-git-backend/SKILL.md` 文件記載的 capabilities/版本落後腳本本體實際版本 | [items/todo-skillmd-capabilities-stale-20260910.md](items/todo-skillmd-capabilities-stale-20260910.md) |
| 2026-09-10 | 2026-09-10 新增待辦：「補待辦」五步序列建議固化成 script-steward.ps1 新 verb | [items/todo-todo-append-verb-suggestion-20260910.md](items/todo-todo-append-verb-suggestion-20260910.md) |
| 2026-09-10 | 2026-09-10 新增待辦：Evidence 段落塞逐字 `git show` diff 建議固化成 `insert-evidence-block.py` work-script | [items/todo-insert-evidence-block-workscript-20260910.md](items/todo-insert-evidence-block-workscript-20260910.md) |
| 2026-09-11 | 2026-09-11 新增待辦：`synology-git-backend.ps1` 兩項可靠性補強（write 缺遠端校驗、noise-guard 無差別 fail-closed）+ 快取/log 誤寫入唯讀 clone 根因 | [items/todo-reliability-enhancements-cache-log-path-20260911.md](items/todo-reliability-enhancements-cache-log-path-20260911.md) |
| 2026-09-11 | 2026-09-11 新增待辦（兩則）：scp+ssh 腳本執行模式建議固化為 work-script、rumi725p non-bare-repo push 限制補記；2026-09-30 第二次復發（`agent-space-rumi` repo，同一根因，本機 commit `b2a7958` 待落地） | [items/todo-remote-run-workscript-nonbare-push-20260911.md](items/todo-remote-run-workscript-nonbare-push-20260911.md) |
| 2026-09-11 | 2026-09-11 新增待辦：`.ps1` 一次性 driver 呼叫模式建議固化成可重用 wrapper script | [items/todo-ps1-oneshot-driver-wrapper-20260911.md](items/todo-ps1-oneshot-driver-wrapper-20260911.md) |
| 2026-09-11 | 2026-09-11 新增待辦：basehash-guard「write 被拒：no baseline」修法建議寫成標準操作說明或 helper script | [items/todo-basehash-guard-no-baseline-helper-20260911.md](items/todo-basehash-guard-no-baseline-helper-20260911.md) |
| 2026-09-12 | 2026-09-12 新增記錄：`synology-git-backend` 無內容層級 diff/show action，`CONTRACT.md` §G-2 逐字 diff 需求改走裸 SSH `git show`/`git merge-base` | [items/todo-no-content-diff-show-action-20260912.md](items/todo-no-content-diff-show-action-20260912.md) |
| 2026-09-12 | 2026-09-12 新增待辦：本機 git-bash 環境下 `python3` 指令解析到 Windows Store 空殼、呼叫時靜默無效果 | [items/todo-python3-windows-store-alias-20260912.md](items/todo-python3-windows-store-alias-20260912.md) |
| 2026-09-12 | 2026-09-12 新增待辦：`synology-agent-workspace` skill 尚未包住 `synology-git-backend` 的 read/write/status/publish 動作，仍需每次手動重複 5 個身分參數 | [items/todo-agent-workspace-skill-identity-params-20260912.md](items/todo-agent-workspace-skill-identity-params-20260912.md) |
| 2026-09-12 | 2026-09-12 新增待辦：2026-09-11 addendum 對「三個舊 CLI 是否已退役」的記載已與現況出現落差，需另案完整重確認 | [items/todo-three-old-clis-retirement-stale-20260912.md](items/todo-three-old-clis-retirement-stale-20260912.md) |
| 2026-09-13 | 2026-09-13 新增待辦：claude-fail-count 等「純日誌型」治理資產與 asset-set/execute-division 全套治理流程的適用界線不清楚 | [items/todo-claude-fail-count-governance-boundary-20260913.md](items/todo-claude-fail-count-governance-boundary-20260913.md) |
| 2026-09-14（2026-10-05 第四次佐證） | 2026-09-14 新增待辦：`publish -Paths <scope> -IgnoreNoise` 遇到 peer noise 檔仍會讓 `git pull --rebase origin` 失敗，需固化成 wrapper；2026-10-05 `close-check-rumi` 對 `agent-workspace` publish 又復發一次，確認同一套「直接原生 ssh push」修法仍適用 | [items/todo-publish-ignorenoise-rebase-fail-20260914.md](items/todo-publish-ignorenoise-rebase-fail-20260914.md) |
| 2026-09-16 | 2026-09-16 新增待辦：`MSYS2_ARG_CONV_EXCL='*'` 仍為必要條件、非可選——本輪再次踩坑並補充 tar 案例，請評估能否由 script 端根治 | [items/todo-msys2-arg-conv-excl-required-20260916.md](items/todo-msys2-arg-conv-excl-required-20260916.md) |
| 2026-09-16 | 2026-09-16 新增待辦：`-Action write` 在缺 MSYS 環境變數時會靜默回報成功但實際沒寫入 remote，且失敗後補寫會被殘留 `.basehash` sidecar 擋下 | [items/todo-write-silent-failure-basehash-block-20260916.md](items/todo-write-silent-failure-basehash-block-20260916.md) |
| 2026-09-17 | 2026-09-17 新增待辦：`diff-paths` 的 `-Paths` 為必填參數，不給時直接報錯，不能拿來做「全庫掃描找出所有變動路徑」用途 | [items/todo-diff-paths-required-param-20260917.md](items/todo-diff-paths-required-param-20260917.md) |
| 2026-09-18 | 2026-09-18：diff-paths -Paths 必填說明補記——執行完成但 Product QA Gate 卡在流程違規，待下一輪處理 | [items/todo-diff-paths-caveat-qa-gate-blocked-20260918.md](items/todo-diff-paths-caveat-qa-gate-blocked-20260918.md) |
| — | 修復 script-steward -Body inline 參數解析 | [items/todo-backlog-script-steward-body-inline-parse.md](items/todo-backlog-script-steward-body-inline-parse.md) |
| — | 修正 todo-sync 路徑（另有記錄稱2026-08-30已用config修復，狀態存疑） | [items/todo-backlog-todo-sync-path-fix.md](items/todo-backlog-todo-sync-path-fix.md) |
| — | todo-sync 改 skill class | [items/todo-backlog-todo-sync-skill-class.md](items/todo-backlog-todo-sync-skill-class.md) |
| — | skills-manager 改名為 skills-sync | [items/todo-backlog-skills-manager-rename.md](items/todo-backlog-skills-manager-rename.md) |
| — | skills-* actions 實際驗證 | [items/todo-backlog-skills-actions-verify.md](items/todo-backlog-skills-actions-verify.md) |
| — | script-steward.ps1 廢棄 | [items/todo-backlog-script-steward-deprecate.md](items/todo-backlog-script-steward-deprecate.md) |
| — | 06-utils/claude-tools/ 三個舊 CLI SKILL 退役 | [items/todo-backlog-three-old-clis-retire.md](items/todo-backlog-three-old-clis-retire.md) |
| — | auto-sync-cache.json 加進 .gitignore | [items/todo-backlog-auto-sync-cache-gitignore.md](items/todo-backlog-auto-sync-cache-gitignore.md) |
| — | 新增本機檔案／目錄刪除能力（設計需求） | [items/todo-backlog-local-file-delete-capability.md](items/todo-backlog-local-file-delete-capability.md) |
| — | 刪除動作一律需要使用者一次性授權 | [items/todo-backlog-delete-action-authorization.md](items/todo-backlog-delete-action-authorization.md) |
| — | 停止手打 identity 參數（更新後的正確方向） | [items/todo-backlog-stop-manual-identity-params.md](items/todo-backlog-stop-manual-identity-params.md) |
| — | 能用 backend action 就不要 raw ssh | [items/todo-backlog-prefer-backend-action-over-raw-ssh.md](items/todo-backlog-prefer-backend-action-over-raw-ssh.md) |
| — | 把 todo 業務邏輯搬進 synology-git-tools（分析完成，未實作） | [items/todo-backlog-todo-logic-move-into-synology-git-tools.md](items/todo-backlog-todo-logic-move-into-synology-git-tools.md) |
| — | backend read→編輯→write 的往返會破壞換行 | [items/todo-backlog-backend-roundtrip-breaks-newline.md](items/todo-backlog-backend-roundtrip-breaks-newline.md) |
| — | script-steward.ps1 的 git-write 只認得曾 git-read 過的本機路徑 | [items/todo-backlog-git-write-only-known-local-path.md](items/todo-backlog-git-write-only-known-local-path.md) |
| — | script 設定檔不應寫死路徑，應動態解析 | [items/todo-backlog-script-config-hardcoded-path.md](items/todo-backlog-script-config-hardcoded-path.md) |
| — | synology-git-backend.ps1 RemoteRoot 路徑轉換問題，第四次獨立踩到（2026-09-29），根因已定位到腳本第966行未加引號 | [items/todo-backlog-msys-no-pathconv-unsolved.md](items/todo-backlog-msys-no-pathconv-unsolved.md) |
| — | 正式補回 git-remove verb 與 publish 的 pull-rebase 併發 dirty file 保護 | [items/todo-backlog-git-remove-verb-and-pull-rebase-protection.md](items/todo-backlog-git-remove-verb-and-pull-rebase-protection.md) |
| — | PS1 CJK mojibake 這類問題本session前段又踩到一次，待裁決 | [items/todo-backlog-ps1-cjk-mojibake-pending-decision.md](items/todo-backlog-ps1-cjk-mojibake-pending-decision.md) |
| — | 佐證既有待辦：pull --rebase 被同機其他session未提交的dirty file擋住；2026-09-30 第三次復發（同時打中 agent-framework/agent-workspace 兩個 repo）＋新變因：`-SkipRebase` 被 Claude Code auto-mode 分類器判定 `[Git Destructive]` 擋下 | [items/todo-backlog-pull-rebase-dirty-file-blocked-corroboration.md](items/todo-backlog-pull-rebase-dirty-file-blocked-corroboration.md) |
| 2026-09-21 | 2026-09-21 新增待辦：README.md「目標」節在資產改名／STATE.md 重整後未同步更新，需固化機械式檢查 | [items/todo-readme-goals-drift-check-20260921.md](items/todo-readme-goals-drift-check-20260921.md) |
| 2026-09-21 | 2026-09-21 新增待辦：本 session pinned working directory 造成 `tmp_project_run` 空殼目錄無法移除，待下個 session 清掉 | [items/todo-pinned-dir-stub-cleanup-20260921.md](items/todo-pinned-dir-stub-cleanup-20260921.md) |
| 2026-09-23（2026-10-05 第二次佐證） | 2026-09-23 新增待辦：把「read → 本機編輯 → write → publish」流程固化成一個 command 範本，供以後修改遠端 governed repo 檔案並 push 的場景重複使用；2026-10-05 再次於 `close-step-maintain` 併入 `asset-maintenance` 任務中完整示範（8 新檔+STATE更新+2刪除，單次 publish 成功），佐證範本已足夠涵蓋多檔+刪除混合場景 | [items/todo-command-template-read-edit-write-publish-flow-20260923.md](items/todo-command-template-read-edit-write-publish-flow-20260923.md) |
| 2026-09-25 | 2026-09-25 整併自 `permission-lifecycle-audit` 專案的 STATE.md 全文（332 行，逐字保留，未拆分未摘要），仍含多項未結案待辦（heredoc quote-stripping 修復、PowerShell 變數賦值前綴 wildcard 盲點、Edit/Write path-cluster 暫存目錄重新設計、`/close` 移除 `permission-cross-machine-sync` 依賴、`rm -rf` §B 硬擋 fallback 設計、hooks/script 子目錄遷移未收尾、SKILL.md 版本落後等），故歸類待辦而非已完成；2026-09-26 補充一次新的 watermark 觸發訊號（allow rule delta 1901，總數 1951）；2026-10-01 補充 watermark 觸發訊號（delta 3037，總數 3106，已執行第 C 節診斷並 update-watermark/clear-audit-flag）；2026-10-01 另補充 heredoc quote-stripping 項目（第(2)項）的兩次新觸發實例（原記錄於 `close-check-rumi` 專案 item 16，確認同一根因後搬移整併，未另立新檔案）；2026-10-02 再補充一次 watermark 觸發訊號（delta 3466，總數 3509，根因同為專案層級 `C:\ClaudeCode\.claude\settings.local.json` 膨脹，使用者層級 43 條本身乾淨，已執行 update-watermark/clear-audit-flag）；2026-10-03 本輪 `/close-check-rumi` 執行中又補充一次 watermark 觸發訊號（delta 3475，總數 3518，根因同上，已執行 update-watermark/clear-audit-flag）；2026-10-04 再補充一次 watermark 觸發訊號（delta 2451，總數 2501，根因同上，已執行 update-watermark/clear-audit-flag；本次並澄清本項目本身即為 `permission-lifecycle-audit` 現行落腳處，撤銷一度誤判的「位置未定」分支記錄）；2026-10-05 補充 watermark 觸發訊號（delta 2944，總數 2983，根因同上，已執行 update-watermark/clear-audit-flag）；2026-10-06 再補充一次 watermark 觸發訊號（delta 2579，總數 2629，根因同上，已執行 update-watermark/clear-audit-flag），詳見連結檔案 | [items/todo-permission-lifecycle-audit-merged-source-20260925.md](items/todo-permission-lifecycle-audit-merged-source-20260925.md) |
| 2026-10-01 | 2026-10-01 新增待辦：PowerShell 呼叫兩種常見 quoting 陷阱（`-Command` 陣列字面值被 bash 雙引號誤判、`$env:` 變數放進 `-File` 參數不展開＋外層 bash 雙重出錯）建議固化成 wrapper 或文件化慣例，來源 `/close-check-rumi` 本輪 Intent 2 掃描；2026-10-02 補充第三種陷阱——MSYS 路徑轉譯導致 `synology-git-backend.ps1` 的 `write` 假成功（`-RemoteRoot` 被靜默改寫成 `C:/Program Files/Git/...`），需同時設 `MSYS_NO_PATHCONV`/`MSYS2_ARG_CONV_EXCL` 並改用 Windows 風格 `-File` 路徑，否則假成功留下的 stale sidecar 會卡住下一次重試；2026-10-02 再補第四種陷阱——同一 MSYS 私用區字元編碼讓 `archive-move`（底層 `Compress-Archive`）對含亂碼檔名的目錄樹直接整個失敗且錯誤訊息不指路，與第三種同根因不同症狀，詳見 `close-check-rumi` 專案 item 40；2026-10-02 再補第五種陷阱——bash 管線把 JSON 餵進 PowerShell `$_` pipeline 運算式時，bash 字串展開規則會先把 `$_`/`$json` 當自己的變數吃掉，導致 PowerShell 端收到殘缺指令（`ParserError: EmptyPipeElement`），應改用純字面值迴圈變數經 `-File` 具名參數傳遞，或改寫成獨立 `.ps1` 檔案，不在 bash 字串內嵌 PowerShell pipeline 語法；2026-10-04 `/close-check-rumi` 本輪再補第六種陷阱——澄清第一則「陣列字面值」陷阱的修法範圍：真正踩雷點是 `-File` + 直接展開複合型別參數（陣列字面值完全不在引號保護內），改用 `-Command "& '<script>' ...含陣列字面值..."` 整段包進雙引號（或單引號）即可成功，不限定只能單引號；2026-10-06 `/close-check-rumi` item 66 本輪再補第七種陷阱——Bash 工具擷取 PowerShell 含 CJK 字元的 stdout 會顯示成亂碼（純顯示層問題，非資料損毀），機械替代方案是腳本輸出改導向檔案＋用 `Read` 工具核對 | [items/todo-powershell-quoting-pitfalls-wrapper-20261001.md](items/todo-powershell-quoting-pitfalls-wrapper-20261001.md) |
| 2026-10-06 | 2026-10-06 新增待辦：`close-check-rumi` item 66 執行過程中連續 3 次手動走完「本機取正規化內容→scp 上傳 NAS→SSH 原生 `git add`+`commit`+`push`→本機 `fetch`+`merge --ff-only`」這套流程，建議固化成共用 work-script，來源 `/close-check-rumi` 本輪 Intent 2 掃描 | [items/todo-nas-native-commit-helper-script-20261006.md](items/todo-nas-native-commit-helper-script-20261006.md) |

## Blockers

無獨立於待辦索引表之外的額外 Blockers 彙總——原「## Blockers」節內容已逐字保留於
[items/todo-blockers.md](items/todo-blockers.md)，其內容本身即為當時的阻塞狀態說明，
請直接參閱該檔案。若該檔內容已不構成現行阻塞，於下次維護時一併確認並更新其 `status`。

## 新項目記錄方式

沿用既有「YYYY-MM-DD 新增待辦／新增記錄」格式：

- 新事件先判斷屬於既有 `items/*.md` 中哪個主題延續，若有明確對應項目，直接在該 item 檔案
  內用「YYYY-MM-DD 補充」小節附加記錄（不新增檔案），並同步更新本檔索引表對應列的摘要／狀態。
- 若是全新主題，於 `items/` 下新增一個 `todo-<slug>.md`，並在本檔「待辦索引表」新增一列，
  連結到新檔案。
- 待辦轉為已完成時：以 `git mv` 把該 item 檔從 `items/` 搬到 `archive/`（檔名不變，含
  `todo-`／`todo-backlog-` 前綴，不重寫內容），並把索引表列從「待辦索引表」移到「已完成索引表」、
  連結目標同步改成 `archive/<原檔名>.md`（2026-09-25 起採用 `archive/` 慣例，取代此前的
  「原地把 `todo-` 改名 `done-`」做法）。
- 大量瑣碎待辦仍可暫時併入既有 `items/todo-backlog-*.md` 對應子主題檔案，不必每則都獨立成檔，
  除非主題與現有子項明顯不同。

## 範疇

本專案 maintain 的資產範圍：`synology-agent-script`（本地端 agent CLI，原名
`synology-agent-workspace`，2026-09-21 改名，再往前原名 `synology-git-tools`，2026-09-04 改名，
見 [archive/done-case-rename-20260904.md](archive/done-case-rename-20260904.md)、
[archive/done-case-rename-2-20260921.md](archive/done-case-rename-2-20260921.md) 與
[archive/done-asset-rename-to-synology-agent-script-20260921.md](archive/done-asset-rename-to-synology-agent-script-20260921.md)）
及其與 `synology-git-backend`（線上端）之間的邊界協調、本機安裝／Junction／設定檔遷移、
與退役中舊資產（`synology-git-tools`／`script-steward`／`skills-manager`／`todo-sync` 等）的
交接紀錄。完整背景與範圍決策見
[archive/done-architecture-decision-20260902.md](archive/done-architecture-decision-20260902.md)。
