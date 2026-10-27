---
source: STATE.md
source_heading: "2026-09-11 新增待辦：basehash-guard「write 被拒：no baseline」修法建議寫成標準操作說明或 helper script"
original_date: 2026-09-11
status: todo
---

## 2026-09-11 新增待辦：basehash-guard「write 被拒：no baseline」修法建議寫成標準操作說明或 helper script

**來源**：`C--ClaudeCode` session，`/close-session-check` 收尾檢查（Intent 2：token-saving opportunities），使用者指示記錄到本專案。

**現象**：`synology-git-backend` 的 baseline-guard（`.basehash` sidecar）在本機 basehash 與遠端最新內容不一致時會拒絕 `write`（`write 被拒：no baseline` 或 baseline mismatch 類錯誤）。本 session 內至少重演一次，且據壓縮前摘要指出壓縮前也發生多次，每次都靠人工現場重建同一套修法序列：

1. 備份已編輯的內容（另存一份）。
2. 用 `-Action read` 重新讀取遠端最新內容，覆蓋本機檔案並重置本機 basehash 基準。
3. 把步驟 1 備份的已編輯內容還原回本機檔案（basehash sidecar 仍指向步驟 2 剛刷新的基準，不受還原動作影響）。
4. 重試 `-Action write`，這次因 basehash 已對齊而能成功寫入。

**建議方向**：把這段修法寫成 `synology-git-backend` SKILL.md 的一段標準操作說明（README 或 SKILL.md 的「常見錯誤與修法」段落），或進一步固化成一支 helper script（例如 `script/write-with-rebase.ps1`，內部自動執行「read 刷新 baseline → 還原編輯內容 → 重試 write」，遇到 baseline mismatch 時自動觸發一次而非要求呼叫端手動重建整個序列），取代每次臨場重建。

**判斷路徑**：與上方「`.ps1` 一次性 driver 呼叫模式」待辦同屬「重複工具呼叫形狀固化候選」，應走 `delegation-enhance` 做 Six Dimensions 稽核（頻率、變異度、風險、現有覆蓋、ROI），確認值得固化後再走 `delegation-maintenance` 實際新增，兩者可排入同一輪稽核一併評估，不需分兩次個別稽核。

**disposition**：待評估（是否固化需 Six Dimensions 稽核裁決，非本次記錄動作本身能決定）。

**Priority**：Low-Medium（純屬效率優化，非事故性缺陷；但 baseline mismatch 修法重演頻率已達多次，長期發生頻率可觀）。

**2026-10-06 補充（新發現：`git-sync-upload-ahead` 這個新 action 本身結構性必定撞上同一道 guard，非單次 mismatch）**：

本次 `/project-run` 盤點歸檔 4 項已解決待辦＋修復 STATE.md 索引缺口後，呼叫
`synology-agent-script.ps1 -Action git-sync-upload-ahead`（對 `agent-space-rumi`，`-Force`
開關也試過，結果相同）上傳本機領先的 1 個內容 commit，兩次都被 backend 擋下：
`Refusing to overwrite project/synology-agent-script-maintain/STATE.md : no baseline recorded`。

追查 `synology-agent-script.ps1` 原始碼（`Do-GitSyncUploadAhead` 函式，約第 883-899 行）確認根因：
這個 action 每次呼叫都把 `git show HEAD:<path>` 的內容寫到 `$tempDir` 下一個全新 GUID 命名的暫存檔
（例如 `gsua-upload-<guid>/<guid>-STATE.md`），再把這個全新暫存路徑交給 backend 的
`sync-upload-ahead`。因為這個暫存路徑**每次呼叫都是新的**，backend 的 baseline-guard 必然找不到
對應的 `.basehash` sidecar——這不是「baseline 過期」這種可重試修復的情況，而是「這個暫存路徑從來
沒有被記錄過 baseline」的結構性必然結果。更關鍵的是：`$backendArgs`（約第 892-894 行）只組出
`Action`/`FileMapFile` 兩個欄位，**完全沒有把 `-Force` 開關轉傳給 backend 呼叫**——所以即使呼叫端
對 `git-sync-upload-ahead` 加 `-Force`，也不會改變任何行為（本次實測兩次呼叫錯誤訊息逐字相同，
證實 `-Force` 確實被忽略，而非被轉傳後 backend 仍拒絕）。

實務影響：**只要目標 repo 裡該檔案是已存在、曾經被追蹤過的檔案（非全新路徑），`git-sync-upload-ahead`
目前幾乎必定會在這個 guard 上失敗**，使這個 2026-10-02 才新增的 action 在最常見的使用情境（修改一個
既有檔案後要上傳）下實質上無法成功完成，只有「上傳一個 repo 裡從未存在過的全新路徑」這種邊角情況
才可能僥倖通過。本次被迫改用已知的 raw 繞法（scp 新內容到 NAS 工作目錄 → `nas-commit-native` 原生
commit+push，另見新待辦 `items/todo-nas-native-commit-helper-script-20261006.md` 同一類手法）完成
落地，過程詳見本專案 `/project-run` 本輪 session 記錄。

**待辦動作**：修 `synology-agent-script.ps1` 的 `Do-GitSyncUploadAhead`，讓它呼叫 backend
`sync-upload-ahead` 時一律帶 `-Force`（理由同本檔案上方既有論述：這個 action 的設計前提就是「內容
來自 git 已提交的 blob、呼叫端已經確認這個版本該取代遠端」，與人工呼叫 `write` 時「可能真的沒先核對
過遠端」的情境不同，baseline-guard 在這個 action 裡本來就不該擋）。屬於本檔案既有「basehash-guard
no-baseline helper」同一叢集的具體新實例。**（2026-10-06 更正：此修復項已拆成可獨立驗收的
`items/todo-git-sync-upload-ahead-force-not-forwarded-20261006.md`，Contract／Plan／QA 在該檔進行，
避免本檔「是否固化 helper」的評估範圍被連帶結案。）**

**判斷完成的方法**：對一個已存在的 repo 已追蹤檔案做本機 commit 後，直接呼叫
`git-sync-upload-ahead`（不繞過、不手動 scp+nas-commit-native），確認能成功上傳並對齊，不再出現
「no baseline recorded」。

---


**2026-10-07 追記**：`git-sync-upload-ahead` 的 `-Force` 轉傳已於 v1.3.3 修復並結案
（[archive/done-git-sync-upload-ahead-force-not-forwarded-20261006.md](../archive/done-git-sync-upload-ahead-force-not-forwarded-20261006.md)），
該 action 不再受 baseline-guard 阻擋（改以祖先檢查把關）。本檔「baseline mismatch 修法是否固化成 helper」
的評估範圍不變、仍待辦。

**2026-10-16 追記（/close-check-rumi 步驟 1 Intent 2）**：同一 session 內發布 permission-lifecycle v1.21.0、v1.21.1、v1.21.2 三次到 agent-space-rumi，`synology-git-backend -Action sync-upload-ahead` 三次都因無 `.basehash` 被 baseline guard 擋下，每次都要人工驗證同一組判準（遠端 master == 本機 commit 的 parent，且每個遠端檔 sha256 == parent blob）後請使用者授權強制旗標。這組判準是固定的機械檢查、不需 LLM 判斷，正是本檔「固化成 helper」的對象；`synology-agent-script.ps1 -Action git-sync-upload-ahead`（v1.3.3）已用祖先檢查自動把關，可評估讓 `sync-upload-ahead` 共用同一檢查，或在 command／SKILL 中改指向 `git-sync-upload-ahead`。

**2026-10-27 追記（/close-check-rumi 步驟 1 Intent 2）**：claude-allow-click v1.9.0／v1.10.0 兩次對 agent-knowledge 執行 `push-files`（FileMap 含 main.py、build.ps1、CHANGELOG.md、新 png、dist exe），都因本機檔已先修改、從未 `read` 過而被擋下「no baseline recorded」。修法同本檔四步：把修改後的檔暫存、逐檔 `-Action read` 讀回原路徑登記 baseline、還原修改內容、重跑 `push-files`。每次 5 個檔都要手動重做一輪，且新增檔（遠端還沒有）也要另外判斷怎麼處理。仍屬本檔「固化成 helper」的範圍：建議 `push-files` 提供「NAS HEAD 等於 `-BaseCommit`、且遠端檔 sha256 等於該 commit 的 blob 時，自動登記 baseline」的選項，或提供一個只登記 baseline、不覆寫本機檔的 action。

## 2026-10-27 合併

2026-10-27 `/auto-project-run` 第 13 輪：本項與 [todo-sgb-sync-upload-ahead-auto-read-baseline-20261021](../items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md) 是同一個機制，合併過去，後續在該 item 追蹤。
