# 遠端專案無法直接跑 list_runnable.py，需要鏡像腳本；本機 synology-git-backend 沒有 config.json

## 現象

- 2026-11-03 在 Windows 本機執行 `/auto-project-run /home/jenkins/agent-workspace/asset-maintain/asset-maintenance --run`。`list_runnable.py` 只讀本機檔案，專案本體在 NAS，本機沒有 clone，只能逐檔 `read` 到 `C:\tmp\amaint-run\` 再跑。
- `synology-git-backend.ps1` 沒帶 `-SshKey` 時回報 `Identity config not found`，因為 `%APPDATA%\synology-git-backend\config.json` 不存在；每次呼叫都得手動補 `-SshKey C:/Users/rumilu/.ssh/id_ed25519`（反斜線路徑會被吃掉，要用正斜線）。
- 本機鏡像目錄 `C:\tmp\amaint-run\` 是 scratch，已無用。

```reverify
manual: local path not portable
```

## 為什麼 agent 不能直接處理

- 這兩件都不需要 LLM 判斷，是固定動作：寫一支唯讀鏡像腳本（遠端專案的 STATE.md 與 items 拉到暫存目錄後跑 `list_runnable.py`），並在每台機器補 backend 的 `config.json`。
- 但 `config.json` 屬機器專屬設定，欄位值（host、port、user、key）要依該機器填，收尾沒有人可確認；腳本設計（放哪個 skill、與 `synology-agent-script` 的分工）需要依 SPEC 另行裁示。

## 建議下一步

1. 在 `synology-agent-script` 加唯讀 action（例如 `project-mirror`），輸入 NAS 專案路徑，輸出到暫存目錄並印出路徑，供 `list_runnable.py` 使用。
2. 部署流程補一步：若 `%APPDATA%\synology-git-backend\config.json` 不存在，依 `identity-defaults.ps1` 欄位建立範本並提示填值。
3. 文件註明 `-SshKey` 要用正斜線路徑。

## 機制連結（2026-11-27，/auto-project-run review-3）

- 相關：[todo-git-backend-identity-config-missing-on-this-machine-20261029](todo-git-backend-identity-config-missing-on-this-machine-20261029.md)。

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/close-check-rumi-item-20261103-032900-7c1e-mirror-remote-project-for-list-runnable-and-backend-config.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| close-check-rumi-item-20261103-032900-7c1e-mirror-remote-project-for-list-runnable-and-backend-config-split | `delegate/close-check-rumi-item-20261103-032900-7c1e-mirror-remote-project-for-list-runnable-and-backend-config-split/out/` | 待回收 |

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 close-check-rumi-item-20261103-032900-7c1e-mirror-remote-project-for-list-runnable-and-backend-config-split
- 回收前不要自行製作

## 範疇移出（2026-11-27）

- 原專案：/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain
- 判定依據：「本機 backend 沒有 config.json」這半已併入本專案 `todo-git-backend-identity-config-missing-on-this-machine-20261029`；剩下「遠端專案要鏡像到本機才能跑 list_runnable.py」屬 /auto-project-run（space-install README 明列由它負責）。
- 移往：/home/jenkins/agent-space-rumi/project/space-install
- 使用者 2026-11-27 AskUserQuestion 回答「拆開各歸各位（建議）」。
