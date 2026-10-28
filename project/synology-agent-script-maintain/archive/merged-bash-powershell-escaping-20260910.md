---
source: STATE.md
source_heading: "2026-09-10 新增待辦：Bash 工具呼叫 PowerShell/cmd 時字串轉義規則會破壞 `$var` 插值與反斜線路徑，尚待評估是否收斂進本專案"
original_date: 2026-09-10
status: todo
---

## 2026-09-10 新增待辦：Bash 工具呼叫 PowerShell/cmd 時字串轉義規則會破壞 `$var` 插值與反斜線路徑，尚待評估是否收斂進本專案

**來源**：`C--ClaudeCode` session 處理另一項任務時，兩次踩到 Bash 工具呼叫 Windows 直譯器的字串轉義問題，使用者指示記錄到本專案待辦。

**現象**：Bash 工具執行 `powershell -Command "...$var..."`（內含 PowerShell `$var` 插值）或 `cmd //c "...反斜線路徑...巢狀雙引號..."` 時，字串會被 Bash 自身的轉義規則破壞，導致目標直譯器（PowerShell 或 cmd）收到的是損毀後的字串而非預期內容，進而執行失敗（例如 `$var` 在傳入 PowerShell 前已被剝除或改寫，`cmd` 收到的反斜線路徑/巢狀雙引號組合被誤解析）。

**目前因應方式（workaround，非根治）**：先用 Write 工具把要執行的內容寫成一份純語法、不經過 Bash 轉義層的暫存 `.ps1`／`.cmd` 檔案，再用 `-File <path>`（PowerShell）或直接執行該檔案路徑（cmd）呼叫，避開 Bash 轉義層。

**待辦動作**：評估 synology-agent-workspace-maintain 既有運作範圍是否適合擴展承接「PowerShell/cmd 呼叫慣例規範化」這類問題——例如是否該在本專案（或某個共用 SKILL／README）明確記錄這條轉義規則與對應 workaround，讓未來 session 有現成參考、不必每次重新踩坑重新摸索。**本次不預先下結論是否要擴展**，留待後續處理本待辦時裁決。

**disposition**：待評估（是否擴展本專案範圍需要人工判斷，非本次記錄本身能決定）。

**Priority**：Medium（與本檔案已大量記載的 synology-git-backend 呼叫慣例類問題同屬「重複踩坑、缺統一參考」性質，但目前僅兩次實例、尚未像 `-Paths`/noise-guard 系列那樣反覆復發，暫不列 High）。

---

## 2026-09-29 補充：第三次復發，且抓到互補的另一個具體 workaround

**情境**：`C--ClaudeCode` session 安裝 `agent-framework` 時，用 Bash 工具跑
`powershell.exe -NoProfile -Command "& '$env:USERPROFILE\...\sync-status.ps1'"`——
外層 Bash 用**雙引號**包住整串，導致 `$env:USERPROFILE` 先被 Bash 自己當成（不存在的）
Bash 變數展開成空字串，PowerShell 收到的是一條斷頭路徑，回報
`CommandNotFoundException`（路徑變成 `:USERPROFILE\...`）。

**與 2026-09-10 記錄的差異**：當時的现象是「`$var` 插值被剝除」，並列了「先寫成 `.ps1` 檔用
`-File` 呼叫」這個 workaround；這次額外定位出**另一個更輕量、不需要額外寫檔的解法**——
把外層 Bash 字串改成**單引號**（`powershell.exe -NoProfile -Command '& "$env:USERPROFILE\...\...ps1"'`），
Bash 單引號內不做任何變數展開，`$env:USERPROFILE` 會原封不動傳給 PowerShell，由 PowerShell
自己展開，即可正確解析。也就是說：只要 PowerShell 那段內容本身不需要 Bash 端插入任何
Bash 變數，外層一律用單引號包住，內層再用雙引號給 PowerShell 自己的字串/路徑用，就能避開這整類
問題，不必每次都繞去寫暫存 `.ps1` 檔。

**待辦動作更新**：累計已達三次獨立情境（2026-09-10 兩次、2026-09-29 一次），符合原 disposition
標註的「反覆復發」門檻，建議加速裁決是否擴展本專案範圍——具體建議收斂成一條可直接套用的規則寫進
README／SKILL 層級：「Bash 呼叫 `powershell.exe -Command` 時，若內容含 `$env:` 或其他只該由
PowerShell 展開的變數，外層 Bash 字串一律用單引號；若內容本身需要 Bash 端插值，才改用寫暫存
`.ps1` 檔＋`-File` 呼叫的既有 workaround。」

**Priority**：調升為 High（三次復發，且已有現成的完整規則可直接寫入文件，不再是「待評估」而是「待落實」）。


---

## 2026-10-04 補充：第四次復發（`/close-check-rumi` 步驟 4）

**情境**：執行 `/space-verify`／`/space-install` 時，用 Bash 工具跑
`powershell -NoProfile -Command "... \"$env:USERPROFILE\...\" ..."`（外層雙引號），
`$env:USERPROFILE` 又一次被 Bash 剝成空字串，PowerShell 收到斷頭路徑，回報
`NOT_INSTALLED`／`不支援的本機路徑格式` 錯誤結果。本次改回 2026-09-10 記錄的
「先寫暫存 `.ps1` 檔＋`-File` 呼叫」workaround 後正常執行。

**備註**：本次未測試 2026-09-29 補充的「外層改單引號」解法是否同樣有效，直接採用
既有 `.ps1` 檔 workaround 收尾；不影響本項「待落實」的 disposition 與 High priority，
僅追加一次復發紀錄供後續裁決參考（累計四次）。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-bash-powershell-escaping-20260910.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-bash-powershell-escaping | `delegate/ts-cls-sasm-bash-powershell-escaping/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-bash-powershell-escaping executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-bash-powershell-escaping-20260910 | `delegate/sp-sasm-bash-powershell-escaping-20260910/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-bash-powershell-escaping-20260910 executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp2-sasm-bash-powershell-escaping-20260910 | `delegate/sp2-sasm-bash-powershell-escaping-20260910/out/split.tsv` | 已回收 |

2026-10-27 第 14 輪：ts-cls-sasm-bash-powershell-escaping BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 問「Bash 呼叫 PowerShell 的轉義慣例要怎麼落地」，使用者回答（逐字）：

> 依照 SPEC 處理

下一步：`/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定做法，不再回頭問使用者；在不減少該做的驗證下取最簡單的做法，遇到缺口先用現成工具。

## State Tracker

- 本地佇列：已回收 1、待回收 0、BLOCKED 2、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-27 collect ts-cls-sasm-bash-powershell-escaping BLOCKED secs=174 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-bash-powershell-escaping-20260910 BLOCKED secs=176 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-bash-powershell-escaping-20260910 BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-bash-powershell-escaping-20260910 重上佇列
- 2026-10-28 collect sp2-sasm-bash-powershell-escaping-20260910 已回收 secs=215 model=opencode/big-pickle J=2054

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-bash-powershell-escaping-20260910.md | simply-1 | no | evidence: items/todo-bash-powershell-escaping-20260910.md:20, :40, :46, :71-77 | deviation: No source backs the Priority Medium/High levels or the "三次復發" escalation threshold, and the 2026-10-27 ruling at lines 71-77 lets them be deleted.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 2026-10-28 /auto-project-run：併入

併入 [done-publish-paths-array-type-env-quoting-20260911](../archive/done-publish-paths-array-type-env-quoting-20260911.md)：同一條 Bash→PowerShell 單引號 `$env:` 規則已在該 item 交付（另見 `archive/done-powershell-quoting-pitfalls-wrapper-20261001.md`），backend SKILL.md 已訂 `-File` 呼叫慣例。
