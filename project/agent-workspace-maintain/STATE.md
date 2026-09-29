# 現況

## 目的

本檔案是 `agent-workspace-maintain` 專案（維護 `agent-framework` 骨架/治理工具 repo 本身的部署層正確性，
見 `README.md`）的索引檔。專案剛建立、項目不多，暫不拆 `items/*.md`，直接寫在本檔。

## 待辦索引表

| 日期 | 摘要 | 狀態 |
|---|---|---|
| 2026-09-29 | `framework-install`/`framework-verify` manifest 漏收 `execute-division`/`execute-item`；`sync-status.ps1` 兩行預設值過期；兩者皆卡在治理流程本身不可用 | manifest 缺口已解決；收尾回歸 + `sync-status.ps1` 仍擱置（見下 2026-09-30 補充） |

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

## 2026-09-30 補充：manifest 缺口已由另一 session 解決並部署，但留下自測回歸與文件過期，比照原裁示擱置

**來源**：`C--ClaudeCode` session，使用者要求處理上面「現象 1」記錄的問題，重新調查現況後發現。

**現象 1 已解決**：`agent-framework` repo 的 `install-items.json` 已在 commit
`f85149c`（2026-09-29 23:06，作者 `rumilu`，`Co-Authored-By: Claude Sonnet 5`，**已 push 到
origin**）補上 `execute-division`／`execute-item` 兩筆項目（現在共 9 筆：原 6 筆 +
先前已存在但同樣未記載進 `SKILL.md` 說明的 `framework-verify-sessionstart-hook` 第 7 筆 +
這次新增 2 筆）。commit message 說明這是**另一個 session** 為了接續處理「現象 2」
（`sync-status.ps1` 的 governed-asset 修法）才先做的鋪路動作，不是本待辦記錄的原
session 做的。`~/.claude/skills/execute-division`、`~/.claude/skills/execute-item`
兩個 junction 已於同一時間點（commit 後 2 分鐘）建立，指向 `agent-framework` 對應
skill 目錄——已核對確認兩個 skill 現在確實部署在本機。原本「本機已有一筆未 commit 的
staged 修正、來源不明」那句已過期，那筆 staged 修正就是後來變成 `f85149c` 的內容。

**新發現的收尾回歸**：commit `f85149c` 只改了 `install-items.json` 一個檔案（`git show
--stat f85149c` 核對），沒有同步更新兩處文件/測試：
- `skills/framework-lifecycle/SKILL.md` 第 22 行「Current 6 entries」說明字樣過期（原本在
  hook 項目加入時就已經過期，這次更加過期，現在實際是 9 筆）
- `tests/self/manifest-real-entries.ps1` 第 37 行寫死 `Count -ne 7` 的判斷，實際執行已確認
  自測失敗：`FAIL: expected exactly 7 entries, found 9`

順手跑過 `tests/self/` 整批 self-test，額外發現三個失敗，但確認與 `f85149c` 無關、屬既有
問題、不在本待辦範圍（`git show --stat f85149c` 只動了 `install-items.json`，可佐證與這三項
無關）：`asset-set-compliance.ps1`（測試腳本裡寫死了 `C:\Users\someoneelse\` 這個路徑字串
觸發自己的檢查邏輯）、`execute-item-process-compliance.ps1`（缺 `synology-git-backend` slug
等既有內容問題）、`sync-status-not-installed.ps1`（測試前提「clone 路徑不存在」在本機不成立，
屬環境限制導致的假陽性，非真回歸）。這三項純記錄，不併入本待辦處理範圍，避免混記。

**卡點依然存在**：修正 `SKILL.md` 說明行、`manifest-real-entries.ps1` 的寫死筆數，本質上是對
`agent-framework` 的 governed asset（SKILL.md 內容、測試斷言）做修改，依規仍要走
`asset-set` + `execute-division`。`execute-division` 雖然現在已部署本機，但重新核對過，
它 Loading 步驟要求先讀取的「plan 檔案」存放機制，整個 repo（含 `project-run`）仍然只有
「執行完封存到 `08-archive/plans/`」這種事後歸檔語意，沒有「plan 檔案怎麼被建立/存放」的
機制本身——與 2026-09-29 記錄的卡點完全相同，並未解除。「現象 2」（`sync-status.ps1`
預設值過期）狀態不變，另一 session 的 commit message 顯示他們接下來要處理的正是這個，
但截至本次核對尚未看到對應 commit，本待辦不代替他們寫入。

**裁示（2026-09-30）**：現象 1 的核心問題（manifest 缺 2 個 skill）標記**已解決**；其收尾
回歸（SKILL.md 過期說明 + 測試寫死筆數）與現象 2（`sync-status.ps1`）比照 2026-09-29 原裁示，
**繼續擱置**，不做一次性例外繞過；等治理路徑本身的 plan 檔案存放機制解決後，一次透過
`asset-set` + `execute-division` 處理。

**Priority**：Low（manifest 本體已解決，不再阻斷任何本機使用；剩下的自測回歸只影響
`agent-framework` repo 自己的測試綠燈，不影響本機日常使用；`sync-status.ps1` 誤報維持原有
Medium 評估不變）。

**disposition**：現象 1 已解決；收尾回歸與現象 2 擱置待治理路徑缺口解決。
