# 現況

## 目的

本檔案是 `agent-workspace-maintain` 專案（維護 `agent-framework` 骨架/治理工具 repo 本身的部署層正確性，
見 `README.md`）的索引檔。專案剛建立、項目不多，暫不拆 `items/*.md`，直接寫在本檔。

## 待辦索引表

| 日期 | 摘要 | 狀態 |
|---|---|---|
| 2026-09-29 | `framework-install`/`framework-verify` manifest 漏收 `execute-division`/`execute-item`；`sync-status.ps1` 兩行預設值過期；兩者皆卡在治理流程本身不可用 | 擱置待處理（見下） |

## 2026-09-29 新增待辦：manifest 漏掉 execute-division/execute-item + sync-status.ps1 預設值過期，兩者皆卡在治理流程本身不可用

**來源**：`C--ClaudeCode` session，使用者在嘗試依規走 `asset-set` + `execute-division` 修 `sync-status.ps1`
的兩行預設值時，發現治理流程本身卡住，要求記錄現況並先擱置。

**現象 1 — manifest 漏收兩個 skill**：`agent-framework` repo（`C:\Users\Synology\.claude\agent-framework`，
remote `ssh://root@rumi725p.synology.me:23231/home/jenkins/agent-framework`）的
`skills/framework-lifecycle/manifest/install-items.json` 未收錄 `execute-division`、`execute-item`
這兩個實際存在於 `skills/` 底下的 skill，導致 `/framework-verify` 的部署層檢查、`/framework-install`
的安裝都不會涵蓋它們——這兩個 skill 因此也沒有部署到本機 `~/.claude/skills/`（不是有意保留，是
manifest 本身的缺口）。
本機已有一筆**未 commit** 的 staged 修正（`git diff --cached` 顯示已加上這兩筆項目），來源不明
（可能是先前某個 session 的未完成嘗試），目前原封不動留在 working tree，未動它。

**現象 2 — sync-status.ps1 預設值過期**：`skills/framework-lifecycle/script/sync-status.ps1` 的
`$RemoteUrl` 參數預設值寫死為 `git@git.synology.inc:snq/agent-framework.git`，但本機 clone 實際的
`origin` 是 `ssh://root@rumi725p.synology.me:23231/home/jenkins/agent-framework`——兩者不一致，
`git ls-remote $RemoteUrl` 打錯位址失敗，導致固定回報 `UNREACHABLE`（SessionStart hook 每次都印
`sync=UNREACHABLE -- clone/remote drift`）。修法是把該行預設值改成實際 origin（另外可能也要核對
`$ClonePath`/`$Branch` 兩個參數是否也需要一併更新，未逐一確認）。

**卡點**：以上兩項照規矩都該走 `asset-set` + `execute-division`（governed asset 修改），但：
- `execute-division`/`execute-item` 本身就是「該部署但沒部署」的那組 skill（正是現象 1 的內容，
  形成循環依賴——要用 execute-division 去修「execute-division 沒被部署」這件事）
- 即使部署了，`execute-division` 的 Loading 步驟依規要先讀取一份「plan 檔案」，而 plan 檔案的存放
  機制本身目前整組不存在——使用者指出此缺口已記錄在另一個「`project-running-maintain`」專案的
  新項目（本 session 未獨立核對該專案是否存在於目前可存取的 repo 範圍內，待後續確認）

**裁示（2026-09-29）**：兩項修法（manifest 補項目、`sync-status.ps1` 改預設值）均先**擱置**，不做
任何一次性例外繞過，一併記進本待辦；等治理路徑本身的兩個缺口（execute-division 本機部署、plan
檔案存放機制）解決後再處理。**不要**因為這是「兩行小改動」「低風險」就跳過 governed asset 的治理
流程直接動手改。

**Priority**：Medium（不阻斷日常使用——`sync-status.ps1` 誤報只影響 `/framework-verify` 的同步狀態
顯示，manifest 缺口只影響這兩個尚未在本機日常使用的 skill）。

**disposition**：擱置待治理路徑缺口解決。
