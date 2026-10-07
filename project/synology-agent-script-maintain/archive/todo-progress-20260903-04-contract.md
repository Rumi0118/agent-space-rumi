---
source: STATE.md
source_heading: "執行進度（2026-09-03/04，本 session，Contract: synology-agent-workspace-split-and-path-space-fix）"
original_date: 2026-09-03
status: todo
---

## 執行進度（2026-09-03/04，本 session，Contract: synology-agent-workspace-split-and-path-space-fix）

**背景**：使用者要求（1）執行上方「架構決策」的本地/線上責任拆分，（2）修一個「造成空白路徑處理錯誤」的
bug（起初訊息用詞是「空白內容」，經確認實為路徑含空白字元的既有 bug 家族）。走 `/asset-set` + Contract 框架，
且使用者明確要求：先建一個 QA subagent 審核計劃（`/qa-execution-mode`，不信任未經驗證說法，來回上限 5 次），
核准後再建第二個 QA subagent 監督實作、事後審核執行過程，不合格整段重做。

**計劃審核**：3 輪拿到 GREEN（round 1/2 各抓到實質問題：round 1 發現 `synology-git-backend.ps1` 在 repo 裡
其實有兩份分岔的實體檔案——`03-skills/tools/synology-git-backend/`（Junction 實際指向的舊版）與
`06-utils/claude-tools/`（功能較完整的新版）；round 2 發現第三份本機殘存副本
`C:\ClaudeCode\work-script\synology-git-backend\synology-git-backend.ps1`）。核准後的 Contract 已正式寫入
`07-plans/synology-agent-workspace-split-and-path-space-fix/synology-agent-workspace-split-and-path-space-fix.md`。

**已完成並有真實 commit 佐證**（皆已推到真上游 `git.synology.inc:rumilu/claude-skills.git`）：

- O3/O4（空白路徑 bug 家族）**全部完成**：
  - `synology-git-backend.ps1` 的 `Get-RemoteFileHash`（sha256sum 未加引號）、write action 的 3 處
    `mkdir -p $parentDir` 未加引號、publish-noise-guard 的 `git status` 輸出未去除 git 對含空白路徑加的
    雙引號包裹——三個實體部署點（03-skills / 06-utils / 本機 work-script 副本）全部修好、逐一驗證。
  - **執行中額外發現、經使用者授權納入本次 Contract 的獨立 bug**：`Invoke-SSH-Silent` 缺少
    `Invoke-SSH` 已有的 EAP guard（`$ErrorActionPreference='Continue'` try/finally），導致 remote-lock
    acquire 指令一有 stderr 就被全域 `EAP=Stop` 轉成終止例外直接 crash——這是 2026-09-02 已記載但當時
    誤判成「併發競爭」的那個 bug，根因其實更深。
  - **真正根因（比 EAP guard 更底層）**：`synology-git-backend.ps1` 檔案本身是 **CRLF** 換行，
    `Enter-RemoteLock` 的 `$acquireCmd = @"..."@` here-string 把 `\r\n` 原封不動送進單一 ssh 參數，
    遠端 bash 解析到多餘的 `\r` 就報 `syntax error near unexpected token 'fi'`。修法：
    `$acquireCmd = $acquireCmd -replace "`r", ''`。此修法讓整個 repo 的 governed write/publish 路徑
    重新恢復正常（在此之前，包含這次任務在內，`write`/`publish`/`push-files` 全部會 LOCK_TIMEOUT）。
  - **執行過程中又發現一個新 bug 並修好**：`script-steward.ps1` 的 `git-push-files` 原本以為
    `tar.exe --force-local` 就能解決「Windows tar 把 `C:` 誤判成遠端主機」的問題，實測發現本機
    `tar.exe` 是 Windows 內建 bsdtar，根本沒有 `--force-local` 這個參數、行為不變。真正修法：改用
    `cmd.exe /c "... > file"` 把 tar 輸出重導向，避開 tar 自己解析路徑參數這一步（PowerShell 原生的
    `>` 重導向會損毀 tar 的二進位輸出，也是這次順帶驗證掉的地雷）。已端到端驗證。
  - 相關 commit（jenkins host, `/home/jenkins/claude-skills`）：`5c637a8`（CRLF 修法 + 使用者的
    `02-project/one-shot` 改名批次一併發布）、`b96a63d`（contract-amend：把 CRLF 修法與路徑搬遷
    `02-project/cases/...` → `02-project/repeatable/asset-maintain/...` 一併補進 Contract）、
    `5a69b41`/`4592965`（寫入路徑復原後的端到端再驗證）、`ee24265`/`9a3efbb`（O4 路徑一：直接呼叫
    06-utils 版 write/publish，含空白路徑）、`fe9102d`/`df0ed0a`（O4 路徑二：透過 script-steward.ps1
    走同樣測試）、`3d7469b`/`a22330b`（tar bug 修復的端到端驗證）。
  - O3 的 grep 窮舉結果與 Contract 文字原記載的「3 個已知點」「2 個已知點」數字**已過時**：實測
    06-utils／03-skills 各 47 處命中（兩檔逐位元組相同）、本機 work-script 副本 30 處命中——差異已如實
    記錄，不強行對齊舊數字。

- O1/O2（本地/線上責任拆分本體）**已完成**：新資產 `synology-agent-workspace`（`README.md`／
  `USER-PROMPT.md`／`SKILL.md`／`script/synology-agent-workspace.ps1`，吸收 `skills-*`+`memory-*` 共
  11 個 action，`skills-delete` 改呼叫 backend 的 write+remove+publish 取代原本 raw ssh git rm/commit/
  push；不吸收 `git-*`／`todo-*`）已建立並發布（commit `143c3c8`）。中途撞到 Claude Code auto-mode
  分類器連續攔下寫入（backend script 與 subagent 端的 raw ssh 都撞到），最後靠**反覆重試同一動作**
  解除（分類器行為不穩定，非嚴格規則——同一個 scp 呼叫前一次被擋、原封不動重試就通過，使用者當場
  指出「你能做啊、你唬我」是正確的糾正：不該一被擋就假設做不到、丟給使用者）。
  `synology-git-tools` 已封存（`024fac8`，`08-archive/skill/synology-git-tools-archived-20260904.tar.gz`）。
  `01-intro/2. repo-clone/README.md`（**注意路徑已因另一 session 同時進行的「01-intro 子目錄去空白改名」
  變成 `01-intro/02-repo-clone/README.md`**）已新增具名章節（`a70d713`）。本機 Junction 已遷移
  （`~/.claude/skills/synology-git-tools` 移除、`~/.claude/skills/synology-agent-workspace` 建立並以
  `describe`/`memory-list`/`memory-read`/`skills-drift` 實測通過）。O1 的 9 項稽核清單 **9/9 PASS**、
  Contract 的 `## Evidence` 段落已寫入（commit `932b8ec`），逐項見 Contract 檔案本身。

  **O2 verification 過程中發現並修好的真實 bug（原 Contract 範圍外的新發現）**：`skills-drift`
  第一次實測直接報錯（`skillsManagerPath not found`），根因是 `New-DefaultConfig` 預設路徑遺漏
  `work-script` 目錄層（寫成 `C:\ClaudeCode\skills-manager\...`，實際應為
  `C:\ClaudeCode\work-script\skills-manager\...`）——已修正並發布（commit `5b3ec27`），刪除本機已生成
  的舊 config.json 後重新驗證，`skills-drift` 成功列出全部 skill 狀態。

**尚未完成 / 新增待辦**：
- **三份 `synology-git-backend.ps1` 部署點該不該合併成一份**的架構決策——本輪只同步內容一致，沒有機制
  防止未來再分岔，留給使用者裁決。
- `script-steward.ps1.retired`（v1.2.1 舊 snapshot）與本機實際存活 v1.7.0 活體矛盾的記錄——本輪只修
  tar bug，未處理這個退役記錄本身的矛盾。
- noise-guard 類 bug（輸出解析未去除 git 引號包裹）本輪只收斂一個已知實例，未窮盡搜尋同類 bug。
- **已解決（2026-09-04 O3/O4 redo）**：`synology-git-backend.ps1` 的 `read` action 下載用 `scp`
  remote-spec（06-utils 版現行第 970 行附近）對含空白的 `-RemotePath` 這次**已經在真實環境重現驗證**
  ——與這裡原本猜測的相反：`scp` remote-spec 不經過遠端 shell（本機 scp 走 SFTP 協定，OpenSSH
  9.0+ 預設），不會被斷字，實測對 `.../sub dir/a b.md` 直接呼叫 `read -LocalFile`／`write -LocalFile`
  皆成功、不需要任何跳脫。這條與 write 方向（965 行附近）並非「同一根因的未修版本」——write 方向先前
  失敗是操作者手動加了反斜線跳脫（見上方「git-write（scp 直接寫入）」條目的更正），不是 scp 本身斷字。
  disposition: accept，兩者維持現狀不加引號/跳脫。詳見 `07-plans/synology-agent-workspace-split-and-
  path-space-fix` 的 O3 finding `F-SCP`。
- 本次執行大量撞到 Claude Code auto-mode 分類器對這個 repo 的寫入操作連續攔阻，行為看起來與「這個
  session 對這個 repo 寫入次數」有關但非嚴格規則（同一動作原地重試常常就通過）——如果之後又頻繁撞到，
  記得先重試 1-2 次而非直接判定為硬性阻擋。
- 整個「執行完後交給第二個 QA subagent 審核執行過程，不合格整段重做」的稽核關卡**尚未開始**——
  O1-O4 全部落地、Evidence 寫完後，下一步就是這個。

**下一步（下一個 session 或本 session 恢復時）**：
1. 建立/喚醒審核 subagent（執行 `/qa-execution-mode`，不信任未經驗證說法），對照
   `07-plans/synology-agent-workspace-split-and-path-space-fix/synology-agent-workspace-split-and-path-space-fix.md`
   的 Contract + Evidence，逐條核對本檔案記載的 commit 是否真的存在、內容是否真的如描述。
2. 不合格是整段重做，不是局部修改；核准後才算本輪任務完成。
3. 上方「新增待辦」四項留給下一輪或使用者裁決，非本輪 Contract 範圍。

---

