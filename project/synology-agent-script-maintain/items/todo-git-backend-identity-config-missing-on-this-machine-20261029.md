# 這台機器沒有 synology-git-backend 的 `%APPDATA%\synology-git-backend\config.json`，每次呼叫都要手帶 host／port／key

## 現象

2026-10-29（本機 `C:\Users\Synology`）不帶 `-RemoteHost`／`-Port`／`-SshKey` 呼叫 `synology-git-backend.ps1` 時，失敗並顯示 `Identity config not found: C:\Users\Synology\AppData\Roaming\synology-git-backend\config.json`（v2.16.0 起的 identity-defaults 行為）。session 因此必須手動補 `-RemoteHost rumi725p.synology.me -Port 23231 -SshUser root -SshKey <home>\.ssh\id_ed25519`，且這組值要靠 MEMORY／全域 CLAUDE.md 記憶。每個新 session 都會重複這個摸索。

## 為什麼是固定動作

建立 `config.json`（欄位 `remoteHost`／`port`／`sshUser`／`sshKey`）是不需要 LLM 判斷的機械動作，且值已在使用者全域指引中明載；缺的是「在每台機器上自動建好」的機制（例如 `/space-install` 的 bootstrap 或 `type: skill-setup` 項目），而不是這一台手動建一次。

## 建議下一步

由 `synology-git-backend` 的安裝流程（`/space-install` 的 `bootstrap-install.ps1` 或 manifest 的 skill-setup 項目）在缺 config 時產生它（值取 install 的已知 relay identity，不含私鑰內容），`sync-status`／verify 加一道 `config.json` 存在檢查，並更新 `reference_synology_git_backend_tool` 說明預設來源。範圍：`synology-git-backend`／`space-install`。

## 機制連結（2026-11-27，/auto-project-run review-3）

- 相關：[close-check-rumi-item-20261103-032900-7c1e](close-check-rumi-item-20261103-032900-7c1e-mirror-remote-project-for-list-runnable-and-backend-config.md)（同屬本機 backend config 缺漏）。

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-git-backend-identity-config-missing-on-this-machine-20261029.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-git-backend-identity-config-missing-on-this-machine-20261029-split | `delegate/todo-git-backend-identity-config-missing-on-this-machine-20261029-split/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-7）

# 第 1 段：這台機器有 synology-git-backend 的 config.json，呼叫不必手帶 host／port／key

- 目標：這台機器有 synology-git-backend 的 config.json，呼叫不必手帶 host／port／key。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：依本項「建議下一步」補 `%APPDATA%\synology-git-backend\config.json` 的產生方式（安裝時建立或缺檔時明確報錯並說明怎麼補）；併入的 7c1e config 那半一起處理。
- 本輪授權：使用者 2026-11-27 AskUserQuestion 回答「全部授權本輪改並發布（建議）」。
- 已裁決：
  - 使用者 2026-11-27 AskUserQuestion 回答「拆開各歸各位（建議）」。

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-git-backend-identity-config-missing-on-this-machine-20261029-split
- 回收前不要自行製作

## 併入（2026-11-27，/auto-project-run review-7）

- 自 `close-check-rumi-item-20261103-032900-7c1e-...` 拆入「本機 synology-git-backend 沒有 config.json」這半，與本項同一件事；另一半（遠端專案鏡像到本機才能跑 list_runnable）移往 space-install。
- 使用者 2026-11-27 AskUserQuestion 回答「拆開各歸各位（建議）」。
