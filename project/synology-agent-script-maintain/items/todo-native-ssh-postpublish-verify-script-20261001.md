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
