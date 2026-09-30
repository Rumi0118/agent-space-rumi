---
source: session record (Claude Code, C--ClaudeCode project)
date: 2026-09-30
status: resolved
---

# 2026-09-30 `/space-verify` + `/space-install` + backend-publish 疑難排除紀錄

本次 session 的任務序列：`/space-verify` -> `/space-install`（撞 `DIRTY`）-> 判斷並 commit 真正的待
commit 內容 -> 重跑 `/space-install`（撞真分支分歧 + 腳本 bug）-> 修復後跑通 `RESULT: OK` -> 透過
`synology-git-backend` 的 `push-files` 把本機 6 個 commit 的內容推上 `rumi725p` 遠端。過程中遇到
的問題與結論記錄如下，供未來同類任務參考，不代表這些行為需要改動。

## 1. `sync-status.ps1`（本 repo 自己那份）的 `OUT_OF_DATE` 語意——不是 bug

本地 `install/script/sync-status.ps1` 只要 `localHead -ne remoteHead` 就回報 `OUT_OF_DATE`，**不分
本地是領先、落後、還是已分歧**。第一次撞到「明明本地是領先（有未推送 commit）卻被判
`OUT_OF_DATE`」時一度懷疑是 bug，讀完腳本邏輯後確認這是刻意設計（見腳本內註解與
`framework-lifecycle` SKILL 的 Verify flow 定義）——`OUT_OF_DATE` 這個狀態名稱在這份腳本的語意是
「跟 remote 不同步」的泛稱，不是「落後」的專稱。**未來看到這個狀態不要預設是落後，要先看
ahead/behind 方向再決定要 `pull` 還是要處理分歧。**

## 2. `bootstrap-install.ps1` 的 `Invoke-GitNative` 真 bug：成功的 pull 被誤判 `PULL_FAILED`

**現象**：手動 `git pull --ff-only` 明明成功（`Already up to date.`, exit 0），`bootstrap-install.ps1`
卻持續回報 `RESULT: PULL_FAILED`。

**根因**：`Invoke-GitNative` 函式原本寫成 `& git @GitArgs; return $LASTEXITCODE`（無重導向）。這個
寫法解決了「stderr 被包成 terminating NativeCommandError」的舊問題（見腳本內第一段註解），但留下
另一個獨立問題：呼叫端用 `$pullExit = Invoke-GitNative @(...)` **把函式回傳值指派給變數**時，
PowerShell 會把 git 這個原生命令自己的 **stdout**（例如 `git pull` 印出的 `Already up to date.`）
也收進同一條輸出流，跟後面的 `return $LASTEXITCODE` 疊在一起，變成一個 2 元素的集合（字串 +
整數），對這個集合做 `-ne 0` 比較恆為 true——於是成功的 no-op pull 被誤判失敗。

**修復**：改成 `& git @GitArgs | Out-Host; return $LASTEXITCODE`——只把 stdout 導到 `Out-Host`（直接
印到終端機，不進函式自己的輸出流），不能寫成 `2>&1 | Out-Host`（那會重新觸發本節開頭提到的舊
stderr 問題）。修復後以獨立最小重現腳本驗證過（成功案例回傳乾淨的 `Int32 0`，同時終端機仍看得到
git 的訊息），再實際重跑 `bootstrap-install.ps1` 確認 `RESULT: OK`。

**這類「函式回傳值被原生命令自己的輸出流污染」的坑，只要函式簽章長這樣（呼叫端會 capture 回傳值）
就有可能發生，不限這一支腳本，未來寫類似 wrapper 要留意。**

## 3. `synology-git-backend` 的 `push-files`／`publish` 不是「幫你 push 本地 commit」

**現象**：用 `push-files -Message ...` 把本機 5 個變更檔案的內容推上遠端成功（遠端多了一個新
commit），但推完之後 `git log --oneline` 一看，本機 HEAD 跟 `origin/master` 變成兩條分岔的歷史，
只共享同一個更早的祖先 commit。

**根因（架構本質，不是 bug）**：`synology-git-backend.ps1` 的所有 mutating action 都是在**遠端
Jenkins host 自己的 git 工作樹**上執行 `scp` + `git add` + `git commit` + `git push`，操作的是遠端
自己的 git 歷史，跟呼叫端本機 clone 的 git 歷史完全無關——它不知道、也不會嘗試對齊呼叫端本機已經
存在的 commit。用這個機制「發布」本機已經用 `git commit` 做好的變更，內容會確實送達遠端，但送達
方式是遠端重新產生一個新 commit（可能連換行符正規化都會不一樣，這次就順帶把 CRLF 正規化成
LF），跟本機原本的 commit 是兩個不同物件。

**後果**：呼叫端本機的 git 歷史會跟遠端「內容一致但歷史分岔」，`git diff origin/master HEAD` 可能
還會顯示純換行符差異（需要用 `git show <ref>:<path> | tr -d '\r' | md5sum` 逐檔比對排除是不是真的
內容差異）。要讓本機恢復乾淨同步，需要额外一步 `git reset --hard origin/master`（做之前務必先確認
內容真的一致，不能只看 diff 有沒有東西）。

**這一步的 `git reset --hard` 被本機 `permission-lifecycle` 的 PreToolUse hook 直接擋下**（規則：
`git reset --hard discards changes permanently` 一律要求改由使用者手動執行，不允許換工具/shell
繞過）——這是預期行為，不是護欄壞掉，最後改請使用者自己跑這條指令收尾。

**結論**：如果一個 repo 本機端已經有尚未推送的 git commit，想用 `synology-git-backend` 發布，目前
沒有「保留本機 commit 邊界/訊息」的路徑；發布後要有心理準備本機歷史會分岔，需要額外
`git reset --hard origin/master`（在內容比對過確認一致之後）才能讓本機跟遠端重新對齊成同一條
歷史。

## 相關 commit（`agent-space-rumi` 本機 clone）

- `e4486b9` — 補 `.gitignore`，取消追蹤誤 commit 進去的 basehash/audit 噪音檔
- `606d19b` — 修 `Invoke-GitNative` stdout 污染 bug
- 遠端 `2e94796`（`push-files` 產生，非本機 commit 的延伸）— 把上述變更的內容實際送達
  `rumi725p`
