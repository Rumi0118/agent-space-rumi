# MEMORY 歸類計畫表

產生日期 2026-10-29。涵蓋三台機器：10202-DT-005（快照 2026-10-29T12:15:19+0800，11 檔，C--ClaudeCode）、10206-DT-016（快照 2026-10-29T12:08:18+0800，88 檔，C--AI-cowork／C--Users-Synology）、10401-DT-010（快照 2026-10-29T10:59:03+0800，71 檔，C--ClaudeCode，含 2 處 `[REDACTED]`）。

路徑簡寫：`~` = `C:\Users\rumilu\.claude`；`ASR` = `~/agent-space-rumi`；`AW` = `C:\ClaudeCode\agent-workspace`；`WIKI` = `~/agent-knowledge/00-SNQ-wiki/wiki`（wiki 一律走 `/wiki-save`，本 command 不直接寫）；`SGB` = `~/skills/synology-git-backend/SKILL.md`；`CCR` = `ASR/commands/close-check-rumi.md`（`~/commands/` 下同名檔為部署副本）。機器簡寫：10202 / 10206 / 10401。

> 2026-10-29 13:58 補註：本表產生後（12:32），10202-DT-007 的快照（12:11:39，70 檔，commit `7eee94b`）才上傳，本表**未涵蓋**該機條目；執行 `--apply` 前需重跑不帶參數的 `/memory-consolidate` 把它併入。追蹤於 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md`。

> 2026-10-29 補註（/close-check-rumi 步驟 2）：10401-DT-010 於 2026-10-29T14:07:13+0800 重新快照，71 檔，內容與 10:59 快照相同（只有既有 2 處 `[REDACTED]`），本表 10401 部分不需變動。

> 2026-10-30 補註（/close-check-rumi 步驟 2）：10401-DT-010 於 2026-10-30T00:49+0800 重新快照，72 檔（較上次 +1：`feedback_auto_project_run_run_mode_must_loop_until_empty.md`，內容規定 auto-project-run --run 的流程，依「project-run 規則不寫進記憶」應於 --apply 時歸入 `auto-project-run` command／SKILL 後從 MEMORY 移除；`MEMORY.md` 索引多該一行），其餘內容不變，仍只有既有 2 處 `[REDACTED]`。本表 10401 部分執行 --apply 前需重跑不帶參數的 `/memory-consolidate` 納入該條。

> 2026-10-29 補註（/close-check-rumi 步驟 2）：10206-DT-016 於 2026-10-29T22:23:52+0800 重新快照，88 檔（檔案數不變），其中 5 檔內容較 12:08 快照更新（`C--AI-cowork/` 的 `MEMORY.md`、`feedback_poka_slides_skill_gate.md`、`feedback_todo_related_material_upload.md`、`project_pretooluse_hook_dispatch_broken.md`、`reference_synology_git_backend_tool.md`），無機密（redacted=0）。本表 10206 部分以舊快照產生，執行 `--apply` 前需重跑不帶參數的 `/memory-consolidate` 再核對這 5 條。

> 2026-10-30 補註（/close-check-rumi 步驟 2）：10202-DT-007 於 2026-10-30T11:23:55+0800 重新快照，71 檔（較 2026-10-29T12:11:39 快照 +1：`C--ClaudeCode/reference_sgb_writecommit_after_tempworktree_needs_mergeff.md`，synology-git-backend 用 -TempWorktree 發布後 write-commit 會 rebase 衝突、需先 merge-ff 的操作踩雷，依歸類判準應於 --apply 時歸入 `synology-git-backend` SKILL 或 wiki 後從 MEMORY 移除；`C--ClaudeCode/MEMORY.md` 索引多該一行），其餘內容不變，無機密（redacted=0）。本表本來就未涵蓋 10202-DT-007（見上方 13:58 補註），執行 --apply 前需重跑不帶參數的 `/memory-consolidate` 併入。

> 2026-10-30 補註（/close-check-rumi 步驟 2）：10206-DT-016 於 2026-10-30T18:58+0800 重新快照，90 檔（較 2026-10-29T22:23:52 快照 +2：`C--AI-cowork/feedback_agent_repos_push_via_backend_lf.md`（四庫遠端非 bare、本機 git push 被拒，改用 synology-git-backend write+publish 並上傳 LF blob，依歸類判準應於 --apply 時歸入 `synology-git-backend` SKILL 後從 MEMORY 移除）、`C--AI-cowork/reference_ssh_dpapi_cred_store.md`（本機 DPAPI SSH 憑證檔位置與已存項目，屬機器專屬事實，留在 MEMORY）；`MEMORY.md` 索引多這兩行；另 2 檔只差檔尾換行、1 檔編碼差異，內容不變）。本次快照統一轉成 LF，無機密（redacted=0）。本表 10206 部分執行 --apply 前需重跑不帶參數的 `/memory-consolidate` 納入這 2 條。
> 2026-11-11 補註（/close-check-rumi 步驟 2）：10401-DT-010 重新快照，74 檔，內容與 2026-11-11T14:50 快照相同（僅既有 2 處 `[REDACTED]`），無新增條目；本機沒有 `_pending-removal.txt`。其餘機器的條目仍未重跑不帶參數的 `/memory-consolidate`，`--apply` 前需先重跑。

> 2026-10-31 補註（/close-check-rumi 步驟 2）：10202-DT-007 於 2026-10-31T00:30:14+0800 重新快照，71 檔，內容與 2026-10-30T11:23:55 快照逐檔 md5 相同（只更新 `_snapshot.txt` 時間戳），無 `_pending-removal.txt`，無機密（redacted=0）。本表 10202-DT-007 部分維持上方 13:58 補註的狀態：執行 --apply 前需重跑不帶參數的 `/memory-consolidate` 併入。

> 2026-10-31 補註（/close-check-rumi 步驟 2）：10401-DT-010 於 2026-10-31T13:45:56+0800 重新快照（commit `8c27a1f`），72 檔，與 2026-10-30T00:49 快照相比內容相同，只差 `[REDACTED]` 取代字樣（`MEMORY.md`、`feedback_gitlab_secret_scanner_url_pattern.md` 兩處改為保留 `scheme://` 前綴），無 `_pending-removal.txt`。本表 10401 部分維持 2026-10-30 補註的狀態：執行 --apply 前需重跑不帶參數的 `/memory-consolidate`。

> 2026-11-03 補註（/close-check-rumi 步驟 2）：10401-DT-010 於 2026-11-03T09:43+0800 重新快照，73 檔（較 2026-10-31 +1：`feedback_spec_no_history.md`，規定 SPEC 不寫歷程，依歸類判準應於 --apply 時歸入對應 SPEC／SKILL 後從 MEMORY 移除），其餘內容不變，仍只有既有 2 處 `[REDACTED]`，無 `_pending-removal.txt`。本表 10401 部分執行 --apply 前需重跑不帶參數的 `/memory-consolidate`。

> 2026-11-05 補註（/close-check-rumi 步驟 2）：10401-DT-010 於 2026-11-05T18:22+0800 重新快照，73 檔，內容與 16:54 快照逐檔相同（只有既有 2 處 `[REDACTED]`），無 `_pending-removal.txt`；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-09 補註（/close-check-rumi 步驟 2）：10202-DT-007 於 2026-11-09T11:08:43+0800 重新快照，72 檔（較 2026-11-05T16:34:53 快照多 1 檔：`C--ClaudeCode/feedback_check_user_prompt_before_asking.md`。內容是「ASK 前先 grep 專案 USER-PROMPT.md／SPEC，office 文件用本機 synoagentcli 讀」，依歸類判準屬做法規則，應於 --apply 時歸入 `project-run` 或 `execute-item` SKILL（提問前查 USER-PROMPT）與 wiki（synoagentcli），之後從 MEMORY 移除。`C--ClaudeCode/MEMORY.md` 索引多了這一行。`C--ClaudeCode/project_framework_install_test_separate_machine.md` 內容更新，新增 2026-11-06 使用者同意本機可跑 /framework-install 的例外；這是機器專屬事實，留在 MEMORY）。其餘檔案不變，沒有 `_pending-removal.txt`，也沒有機密（redacted=0）。本表 10202-DT-007 部分維持上方 13:58 補註的狀態：執行 --apply 前需重跑不帶參數的 `/memory-consolidate` 併入。

> 2026-11-09 補註（/close-check-rumi 步驟 2）：10401-DT-010 於 2026-11-09T11:06+0800 重新快照，73 檔，內容與 2026-11-05 快照相同（僅 `feedback_gitlab_secret_scanner_url_pattern.md` 的 `[REDACTED]` 取代範圍微調），無 `_pending-removal.txt`；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-09 補註（/close-check-rumi 步驟 2）：10202-DT-007 於 2026-11-09T15:14:53+0800 重新快照，72 檔，內容與同日 12:44:49 快照逐檔相同（只更新 `_snapshot.txt` 時間戳），沒有 `_pending-removal.txt`，也沒有機密（redacted=0）；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-12 補註（/close-check-rumi 步驟 2）：10202-DT-007 於 2026-11-12T10:01:55+0800 重新快照，72 檔，內容與 2026-11-11T19:02:20 快照逐檔相同（只更新 `_snapshot.txt` 時間戳），沒有 `_pending-removal.txt`，也沒有機密（redacted=0）；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-12 補註（/close-check-rumi 步驟 2）：10202-DT-005 於 2026-11-12T10:06:59+0800 重新快照，12 檔（較 2026-11-03T10:20:28 快照 +1：`C--ClaudeCode/feedback_backup_and_branch_disposal.md`，規定備份／暫存檔照 `/close-check-rumi` 收尾規則 2～4 處理、git 分支殘留照 `/git-fix` 處理、都不必問使用者；依歸類判準屬做法規則，應於 --apply 時歸入 `close-check-rumi` command 與 `git-fix` SKILL 後從 MEMORY 移除。`C--ClaudeCode/MEMORY.md` 索引多該一行），其餘檔案不變，沒有 `_pending-removal.txt`，也沒有機密（redacted=0）。計畫表有新增待確認列（上述條目），連同既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-12 補註（/close-check-rumi 步驟 2，第二次）：10202-DT-007 於 2026-11-12T12:07:27+0800 重新快照，72 檔，內容與 2026-11-12T10:01:55 快照逐檔相同（只更新 `_snapshot.txt` 時間戳），沒有 `_pending-removal.txt`，也沒有機密（redacted=0）；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-16 補註（/close-check-rumi 步驟 2）：10401-DT-010 於 2026-11-16T18:21:03+0800 重新快照，74 檔，內容與 2026-11-16T16:45:30 快照逐檔相同（只有既有 2 處 `[REDACTED]`，只更新 `_snapshot.txt` 時間戳），沒有 `_pending-removal.txt`；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-23 補註（/close-check-rumi 步驟 2）：10401-DT-010 於 2026-11-23T14:40:48+0800 重新快照，74 檔，內容與上次快照逐檔相同（只有既有 2 處 `[REDACTED]`，只更新 `_snapshot.txt` 時間戳），沒有 `_pending-removal.txt`；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-24 補註（/close-check-rumi 步驟 2）：10202-DT-005 於 2026-11-24T09:40:26+0800 重新快照，12 檔，內容與 2026-11-23T17:40:59 快照逐檔相同（只更新 `_snapshot.txt` 時間戳），沒有 `_pending-removal.txt`；本表 10202-DT-005 部分不需變動。

> 2026-11-27 補註（/close-check-rumi 步驟 2）：10202-DT-005 於 2026-11-27T02:20:47+0800 重新快照，13 檔，內容與上次快照逐檔相同（只更新 `_snapshot.txt` 時間戳；`C--tmp` 的 memory 目錄為空，略過），沒有 `_pending-removal.txt`，也沒有機密（redacted=0）；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-28 補註（/close-check-rumi 步驟 2）：10401-DT-010 於 2026-11-28T19:13:30+0800 重新快照，74 檔，內容與 2026-11-27 快照相同（只有既有 `[REDACTED-URL]` 遮蔽），無 `_pending-removal.txt`；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-12-17 補註（/close-check-rumi 步驟 2）：10202-DT-005 於 2026-12-17 重新快照，17 檔，內容與上次快照逐檔相同（只更新 `_snapshot.txt` 時間戳），沒有 `_pending-removal.txt`，也沒有機密（redacted=0）；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

## 計畫表

### A. 跨機合併條目（11 條）

| 來源機器 | name | 類型 | 建議歸宿 | 動作 | 信心 |
|---|---|---|---|---|---|
| 10202、10206（C--AI-cowork、C--Users-Synology）、10401（3 台 4 檔） | reference-todo-sync-target | reference | 過期：todo-management SKILL 已不存在，claude-skills repo 已退役；各版內容衝突見 C1 | 三台皆刪除 | 高 |
| 10202、10206（2 台） | reference-sync-tool | reference | 過期：已由 SGB SKILL 取代（v1.6.0 與四庫命令模板皆舊）；衝突見 C2 | 刪除 | 高 |
| 10202、10206（2 台） | reference-synology-git-backend-tool | reference | 過期：版本 v1.6.0／v2.11.3 皆舊，現況以 SGB SKILL 為準；衝突見 C3 | 刪除 | 高 |
| 10202、10401（2 台） | reference-asset-storage-path-claude-skills-repo | reference | 過期：claude-skills repo 已退役 | 刪除 | 高 |
| 10202、10401（2 台） | reference-asset-storage-path-synology-git-backend-script | reference | 過期：腳本位置以 SGB SKILL 為準；同時從 SGB「## Related MEMORY slugs」段移除此 slug；衝突見 C4 | 刪除＋改 SGB 一行 | 中 |
| 10202（reference-remote-git-host）、10401（reference-synology-git-connection）（2 台） | 遠端 git 主機連線資訊（rumi725p.synology.me:23231） | reference | 專案：`AW/test-environment-maintain/jenkins-maintain/runtime/ENV.md` 新增「Synology git 主機」段（該檔已提及 rumi725p 2 處，併入既有段落）；只寫主機、port、帳號、用途，不寫 key 內容；去掉 claude-skills 與 v1.6.0 tools 路徑等過時句 | 合併寫入後刪除 | 中 |
| 10202（feedback-agent-workspace-auto-commit-push）、10401（feedback-todo-add-still-needs-commit-push-authorization）、10206（feedback-auto-publish-agent-workspace-only）（3 台） | 自動 commit／push 授權範圍 | feedback | 待你決定（衝突 C5）。建議以「agent-workspace＋agent-space-rumi 兩庫」版留在 MEMORY，或寫入全域 CLAUDE.md | 待定 | — |
| 10206、10401（2 台） | feedback-todo-related-material-upload | feedback | SKILL（command）：`CCR` 「## 6 待辦分類記錄」（第 65 行）段末加一條「待辦相關資料一併上傳」 | 併入後刪除 | 中 |
| 10206（feedback-close-session-check-intent4-and-wiki-save）、10401（feedback-close-session-intent4-cleanup-routine）（2 台） | Intent 4 處理順位＋收尾接 /wiki-save | feedback | SKILL（command）：`CCR` 「## 1 個人化收尾」（第 9 行）段內新增條列 | 合併併入後刪除 | 中 |
| 10206（feedback-synology-git-backend-publish-staged-pickup）、10401（git-publish-requires-paths-scope）（2 台） | publish 必帶 -Paths 限縮範圍（避免 add -A 夾帶他人 staged） | feedback | wiki：`WIKI/concept/nas-peer-wip-publish-patterns.md`；SGB How to invoke 段目前沒寫 add -A 夾帶問題 | 走 /wiki-save 後刪除 | 中 |
| 10206（reference-permission-lifecycle-install）、10401（reference-asset-storage-path-permission-lifecycle-hook-script）（2 台） | permission-lifecycle hook 安裝路徑 | reference | 過期：`~/skills/permission-lifecycle/SKILL.md` From-Zero Install 段（第 355 行）已涵蓋 | 刪除 | 中 |

### B. 10202-DT-005 單獨條目（3 條）

| 來源機器 | name | 類型 | 建議歸宿 | 動作 | 信心 |
|---|---|---|---|---|---|
| 10202 | feedback-decide-by-spec-not-user | feedback | SKILL：`~/skills/project-run/SKILL.md` §6 When to ask the user（第 73 行）段末 | 併入後刪除 | 中 |
| 10202 | feedback-two-test-environments | feedback | 專案：`AW/test-environment-maintain/snq-lab-info/ENV.md` 開頭說明段後新增「兩套測試環境」段（網段、Jenkins 主機、攝影機分屬）；備選 `WIKI/entity/jenkins-ci-infrastructure.md` | 寫入後刪除 | 中 |
| 10202 | reference-asset-storage-path | reference | 過期：asset-storage-path SKILL 本機已不存在 | 刪除 | 高 |

### C. 10206-DT-016 單獨條目（77 條）

| 來源機器 | name | 類型 | 建議歸宿 | 動作 | 信心 |
|---|---|---|---|---|---|
| 10206 | workflow-skill-creation | feedback | 過期：meta-create-skill SKILL 已不存在，改由 asset-set 規範 | 刪除 | 高 |
| 10206 | feedback-skill-taxonomy-check | feedback | 過期：meta-skill-taxonomy SKILL 已不存在 | 刪除 | 高 |
| 10206 | project-synocam-skills | project | 過期：synocam-lib SKILL 已不存在 | 刪除 | 高 |
| 10206 | feedback-force-workflow-state-outside-target | feedback | 過期：force-workflow 已不存在 | 刪除 | 高 |
| 10206 | project-execute-core-ecc-build-status | project | 過期：execute-core-ecc 已廢除（wiki entity/execute-core-ecc 有記錄） | 刪除 | 高 |
| 10206 | feedback-use-script-steward-for-git-not-raw-backend | feedback | 過期：條目內文已自標失效，script-steward 本機不存在 | 刪除 | 高 |
| 10206 | reference-claude-skills-repo-git-topology | reference | 過期：claude-skills 已退役 | 刪除 | 高 |
| 10206 | feedback-synology-git-backend-msys-pathconv | feedback | 過期：SGB v2.13.1／v2.13.2 已自動還原 MSYS 路徑 | 刪除 | 高 |
| 10206 | feedback-git-backend-publish-ignorenoise-rebase-gap | feedback | 過期：SGB v2.17 已改為不 stash、跳過 rebase，且 SKILL 明文禁止手動 ssh push | 刪除 | 高 |
| 10206 | project-snq-lab-info | project | 過期：舊 pointer，專案已在 `AW/test-environment-maintain/snq-lab-info/` | 刪除 | 高 |
| 10206 | project-srm-1-3-update | project | 過期：舊 pointer，專案已在 `AW/srm/srm-1.3-update/`（INDEX.md、runtime/RESUME.md） | 刪除 | 高 |
| 10206 | feedback-no-process-log | feedback | 過期：與現行專案結構不符（vpn-plus 專案仍有 PROCESS_LOG，規則已不一致） | 刪除 | 中 |
| 10206 | feedback-recheck-delegation-before-manual-ops | feedback | 過期：引用的委派機制已由 local-queue／project-run §7 取代 | 刪除 | 中 |
| 10206 | feedback-check-skill-before-improvising-infra-commands | feedback | 過期：引用的工具 SKILL（synology-git-tools 等）已不存在；原則已在 asset-set 載入規則 | 刪除 | 中 |
| 10206 | feedback-synology-git-backend-first-upload-no-guard | feedback | 過期：SGB v2.22 已有 upload guard `-BaseCommit` | 刪除 | 中 |
| 10206 | feedback-changelog-declared-vs-actual-drift | feedback | 過期：asset-set 規定不另設 CHANGELOG（第 190、293 行） | 刪除 | 中 |
| 10206 | feedback-remote-path-verify-before-read | feedback | 過期：條目路徑屬 claude-skills 時代 | 刪除 | 中 |
| 10206 | feedback-plan-archive-on-completion | feedback | 過期：引用的 08-archive 已不存在（agent-workspace 只有 00-archived） | 刪除 | 中 |
| 10206 | reference-synocam-hw-reset-project | reference | 過期：舊 pointer，`AW/synocam/synocam-hw-reset/INDEX.md` 已存在 | 刪除 | 中 |
| 10206 | feedback-permission-path-format-windows | feedback | SKILL：`~/skills/permission-lifecycle/SKILL.md` Limitations（第 469 行） | 併入後刪除 | 中 |
| 10206 | project-script-adoption-cleanup | project | SKILL：permission-lifecycle §D Cleanup-direction（第 282 行） | 併入後刪除 | 中 |
| 10206 | feedback-auto-allow-own-creations | feedback | SKILL：permission-lifecycle §C-2（第 117 行） | 併入後刪除 | 中 |
| 10206 | feedback-robocopy-mir-hook-false-positive | feedback | SKILL：permission-lifecycle Command-line patterns to avoid（第 456 行） | 併入後刪除 | 中 |
| 10206 | feedback-rm-hook-granularity | feedback | SKILL：permission-lifecycle Command-line patterns to avoid（第 456 行） | 併入後刪除 | 中 |
| 10206 | feedback-check-hooks-before-skill-delete | feedback | SKILL：`~/skills/asset-set/SKILL.md` §10 | 併入後刪除 | 中 |
| 10206 | feedback-skill-placement | feedback | SKILL：asset-set §7 | 併入後刪除 | 中 |
| 10206 | feedback-asset-changes-follow-current-asset-set-spec | feedback | SKILL：asset-set Loading 段 | 併入後刪除 | 中 |
| 10206 | feedback-skill-maintenance | feedback | SKILL：`~/skills/asset-refactor/SKILL.md`（拆分前置檢查段） | 併入後刪除 | 中 |
| 10206 | feedback-skip-doomed-file-reads | feedback | SKILL：asset-refactor（同上段） | 併入後刪除 | 中 |
| 10206 | feedback-contract-review-literal-convention-check | feedback | SKILL：`~/skills/contract-check/SKILL.md` 檢查項段 | 併入後刪除 | 中 |
| 10206 | feedback-wiki-save-full-conversation-scope | feedback | SKILL：`~/skills/wiki-save/SKILL.md` Overview | 併入後刪除 | 高 |
| 10206 | feedback-verify-no-concurrent-writer-before-scratch-cleanup | feedback | SKILL：`~/skills/close-session-check/SKILL.md` 「### Intent 4 — Local leftover to clean」（第 74 行） | 併入後刪除 | 中 |
| 10206 | feedback-dont-bounce-work-as-decision | feedback | SKILL：project-run §6（第 73 行）；§6 已有 never hand work to user，併入前核對是否重複 | 併入或確認已涵蓋後刪除 | 中 |
| 10206 | feedback-rule-objection-as-item-not-ask-bypass | feedback | SKILL：project-run §6（已含 rule disputes，可能已涵蓋，套用前核對） | 併入或確認已涵蓋後刪除 | 中 |
| 10206 | feedback-result-check-fail-must-be-scheduled | feedback | SKILL：project-run §13 Final-check discipline（第 137 行） | 併入後刪除 | 中 |
| 10206 | feedback-close-check-mirror-sync-after-push | feedback | SKILL（command）：`CCR` 「## 3 四 repo 三層同步」（第 32 行） | 併入後刪除 | 高 |
| 10206 | feedback-ssh-heredoc-and-nas-script-locality | feedback | 第 2～4 點 → SKILL：`~/skills/close-check-rumi-scan/SKILL.md`；第 1 點（ssh heredoc）→ wiki `WIKI/concept/remote-ssh-operation-pitfalls.md` | 拆分歸位後刪除 | 中 |
| 10206 | feedback-synocam-tests-must-be-model-generic | feedback | 專案：`AW/synocam/synocam-web-ui-autotest/TARGET.md` 規則段 | 寫入後刪除 | 高 |
| 10206 | project-synocam-svs-camera-api-mismatch-handoff | project | 專案：`AW/synocam/synocam-web-ui-autotest/STATE.md`（需核對 handoff 是否仍未處理） | 寫入後刪除 | 低 |
| 10206 | reference-synocam-test-env | reference | 專案：`AW/test-environment-maintain/jenkins-maintain/runtime/ENV.md` | 寫入後刪除 | 中 |
| 10206 | reference-srm-vpn-plus-test-env | reference | 專案：`AW/srm/vpn-plus-server-upgrade-test/INDEX.md` 環境段（該專案無 runtime/ENV.md）；不帶任何密碼 | 寫入後刪除 | 中 |
| 10206 | project-jenkinsscripts-mail-migration | project | 專案：`AW/test-environment-maintain/jenkins-maintain/INDEX.md` | 寫入後刪除 | 中 |
| 10206 | feedback-ps1-splat-hashtable-for-named | feedback | wiki：`WIKI/concept/powershell-5.1-gotchas.md` | 走 /wiki-save 後刪除 | 高 |
| 10206 | feedback-ps1-utf8-json-read | feedback | wiki：powershell-5.1-gotchas | 走 /wiki-save 後刪除 | 高 |
| 10206 | feedback-poka-slides-skill-gate | feedback | wiki：`WIKI/entity/poka-slides.md` | 走 /wiki-save 後刪除 | 高 |
| 10206 | feedback-poka-chrome | feedback | wiki：poka-slides | 走 /wiki-save 後刪除 | 中 |
| 10206 | feedback-auto-mode-classifier-blocks-hook-guard-content | feedback | wiki：`WIKI/concept/permission-hook-and-classifier-blocks.md` | 走 /wiki-save 後刪除 | 高 |
| 10206 | feedback-no-parallel-connection-during-test | feedback | wiki：`WIKI/concept/remote-ssh-operation-pitfalls.md` | 走 /wiki-save 後刪除 | 中 |
| 10206 | feedback-synoagentcli-shell-special-chars | feedback | wiki：`WIKI/entity/synoagentcli.md` | 走 /wiki-save 後刪除 | 高 |
| 10206 | feedback-gitlab-via-jenkins | feedback | wiki：`WIKI/entity/jenkins-ci-infrastructure.md` | 走 /wiki-save 後刪除 | 中 |
| 10206 | feedback-confirm-ci-host-before-diagnosing | feedback | wiki：jenkins-ci-infrastructure | 走 /wiki-save 後刪除 | 中 |
| 10206 | feedback-wiki-inject-via-local-http | feedback | wiki：`WIKI/concept/claude-browser-remote-ui-automation.md` | 走 /wiki-save 後刪除 | 中 |
| 10206 | feedback-git-backend-baseline-lost-after-compaction | feedback | wiki：`WIKI/concept/sgb-upload-baseline-guard.md` | 走 /wiki-save 後刪除 | 中 |
| 10206 | feedback-hard-contract-over-soft-reminder | feedback | wiki：`WIKI/concept/governed-asset-discipline.md` | 走 /wiki-save 後刪除 | 中 |
| 10206 | feedback-no-ai-commit-synocam-source-repos | feedback | wiki：`WIKI/entity/synocamlib.md`（公司規定） | 走 /wiki-save 後刪除 | 中 |
| 10206 | reference-srm-webapi-deploy-source | reference | wiki：`WIKI/entity/srm.md` | 走 /wiki-save 後刪除 | 中 |
| 10206 | workflow-skill-execution-discipline | feedback | 留在 MEMORY（個人偏好） | 保留 | 中 |
| 10206 | workflow-retrospective-review | feedback | 留在 MEMORY（個人偏好） | 保留 | 中 |
| 10206 | workflow-target-spec-iteration | feedback | 留在 MEMORY（個人偏好） | 保留 | 中 |
| 10206 | feedback-project-env-rules-go-to-project-content | feedback | 留在 MEMORY（個人偏好） | 保留 | 中 |
| 10206 | feedback-plan-stale-halt | feedback | 留在 MEMORY（個人偏好） | 保留 | 中 |
| 10206 | feedback-follow-handoff-entry-flow | feedback | 留在 MEMORY（個人偏好） | 保留 | 中 |
| 10206 | feedback-active-monitoring | feedback | 留在 MEMORY（個人偏好） | 保留 | 中 |
| 10206 | feedback-batch-edits | feedback | 留在 MEMORY（個人偏好） | 保留 | 中 |
| 10206 | feedback-direct-factual-answer-first | feedback | 留在 MEMORY（個人偏好） | 保留 | 高 |
| 10206 | feedback-rules-in-data-not-in-code | feedback | 留在 MEMORY（個人偏好） | 保留 | 中 |
| 10206 | feedback-log-first-fix-on-confirmed-cause | feedback | 留在 MEMORY（個人偏好） | 保留 | 中 |
| 10206 | feedback-replace-all-for-repetitive-substitutions | feedback | 留在 MEMORY（個人偏好） | 保留 | 中 |
| 10206 | feedback-no-self-granted-rule-exceptions | feedback | 留在 MEMORY（個人偏好） | 保留 | 中 |
| 10206 | feedback-no-overclaim-workaround-as-root-fix | feedback | 留在 MEMORY（個人偏好） | 保留 | 中 |
| 10206 | feedback-wait-for-full-requirements | feedback | 留在 MEMORY（個人偏好） | 保留 | 高 |
| 10206 | reference-qa-wiki-ai-notes-project-path | reference | 留在 MEMORY（機器專屬：10206-DT-016 本機路徑） | 保留並註明機器 | 中 |
| 10206 | project-pretooluse-hook-dispatch-broken | project | 留在 MEMORY（機器專屬：10206-DT-016 的 hook 狀態） | 保留並註明機器 | 中 |
| 10206 | feedback-delete-no-archive | feedback | 待你決定（衝突 C6） | 待定 | — |
| 10206 | feedback-bash-tool-for-scripts | feedback | 待你決定：引用 10206 本機路徑，本機無法驗證 | 待定 | — |
| 10206 | feedback-auto-allow-management | feedback | 待你決定：約 15KB、含多條規則，可能與 permission-lifecycle §C 大量重疊，需逐條拆 | 待定 | — |
| 10206 | feedback-intent4-default-archive-per-taxonomy | feedback | 待你決定：`ASR/project/close-check-rumi/memory/backup/` 已有全文備份，是否仍需歸位 | 待定 | — |

### D. 10401-DT-010 單獨條目（61 條）

| 來源機器 | name | 類型 | 建議歸宿 | 動作 | 信心 |
|---|---|---|---|---|---|
| 10401 | feedback-cp-keyword-match-user-friction | feedback | 過期：force-workflow 已不存在 | 刪除 | 高 |
| 10401 | feedback-git-push-refspec-ambiguity-and-shared-worktree-race | feedback | 過期：claude-skills 時代的推送方式；SGB 已禁止手動 push | 刪除 | 高 |
| 10401 | synology-git-backend-paths-param-type-varies-by-instance | feedback | 過期：SGB How to invoke 段已明文 `-Paths` 為逗號分隔字串 | 刪除 | 高 |
| 10401 | feedback-synology-git-backend-publish-paths-rename-two-halves | feedback | 過期：SGB v2.13.0 已處理 rename 兩半 | 刪除 | 高 |
| 10401 | reference-asset-storage-path-asset-script | reference | 過期：asset-storage-path 已不存在 | 刪除 | 高 |
| 10401 | reference-asset-storage-path-asset-memory-script | reference | 過期：同上 | 刪除 | 高 |
| 10401 | reference-asset-storage-path-todo-management-remote | reference | 過期：todo-management 已不存在 | 刪除 | 高 |
| 10401 | reference-synology-git-backend-remote-path | reference | 過期：路徑以 SGB SKILL 與 identity-defaults config 為準 | 刪除 | 高 |
| 10401 | reference-synology-agent-workspace-config-paths | reference | 過期：synology-agent-workspace SKILL 已不存在 | 刪除 | 高 |
| 10401 | reference-synology-git-tools-script | reference | 過期：synology-git-tools 已不存在（已拆為 synology-agent-script） | 刪除 | 高 |
| 10401 | feedback-synology-git-backend-publish-paths-no-recursive-glob | feedback | 過期：SGB v2.13.0 noise-guard 已改為目錄前綴感知；條目引用的 `02-project/...` 遠端路徑屬舊結構。套用前可用巢狀目錄實測一次 | 刪除 | 中 |
| 10401 | dont-force-push-others-dirty-tree | feedback | 過期：被 SGB 規則與 feedback-nas-rw-must-use-backend-not-native-ssh 取代 | 刪除 | 中 |
| 10401 | git-write-remove-not-auto-published | feedback | 過期：現已有 write-commit（v2.10）、remove-commit 等含 commit 的 action | 刪除 | 中 |
| 10401 | synology-git-backend-baseline-sidecar-bound-to-local-path | feedback | 過期：SGB v2.26 帶 `-BaseCommit` 時不看 sidecar | 刪除 | 中 |
| 10401 | project-agent-space-rumi-bootstrap | project | 過期：`bootstrap-install.ps1` 的 2>&1 bug 已修（第 61～87 行註解） | 刪除 | 中 |
| 10401 | reference-agent-workspace-native-ssh-publish-recipe | reference | 過期：wiki `concept/native-ssh-publish-flow` 已涵蓋 | 刪除 | 中 |
| 10401 | reference-asset-maintain-todo-location | reference | 過期：舊 TODO 位置，現由各專案 STATE.md 承接 | 刪除 | 中 |
| 10401 | asset-storage-path-synology-agent-script-maintain | reference | 過期：專案已在 `ASR/project/synology-agent-script-maintain/` | 刪除 | 中 |
| 10401 | reference-project-running-maintain-sendmessage-fallback | reference | 過期：專案已在 `AW/asset-maintain/project-running-maintain/`（README、STATE） | 刪除 | 中 |
| 10401 | feedback-permission-lifecycle-force-keyword-yunxu | feedback | SKILL：permission-lifecycle §B（第 39 行） | 併入後刪除 | 中 |
| 10401 | permission-lifecycle-heredoc-keyword-false-positive | feedback | SKILL：permission-lifecycle Command-line patterns to avoid（第 456 行） | 併入後刪除 | 中 |
| 10401 | project-permission-bloat-source-project-local-json | project | SKILL：permission-lifecycle §C-3（第 169 行） | 併入後刪除 | 中 |
| 10401 | feedback-nas-rw-must-use-backend-not-native-ssh | feedback | SKILL：SGB How to invoke 段（與 v2.17 「Do not work around … manual ssh」同段） | 併入後刪除 | 中 |
| 10401 | feedback-close-check-rumi-step6-non-blocking-report | feedback | SKILL（command）：`CCR` 「## 6 待辦分類記錄」（第 65 行） | 併入後刪除 | 高 |
| 10401 | feedback-close-check-rumi-sync-goal-overrides-process-nitpick | feedback | SKILL（command）：`CCR` 「## 3」（第 32 行）與「## 8 回報」（第 90 行） | 併入後刪除 | 高 |
| 10401 | feedback-dont-restate-info-already-documented-elsewhere | feedback | SKILL：`~/skills/wiki-save/SKILL.md` Overview | 併入後刪除 | 中 |
| 10401 | verify-subagent-spawn-claims | feedback | SKILL：project-run §7 Delegation（第 92 行） | 併入後刪除 | 中 |
| 10401 | feedback-abstract-io-needs-real-backend-integration-test | feedback | SKILL：`~/skills/execute-item/SKILL.md` verify 段 | 併入後刪除 | 低 |
| 10401 | reference-asset-storage-path-executions-dir | reference | SKILL：execute-item（`~/.claude/executions` 存在，但 SKILL 內未提及 executions） | 併入後刪除 | 中 |
| 10401 | feedback-script-api-inline-body-param | feedback | 專案：`ASR/project/synology-agent-script-maintain/README.md` 設計規則段 | 寫入後刪除 | 中 |
| 10401 | feedback-wrapper-must-cover-agent-needs | feedback | 專案：同上 README.md | 寫入後刪除 | 中 |
| 10401 | reference-ds916-ssh-connection | reference | 專案：`AW/test-environment-maintain/snq-lab-info/ENV.md` 新增 DS916 段（目前檔內無 DS916）；不寫 key；`~/.claude/tools/ds916-config.sh` 路徑屬 10401 機器專屬，註明機器名 | 寫入後刪除 | 中 |
| 10401 | feedback-ps-convertto-json-depth-hang | feedback | wiki：`WIKI/concept/powershell-5.1-gotchas.md` | 走 /wiki-save 後刪除 | 高 |
| 10401 | feedback-ps-getcontent-raw-ets-wrapper | feedback | wiki：powershell-5.1-gotchas | 走 /wiki-save 後刪除 | 高 |
| 10401 | feedback-ps-wrapper-outnull-noisy-child-output | feedback | wiki：powershell-5.1-gotchas | 走 /wiki-save 後刪除 | 高 |
| 10401 | feedback-ps-variable-cross-toolcall | feedback | wiki：powershell-5.1-gotchas | 走 /wiki-save 後刪除 | 中 |
| 10401 | feedback-agent-framework-push-sidebranch-bare-name | feedback | wiki：`WIKI/concept/remote-git-backend-conventions.md` | 走 /wiki-save 後刪除 | 中 |
| 10401 | feedback-gitlab-secret-scanner-url-pattern | feedback | wiki：remote-git-backend-conventions。快照此檔已 `[REDACTED]`，寫 wiki 時只寫 URL 樣式，不寫帳密 | 走 /wiki-save 後刪除 | 中 |
| 10401 | reference-agent-workspace-three-repo-split | reference | wiki：remote-git-backend-conventions | 走 /wiki-save 後刪除 | 中 |
| 10401 | feedback-synology-git-backend-writecommit-message-non-ascii-corruption | feedback | wiki：remote-git-backend-conventions（wiki 無 SGB 專頁） | 走 /wiki-save 後刪除 | 中 |
| 10401 | feedback-agent-space-rumi-nas-repo-push-topology | feedback | wiki：`WIKI/entity/agent-space-rumi.md` | 走 /wiki-save 後刪除 | 中 |
| 10401 | dont-touch-other-sessions-commit | feedback | wiki：`WIKI/concept/cross-session-coordination.md` | 走 /wiki-save 後刪除 | 中 |
| 10401 | reference-cross-machine-plan-doc-handoff | reference | wiki：cross-session-coordination | 走 /wiki-save 後刪除 | 低 |
| 10401 | feedback-git-commit-no-pathspec-includes-preexisting-staged-index | feedback | wiki：`WIKI/concept/nas-peer-wip-publish-patterns.md` | 走 /wiki-save 後刪除 | 中 |
| 10401 | synology-git-backend-read-localfile-baseline | feedback | wiki：`WIKI/concept/sgb-upload-baseline-guard.md` | 走 /wiki-save 後刪除 | 中 |
| 10401 | feedback-perl-missing-use-utf8-silent-regex-mismatch | feedback | wiki：新頁（建議 `concept/perl-utf8-pitfalls`） | 走 /wiki-save 後刪除 | 中 |
| 10401 | feedback-synology-drive-rename-osheet-extension | feedback | wiki：新頁（建議 `entity/synology-drive` 或 `concept/synology-drive-rename-pitfalls`） | 走 /wiki-save 後刪除 | 中 |
| 10401 | feedback-askuserquestion-plain-language | feedback | 留在 MEMORY（個人偏好） | 保留 | 高 |
| 10401 | feedback-dont-end-turn-with-promise-of-next-action | feedback | 留在 MEMORY（個人偏好） | 保留 | 高 |
| 10401 | feedback-status-update-brevity-file-dont-narrate | feedback | 留在 MEMORY（個人偏好） | 保留 | 高 |
| 10401 | no-project-run-rules-in-memory | feedback | 留在 MEMORY（個人偏好） | 保留 | 高 |
| 10401 | feedback-avoid-background-ps1-builder-scripts | feedback | 留在 MEMORY（個人偏好） | 保留 | 中 |
| 10401 | dont-frame-move-as-deletion | feedback | 留在 MEMORY（個人偏好） | 保留 | 中 |
| 10401 | dont-infer-rule-direction-from-slug-name | feedback | 留在 MEMORY（個人偏好） | 保留 | 中 |
| 10401 | dont-oversimplify-user-tiered-clarifications | feedback | 留在 MEMORY（個人偏好） | 保留 | 中 |
| 10401 | follow-argument-ruleset-literally-not-reinterpreted | feedback | 留在 MEMORY（個人偏好） | 保留 | 中 |
| 10401 | feedback-verify-destination-before-move-not-assume-empty | feedback | 留在 MEMORY（個人偏好） | 保留 | 中 |
| 10401 | verify-own-prior-turn-citations-not-just-subagent-claims | feedback | 留在 MEMORY（個人偏好） | 保留 | 中 |
| 10401 | cleanup-decision-default-delete-or-archive-move | feedback | 待你決定（衝突 C6） | 待定 | — |
| 10401 | contract-enforcement-qa-audit-stance | feedback | 待你決定：無法確認所指 plan 是否仍在進行 | 待定 | — |
| 10401 | misread-filename-as-drive-rename | feedback | 待你決定：無法判斷屬哪個專案 | 待定 | — |

## 衝突清單（6 個）

- **C1 reference-todo-sync-target**：
  - 10202（modified 2026-07-30）：TODO 同步目標為 remote-git `/home/jenkins/claude-skills/TODO.md`。
  - 10206 C--AI-cowork 版：已改用各專案 STATE.md。
  - 10206 C--Users-Synology 版（2026-08-03 舊版）：仍指 claude-skills TODO。
  - 10401 版：標示已退休。
  - 處理：四版都指向已退役機制，建議全數刪除，不需擇一。
- **C2 reference-sync-tool**：10202（2026-08-07）記 v1.6.0、`~/.claude/scripts/synology-git-backend/` 路徑；10206（2026-10-02）記四庫命令模板。兩版都已被 SGB SKILL 取代，建議都刪。
- **C3 reference-synology-git-backend-tool**：10202（2026-08-07）記 v1.6.0；10206 記 v2.11.3、skills junction。現行版本以 SGB SKILL 為準，建議都刪。
- **C4 reference-asset-storage-path-synology-git-backend-script**：10202（2026-08-07）指 `~/.claude/scripts/synology-git-backend/`（本機該目錄仍在，為 v1.6.0 舊檔，日期 Aug 7）；10401（2026-10-03）指 `~/.claude/skills/synology-git-backend/` symlink。建議都刪，另由你決定本機舊 `scripts/synology-git-backend/` 目錄是否清除（不在本計畫範圍）。
- **C5 自動 commit／push 授權範圍**：10202（2026-10-22）與 10401（2026-10-14）涵蓋 agent-workspace＋agent-space-rumi 兩庫；10206（2026-10-08）只限 agent-workspace。範圍不同，不自行擇一。
- **C6 清理預設動作**：10206 feedback-delete-no-archive 主張直接刪除、不封存；10401 cleanup-decision-default-delete-or-archive-move 主張依情況刪除或封存搬移。方向矛盾，不自行擇一。

## 缺快照機器

- 三台已涵蓋機器（10202-DT-005、10206-DT-016、10401-DT-010）快照皆為 2026-10-29，未超過 14 天。
- command 描述為四台電腦，第四台機器名稱未知、`machines/` 下無其快照：**未涵蓋**。請到該機器執行 `/memory-consolidate --collect-only`。

## 待你決定清單（8 條＋1 項範圍外議題）

1. 自動 commit／push 授權範圍（C5）：採兩庫版或一庫版；放 MEMORY 或全域 CLAUDE.md。
2. feedback-delete-no-archive（10206）與 3. cleanup-decision-default-delete-or-archive-move（10401）（C6）：清理預設採哪一方向；決定後另一條刪除，留下的一條建議併入 `~/skills/close-session-check/SKILL.md` Intent 4。
4. feedback-bash-tool-for-scripts（10206）：引用 10206 本機路徑，請在 10206 上確認是否仍有效。
5. feedback-auto-allow-management（10206）：約 15KB 多條規則，是否逐條拆入 permission-lifecycle §C，或整條保留。
6. feedback-intent4-default-archive-per-taxonomy（10206）：backup 已有全文，是否直接刪除。
7. contract-enforcement-qa-audit-stance（10401）：所指 plan 是否仍在進行。
8. misread-filename-as-drive-rename（10401）：屬哪個專案。
9. （範圍外）跨機共通的個人偏好（C、D 兩節「留在 MEMORY」共 28 條）是否改放全域 `~/CLAUDE.md`，讓四台一致；本 command 不改 CLAUDE.md，只列出供你決定。

## 統計

- 合併後條目：152（A 11、B 3、C 77、D 61）。
- 各歸宿條數：過期 45、SKILL（含 command `CCR`）31、wiki 30、留在 MEMORY 28（其中機器專屬 2）、專案 10、新 SKILL 0、待你決定 8。
- 衝突：6（C1～C6）。

## 預期異動的檔案總數：約 168

- SKILL／command 檔 10：permission-lifecycle、asset-set、asset-refactor、contract-check、wiki-save、close-session-check、project-run、close-check-rumi-scan、synology-git-backend、execute-item 各 SKILL.md，以及 `CCR`。
- 專案檔 7：jenkins-maintain `runtime/ENV.md`、`INDEX.md`；snq-lab-info `ENV.md`；synocam-web-ui-autotest `TARGET.md`、`STATE.md`；vpn-plus-server-upgrade-test `INDEX.md`；synology-agent-script-maintain `README.md`。
- wiki 頁 17（經 /wiki-save）：既有 15 頁（powershell-5.1-gotchas、poka-slides、permission-hook-and-classifier-blocks、remote-ssh-operation-pitfalls、synoagentcli、jenkins-ci-infrastructure、claude-browser-remote-ui-automation、sgb-upload-baseline-guard、governed-asset-discipline、synocamlib、srm、nas-peer-wip-publish-patterns、remote-git-backend-conventions、agent-space-rumi、cross-session-coordination）＋新頁 2。
- MEMORY 檔 132：10202 刪 9＋`MEMORY.md` 1；10206 刪 64＋`MEMORY.md` 2；10401 刪 55＋`MEMORY.md` 1（待你決定的條目暫不計入刪除）。
- `_pending-removal.txt` 2：本機以外兩台各一（實際是哪兩台取決於在哪台執行 `--apply`）。

> 2026-10-30 補註（/close-check-rumi 步驟 2，10202-DT-005）：本機於 2026-10-30T11:18:42+0800 重新快照，11 檔，內容與 2026-10-29T12:15:19 快照逐檔相同，本表 10202-DT-005 部分不需變動；仍待 `--apply` 前重跑計畫（見 memory-plan-awaiting-apply item）。

> 2026-10-31 補註（/close-check-rumi 步驟 2）：10202-DT-007 於 2026-10-31T13:34:39+0800 重新快照，71 檔，內容與 2026-10-31T00:30:14 快照逐檔相同（diff 只差 .basehash 旁檔，不納入快照），只更新 `_snapshot.txt` 時間；本表歸類不變，仍待 `--apply`，追蹤於 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md`。
> 2026-11-02 補註（/close-check-rumi 步驟 2）：10202-DT-007 於 2026-11-02T00:21:29+0800 重新快照，71 檔，內容與 2026-10-31T13:34:39 快照逐檔相同（git 只見 _snapshot.txt 變動）。無 _pending-removal.txt；計畫表無新增待確認列，不另落地待辦。

> 2026-10-31 補註（/close-check-rumi 步驟 2）：10202-DT-005 於 2026-10-31T13:44:10+0800 重新快照，11 檔，內容與前次快照相同；本表其餘不變，`--apply` 仍待使用者另行執行（見 items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md）。
> 2026-11-02 補註（/close-check-rumi 步驟 2）：10202-DT-005 於 2026-11-02T11:00:54+0800 重新快照（11:11:15 再次刷新，內容不變），11 檔，內容與 2026-10-31T13:44:10 快照逐檔相同（無機密，redacted=0）；本機無 `_pending-removal.txt`。四台快照皆在 14 天內（007 11-02、005 11-02、010 10-31、016 10-30）。`--apply` 仍待使用者另行執行，提醒見 items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md。

> 2026-11-02 補註（/close-check-rumi 步驟 2，第二次）：10202-DT-007 於 2026-11-02T11:09:57+0800 重新快照，71 檔，內容與 2026-11-02T00:21:29 快照逐檔相同（只更新 _snapshot.txt 時間戳），無 _pending-removal.txt，無機密（redacted=0）；計畫表無新增待確認列，不另落地待辦。

> 2026-11-02 補註（/close-check-rumi 步驟 2）：10401-DT-010 於 2026-11-02T15:54:33+0800 重新快照，73 檔（較 2026-10-31T13:45:56 快照 +1：`feedback_spec_no_history.md`，SPEC 只寫現行規則、歷程放 item／USER-PROMPT，依歸類判準應於 --apply 時歸入 asset-set SKILL 後從 MEMORY 移除；`MEMORY.md` 索引多該一行），其餘內容不變，仍只有既有 2 處 `[REDACTED]`。本表 10401 部分執行 --apply 前需重跑不帶參數的 `/memory-consolidate` 納入該條。

> 2026-11-02 補註（/close-check-rumi 步驟 2，第二次）：10401-DT-010 於 2026-11-02T23:38:24+0800 重新快照，73 檔，內容與 15:54:33 快照逐檔相同（只更新 _snapshot.txt 時間戳），無 _pending-removal.txt，無機密新增（仍只有既有 2 處 [REDACTED]）；計畫表無新增待確認列。

> 2026-11-03 補註（/close-check-rumi 步驟 2）：10202-DT-005 於 2026-11-03T00:05:46+0800 重新快照，11 檔，內容與 2026-11-02T11:11:15 快照逐檔相同（只更新 _snapshot.txt 時間戳），無 _pending-removal.txt，無機密（redacted=0）；計畫表無新增待確認列，既有待確認列沿用 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 追蹤。

> 2026-11-03 補註（/close-check-rumi 步驟 2）：10206-DT-016 於 2026-11-03T00:13:39+0800 重新快照，91 檔（較 2026-10-30T18:58:00 快照 +1：`feedback_simply_check_no_intermediate_churn.md`，紀錄只寫有出處的內容、不自加推論；`MEMORY.md` 索引多該一行），其餘內容不變，無機密（redacted=0），無 `_pending-removal.txt`。本表 10206 部分執行 --apply 前需重跑不帶參數的 `/memory-consolidate` 納入該條；`--apply` 仍待使用者另行執行，追蹤於 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md`。

> 2026-11-03 補註（/close-check-rumi 步驟 2，第二次）：10202-DT-005 於 2026-11-03T01:22:07+0800 重新快照，11 檔，內容與 2026-11-03T00:05:46+0800 快照逐檔 md5 相同（只更新 _snapshot.txt 時間戳），無 _pending-removal.txt，無機密（redacted=0）；計畫表無新增待確認列，既有待確認列沿用 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 追蹤。

> 2026-11-03 補註（/close-check-rumi 步驟 2）：10202-DT-007 於 2026-11-03T01:22:35+0800 重新快照，71 檔，內容與 2026-11-02T11:09:57+0800 快照逐檔相同（只更新 _snapshot.txt 時間戳），無 _pending-removal.txt，無機密（redacted=0）；計畫表無新增待確認列，既有待確認列沿用 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 追蹤。

> 2026-11-03 補註（/close-check-rumi 步驟 2）：10401-DT-010 於 2026-11-03T01:54:45+0800 重新快照，73 檔，內容與 2026-11-02T23:38:24+0800 快照逐檔相同（只更新 `_snapshot.txt` 時間戳），無 `_pending-removal.txt`，仍只有既有 2 處 `[REDACTED]`。--apply 前需重跑不帶參數的 `/memory-consolidate` 的追蹤仍在 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md`。

> 2026-11-03 補註（/close-check-rumi 步驟 2，第三次）：10202-DT-005 於 2026-11-03T10:20:28+0800 重新快照，11 檔，內容與 2026-11-03T01:22:07+0800 快照逐檔相同（只更新 `_snapshot.txt` 時間戳），無 `_pending-removal.txt`，無機密（redacted=0）。本表 10202-DT-005 部分不需變動。

> 2026-11-05 補註（/close-check-rumi 步驟 2）：10202-DT-007 於 2026-11-05T16:34:53+0800 重新快照，71 檔，內容與 2026-11-03T01:22:35+0800 快照逐檔相同（只更新 `_snapshot.txt` 時間戳），無 `_pending-removal.txt`，無機密（redacted=0）；計畫表無新增待確認列，既有待確認列由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-05 補註（/close-check-rumi 步驟 2）：10401-DT-010 於 2026-11-05T16:54:21+0800 重新快照，73 檔（檔案數不變），其中 `C--ClaudeCode/MEMORY.md` 與 `feedback_gitlab_secret_scanner_url_pattern.md` 為既有的 2 處 `[REDACTED]` 檔（redacted=2，與前次相同），無 `_pending-removal.txt`；計畫表無新增待確認列，既有待確認列由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-09 補註（/close-check-rumi 步驟 2）：10401-DT-010 於 2026-11-09T14:01:02+0800 重新快照，73 檔，與 2026-11-09T11:06 快照相同（僅既有 2 處 `[REDACTED]`）；本表仍待重跑 `/memory-consolidate` 後 `--apply`，追蹤於既有 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md`。

> 2026-11-09 補註（/close-check-rumi 步驟 2，第二輪）：10202-DT-007 於 2026-11-09T12:44:49+0800 重新快照，72 檔，內容與 11:08:43 快照逐檔相同（只更新 `_snapshot.txt` 時間戳），沒有 `_pending-removal.txt`，也沒有機密（redacted=0）。計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-09 補註（/close-check-rumi 步驟 2）：10206-DT-016 於 2026-11-09T15:13:29+0800 重新快照，92 檔（較 2026-11-03T00:13:39 快照 +1：`C--AI-cowork/feedback_concise_bullets_ask_for_decisions.md`，回報條列重點、要決定的事用 AskUserQuestion，屬個人回報風格偏好，留在 MEMORY；`MEMORY.md` 索引多該一行），其餘內容不變，無機密（redacted=0），無 `_pending-removal.txt`。計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 追蹤。

> 2026-11-10 補註（/close-check-rumi 步驟 2）：10202-DT-007 於 2026-11-10T11:28+0800 重新快照，72 檔，內容與 2026-11-09 快照逐檔相同（只更新 `_snapshot.txt` 時間戳），沒有 `_pending-removal.txt`，無機密（redacted=0）。計畫表無新增待確認列；`--apply` 追蹤仍在既有 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md`，不另開待辦。
> 2026-11-10 補註（/close-check-rumi 步驟 2）：10206-DT-016 於 2026-11-10T10:50:07+0800 重新快照，92 檔，內容與 2026-11-10T10:47:34 快照逐檔相同（只更新 `_snapshot.txt` 時間戳），沒有 `_pending-removal.txt`，也沒有機密（redacted=0）。計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。
> 2026-11-10 補註（/close-check-rumi 步驟 2）：10401-DT-010 於 2026-11-10T11:25+0800 重新快照，73 檔（檔案數不變，內容有更新），既有 2 處 `[REDACTED]`，無 `_pending-removal.txt`；本表未重算，沒有新增待確認列。
> 2026-11-11 補註（/close-check-rumi 步驟 2）：10401-DT-010 於 2026-11-11 重新快照，74 檔（較 2026-11-10 快照 +1：`feedback_ps_script_missing_mandatory_param_hangs_background_17h.md`，內容是 PowerShell 腳本漏傳 Mandatory 參數會等 stdin、丟到背景後永遠沒有通知，一律帶齊參數並加 `< /dev/null` 和 timeout；依歸類判準屬做法踩雷，應於 --apply 時歸入 wiki 或對應 SKILL 後從 MEMORY 移除；`MEMORY.md` 索引多這一行），其餘內容不變，仍只有既有 2 處 `[REDACTED]`，無 `_pending-removal.txt`。既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-11 補註（/close-check-rumi 步驟 2）：10202-DT-007 於 2026-11-11T19:02+0800 上傳快照（72 檔），相較前次只有 `MEMORY.md` 索引與 `reference_synology_git_backend_identity_location.md` 變動，無 `_pending-removal.txt`、無密碼類內容、無新增待確認列；既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。
> 2026-11-12 補註（/close-check-rumi 步驟 2）：10401-DT-010 於 2026-11-12T12:00+0800 重新快照，74 檔，內容與 2026-11-11 快照逐檔相同（只更新 `_snapshot.txt` 時間戳），仍只有既有 2 處 `[REDACTED]`，無 `_pending-removal.txt`、無新增待確認列；既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-13 補註（/close-check-rumi 步驟 2）：10401-DT-010 於 2026-11-13T09:48:48+0800 重新快照，74 檔，內容與 2026-11-12 快照相同（僅既有 2 處 `[REDACTED]`），無新增條目，無 `_pending-removal.txt`；既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `/memory-consolidate --apply`。

> 2026-11-16 補註（/close-check-rumi 步驟 2）：10401-DT-010 重新快照，74 檔，內容與前次快照相同（僅既有 2 處 `[REDACTED]`），無新增條目；本機沒有 `_pending-removal.txt`。其他三台快照仍為 2026-11-10～11-12，未超過 14 天。

> 2026-11-17 補註（/close-check-rumi 步驟 2）：10202-DT-007 於 2026-11-17T09:33:07+0800 重新快照，73 檔（較 2026-11-12T12:07:27 快照多 1 檔：`C--ClaudeCode/feedback_clarify_first_means_no_mechanism_edits.md`。內容是「使用者說先釐清時只讀＋記 item、不碰機制；精簡要求的對象是日後 SPEC 成果、不是眼前 item」，依歸類判準屬做法規則，應於 --apply 時歸入 `project-run` SKILL 或 wiki 後從 MEMORY 移除。`C--ClaudeCode/MEMORY.md` 索引多了這一行）。其餘檔案不變，沒有 `_pending-removal.txt`，也沒有機密（redacted=0）。本表 10202-DT-007 部分維持上方 13:58 補註的狀態：執行 --apply 前需重跑不帶參數的 `/memory-consolidate` 併入；既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒。

> 2026-11-17 補註（/close-check-rumi 步驟 2）：10202-DT-005 於 2026-11-17T10:27:51+0800 重新快照，12 檔，內容與 2026-11-12 快照逐檔相同（只更新 `_snapshot.txt` 時間戳），無 `_pending-removal.txt`、無機密（redacted=0）。其他機器快照皆未逾 14 天：10202-DT-007 2026-11-17T09:33:07（73 檔，較本表所列多 1 檔）、10401-DT-010 2026-11-16T18:21:03（74 檔）、10206-DT-016 2026-11-10T10:50:07（92 檔，最舊、距今 7 天）。本表尚未併入上述較新的 10202-DT-007／10206-DT-016 條目，執行 --apply 前須重跑不帶參數的 `/memory-consolidate`；既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒。

> 2026-11-17 補註（/close-check-rumi 步驟 2）：10401-DT-010 於 2026-11-17T10:28:08+0800 重新快照，74 檔，內容與 2026-11-16T18:21 快照相同（僅既有 2 處 `[REDACTED]`），無 `_pending-removal.txt`；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-17 補註（/close-check-rumi 步驟 2，第二次）：10202-DT-005 於 2026-11-17T10:30:44+0800 重新快照，12 檔，內容與同日 10:27:51 快照逐檔相同（只更新 `_snapshot.txt` 時間戳），沒有 `_pending-removal.txt`，也沒有機密（redacted=0）；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-18 補註（/close-check-rumi 步驟 2）：10202-DT-005 重新快照，12 檔，內容與上次相同（C--tmp 無記憶檔、無需刪除清單）；本表其餘條目未重算。

> 2026-11-18 補註（/close-check-rumi 步驟 2）：10206-DT-016 於 2026-11-18T16:29:33+0800 重新快照，92 檔（檔案數不變）。相較 2026-11-10T10:50:07 快照有 3 檔內容更新：`C--AI-cowork/MEMORY.md`（索引描述更新）、`feedback_agent_repos_push_via_backend_lf.md`、`reference_ssh_dpapi_cred_store.md`（slug 由 credential-security 更名為 ssh-dpapi-cred，跟著工具更名）。沒有 `_pending-removal.txt`，也沒有機密（redacted=0）。計畫表無新增待確認列；本表尚未併入此快照，執行 --apply 前須重跑不帶參數的 `/memory-consolidate`；既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒。

> 2026-11-19 補註（/close-check-rumi 步驟 2）：10401-DT-010 於 2026-11-19T01:58:42+0800 重新快照，74 檔，內容與 2026-11-17T10:28:08 快照逐檔相同（僅既有 2 處 `[REDACTED]`），沒有 `_pending-removal.txt`；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-19 補註（/close-check-rumi 步驟 2）：10202-DT-007 於 2026-11-19T17:40:00+0800 重新快照，73 檔（C--ClaudeCode 31、C--Users-Synology 42），內容與 2026-11-17T09:33:07 快照逐檔相同，沒有 `_pending-removal.txt`，也沒有機密（redacted=0）；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-19 補註（/close-check-rumi 步驟 2）：10202-DT-007 於 2026-11-19T13:04+0800 重新快照，73 檔；與上次快照相比只有 `feedback_shared_skill_not_for_personal_habit_fix.md` 追加一段（個人用的表與 sgb 規則放個人版資產、不放共用 close-session-check），歸類不變（留在 MEMORY／併入該 feedback 條目），本表其餘不需變動。

> 2026-11-19 補註（/close-check-rumi 步驟 2，第二次）：10202-DT-007 於 2026-11-19T13:17:54+0800 重新快照，73 檔，內容與同日 13:04:30 快照逐檔相同（只更新 `_snapshot.txt` 時間戳），沒有 `_pending-removal.txt`，也沒有機密（redacted=0）；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-20 補註（/close-check-rumi 步驟 2）：10206-DT-016 於 2026-11-20T11:11:58+0800 重新快照，92 檔，內容與 2026-11-18T16:29:33 快照逐檔 md5 相同（只更新 `_snapshot.txt` 時間戳），沒有 `_pending-removal.txt`，無機密（redacted=0）。計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-23 補註（/close-check-rumi 步驟 2）：10202-DT-005 於 2026-11-23T14:47:05+0800 重新快照，12 檔，內容與 2026-11-18 快照逐檔相同（只更新 `_snapshot.txt` 時間戳），沒有 `_pending-removal.txt`，也沒有機密（redacted=0）；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-23 補註（/close-check-rumi 步驟 2，git-fix 分支收斂 session）：10202-DT-005 於 2026-11-23T17:40:59+0800 重新快照，12 檔，內容與同日 14:47:05 快照逐檔相同（只更新 `_snapshot.txt` 時間戳），無 `_pending-removal.txt`，無機密（redacted=0）；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-24 補註（/close-check-rumi 步驟 2）：10202-DT-007 於 2026-11-24T15:47:36+0800 重新快照，73 檔，內容與 2026-11-19T13:17:54 快照相同（逐檔無差異，只更新 `_snapshot.txt` 時間戳），無 `_pending-removal.txt`，無機密（redacted=0）。其餘機器條目與先前補註相同，`--apply` 前仍需先重跑不帶參數的 `/memory-consolidate`。

> 2026-11-24 補註（/close-check-rumi 步驟 2，第二次）：10202-DT-007 於 2026-11-24T16:59:45+0800 重新快照，73 檔，內容與同日 15:47:36 快照逐檔相同（只更新 `_snapshot.txt` 時間戳），沒有 `_pending-removal.txt`，也沒有機密（redacted=0）；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-26 補註（/close-check-rumi 步驟 2）：10401-DT-010 重新快照（已遮蔽 URL 樣板），已發布於上游 18423eb；未執行 --apply，待確認列追蹤於既有 item `items/close-check-rumi-item-20261126-*-awaiting-apply*`（見 items 目錄 2026-11-26 的 MEMORY apply item）。


> 2026-11-27 補註（/close-check-rumi 步驟 2）：10202-DT-005 於 2026-11-27T00:24:59+0800 重新快照，13 檔（較 2026-11-24 快照 +1：`C--ClaudeCode/feedback_web_link_index_html.md`，使用者偏好「10.17.173.1 網頁連結寫到 index.html」，`--apply` 時建議併入 todo-report README 或留在 MEMORY）；沒有 `_pending-removal.txt`，redacted=0；未執行 `--apply`，待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 追蹤。


> 2026-11-27 補註（/close-check-rumi 步驟 2）：10202-DT-007 於 2026-11-27T00:32:43+0800 重新快照，73 檔（C--ClaudeCode 31、C--Users-Synology 42），內容與上游前次快照逐檔相同（只更新 `_snapshot.txt` 時間戳），沒有 `_pending-removal.txt`，無機密（redacted=0）。四台機器快照都在 14 天內（10202-DT-005 2026-11-27、10206-DT-016 2026-11-20、10401-DT-010 2026-11-26），無缺快照機器；計畫表無新增待確認列，既有待確認列仍待另行執行 `/memory-consolidate --apply`。


> 2026-11-27 補註（/close-check-rumi 步驟 2）：10202-DT-005 重新快照，13 檔，內容與前次逐檔相同，無機密（redacted=0），無 `_pending-removal.txt`；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。


> 2026-11-27 補註（/close-check-rumi 步驟 2）：10401-DT-010 重新快照，74 檔，內容與上次快照逐檔相同（只有既有 2 處 `[REDACTED]`，只更新 `_snapshot.txt` 時間戳），沒有 `_pending-removal.txt`；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-27 補註（/close-check-rumi 步驟 2）：10206-DT-016 於 2026-11-27T15:47:36+0800 重新快照，92 檔，新增/變更 0 檔、刪除 0 檔，無機密（redacted=0），無 _pending-removal.txt。變更檔：無。內容與上次快照相同，計畫表無新增待確認列；既有待確認列仍由 items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md 提醒。

> 2026-11-27 補註（/close-check-rumi 步驟 2）：10202-DT-007 於 2026-11-27T15:56:23+0800 重新快照，73 檔，內容與 2026-11-27T00:32:43 快照逐檔相同（只更新 `_snapshot.txt` 時間戳），無機密（redacted=0），無 `_pending-removal.txt`；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-28 補註（/close-check-rumi 步驟 2）：10202-DT-005 重新快照，13 檔，內容與 2026-11-27T02:20 快照相同，無機密（redacted=0），無 `_pending-removal.txt`；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-28 補註（/close-check-rumi 步驟 2）：10202-DT-007 於 2026-11-28T00:50:54+0800 重新快照，73 檔，檔案集合與上次相同，無 `_pending-removal.txt`，無機密（redacted=0），計畫表無新增待確認列；既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-28 補註（/close-check-rumi 步驟 2）：10206-DT-016 於 2026-11-28T13:25:01+0800 重新快照，92 檔，新增/變更 0 檔、刪除 0 檔，無機密（redacted=0），無 `_pending-removal.txt`；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-28 補註（/close-check-rumi 步驟 2，2026-11-28T19:11:22+0800）：10202-DT-005 重新快照，13 檔，內容與 2026-11-28T00:46 快照逐檔相同，無機密（redacted=0），無 `_pending-removal.txt`；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-30 補註（/close-check-rumi 步驟 2）：10202-DT-005 重新快照，14 檔（較 2026-11-28 快照 +1：`C--ClaudeCode/reference_synoci_nas_machine.md`，synoci 測試 NAS 的個人機器資訊（型號、SSH 落點、路徑對應），屬機器專屬事實，歸宿「留在 MEMORY」，不需 `--apply` 動作；`MEMORY.md` 索引多一行），無機密（redacted=0；檔內僅有「token 不記」字樣），無 `_pending-removal.txt`；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-11-30 補註（/close-check-rumi 步驟 2）：10206-DT-016 重新快照（92 檔）。本表仍有待確認列，已有待辦 [[close-check-rumi-item-20261119-133004-a3e8-memory-plan-pending-decisions-need-apply]] 與 [[close-check-rumi-item-20261126-142534-f5b7-memory-plan-needs-apply-and-misc-unpublished-writebacks]] 提醒使用者另行執行 `/memory-consolidate --apply`，本輪不重複開項。

> 2026-11-30 補註（/close-check-rumi 步驟 2）：10202-DT-007 於 2026-11-30T17:44+0800 重新快照，73 檔（檔案數與內容和 2026-11-28 快照相同），無機密（redacted=0）；本機無 `_pending-removal.txt`。本表未重跑，執行 --apply 前需重跑不帶參數的 `/memory-consolidate`。

> 2026-12-01 補註（/close-check-rumi 步驟 2）：10202-DT-007 重新快照，74 檔（含新增 `C--ClaudeCode/feedback_show_links_and_screenshots_with_explanations.md`：講解成果要附連結與截圖，屬做法規則，--apply 時歸入 `office-slides-builder` v1.3.0 已有的「連結與截圖」規則或通用 SKILL 後從 MEMORY 移除），無 `_pending-removal.txt`，無機密（redacted=0）。計畫表無其他新增待確認列，仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-12-01 補註（/close-check-rumi 步驟 2）：10401-DT-010 於 2026-12-01T10:02:22+0800 重新快照，74 檔，內容與 2026-11-28 快照相同（只有既有 [REDACTED-URL] 取代），無 `_pending-removal.txt`；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-12-01 補註（/close-check-rumi 步驟 2，第二次）：10401-DT-010 於 2026-12-01T15:45:04+0800 重新快照，74 檔，內容與同日 10:02:22 快照逐檔相同（只有既有 [REDACTED-URL] 取代，只更新 `_snapshot.txt` 時間戳），無 `_pending-removal.txt`；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 追蹤。

> 2026-12-02 補註（/close-check-rumi 步驟 2）：10401-DT-010 於 2026-12-02T10:15:43+0800 重新快照，74 檔，內容與 2026-12-01 快照相同（僅既有 [REDACTED] 遮罩），無 `_pending-removal.txt`；其餘機器仍需重跑不帶參數的 `/memory-consolidate` 後才能 `--apply`。

> 2026-12-02 補註（/close-check-rumi 步驟 2）：10206-DT-016 於 2026-12-02T10:39:30+0800 重新快照，92 檔，內容與 2026-11-30 14:52:38 快照逐檔相同（只更新 `_snapshot.txt` 時間戳），無 `_pending-removal.txt`，無機密（redacted=0）；其餘機器仍需重跑不帶參數的 `/memory-consolidate` 後才能 `--apply`。
> 2026-12-02 補註（/close-check-rumi 步驟 2）：10202-DT-005 重新快照，14 檔（較 2026-10-29 的 11 檔 +3），未改變本表歸類結論；未跑 --apply，本表其餘部分未重算。

> 2026-12-02 補註（/close-check-rumi 步驟 2）：10206-DT-016 於 2026-12-02T17:11+0800 重新快照，93 檔；相較上次快照新增 `C--AI-cowork/reference_web_share_url.md`（web 共用主機／Rumi_tmp 與 UNC→http 網址規律，屬機器專屬事實，依歸類判準留在 MEMORY）。無 `_pending-removal.txt`；其餘條目無變動，本表其他列不需變動。

> 2026-12-04 補註（/close-check-rumi 步驟 2）：10401-DT-010 重新快照，74 檔，內容與 2026-12-03T14:50 快照相同（僅既有 5 處 `[REDACTED-URL]`），無新增條目；本機沒有 `_pending-removal.txt`。其餘機器的條目仍未重跑不帶參數的 `/memory-consolidate`，`--apply` 前需先重跑。
> 2026-12-04 補註（/close-check-rumi 步驟 2）：10202-DT-005 重新快照，14 檔，內容與 2026-12-02T10:39:47 快照逐檔相同，無新增條目，無 `_pending-removal.txt`，無機密（redacted=0）。其餘機器條目仍未重跑不帶參數的 `/memory-consolidate`，`--apply` 前需先重跑。

> 2026-12-07 補註（/close-check-rumi 步驟 2）：10401-DT-010 於 2026-12-07T10:43+0800 重新快照，74 檔，與 2026-12-04 快照相比只有 `MEMORY.md` 索引內容更新（僅既有 1 處 `[REDACTED-URL]` 維持）；無 `_pending-removal.txt`；未執行 `--apply`，本表其餘條目未重算。

> 2026-12-08 補註（/close-check-rumi 步驟 2）：10202-DT-007 於 2026-12-08T09:50:49+0800 重新快照，76 檔（C--ClaudeCode 34 檔，新增 `feedback_browser_use_system_chrome.md`，其餘為既有條目）；其他機器最新快照：10202-DT-005 2026-12-04、10401-DT-010 2026-12-07。本表仍未涵蓋這些新快照內容，`--apply` 前需重跑不帶參數的 `/memory-consolidate`；追蹤於 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md`。

> 2026-12-08 補註（/close-check-rumi 步驟 2）：10202-DT-007 於 2026-12-08T18:34:16+0800 重新快照，75 檔（C--ClaudeCode 33＋C--Users-Synology 42，與本機逐檔名一致；09:50:49 快照記 76 檔為當時計數含多餘一項，內容逐檔相同），沒有 `_pending-removal.txt`，也沒有機密（redacted=0）；計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-12-09 補註（/close-check-rumi 步驟 2）：10202-DT-007 於 2026-12-09T11:42+0800 重新快照，75 檔，內容與 2026-12-08T18:34 快照逐檔相同（只更新 `_snapshot.txt` 時間戳），無 `_pending-removal.txt`，無機密（redacted=0）。計畫表無新增待確認列；既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-12-09 補註（/close-check-rumi 步驟 2）：10206-DT-016 重新快照，94 檔，較 2026-12-02 快照多 1 檔：`C--AI-cowork/reference_srm_ui_login_env.md`（登入 SRM UI 的 proxy 工具路徑與 router 位址，屬機器專屬事實，留在 MEMORY；通用步驟已在 srm-ui-operate skill）；`MEMORY.md` 索引多該一行，無機密（redacted=0），無 `_pending-removal.txt`。計畫表無新增待確認列，既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-12-09 補註（/close-check-rumi 步驟 2）：10401-DT-010 於 2026-12-09T12:00+0800 重新快照，74 檔，內容與 2026-12-07 快照相同（僅既有 5 處遮蔽字樣 `[REDACTED-URL]`），無 `_pending-removal.txt`；四台機器快照日期皆在 14 天內；計畫表無新增待確認列，既有待確認列由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒；執行 `--apply` 前需重跑不帶參數的 `/memory-consolidate`。


> 2026-12-10 補註（/close-check-rumi 步驟 2）：10401-DT-010 於 2026-12-10T09:58+0800 重新快照，74 檔，內容與 2026-12-07 快照相同（僅既有 5 處遮蔽字樣 `[REDACTED-URL]`），無 `_pending-removal.txt`；四台機器快照日期皆在 14 天內（10202-DT-005 為 2026-12-04，10202-DT-007 與 10206-DT-016 為 2026-12-09）；計畫表無新增待確認列，既有待確認列由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒；執行 `--apply` 前需重跑不帶參數的 `/memory-consolidate`。

> 2026-12-10 補註（/close-check-rumi 步驟 2）：10202-DT-005 於 2026-12-10 重新快照，16 檔（較 2026-12-04 快照 14 檔 +2：`feedback_qcd_token_no_revoke.md`（帳密不強加顧慮、不說教）、`feedback_read_git_synology_inc_via_nas.md`（git.synology.inc repo 一律經 NAS 讀；屬做法規則，應於 --apply 時歸入 `synology-git-backend` SKILL 後從 MEMORY 移除）；另 4 檔內容更新）。沒有 `_pending-removal.txt`，沒有機密。計畫表有新增待確認列，連同既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-12-11 補註（/close-check-rumi 步驟 2）：10202-DT-005 於 2026-12-11T11:19+0800 重新快照，16 檔，內容與上次快照相同，無 `[REDACTED]`；本表其餘部分不變，仍待 `/memory-consolidate --apply`。

> 2026-12-11 補註（/close-check-rumi 步驟 2）：10206-DT-016 於 2026-12-11T14:26+0800 重新快照，94 檔，內容與 2026-12-09T11:43:04 快照逐檔相同（git diff 僅 `_snapshot.txt` 時間戳），無 `_pending-removal.txt`，無機密值。本表歸類不需變動；其餘機器仍未重跑不帶參數的 `/memory-consolidate`，`--apply` 前仍需重跑。

> 2026-12-15 補註（/close-check-rumi 步驟 2）：10206-DT-016 重新快照（2026-12-15 15:17:51 files=96），96 檔，較 2026-12-11T14:26 快照多 2 檔：`C--AI-cowork/feedback_report_section_content_placement.md`（結構化報告每區塊放自己的實際內容，屬做法規則，應於 --apply 時歸入對應報告類 SKILL 後從 MEMORY 移除）、`C--AI-cowork/feedback_reusable_scripts_in_project_repo.md`（有重用價值的輔助腳本上傳進專案 repo，屬做法規則，應於 --apply 時歸入 `project-run` 或 `asset-set` 相關 SKILL 後從 MEMORY 移除）；`MEMORY.md` 索引多這兩行。無 `_pending-removal.txt`，無機密（redacted=0）。計畫表有新增待確認列，連同既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。

> 2026-12-17 補註（/close-check-rumi 步驟 2）：10202-DT-005 於 2026-12-17T10:26:31+0800 重新快照，17 檔（較 2026-12-11T11:19 快照 +1：`C--ClaudeCode/feedback_workplus_issue_create_ask.md`，規定建 WorkPlus 工單一律先確認，屬做法規則，依歸類判準應於 --apply 時歸入對應 SKILL 後從 MEMORY 移除；`MEMORY.md` 索引多該一行，另有索引描述更新），無機密（redacted=0），無 `_pending-removal.txt`。其餘機器快照未變（10202-DT-007 2026-12-09、10401-DT-010 2026-12-10，10206-DT-016 2026-12-15T15:17:51 96 檔，皆未超過 14 天），既有待確認列仍由 `items/close-check-rumi-item-20261029-135600-b7e2-memory-plan-awaiting-apply.md` 提醒執行 `--apply`。
