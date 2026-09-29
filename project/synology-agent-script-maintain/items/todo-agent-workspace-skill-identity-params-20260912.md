---
source: STATE.md
source_heading: "2026-09-12 新增待辦：`synology-agent-workspace` skill 尚未包住 `synology-git-backend` 的 read/write/status/publish 動作，仍需每次手動重複 5 個身分參數"
original_date: 2026-09-12
status: todo
---

## 2026-09-12 新增待辦：`synology-agent-workspace` skill 尚未包住 `synology-git-backend` 的 read/write/status/publish 動作，仍需每次手動重複 5 個身分參數

**來源**：`C--ClaudeCode` session，`/close-session-check` 收尾檢查（Intent 2：token-saving opportunities），使用者指示記錄到本專案。

**現象**：本 session 對 `synology-git-backend.ps1` 連續執行 4 次操作（read baseline / write / status / publish），每次都要手動重複打完整的 5 個身分參數（`-RemoteHost -Port -SshUser -SshKey -RemoteRoot`），即使 `synology-agent-workspace` 的 `config.json`（`C:\Users\User\AppData\Roaming\synology-agent-workspace\config.json`）已經存好這些預設值（`remoteHost`/`port`/`sshUser`/`sshKey`/`remoteRoot`，同檔內也記著 `synologyGitBackendPath`）。目前呼叫端（本 session）是直接呼叫 `synology-git-backend.ps1`，未透過任何會自動代入這些設定值的 wrapper。

**待辦動作**：確認 `[[synology-agent-workspace]]` skill 目前的 dispatch 範圍是否已涵蓋 `synology-git-backend` 的 `read`/`write`/`status`/`publish` 等一般性 action（而不只是 skill 安裝／`skills-*` 相關用途）；若尚未支援，評估是否該補一層 passthrough（呼叫端只需給 action 名稱＋該 action 特有參數，身分參數自動從 `config.json` 讀取代入），取代目前每次呼叫都要重打 5 個身分參數的模式。

**判斷路徑**：這是重複工具呼叫形狀固化候選，應走 `delegation-enhance` 做 Six Dimensions 稽核（頻率、變異度、風險、現有覆蓋、ROI），確認值得固化後再走 `delegation-maintenance` 實際新增，不要跳過稽核直接寫死。

**disposition**：待評估（是否固化需 Six Dimensions 稽核裁決，非本次記錄動作本身能決定）。

**Priority**：Low-Medium（純屬效率優化，非阻斷性缺陷；但本 session 內短短數次操作即重複踩此模式，長期發生頻率可觀）。

---

