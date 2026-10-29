---
name: project-agent-space-rumi-bootstrap
description: 新 repo agent-space-rumi（2026-09-29/30 建立）專門解決全新機器 bootstrap 的雞生蛋問題，含已知 bootstrap-install.ps1 clone 階段 bug 與 workaround
metadata:
  node_type: memory
  type: project
  originSessionId: e9ca90ef-d191-4429-be05-2638fdf0b1a1
  modified: 2026-09-30T04:29:34.001Z
---

`/home/jenkins/agent-space-rumi`（遠端 `git.synology.inc/rumilu/agent-space-rumi`，經 [[reference_synology_git_connection]] 同一台 Jenkins 中介主機存取）是繼 agent-framework/agent-knowledge/agent-workspace 三分之後、2026-09-29~30 新建的第四個獨立 repo，專門處理「全新機器上 `/space-install` 等指令還沒被部署、沒辦法用一般 framework-lifecycle 手動流程」的雞生蛋情境。

結構：
- `install/script/bootstrap-install.ps1` — 單一 idempotent 入口，內部呼叫 agent-framework 的共用 `sync-status.ps1`/`deploy-item.ps1`（不重複邏輯），自動 clone-or-check-sync-status，再逐項 check/create manifest 項目
- `install/manifest/install-items.json` — 5 個項目：`synology-git-backend`/`synology-agent-script`/`permission-lifecycle`（type: skill，junction 到 `~/.claude/skills/<id>`）、`space-verify`/`space-install`（type: command，複製到 `~/.claude/commands/<id>.md`）
- `install/space-install.md`、`install/space-verify.md` — 對應 `/space-install`、`/space-verify` 這兩個 slash command 的說明文件

**已知 bug（2026-09-30 於全新機器實測發現，兩個不同路徑各重現一次）**：`bootstrap-install.ps1` 的 clone 分支 `git clone -b $Branch $RemoteUrl $ClonePath 2>&1 | Write-Output` 搭配腳本頂端 `$ErrorActionPreference = 'Stop'`，會把 git clone 寫到 stderr 的正常進度訊息（如 `Cloning into '...'...`）當成 terminating error，導致 clone 在寫完 objects 前就被中止，留下空殼 `.git/`。這正好是腳本文件宣稱要涵蓋的「全新機器」情境，代表任何人第一次照文件跑都會卡住。

**Workaround**：在腳本自動 clone 之前，手動執行不含 `2>&1`/`Stop` 陷阱的等價指令 `git clone -b master ssh://root@rumi725p.synology.me:23231/home/jenkins/agent-space-rumi <ClonePath>`（`GIT_SSH_COMMAND` 若要指定 identity file，路徑要用正斜線 `C:/Users/...`，單引號字串裡的反斜線在 git-bash 呼叫的 sh 裡會被吃掉）。ClonePath 一旦已存在，`bootstrap-install.ps1` 會改走 sync-status 分支，不會再踩到這個 bug。

**Why**：這個 bug 尚未回報/修正到 repo 本身（本次任務只做到本機安裝成功，沒有回頭改 `bootstrap-install.ps1`），且 `/wiki-save` 技能在同一個 session 內、`skills/wiki-save` junction 剛透過這次安裝建立後，Skill 工具當下呼叫不到（`Unknown skill: wiki-save`）——需要新 session 才會刷新可用技能清單，所以這次先記錄在個人 memory，未寫入公司 wiki。

**How to apply**：
- 下次任何人（或我）在新機器跑 `/space-install`／`bootstrap-install.ps1` 卡在 clone 階段報 `NativeCommandError`/`RemoteException` 時，直接套用上面的 workaround，不用重新診斷。
- 若之後有機會進 agent-space-rumi repo 改代碼，這個 clone-stage bug 值得順手修掉（拿掉 `2>&1` 合併，或呼叫 git clone 前把 `$ErrorActionPreference` 暫時設回 `Continue`）。
- 下次 session 若 `wiki-save` 技能可用了，應該把這個 bug caveat 正式寫進公司 wiki（依 framework-lifecycle SKILL 的 Completion 步驟 5 規定），這則記憶屆時可以標記為已轉正、或保留做本機端 cross-reference。
