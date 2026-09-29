---
source: STATE.md
source_heading: "架構決策（2026-09-02，已裁決、待執行）"
original_date: 2026-09-02
status: done
disposition_note: 決策記錄；後續章節確認已執行
---

## 架構決策（2026-09-02，已裁決、待執行）

**背景**：2026-09-02 一輪除錯（execute-item pretooluse-guard 確認 + push 卡在 `synology-git-backend` remote-lock bug）過程中，逐一讀了 `synology-git-tools.ps1` 的 dispatch 實作，發現它的 `git-*`/`todo-*`/`skills-*`/`memory-*` 四組 action 分屬四種完全不同的實作路徑（純 passthrough 給 backend／shell out 給 `todo-sync.ps1`／shell out 給 `skills-manager.ps1`／純本機檔案操作、外加 `skills-delete` 自己手刻一段繞過 backend 保護機制的 raw ssh），邊界混亂到這次除錯本身就多繞了好幾輪。使用者裁示：**不要維護 3-4 個小 skill，只要「本地一個、線上一個」兩包**。

**最終形狀（兩包）**：

1. **`synology-git-backend`（線上／remote 那包，範圍不變）**——唯一允許碰 `/home/jenkins/claude-skills` remote repo git 層的入口：`read`/`write`/`list`/`publish`/`push-files`/`status`/`remove`/`archive-plan`/`revert-and-sync`/`rev-parse`/`diff-paths`/`find`/`grep`，含 remote-lock／taxonomy／baseline 三層保護。這包已經存在、範圍已經對，不用重拉。

2. **`synology-agent-workspace`（本地那包，新名字，取代 `synology-git-tools`）**——使用者已選定此名稱（另一個候選「沿用 synology-git-tools 不改名」已否決，因為名字帶 git 字樣會持續跟 backend 混淆）。範圍：
   - 吸收 `todo-*`（六個 action，業務邏輯直接內建，不再 shell out 給 `todo-sync.ps1`——見下方既有「把 todo 業務邏輯搬進 synology-git-tools」條目，目的地隨改名同步變成本資產，內容與模型決策照舊未變）
   - 吸收 `skills-*`（index／Junction 管理，直接內建或視情況繼續委派 `skills-manager.ps1`，但 **`skills-delete` 必須改掉**——目前它自己手刻 `ssh ... git rm/commit/push`，繞過 `synology-git-backend` 的 remote-lock／taxonomy／baseline 三層保護，是整個生態系唯一真正「重新發明輪子且少了安全機制」的地方，必須改成呼叫 `synology-git-backend` 的 `write`+`publish`/`push-files`）
   - 吸收 `memory-*`（純本機 `~/.claude/projects/*/memory/` 操作，不變）
   - **不再有 `git-*` action 群組**：這 6 個 action 對 backend 是 1:1 passthrough、零加值，直接刪除；agent 要做原始 git I/O 一律直接呼叫 `synology-git-backend`，不透過本資產轉一手

**與既有條目的關聯（執行時要一併處理，不要各自為政）**：
- 下方「把 todo 業務邏輯搬進 `synology-git-tools`」條目：目的地改成 `synology-agent-workspace`，內容（模型決策、六個 action 落差表）不變，照舊先解決 Id vs `-Match` 關鍵字模型的決策才能真正搬。
- 下方「06-utils/claude-tools/ 三個舊 CLI SKILL 退役（script-steward / skills-manager / todo-sync）」：`synology-agent-workspace` 把 todo-*/skills-* 業務邏輯真正內建之後，這三個舊 CLI 才具備「可安全退役」的前提；順序是先建新資產、驗證 action 對等後，再走這條的封存步驟。
- `01-intro/2. repo-clone` 的 Junction 安裝規則會受影響：`synology-git-tools` 改名為 `synology-agent-workspace` 屬於「新資產」而非原地編輯，需要 `git mv` 搬遠端目錄、舊 Junction 移除、新 Junction 建立——**且要考慮所有已建過舊 Junction 的機器**，不是只改這台。執行前要先確認有哪些機器已裝過 `synology-git-tools` 的 Junction（目前至少本機一台）。

**執行方式**：整包跨多個 governed asset（新建 `synology-agent-workspace`、封存 `synology-git-tools`、修改 `01-intro/2. repo-clone`），走 `/asset-set` + `/execute-division`，不要原地 Edit。**本輪只記錄裁決方向，尚未執行**——使用者 2026-09-02 明確選擇「先記錄，下次再正式執行」。

---

