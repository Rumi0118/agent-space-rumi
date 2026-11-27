# git-bash 沒有可用的 python3，每次要手動接 shim 加 PYTHONHOME

- 建立：2026-11-02（/close-check-rumi Intent 2：不需要 LLM 介入的固定動作）
- 類型：固定動作待腳本化
- Priority：中

## 現象

這台 PC 的 git-bash 裡 `python3`／`python` 不能直接用（Windows Store alias 或找不到 stdlib）。2026-11-02 session 每次跑 framework／agent-space-rumi 的 Python 腳本（`archive_item.py`、`check_state_items_consistency.py`、local-queue 的 `cut-task.py` 等）都要先手動組這段：

```
P=/c/tmp/lq1102/py; export PYTHONHOME=$(cygpath -m /c/Users/User/AppData/Local/Programs/Python/Python313) PATH="$P:$PATH" PYTHONUTF8=1 MSYS_NO_PATHCONV=1
```

其中 `/c/tmp/lq1102/py` 是臨時做的 `python3` shim 目錄；腳本路徑還必須寫成 `C:/tmp/...`（寫 `/c/tmp/...` 在 `MSYS_NO_PATHCONV=1` 下變成 `C:\c\tmp` 找不到檔），並加 `</dev/null`。

## 建議下一步

做成固定入口（例如 `synology-agent-script` 的一個 action 或 `~/.claude` 下的 `py3` wrapper），自動找 Python313、設 PYTHONHOME／PYTHONUTF8，轉換 `/c/...` 腳本路徑後執行；是否動手、放哪個 asset，由使用者另行裁示（本項只記錄這個固定動作存在）。

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-gitbash-python3-shim-pythonhome-20261102.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-gitbash-python3-shim-pythonhome-20261102-split | `delegate/todo-gitbash-python3-shim-pythonhome-20261102-split/out/` | 待回收 |

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-gitbash-python3-shim-pythonhome-20261102-split
- 回收前不要自行製作
