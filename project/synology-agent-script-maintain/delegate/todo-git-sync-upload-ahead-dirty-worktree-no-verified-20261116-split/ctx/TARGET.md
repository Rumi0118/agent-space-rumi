# 專案運行基本概念

本機操作 Synology／公司內部 git repo 時，實際卡住的是三個不同層次的問題；底下三個 asset 各自負責其中一個問題，職責互不重疊、彼此委派，不互相取代。

## 三個問題、三個 asset

| 問題 | 負責 asset | 角色 |
|---|---|---|
| 使用者本人不直接連 git，必須先 SSH 進 Jenkins 中介主機才能碰到 git repo | `synology-git-backend` | 把「SSH + git」這段跟直接連 git 不一樣的差異步驟，統一收斂成一支腳本的 contract actions（`status`／`read`／`write`／`list`／`remove`／`publish`／`write-commit`／`remove-commit`／`archive-plan`／`revert-and-sync`／`push-files`／`verify-published`／`delete-branch` 等），agent 只呼叫動詞，不用自己組 ssh/scp/git 指令 |
| 本機端有些操作其實不需要 LLM 判斷，讓 agent 自己想邏輯只是在增加負擔、燒 token | `synology-agent-script` | 把「不需要 LLM 判斷」的本機操作（`skills-*`／`memory-*`／`archive-move`／`guarded-replace`）收斂成腳本動詞，agent 直接呼叫既有腳本，不用自己用 Bash／PowerShell 現場兜邏輯 |
| 前兩者加上其他零散操作，各自需要使用者在 Claude Code 跳出的 allow 視窗按允許，次數一多造成干擾 | `permission-lifecycle` | 不是另外做一層新技術，而是借力「操作入口已經收斂到 synology-agent-script／synology-git-backend 這兩支腳本」這件事本身——allow rule 只要放行這兩支腳本的呼叫，就能涵蓋大部分原本會各自跳視窗的操作；再加上硬擋破壞性指令、以及偵測「重複出現但沒有對應規則」的情況並主動建議 wildcard 合併 |

## 分工邊界

- **synology-git-backend** 擁有任何「需要 git/ssh 才能完成」的遠端變更，是唯一允許對 NAS 端 git working tree 做真正 commit/push 的管道。
- **synology-agent-script** 擁有純本機檔案操作，以及不經過 git 的 NAS share 傳檔（`archive-move` 用的是 UNC 網路磁碟，不是 git repo）；當某個本機動作最終需要落地到 git repo（例如 `skills-delete`），改呼叫 `synology-git-backend` 對應的 action 完成，不自己繞過去發 ssh/git 指令。
- **permission-lifecycle** 不新增操作邏輯，只做兩件事：(B) 硬擋明確危險的指令（`rm -rf`／`git branch -D`／寫到系統路徑等），擋下後要求改走替代路徑；(C) 偵測「重複出現卻沒有對應 allow rule」或「可以合併成 wildcard」的狀況，主動建議整併規則，而不是逐條手動加。「要不要把重複操作包成腳本」的判斷已經移出 permission-lifecycle，交給 asset-governance——因為實務上這類候選早就已經被做成 synology-agent-script／synology-git-backend 的一個 action，permission-lifecycle 剩下要做的只是幫已存在的腳本補上 allow rule。

## 三者如何串起來（例：刪除一個 skill）

1. agent 呼叫 `synology-agent-script -Action skills-delete -Name <x>`，本機判斷與流程由這支腳本機械化處理，agent 不用自己想步驟。
2. `skills-delete` 內部呼叫 `synology-git-backend.ps1` 的 `write`／`remove-commit`，完成遠端封存＋刪除＋commit/push，agent 完全不用碰 SSH／git 細節。
3. 整段過程中兩支腳本的呼叫都落在 permission-lifecycle 預先放行的 blanket allow rule 範圍內，使用者不會被跳出的 allow 視窗打斷。

## 非目標

- 不是要把三者合併成一支腳本——職責邊界刻意分開，方便各自獨立演進版本、獨立出錯範圍。
- permission-lifecycle 不負責「要不要把某個重複操作包裝成腳本」的判斷，那是 asset-governance 的範圍；permission-lifecycle 只處理「腳本已經存在之後，如何讓呼叫它免跳允許視窗」。
