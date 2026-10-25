# 2026-10-09 收尾：agent-workspace 待辦殘項、本機暫存目錄已移 .trash、他 session 的 agent-framework commit 已代為 push

## 現象
1. 本 session 處理 `agent-workspace-maintain`（見 `agent-workspace/asset-maintain/agent-workspace-maintain/STATE.md`）後，下列事項仍未做：`todo-background-git-pull-usage-readme`、`todo-cowork-hook-mirror-command` 兩個相關待辦尚未重驗／處理；`/project-run` 的提示文字尚未追加到該專案 `USER-PROMPT.md`（SKILL Completion 步驟 6，使用者未回覆是否追加）。
2. 新發現並已建待辦（agent-workspace-maintain）：`todo-framework-commands-stale-background-git-pull-ref`（Tier 1）、`todo-synology-git-backend-legacy-copy-retire`、`todo-sgb-version-check-hook-always-failopen`；並在 `project-running-maintain` 建 `todo-tier23-self-authored-contract-qa-gap`。
3. NAS 端 `agent-framework` 有另一 session 已 commit 但未 push 的 `4969dee`（gate skill）；已確認為完整 commit（非未提交 WIP）並代為 push，本機 clone `ff-only` 對齊，`/framework-install` 補建 gate-skill junction 與四個 gate 命令、覆蓋三個過時命令檔（project-run／framework-verify／framework-install），35 項部署全 OK。
4. 本機 `C:\ClaudeCode` 內本 session 產生的 `awm-check-7469`、`awm-check2-7722`、`prm-check-7530` 已移到 `C:\ClaudeCode	mp\.trash61009\`（rm 被 hook 攔截）。該目錄日後清理待使用者確認。
重驗方式：`ls C:\ClaudeCode	mp\.trash61009`；`ssh ... "ls /home/jenkins/agent-workspace/asset-maintain/agent-workspace-maintain/items | grep -c ."`。

## 為什麼 agent 不能直接處理
1. 兩個舊待辦需逐項重驗並以獨立 QA 結案，且 USER-PROMPT 追加需使用者同意；本輪使用者已關閉視窗。
2. 三個新待辦涉及共享治理檔（Tier 1）或本機 allow rule／memory，需使用者裁示。
4. 刪除 .trash 內容需使用者確認不再需要。

## 建議下一步
1. 下一輪 `/project-run agent-workspace-maintain` 優先處理兩個舊待辦（沿用 `todo-background-git-pull-followups` 的重做流程：先寫 Contract、再調查、獨立 QA）。
2. 處理 `todo-synology-git-backend-legacy-copy-retire` 時同步修 memory 與 `settings.local.json:4` 的 allow rule。
3. `.trash/20261009` 確認後再清。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: command not allowed
manual: needs ssh
```

## 本地佇列

（2026-10-25 /auto-project-run 加入）

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/close-check-rumi/items/close-check-rumi-item-20261009-063000-d8a2-gate-skill-installed-and-leftover-followups.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ccr-cls-d8a2 | delegate/ccr-cls-d8a2/out/classify.tsv | 待回收 |

## State Tracker

- 2026-10-25：分類 task `ccr-cls-d8a2` 已上本地佇列，回收前不要自行製作。
