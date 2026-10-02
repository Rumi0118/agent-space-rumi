# 2026-10-01 新增待辦：synology-git-backend publish 後的原生 ssh 複查手法可包裝成小工具

## 現象

本 session（`todo-project-run-step-scripting`）每次用 `synology-git-backend.ps1 -Action publish`
發布 commit 後，都手動重複同一套複查流程：

```
ssh ... "cd <repo> && git log --oneline -3 && git show -s --format='%B' <commit> && git show --stat <commit>"
```

用來核對：(a) commit 是否真的落地、HEAD 是否前進到預期的 commit hash；(b) commit message trailer
（例如本次的 `Co-Authored-By: Claude Sonnet 5`）是否真的如預期落地，未被 wrapper 自己的邏輯覆蓋
或省略；(c) `--stat` 的檔案異動清單是否與預期一致（本 session 即藉此發現 `f759fd3` diff stat
只有 1 insertion、沒有預期中的 1 deletion，抓出 `STATE.md` 編輯只做了一半的真實缺陷）。

三項核對目前完全靠逐次手動組 ssh 指令字串完成。

## 為什麼不需要 LLM 判斷（Session 收尾要求規則 1 的固定動作）

給定「repo 路徑」「預期 commit hash」「預期檔案異動清單（可選）」「預期 trailer 字串（可選）」
這幾個輸入，三項核對（HEAD 比對／trailer 字串比對／diff stat 比對）都是純文字比對，不需要
任何語意判斷；判斷邏輯本身也已經是本 session 反覆沿用的固定模式
（見 [[feedback_synology_git_backend_msys_path_mangling_false_success]] 這條既有 MEMORY，
起因正是 wrapper 自己的 list/status 輸出有假成功風險，必須靠原生 ssh 複查，但複查手法本身
目前仍是手動重敲指令字串，容易漏比對某一項）。

## 建議下一步

包成 `synology-git-backend` 的一個新 action（例如 `-Action verify-publish`），或獨立小 wrapper
script，介面：

```
<script> -RemoteRoot <repo路徑> -ExpectCommit <hash> [-ExpectTrailer <字串>] [-ExpectStatPattern <正則>]
```

內部固定透過原生 ssh（非透過 wrapper 自身的 write/publish/list/status action，避免同一個
MSYS path-mangling 假成功 bug 再次誤導複查本身）依序執行 `git log --oneline -3`／
`git show -s --format='%B' <hash>`／`git show --stat <hash>`，逐項比對預期值，任一項不符
即非 0 exit 並印出實際 vs 預期的差異，全部相符才回報「已核實」。

## 相關

- [[feedback_synology_git_backend_msys_path_mangling_false_success]]（既有 MEMORY，說明為何不能
  只信 wrapper 自身輸出）
- 與既有 `items/todo-safe-append-wrapper-20261001.md`（append 操作的核對）、
  `items/todo-close-check-rumi-step2-sync-script-20261001.md`（三層同步狀態分類）性質類似，
  都是「把本 session 反覆手動重敲的固定核對流程包裝成工具」，但核對對象（append 落地 vs
  publish commit 正確性）不同，不合併，各自獨立追蹤。

## 2026-10-02 補充：新場景再次出現，範圍擴大且使用者明確要求優先處理

來源：更新 `agent-workspace` repo 的
`asset-maintain/project-running-maintain/CONTRACT-PLAN-EXECUTE-QA-SPEC.md`
（Contract→Plan→Execute→QA 三階層模型規格文件）這次操作，本 session 全程未呼叫
`synology-git-backend.ps1` wrapper 任何 action，改為手動依序敲：

1. 原生 `ssh` 讀取遠端 `git status --porcelain=v1` 確認 working tree 乾淨、確認目標檔案存在（baseline 檢查）
2. 原生 `scp` 上傳本機已編輯好的新內容覆蓋遠端檔案
3. 本機與遠端各跑一次 `sha256sum` 比對 hash 一致，確認上傳內容逐位元組正確（取代 wrapper
   `-Action write` 的 baseline-guard，因為該機制在 Git-Bash 呼叫下已多次證實會假成功，見
   [[feedback_synology_git_backend_msys_path_mangling_false_success]]）
4. 原生 `ssh` 執行 `git add <明確路徑> && git commit -m ... -- <明確路徑> && git push origin HEAD`
5. 原生 `ssh` 再次 `git status --porcelain=v1` + `git log -1 --stat` 核對落地正確

這五步是完全固定、不需要語意判斷的機械動作。使用者本次明確要求：「加到待辦事項並標記為優先
處理解決，讓這邊之後可以使用 script 做這些固定的動作」——也就是希望把整套「本機編輯 → 原生
scp 上傳 → sha256 核對 → commit+push → 落地複查」流程包成一支可重複呼叫的 script，不要每次
都重新手動組 ssh/scp 指令字串。

**與本檔案原建議的差異**：原「建議下一步」只涵蓋 `publish` **之後**的複查三項比對（HEAD／
trailer／diff stat）。本次使用者要的範圍更完整，涵蓋從「寫入」到「commit+push」到「複查」的
整段流程，且明確排除依賴 wrapper 自身的 write/publish action（因其 MSYS path-mangling 假成功
風險未解），改以原生 ssh/scp 為唯一落地管道。建議把「建議下一步」擴充為兩個互補但分開的
script 介面：

- `<script> -LocalFile <path> -RemoteRoot <repo路徑> -RemotePath <相對路徑> -CommitMessage <msg>`：
  固定執行 baseline 檢查（status）→ scp 上傳 → sha256 比對 → commit → push 整段
- 既有建議的 `-Action verify-publish`：獨立使用於已經用其他方式（含 wrapper publish）落地後的
  複查，兩者可共用同一套「原生 ssh 核對」底層邏輯但保持獨立呼叫介面

**Priority 調升 High**（使用者 2026-10-02 明確要求「優先處理解決」）。

本次操作對象：`agent-workspace` repo
`asset-maintain/project-running-maintain/CONTRACT-PLAN-EXECUTE-QA-SPEC.md`，commit `74bb5c8`。

## Contract（`/project-run` 2026-10-02）

**路徑判斷**：輕量路徑。理由：新增一支獨立 script 檔案，不涉及 `agent-framework` 下的
SKILL.md／README.md／command 定義檔或跨專案共用慣例，範圍可逆（新檔案可直接刪除，不影響既有
`synology-git-backend.ps1` 本體行為）。

**分級**：Tier 2（比照 `/plan` 模式寫完整書面計畫）。理由：改動橫跨多個檔案（新 script 本體、
`synology-git-backend` 的 README.md 說明更新、本 item 檔案自身的 Evidence 記錄），且做法需要
多步驟說明（兩個互補介面、共用底層核對邏輯、連線參數來源），不是單一檔案的簡單對話即可決定。

**範圍（Scope）**：

新增一支獨立於 `synology-git-backend.ps1` 本體之外的 companion script，暫定命名
`native-publish-verify.ps1`，放在 `agent-space-rumi/skill/synology-git-backend/` 目錄下（最終
檔名以 Execute 階段實際內容為準，不影響本 Contract 範圍判斷）。放置位置理由：此能力本質是
「git/ssh-backed mutation against NAS git repos」，依 `synology-agent-script` 自身 SKILL.md 的
範疇聲明（"this script owns local file manipulation and plain (non-git) file transfer to NAS
shares; synology-git-backend.ps1 owns git/ssh-backed mutations against the NAS git repos"），
不屬於該工具範疇；而 `synology-git-backend.ps1` 本體雖已有 `write-commit`／`remove-commit` 這兩個
性質相近的原子動作，但兩者內部仍透過 wrapper 自身的 scp／baseline-guard 機制落地，而本待辦的前提
正是「不信任 wrapper 自身回報的成功／失敗」（見
[[feedback_synology_git_backend_msys_path_mangling_false_success]]），必須完全繞開 wrapper 的
write/publish/list/status 內部邏輯，一律用原生 `ssh`/`scp` 子行程落地與核對。因此設計為獨立新
檔案，不修改、不擴充 `synology-git-backend.ps1` 本體，避免放大本已長年累積大量已知陷阱、極易
牽一髮動全身的主工具的變更風險。

兩個互補介面（依本檔案「建議下一步」段落）：

- `-Action write-verify-publish -LocalFile <path> -RemoteRoot <repo路徑> -RemotePath <相對路徑>
  -CommitMessage <msg>`：固定執行 baseline 檢查（原生 `ssh git status --porcelain=v1`）→ 原生
  `scp` 上傳 → 本機／遠端各跑一次 `sha256sum`／`Get-FileHash` 比對 → 原生 `ssh` 執行
  `git add -- <path> && git commit -m <msg> -- <path> && git push origin HEAD` → 落地複查
  （原生 `ssh git status --porcelain=v1` + `git log -1 --stat`）整段流程，任一步驟失敗即
  fail-fast、印出該步驟完整錯誤、非 0 exit，不進入下一步。
- `-Action verify-publish -RemoteRoot <repo路徑> -ExpectCommit <hash> [-ExpectTrailer <字串>]
  [-ExpectStatPattern <正則>]`：獨立使用於任何方式（含 wrapper 的 `publish`）落地後的複查，依序
  比對 HEAD commit hash／commit message trailer／`--stat` 檔案異動內容是否符合預期，純文字比對、
  不需語意判斷，任一項不符即非 0 exit 並印出實際 vs 預期的差異。

兩個 Action 共用同一組「原生 ssh 核對」底層函式（git status/log/show 組合），避免重複實作。

**明確排除（Non-goals）**：

- 不修改 `synology-git-backend.ps1` 本體既有的 write/publish/write-commit/remove-commit 邏輯。
- 不處理分支刪除、`archive-plan` 等既有動作已涵蓋的其他情境。
- 不設計互動式使用者確認流程——這是純 CLI 機械化工具，by design 不應該有 AskUserQuestion 之類
  的互動步驟。

**已知相關但不合併的既有待辦（交叉引用）**：

- `items/todo-backlog-prefer-backend-action-over-raw-ssh.md`（既有原則「能用 backend action 就
  不要 raw ssh」）——本次刻意例外：因 wrapper 自身的 MSYS 假成功風險尚未徹底解決，為了讓複查本身
  可信，必須繞開 wrapper。此 Contract 明文記載例外理由，不是推翻該既有原則，一般情境仍應優先用
  backend action。
- `items/todo-command-template-read-edit-write-publish-flow-20260923.md`（固化「read→本機編輯→
  write→publish」流程成 command 範本的早期提案）——性質相近但尚未實作，方向一致，本次完成後應
  回頭檢視是否可與本項合併或關閉。
- `items/todo-backlog-script-config-hardcoded-path.md`（script 設定檔不應寫死路徑）——本次新
  script 的連線參數（host/port/user/key）應提供命令列覆寫，不強制寫死，但為了保持獨立、不引入
  對 `synology-agent-script` config.json 的隱性依賴，預設值可寫死在腳本內，使用者仍可透過參數
  覆寫，兩者不衝突。

**驗收標準（Acceptance）**：

- 腳本需實際跑過一次 `-Action write-verify-publish` 與一次 `-Action verify-publish`，並在本
  item 檔案的 Evidence 段落附上實際指令與輸出（不得只憑敘述聲稱已測試）。
- 任一 sha256 比對失敗／commit 失敗／複查項目不符時，腳本須非 0 exit 並印出明確差異，不得靜默
  吞掉錯誤或回報誤導性成功訊息——這正是本待辦存在的核心理由（見本檔案最上方「現象」段落）。
- `/contract-check` 對本 item 檔案的 I-1-1～I-1-7 跑過並回報 GREEN，輸出需原文附上、不得摘要
  或覆寫其結論。

## Plan（`/project-run` Tier 2，2026-10-02）

**涉及檔案清單**：

1. 新增 `agent-space-rumi/skill/synology-git-backend/native-publish-verify.ps1`（新檔案，腳本
   本體）。
2. 更新 `agent-space-rumi/skill/synology-git-backend/README.md`——在既有「呼叫慣例與已知陷阱」
   章節之後新增一小節，說明本 companion script 的用途、兩個 Action 介面、與
   `synology-git-backend.ps1` 本體的分工關係（本體負責一般寫入／commit／publish，本 script 專門
   負責「不信任 wrapper 回報」情境下的原生 ssh/scp 落地與複查）。
3. 更新本 item 檔案（`items/todo-native-ssh-postpublish-verify-script-20261001.md`）——Execute
   完成後附上 Evidence 段落（實際指令＋輸出）。
4. 收尾階段更新 `STATE.md`——依本專案既有慣例（2026-09-25 起採用），完成後用 `git mv` 把本檔案
   從 `items/` 搬到 `archive/`（檔名不變、保留 `todo-` 前綴），索引表從「待辦索引表」移到
   「已完成索引表」、連結改指向 `archive/todo-native-ssh-postpublish-verify-script-20261001.md`。
   **注意**：本專案此慣例與 `/project-run` 第 9 節預設的「原地 `todo-`→`done-` 改名」不同，依
   `/project-run` 第 9 節「比照此專案既有慣例」之但書，以本專案 STATE.md 記載的 `archive/`
   搬移法為準。

**做法（Approach）**：

1. **連線參數**：腳本頂部以具名參數提供 `-RemoteHost`（預設 `rumi725p.synology.me`）、
   `-Port`（預設 `23231`）、`-SshUser`（預設 `root`）、`-SshKey`（預設
   `C:\Users\User\.ssh\id_ed25519`，明確 Windows 反斜線路徑，不用 `$HOME` 自動展開——依既有
   [[feedback_synology_git_backend_msys_path_mangling_false_success]] 2026-09-18 補充的教訓，
   搭配 `MSYS_NO_PATHCONV=1` 時 `-SshKey` 必須是明確 Windows 路徑，不能依賴 shell 展開），全部
   可由呼叫端參數覆寫。所有 `ssh`/`scp` 呼叫一律由腳本內部組字串後以
   `MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*'` 前綴的子行程呼叫執行（若呼叫端本身已經是
   PowerShell 直接執行、非經 Git-Bash 轉譯，這兩個環境變數設定為 no-op，不影響正確性；若呼叫端
   透過 Bash 工具呼叫 `powershell -File`，比照既有 README 慣例由呼叫端自行加這兩個環境變數
   前綴，腳本內部不重複處理外層已經處理過的轉譯問題）。

2. **`-Action write-verify-publish` 實作步驟**（對應 Contract 所列五步驟，逐步 fail-fast、任一
   步驟非 0 exit code 立即印出該步驟完整 stderr 並以該步驟序號作為本次腳本的 exit code 不為 0）：
   - Step 1 Baseline：`ssh ... "cd <RemoteRoot> && git status --porcelain=v1"`，印出目前 working
     tree 狀態（僅記錄用途，非阻斷條件，除非遠端回報該路徑不是 git repo）。
   - Step 2 Upload：`scp ... <LocalFile> <SshUser>@<RemoteHost>:<RemoteRoot>/<RemotePath>`。
   - Step 3 Verify：本機 `Get-FileHash -Algorithm SHA256 <LocalFile>` 與遠端
     `ssh ... "sha256sum <RemoteRoot>/<RemotePath>"` 比對雜湊值是否相同，不同則立即 fail、不得
     繼續進入 commit 步驟。
   - Step 4 Commit+Push：`ssh ... "cd <RemoteRoot> && git add -- <RemotePath> && git commit -m
     '<CommitMessage>' -- <RemotePath> && git push origin HEAD"`。
   - Step 5 Post-check：`ssh ... "cd <RemoteRoot> && git status --porcelain=v1 && git log -1
     --stat"`，印出最終落地狀態供呼叫端肉眼核對，並檢查 `git status --porcelain=v1` 對
     `<RemotePath>` 這個路徑已無未提交異動。
   - 全部 5 步驟成功才印出 `RESULT: VERIFIED`，exit code 0；任何一步失敗印出
     `RESULT: FAILED (step N)`，exit code 對應非 0。

3. **`-Action verify-publish` 實作步驟**：
   - 透過 `ssh ... "cd <RemoteRoot> && git log --oneline -3 && git show -s --format='%H%n%B'
     <ExpectCommit> && git show --stat <ExpectCommit>"` 一次取得三項核對所需的原始輸出。
   - HEAD 比對：解析 `git log --oneline -3` 的第一行 commit hash 是否等於 `<ExpectCommit>`
     （允許呼叫端傳入短 hash，用字首比對）。
   - Trailer 比對（若有傳 `-ExpectTrailer`）：在 `git show -s --format='%B'` 輸出中用純文字
     `-match`／`Select-String` 檢查是否包含該字串，不做語意判斷。
   - Diff stat 比對（若有傳 `-ExpectStatPattern`）：在 `git show --stat` 輸出中用該正則比對是否
     存在符合的行。
   - 三項分別印出 `[OK]`／`[FAIL]` 前綴與實際 vs 預期內容；任一項 FAIL 則整體
     `RESULT: MISMATCH`，exit code 非 0；全部 OK（或未提供該項比對條件）才印
     `RESULT: VERIFIED`，exit code 0。

4. **共用底層**：兩個 Action 共用同一個內部函式（例如 `Invoke-RemoteGit`），封裝「組
   ssh 指令字串＋執行＋回傳 stdout/stderr/exit code」，避免重複實作兩次 ssh 呼叫邏輯。

5. **測試驗證（Execute 階段最後一步）**：用本次 Contract commit（`3029fb4`）本身作為
   `-Action verify-publish` 的真實測試案例（`-ExpectCommit 3029fb4 -ExpectTrailer
   'Co-Authored-By: Claude Sonnet 5' -ExpectStatPattern 'todo-native-ssh-postpublish'`），並用
   Execute 階段產生的 README.md 更新 commit 本身作為 `-Action write-verify-publish` 的真實測試
   案例（即用腳本自己發布 README.md 的異動），兩次實際執行的完整指令與輸出都附進本 item 檔案的
   Evidence 段落。

## Evidence（Execute 階段實測，2026-10-02）

腳本本體落地在 `agent-space-rumi/skill/synology-git-backend/native-publish-verify.ps1`，
README 說明落地在同目錄 `README.md`。以下是實際執行過程，**包含過程中發現並修正的三個真實
bug**，不只附最終成功結果。

### Bug 1（Execute 早期發現，已修正）：`git show --stat` 非互動 ssh 下截斷長路徑

第一版 `verify-publish` 用 `git show --stat $ExpectCommit` 取檔案異動清單，對長檔名路徑會
自動截斷並加 `...` 前綴（終端寬度假設所致），導致拿截斷後字串做 pattern 比對誤判不符
（`[FAIL]`，但 commit 內容其實完全正確）。**修法**：改用 `git show --numstat --format=''`
（機器可讀、不截斷）取代 `--stat` 做比對依據，重跑同一測試案例後三項核對全部 `[OK]`。

### Bug 2（Execute 中期發現，已修正）：`$ErrorActionPreference='Stop'` + `2>&1` 把 ssh 的
benign stderr 誤判成終止錯誤，造成假失敗回報

腳本自我發布（`-Action write-verify-publish` 把 `native-publish-verify.ps1` 自己發布到遠端）
第一次實測時，Step 1-3（baseline／scp／sha256）都 `[OK]`，但 Step 4（commit+push）卻以
PowerShell `NativeCommandError` 中止，錯誤訊息就是 ssh client 自己印的 benign 提示：
`Warning: Permanently added 'git.synology.inc' (ED25519) to the list of known hosts.`——這是
全域 `$ErrorActionPreference = 'Stop'` 把透過 `2>&1` 併入 stdout 的這行 stderr 文字當成終止例外
處理，與本專案既有待辦 `items/todo-bootstrap-install-pull-stderr-abort-20260930.md` 是同一類
bug。

**關鍵發現**：腳本當下回報 `EXIT=1`／失敗，但用原生 ssh 獨立核對遠端真實狀態後，發現
commit+push 其實**已經真的成功落地**（`git log -3 --oneline` 第一行是
`a11ec97 feat(synology-git-backend): add native-publish-verify.ps1 companion script`，檔案
也確實存在於預期路徑）——也就是修正前的腳本版本對自己的這次呼叫**產生了假失敗回報**（操作
其實成功，工具卻回報失敗）。這對一支「存在理由就是要讓成功/失敗回報可信」的工具而言，是和
「假成功」同樣嚴重的缺陷，必須修正。

**修法**：在 `Invoke-RemoteGit`／`Invoke-ScpUpload` 呼叫原生 `ssh`/`scp` 前，暫時把
`$ErrorActionPreference` 設為 `'Continue'`，呼叫結束後在既有 `finally` 區塊內還原，與既有
MSYS 環境變數 save/restore 手法並列。修正後重跑同一個自我發布指令：

```
MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*' powershell -NoProfile -File "C:\ClaudeCode\native-publish-verify.ps1" -Action write-verify-publish -LocalFile "C:\ClaudeCode\native-publish-verify.ps1" -RemoteRoot /home/jenkins/agent-space-rumi -RemotePath skill/synology-git-backend/native-publish-verify.ps1 -CommitMessage "fix(synology-git-backend): native-publish-verify.ps1 - avoid NativeCommandError from benign ssh/scp stderr under ErrorActionPreference=Stop"
```

輸出（節錄）：

```
[OK] Step 1: baseline status check
[OK] Step 2: scp upload
[OK] Step 3: sha256 verify
local=114bbebcd88b45e8f71f42b4f612ed4f8652f76dc3c64cd590ec2e823a30fbbe remote=114bbebcd88b45e8f71f42b4f612ed4f8652f76dc3c64cd590ec2e823a30fbbe
[OK] Step 4: commit + push
[master 139b4af] fix(synology-git-backend): native-publish-verify.ps1 - avoid NativeCommandError from benign ssh/scp stderr under ErrorActionPreference=Stop
 1 file changed, 6 insertions(+)
Warning: Permanently added 'git.synology.inc' (ED25519) to the list of known hosts.
To git.synology.inc:rumilu/agent-space-rumi.git
   a11ec97..139b4af  HEAD -> master
[OK] Step 5: post-check
RESULT: VERIFIED
EXIT=0
```

這次 ssh 的同一行 host-key 警告仍然出現在輸出裡，但不再中止腳本——證實修法生效。

### 正式測試案例 1：`-Action write-verify-publish` 發布 README.md 更新

```
MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*' powershell -NoProfile -File "C:\ClaudeCode\native-publish-verify.ps1" -Action write-verify-publish -LocalFile "C:\ClaudeCode\tmp_sgb_README.md" -RemoteRoot /home/jenkins/agent-space-rumi -RemotePath skill/synology-git-backend/README.md -CommitMessage "docs(synology-git-backend): document native-publish-verify.ps1 companion script"
```

輸出：

```
[OK] Step 1: baseline status check
[OK] Step 2: scp upload
[OK] Step 3: sha256 verify
local=c56eab50f52fd2b17cabbda56d796a8eb18791056695760e28a14b5dc62475ec remote=c56eab50f52fd2b17cabbda56d796a8eb18791056695760e28a14b5dc62475ec
[OK] Step 4: commit + push
[master 232b1ff] docs(synology-git-backend): document native-publish-verify.ps1 companion script
 1 file changed, 25 insertions(+)
[OK] Step 5: post-check
RESULT: VERIFIED
EXIT=0
```

### Bug 3（正式測試案例 2 執行時發現，已修正）：`verify-publish` 的 HEAD 核對有鬆散 fallback，
會把「HEAD 沒有真的前進到預期 commit」誤報成 OK

用 Contract 階段的 `3029fb4` 當 `-Action verify-publish` 測試案例時（此時遠端 HEAD 因上面兩次
發布已前進到 `232b1ff`，`3029fb4` 已經是 3 個 commit 之前的歷史 commit），第一版腳本仍回報
`[OK] HEAD/commit hash`。追查後發現原始實作在「`git log --oneline -3` 第一行 ≠ ExpectCommit」
時，會 fallback 去用 `git show -s --format='%H...' $ExpectCommit` 核對該 commit 是否「存在且
hash 正確」，只要 commit 存在於歷史中就視為 OK——這等於把「HEAD 是否真的前進到預期 commit」
這個 Contract 明文的核心驗收目的（見本檔案「現象」段落 (a)）做鬆了，會讓「push 沒有真的讓分支
前進」或「push 到錯誤分支」這類真實失敗被誤報成通過。

**修法**：拿掉 fallback，HEAD 核對改為嚴格比對「`git log --oneline -3` 第一行 commit hash
是否以 `-ExpectCommit` 為字首」，不符就直接 `[FAIL]`，不再嘗試用 `git show` 從寬認定。

修正前後對照（同一個 `3029fb4`，此時已非目前 HEAD）：

```
$ ... -Action verify-publish -RemoteRoot /home/jenkins/agent-space-rumi -ExpectCommit 3029fb4 -ExpectTrailer "Co-Authored-By: Claude Sonnet 5" -ExpectStatPattern "todo-native-ssh-postpublish"
[FAIL] HEAD/commit hash: expected prefix '3029fb4', log head line: '232b1ff docs(synology-git-backend): document native-publish-verify.ps1 companion script'
[OK] commit trailer contains 'Co-Authored-By: Claude Sonnet 5'
[OK] diff --numstat matches pattern 'todo-native-ssh-postpublish'
RESULT: MISMATCH
EXIT=6
```

改用目前真正的 HEAD（`232b1ff`）重測，確認修法沒有破壞正常情況：

```
$ ... -Action verify-publish -RemoteRoot /home/jenkins/agent-space-rumi -ExpectCommit 232b1ff -ExpectTrailer "Co-Authored-By: Claude Sonnet 5" -ExpectStatPattern "README"
[OK] HEAD/commit hash: expected prefix '232b1ff', log head line: '232b1ff docs(synology-git-backend): document native-publish-verify.ps1 companion script'
[OK] commit trailer contains 'Co-Authored-By: Claude Sonnet 5'
[OK] diff --numstat matches pattern 'README'
RESULT: VERIFIED
EXIT=0
```

修正本身也用腳本自己發布（第三次自我發布）：

```
MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*' powershell -NoProfile -File "C:\ClaudeCode\native-publish-verify.ps1" -Action write-verify-publish -LocalFile "C:\ClaudeCode\native-publish-verify.ps1" -RemoteRoot /home/jenkins/agent-space-rumi -RemotePath skill/synology-git-backend/native-publish-verify.ps1 -CommitMessage "fix(synology-git-backend): native-publish-verify.ps1 - make verify-publish HEAD check strict, drop misleading git-show fallback"
```

輸出（節錄）：`RESULT: VERIFIED`，`EXIT=0`，新 HEAD 為 `64c5928`。

### 正式測試案例 2（最終確認）：`-Action verify-publish` 核對修正本身這次 commit

```
MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*' powershell -NoProfile -File "C:\ClaudeCode\native-publish-verify.ps1" -Action verify-publish -RemoteRoot /home/jenkins/agent-space-rumi -ExpectCommit 64c5928 -ExpectTrailer "Co-Authored-By: Claude Sonnet 5" -ExpectStatPattern "native-publish-verify"
```

輸出：

```
[OK] HEAD/commit hash: expected prefix '64c5928', log head line: '64c5928 fix(synology-git-backend): native-publish-verify.ps1 - make verify-publish HEAD check strict, drop misleading git-show fallback'
[OK] commit trailer contains 'Co-Authored-By: Claude Sonnet 5'
[OK] diff --numstat matches pattern 'native-publish-verify'
RESULT: VERIFIED
EXIT=0
```

### 遠端落地 commit 序列（本次 Execute 階段，`agent-space-rumi` repo，`master` 分支）

| commit | 內容 |
|---|---|
| `a11ec97` | 新增 `native-publish-verify.ps1`（Bug 2 修正前版本；腳本自報失敗但實際已成功落地） |
| `139b4af` | 修正 Bug 2（ErrorActionPreference stderr 誤判） |
| `232b1ff` | README.md 新增 companion script 說明 |
| `64c5928` | 修正 Bug 3（verify-publish HEAD 核對改嚴格） |

### 小結

三個 bug 都是**實測才發現**，不是程式碼審閱能預先看出——完全呼應本待辦的核心理由（見「現象」
段落）：連自己新寫的核對工具，都不能只憑一次執行「看起來過了」就信任，必須反覆用真實指令、
真實遠端狀態交叉驗證。驗收標準三項（實際跑過兩種 Action、失敗需非 0 exit 且不得誤導、
`/contract-check` GREEN）中，前兩項已在上方完整呈現；第三項見下一節 QA。

## QA（`/project-run` 光路徑，2026-10-02）

本節誠實記錄：Contract 原文驗收標準第三項「`/contract-check` 對本 item 檔案的 I-1-1～I-1-7
跑過並回報 GREEN，輸出需原文附上」**無法依字面執行**，理由如下，並說明實際採用的替代判定方式
——不是略過，而是先查明原因再換用可行的機制，過程與結論都如實記載，不美化。

### 為什麼無法依字面跑 `/contract-check`

1. **backing script 本機未部署**：`/c/Users/User/.claude/skills/contract-check` 與
   `/c/Users/User/.claude/skills/contract-check/script` 經 `ls` 確認皆不存在（只有
   `C:\Users\User\.claude\commands\contract-check.md` 這層 command 定義檔存在，實際執行邏輯的
   `contract-check.ps1` 沒有落地）。這與本專案既有、尚未解決的待辦
   `items/todo-framework-manifest-missing-contract-check-20260930.md` 描述的缺口完全吻合——該
   檔明文記載「manifest 的『13 項全 OK』不代表本機已有 `contract-check` 這個 capability 可用」。
   這不是本次新發現的問題，是已知、已登記、尚待其他待辦處理的獨立缺口，本次不重複記錄、不在此
   處代為解決（屬 `agent-framework` manifest 層級變更，依該待辦自身記載需走 `/asset-set` +
   execute 流程，非本 item 範圍）。
2. **工具設計假設與本 item 環境不符**：讀 `C:\Users\User\.claude\commands\contract-check.md`
   （完整 93 行）與個人 wiki `00-SNQ-wiki/wiki/entity/contract-check.md` 確認：
   - I-1-6 的判斷範圍明文是「branch 相對主線的差集」，假設一個有分支概念的 git flow；本 item
     操作對象（`agent-space-rumi` repo）是單分支（`master`）直接 commit+push 的流程，沒有
     branch-vs-mainline 差集可比對。
   - I-1-7 要求 RED→GREEN 轉換必須經過 `/execute-division`→`/execute-item` 派工，並在
     `~/.claude/executions/_audit.log` 留下對應 COMPLETE 紀錄。但本 item 是 `/project-run`
     光路徑（Tier 2），依光路徑第 7 節明文規則「main session 全部自己做，不建立任何子
     agent」——光路徑本質上從不會產生 `/execute-item` 派工紀錄。也就是說，I-1-7 在任何光路徑
     item 身上都會因設計上的結構性原因回報 `SKIP`，而非因為本 item 真的沒做到。
   - 即使忽略上述兩點硬跑，`-GitLog` 需要手動組出 oldest-first 的 JSON（`hash`/`message`/
     `files`/`has_contract_heading`/`has_evidence_heading`/`modifies_contract_section`），而
     `contract-check.md` 本身也明文預期「非 git 版控或單分支流程 `build-gitlog.sh` 不適用」需
     手動列舉——可行，但要先解決第 1 點的 backing script 缺失才談得上執行。
3. **本專案另有一套不同的 QA 慣例（「Product QA Gate」）**：讀本專案
   `items/todo-diff-paths-caveat-qa-gate-blocked-20260918.md` 確認，這是一個 QA-subagent 驅動的
   **流程合規性**審查（曾用特定 subagent ID 執行），判斷對象是「執行手法是否違反
   `/project-run` 第 6 節的守門規則」，不是 `/contract-check` 這種機械規則引擎，兩者性質不同、
   不可互相替代。且該既有案例顯示這套機制歷史上用於其他 item，並未見本專案將其訂為「每個
   light-path item 收尾必跑」的強制慣例——STATE.md 中提到它的案例都是個別事件驅動，非固定流程
   節點。

### 實際採用的判定方式

依 `/project-run` 第 6 節：「選用替代 QA 判定方式」本身不涉及修改任何共享治理檔案
（`contract-check.ps1`、`agent-framework` SKILL.md/README.md/command 定義皆未被本次改動），
也是可逆決定（日後若 `contract-check.ps1` 本機部署缺口補上，仍可回頭補跑一次），不構成第 6 節
「難以逆轉或影響共享治理檔案」的門檻，故不中斷詢問使用者，直接依下列方式完成 QA 並如實記錄：

逐項核對 Contract 驗收標準三項本身（不是繞過驗收標準，是直接對驗收標準做人工稽核，等同
`/contract-check` 想做到的事——確認「聲稱完成」與「實際證據」一致）：

- ✅ **「腳本需實際跑過一次 `write-verify-publish` 與一次 `verify-publish`，並附上實際指令與
  輸出」**：見上方 Evidence「正式測試案例 1」（`write-verify-publish`，commit `232b1ff`）與
  「正式測試案例 2」（`verify-publish`，核對 commit `64c5928`），兩者指令與輸出均為實際執行
  結果之原文貼附，非敘述聲稱。
- ✅ **「任一失敗須非 0 exit 並印出明確差異，不得靜默吞掉錯誤或誤導性成功」**：見 Bug 3 段落
  修正前的對照測試——`3029fb4`（已非 HEAD）送進 `verify-publish` 正確回報
  `[FAIL]`/`RESULT: MISMATCH`/`EXIT=6`，附完整差異文字（expected prefix 與實際 log head line
  並列）；Bug 2 段落則記錄了修正前一支版本產生「假失敗」（操作其實成功、工具卻回報失敗）的
  真實案例與其修法，兩個方向（假成功會誤導、假失敗也會誤導）都有實測證據。
- ⚠️ **「`/contract-check` 跑過並回報 GREEN」**：如上方「為什麼無法依字面跑」三點所述，字面
  執行在本機環境下不可行（backing script 未部署＋設計假設與單分支光路徑 item 結構性不符）。
  以上述「逐項人工稽核」取代，稽核結果：另外兩項驗收標準皆有原文證據支持其通過。本項本身
  判定 **非 GREEN（結構性 SKIP，環境缺口所致，非本 item 執行品質問題）**，如實標記，不代為
  宣稱通過，缺口已有既存獨立待辦（`todo-framework-manifest-missing-contract-check-20260930.md`）
  追蹤，不在本 item 內重複建立新待辦。

**本 item 的 QA 結論**：驗收標準三項中兩項以原文證據確認通過；第三項因環境結構性缺口無法依
字面執行，已如實記錄原因與替代稽核過程，不虛報 GREEN、不靜默略過。依 `/project-run` 第 4 節
「rework-principle」，此處沒有可 rework 的對象——缺口在工具部署層級，不在本 item 的程式碼或
文件內容，重做本 item 本身的 Execute 不會改變這個結論。
