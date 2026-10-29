# /auto-project-run 產出的 /project-run prompt 越來越長，內容應記回 item

- 建立：2026-10-29
- 類型：一次性（改 `commands/auto-project-run.md`）
- 來源：使用者 2026-10-29 指示（原文見下）

## 使用者原文

「現在你給的 prompt 都越來越長了 / 我希望把內容都記錄回 item 裡面 / 不要讓 prompt 這麼長 / 要改 /home/jenkins/agent-space-rumi/commands/auto-project-run.md / 這件事情幫我記錄成 item / /home/jenkins/agent-space-rumi/project/space-install」

## 現象

`/home/jenkins/agent-space-rumi/commands/auto-project-run.md` 步驟 8 第 7 點的 prompt 範本要求「內容自足，不依賴本 session 的脈絡」，`處理這一項：` 一行要寫「依核心文件修正後的理解」。結果做法、範圍、不做的事、相關 item、驗收方式都被塞進 prompt。例如 2026-10-29 對 `agent-workspace-maintain/items/todo-framework-lifecycle-selftest-baseline-reds-20261029.md` 產出的 prompt，`處理這一項：` 一行就寫了五件事，和同時追加到 item 末段的「做法確認」重複。

## 方向

- 步驟 0～7 得到的理解（做法、範圍、使用者裁示、完成條件）都寫回選定 item（追加、標日期），並在步驟 6 發布。
- prompt 只指向 item：`處理這一項：` 寫一句目標，或直接寫「照 item 內容」。核心運作文件與選這項的原因各一行短句，固定原則段不變。
- 「內容自足」改成由 item 自足：在另一台電腦拉到最新的 item 就能執行，prompt 不重複 item 已有的內容。

## 2026-10-29 規劃（交給 /project-run）

使用者原文：「先幫我規劃 /home/jenkins/agent-space-rumi/project/space-install/items/todo-auto-project-run-prompt-too-long-record-into-item-20261029.md / 最後給我 prompt」

### 要改的地方（只改 `commands/auto-project-run.md`，不改其他資產）

1. 步驟 5（選一項）：選定後，在該 item 文末追加一段 `## <日期> /auto-project-run 交接`，寫：
   - 目標：一句話，依核心文件修正後的理解。
   - 核心運作文件。
   - 選這項的原因。
   - 參數裡的附帶規則，原文照帶。
   - 做法與完成條件：本輪已知的範圍、不做的事、相關 item。
   只追加、不改原文。
2. 步驟 7：使用者的回答與因此做的調整，同樣寫進這一段（已有「回答原文追加到 item 文末」的規則，合併成同一段，不另開段）。
3. 步驟 6 的發布要涵蓋這一段：交接段寫完、步驟 7 的回答寫進去之後才發布，讓其他電腦拉到最新的 item 就能執行。
4. 步驟 8 第 7 點的 prompt 範本縮成：
   ```
   /project-run
   <選定 item 的 NAS 絕對路徑>
   處理這一項：照 item 的「<日期> /auto-project-run 交接」段

   記得我們的處理原則
   而且我們要處理機制而不是直接處理問題
   ------------------
   project-run 預期就是 agent 可以互相協助補足各自盲點
   不需要使用者介入可以產出符合要求的成果
   不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩
   遇到缺口先自己走現成的工具，不把工作轉給使用者
   ------------------
   ```
   - 「內容自足，不依賴本 session 的脈絡」改成「item 自足」：prompt 不重複 item 已有的內容。
   - 固定原則段是使用者原話，照舊保留。
   - 步驟 8 第 1～6 點是給使用者看的報告，不是 prompt，不動。
5. `skill/auto-project-run/USER-PROMPT.md` 加今天的兩段使用者原文（本 item「使用者原文」段，以及本段開頭那句）。

### 完成條件

- 新增 `skill/auto-project-run/tests/self/self-test-prompt-points-to-item.ps1`（寫法照同目錄既有 self-test：純 ASCII、CJK 用 `\u` 跳脫、讀 `$PSScriptRoot` 相對路徑的 `commands/auto-project-run.md`）。它檢查：
  - 指令檔要求寫交接段；
  - prompt 範本含「照 item 的」；
  - prompt 範本 code block 內不再有 `核心運作文件：`、`選這項的原因：` 兩行。
  缺任一項就印 `RED` 並 exit 1。改之前跑是 RED，改之後是 GREEN。
- 用 agent-framework 的 `skills/execute-item/script/run-self-tests.ps1 -AssetPath <agent-space-rumi>/skill/auto-project-run` 跑全部 self-test：沒有新增 RED（與改前 baseline 比較，baseline 記在本 item）。`python3 tests/*_test.py` 照舊通過。
- 對改過的 `commands/auto-project-run.md` 跑 `/simply-check`，sources 為本 item 與 `skill/auto-project-run/USER-PROMPT.md`，結果是 `SIMPLY PASS`。
- agent-space-rumi 已發布，`verify-published` 通過，並在本機跑 `/space-install` 部署。

### 已知狀況

- 2026-10-29：NAS 主工作樹有另一個 session 的 6 個 project-run commit（`bb22430`..`0e2bfdd`）尚未到上游，`git-sync-upload-ahead` 回 `NOT PUSHED TO UPSTREAM` 拒絕上傳。發布時若仍如此，用現成工具確認那些 commit 的狀態，不動別人的 commit；仍被擋就照 project-run 的 BLOCKED 結局記錄。
