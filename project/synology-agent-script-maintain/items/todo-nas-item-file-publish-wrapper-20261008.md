# 待辦：NAS 上 item 檔「scp 覆蓋 + pathspec commit」固定動作包成 wrapper action

## 現象

2026-10-08 `/project-run` 處理 `todo-cross-machine-audit-log-aggregation` 期間，同一個固定動作重複約 8 次：本機改 `item.md` → `scp` 覆蓋 NAS 上同路徑 → NAS 端 `git commit -m ... -- <item 資料夾>`（pathspec 限定，避免夾帶他人未提交檔案）→ `git log --oneline -1`。每次都是純機械步驟，不需要 LLM 判斷。

## 為什麼不能直接處理

這是新增 `synology-git-backend`／`synology-agent-script` 的 action（共享腳本資產），需使用者裁示是否值得做，並需遵守 wrapper 的 baseline 與 MSYS 路徑轉譯限制（見 MEMORY 既有觀察），不是本次收尾能順手做的事。

## 建議下一步

評估新增一個 `publish-item` 類 action：輸入本機檔、遠端路徑與 commit message，內部做 baseline 核對、覆蓋、pathspec commit，並回傳 commit hash；先查現有 `write` ＋ `publish` 是否已能涵蓋，不能再新增。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-nas-item-file-publish-wrapper-20261008.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-nas-item-file-publish-wrapper | `delegate/ts-cls-sasm-nas-item-file-publish-wrapper/out/classify.tsv` | 待回收 |

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。
