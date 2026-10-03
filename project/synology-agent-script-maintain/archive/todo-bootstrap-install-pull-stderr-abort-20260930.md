---
source: STATE.md
source_heading: "2026-09-30 新增記錄：bootstrap-install.ps1 pull 階段 NativeCommandError 復發，根因已在 origin 修復（902e2c9），本機因 clone 落後而重踩舊版 bug"
original_date: 2026-09-30
status: resolved-by-pull
---

## 2026-09-30 新增記錄：bootstrap-install.ps1 pull 階段 NativeCommandError 復發，根因已在 origin 修復（902e2c9），本機因 clone 落後而重踩舊版 bug

**來源**：`C--ClaudeCode` session，使用者以 `/space-install` 指定參數（`-ClonePath`/`-ManifestPath` 覆蓋）執行 `agent-space-rumi` 的 `install/script/bootstrap-install.ps1`。

**現象**：本機 `agent-space-rumi` clone 停在 `918c8b4`（落後 origin 6 個 commit），`sync-status.ps1` 回報 `OUT_OF_DATE`，腳本走到 `OUT_OF_DATE` 分支的 `git -C $ClonePath pull --ff-only 2>&1 | Write-Output` 這一行（當時版本行號約在第 62 行）時，被 PowerShell 5.1 把 git 正常寫到 stderr 的進度訊息（例如 `From ssh://...`）包裝成 terminating `NativeCommandError`，腰斬 pull，未完成 fast-forward。獨立用 `git status`/`git log` 查證確認並非誤報：本機當時確實仍停在 `918c8b4`，尚未到達 `177daac`。

**根因分類**：與個人 MEMORY（`project_agent_space_rumi_bootstrap.md`）已記載的「clone 階段同一 bug」屬同一 bug class——`$ErrorActionPreference = 'Stop'` 疊加 `2>&1 | Write-Output` 把原生 `git` 指令的 stderr 進度輸出誤判成終止性錯誤，導致操作在完成前被中止。這次是在 `pull --ff-only` 呼叫點重現，而非該份記憶原先只記載的 `git clone` 呼叫點。

**關鍵發現：origin 早已修好，只是本機沒拉到**：查證 `agent-space-rumi` commit 歷史，發現 origin 上 commit `902e2c9`（`fix(install): avoid PowerShell stderr-to-terminating-error trap in bootstrap-install.ps1 native git calls`）已經同時修掉 clone 與 pull 兩個呼叫點——改成 `Invoke-GitNative` 輔助函式，不做任何 `2>&1`/輸出擷取，讓兩個串流直接透傳到 console，`$LASTEXITCODE` 維持原生整數，不受 `$ErrorActionPreference` 影響。本機 `918c8b4` 正是**這個修復 commit的前一版**，所以踩到的其實是「舊版程式碼的已知已修復 bug」，不是新的未修復缺陷。

**Workaround（本次實際採用）**：不透過 `bootstrap-install.ps1`，改為直接執行 `git -C "$ClonePath" pull --ff-only`（不帶 `2>&1`），成功 fast-forward 到 `177daac`（連帶拉到 `902e2c9` 這個修復本身）。之後手動比照 `bootstrap-install.ps1` 現行程式碼的呼叫參數（`-ManifestPath`/`-ClonePath`/`-HomeRoot`，`DeployItemScript` 沿用 `agent-framework` 共用的 `deploy-item.ps1`，未修改其邏輯），逐項對 6 個 manifest 項目跑 `-Op check`／必要時 `-Op create`，全數確認 `OK`。

**disposition**：**已由 pull 本身解決，非待修復的開放 bug**——`902e2c9` 這個修復已經在 origin，本機拉到之後同一台機器不會再犯。記錄本項的目的是留下「已知 bug class 在第二個呼叫點（pull）復發過一次」的佐證，供之後若在其他機器/其他尚未同步到 `902e2c9` 之後版本的 clone 上再次撞見時，可以直接判斷「這是舊版已知 bug，先確認本機是否已同步到 `902e2c9` 之後」，不必重新從頭診斷。

**Priority**：Low（根因已修復並已推送到 origin，剩餘風險僅限「其他機器 clone 尚未同步到 `902e2c9`」這個視窗期）。
