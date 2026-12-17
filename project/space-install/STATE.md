# STATE

## 目前進度

- 2026-09-30：完成一輪 `/space-verify` -> `/space-install`（撞 `DIRTY` -> 判斷並 commit -> 撞分支
  分歧 + `bootstrap-install.ps1` 真 bug -> 修復 -> `RESULT: OK`）-> 透過 `synology-git-backend`
  `push-files` 發布到 `rumi725p`。過程中的問題與結論見
  `archive/20260930-space-verify-install-publish-session.md`（`sync-status.ps1` 的
  `OUT_OF_DATE` 語意、`Invoke-GitNative` stdout 污染 bug 與修復、`push-files` 不保留本機 commit
  邊界導致歷史分岔的架構本質）。

## 待辦

| 項目 | 狀態 |
|---|---|
| [space-install STATE.md does not register archive/20260930-space-verify-install-publish-session.md](items/todo-space-install-orphaned-archive-session-20261022.md) | pending（2026-10-27 自 synology-agent-script-maintain 移入（/auto-project-run 範疇檢查）） |
| [`/close-check-rumi` 步驟 3／4 的 verify 每次都要臨時組腳本](items/todo-close-check-verify-one-shot-script-20261019.md) | pending（2026-10-27 自 synology-agent-script-maintain 移入（/auto-project-run 範疇檢查）） |
| [以 manifest 逐項跑 `deploy-item.ps1 -Op check` 並對 MISMATCH 自動 create 的固定動作包成 script](items/todo-check-all-items-wrapper-20261008.md) | pending（2026-10-27 自 synology-agent-script-maintain 移入（/auto-project-run 範疇檢查，使用者裁示）） |
| [archive_item.py 的 --rename 只改連結路徑、不改連結標籤文字，改名後 STATE.md 標籤仍是舊名（缺口，待審）](items/todo-archive-item-rename-does-not-rewrite-link-labels.md) | pending（2026-10-27 自 agent-workspace project-running-maintain 移入（/auto-project-run 範疇檢查）） |
| [archive_item.py 只認一種已完成表頭，本專案封存直接中斷（機制）](items/todo-auto-project-run-archive-item-assumes-one-state-layout.md) | pending（2026-10-27 自 agent-workspace project-running-maintain 移入（/auto-project-run 範疇檢查）） |
| [/auto-project-run 盤點沒有接手 BLOCKED 的 item](items/todo-auto-project-run-pick-up-blocked.md) | pending（2026-10-27 自 agent-workspace project-running-maintain 移入（/auto-project-run 範疇檢查）） |
| [/auto-project-run 指令檔步驟 4 的分類格式已過時](items/todo-auto-project-run-step4-classify-format-outdated.md) | pending（2026-10-27 自 agent-workspace project-running-maintain 移入（/auto-project-run 範疇檢查）） |
| [/auto-project-run 步驟 4 批次產生本地 AI 分類 task 並上佇列的固定機械步驟](items/todo-local-classify-task-batch-generator-20261028.md) | pending（2026-10-28 自 synology-agent-script-maintain 移入（/auto-project-run 負責範圍檢查，使用者裁示）） |
| [archive_item.py 不接受非 `todo-` 前綴的 item（close-check-rumi-item-* 等）](items/todo-archive-item-non-todo-prefix-items-20261028.md) | pending（2026-10-29 自 synology-agent-script-maintain 移入（/auto-project-run 負責範圍檢查，依 README 範圍 2026-10-28 使用者裁示）） |
| [/auto-project-run 產出的 /project-run prompt 太長，內容應記回 item](items/todo-auto-project-run-prompt-too-long-record-into-item-20261029.md) | pending（2026-10-29 使用者指示） |
| [/auto-project-run 的機械步驟做成腳本（盤點清單＋封存）](items/todo-auto-project-run-step-scripts.md) | pending（2026-10-29 自 agent-workspace token-saving 移入（/auto-project-run 負責範圍檢查，依 README 範圍 2026-10-28 使用者裁示）） |
| [/auto-project-run 步驟 1 改由本地 AI 先把 items 濃縮成摘要表（只承接摘要／分批／合併與改 command；ts-1 那半留在 token-saving）](items/todo-auto-project-run-local-ai-item-digest.md) | pending（2026-10-29 自 agent-workspace token-saving 移入（/auto-project-run 負責範圍檢查，使用者裁示拆開處理）） |
| [auto-project-run 的 SKILL.md「Provenance and limits」字句已過時](items/todo-auto-project-run-skill-provenance-wording-stale.md) | pending（2026-10-29 自 agent-workspace token-saving 移入（/auto-project-run 負責範圍檢查，依 README 範圍 2026-10-28 使用者裁示）） |
| [archive_item.py 封存時連帶刪掉「說明欄連到該 item」的已完成列](items/todo-archive-item-removes-completed-row-mentioning-item-20261031.md) | pending（2026-10-31 自 agent-workspace token-saving 移入（/auto-project-run 範疇檢查）） |
| [/auto-project-run run 模式沒寫 Contract、沒跑 gate-qa 就在 agent-framework／agent-knowledge 本機 commit，留下未 push 的 commit 擋住 /framework-install（agent-workspace-maintain review 發現）](items/todo-auto-project-run-run-mode-skips-contract-gate-20261029.md) | pending（2026-11-27 自 synology-agent-script-maintain 移入（/auto-project-run 範疇檢查）） |
| [把待裁決條目寫進 item 的 `## 待裁決` 段是固定動作，應做成 auto-project-run 腳本](items/close-check-rumi-item-20261103-101600-9a2f-script-insert-ruling-entry-into-item-pending-section.md) | pending（2026-11-27 自 synology-agent-script-maintain 移入（/auto-project-run 範疇檢查）） |
| [遠端專案要鏡像到本機才能跑 list_runnable.py](items/close-check-rumi-item-20261103-032900-7c1e-mirror-remote-project-for-list-runnable-and-backend-config.md) | pending（2026-11-27 自 synology-agent-script-maintain 移入（/auto-project-run 範疇檢查）） |
| [基準線紅：agent-framework 的 skills/local-queue/README.md:30 提到個人指令 /auto-project-run，使 self-test-framework-no-personal-command 紅](items/todo-baseline-red-local-queue-readme-auto-project-run-20261204.md) | pending（2026-12-04 使用者指示：auto-project-run 屬個人使用，歸 space-install；原開在 agent-workspace-maintain，已移入） |
| [auto-project-run：補回 split-all 判定與 list_runnable.classify() 的交叉比對自測（原放在 agent-framework，已移出）](items/close-check-rumi-item-20261204-131700-d4e9-auto-project-run-classify-vs-split-all-cross-check.md) | pending（2026-12-04 /close-check-rumi 收尾；agent-framework f103777 移出個人交叉比對後個人側無對應自測） |
| [新 session 一再讀不到 git.synology.inc 的 repo、不會用 synology-git-backend（含部署的 backend SKILL.md frontmatter 被指令輸出污染）](items/todo-space-install-sgb-cannot-read-git-synology-inc-repo-20261208.md) | pending（2026-12-08 使用者指示：在 space-install 時解決，目標是不再發生） |
| [本機 MEMORY 需要留存的部分全部轉成 SKILL，讓多台電腦行為一致（個人項目）](items/todo-memory-to-skill-convergence-20261211.md) | pending（2026-12-11 使用者指示：先記錄，之後再考慮怎麼處理） |
| [/auto-project-run 拿掉 --run 與 review 模式，改成「從專案挑一項 item 執行」](items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/item.md) | pending（2026-12-16 使用者指示，用 /project-run 執行） |

若待辦項目變多、或單一項目內容變長，改把該項目移到 `items/`（見 `items/README.md`），這裡只留索引。

## 已完成

| 項目 | 狀態 |
|---|---|
| [/auto-project-run run 模式還沒到 RUNNABLE-COUNT 0 就結束回合（機制）](archive/done-auto-project-run-run-mode-stop-guard-hook-20261109.md) | done（2026-11-09，局外 QA＋SIMPLY PASS；`ensure-hooks.ps1 -Check` REGISTERED） |
| [/auto-project-run run 模式的待裁決沒有要求附「已試」與「出處」（機制）](archive/done-auto-project-run-pending-ruling-needs-tried-and-source-20261102.md) | done（2026-11-02，SIMPLY PASS；使用者裁示以 /simply-check 代替 gate-qa） |
| [/auto-project-run 撤下本地佇列的標記沒有失效條件，BLOCKED task 不再上佇列（機制）](archive/done-auto-project-run-queue-withdraw-only-for-current-run-20261030/item.md) | done（2026-10-31，gate-qa PASS round 1） |
| [w/install/manifest/install-items.json 只出現在本機鏡像、不在上游](items/close-check-rumi-item-20261029-140006-a1c6-install-items-json-only-in-mirror.md) | pending（2026-12-01 自 close-check-rumi 移入（範疇檢查）） |
| [部署層 skills/initiative 是手動建立的 junction，不在任何 manifest](items/close-check-rumi-item-20261128-200700-e15a-initiative-junction-not-in-manifest.md) | pending（2026-12-01 自 close-check-rumi 移入（範疇檢查）） |
| [items/ 說明（README）](items/README.md) | 說明檔（2026-12-04 /close-check-rumi 補列，供一致性腳本通過）|
| [archive/ 說明（README）](archive/README.md) | 說明檔（2026-12-04 補列）|
| [20260930 space-verify／install／publish session 封存](archive/20260930-space-verify-install-publish-session.md) | 已封存（2026-12-04 補列；見 items/todo-space-install-orphaned-archive-session）|

## Blockers

- （尚無）
