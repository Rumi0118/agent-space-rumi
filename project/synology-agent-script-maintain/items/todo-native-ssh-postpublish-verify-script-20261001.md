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
