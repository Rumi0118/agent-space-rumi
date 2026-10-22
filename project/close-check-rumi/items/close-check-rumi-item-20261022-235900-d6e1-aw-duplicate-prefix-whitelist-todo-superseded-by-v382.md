# 2026-10-22 收尾：token-saving 的 `todo-state-items-consistency-folder-prefix-whitelist` 與已完成的 project-run v3.8.2 重複，item 仍開著

## 現象
`/auto-project-run` 封存機制 run（token-saving）在 gate-qa 期間，把「`check-state-items-consistency.ps1` 的資料夾前綴白名單沒有 `merged-`／`dropped-`」記成 agent-workspace `asset-maintain/token-saving/items/todo-state-items-consistency-folder-prefix-whitelist.md`（High）。同日另一個 session 在 project-running-maintain 以 agent-framework `14aa87b`／`e700fda`（project-run v3.8.2）處理了同一缺口：腳本第 42 行白名單已含 `merged|dropped`，並新增自測 `self-test-check-state-items-consistency-archive-prefix.ps1`。token-saving 那一筆因此成為重複的未結 item，`STATE.md` 仍列為待辦。

```reverify
check: nas ls /home/jenkins/agent-workspace/asset-maintain/token-saving/items
still-true-if: contains todo-state-items-consistency-folder-prefix-whitelist.md
```

## 為什麼 agent 不能直接處理
要把該 item 結案（`dropped-`／`merged-` 併入 project-running-maintain 已完成的那筆）需要先確認 v3.8.2 確實涵蓋它列出的全部情形（它另提到封存後 item 資料夾內檔案的判斷），並改動 agent-workspace 兩個專案的 `items/`／`archive/`／`STATE.md`；token-saving 與 project-running-maintain 的 agent-workspace 內容可能仍有別的 session 在寫，本輪收尾不碰。

## 建議下一步
1. 在 token-saving 專案內，對照該 item 的「現象」與 `e700fda` 的腳本與自測，確認全涵蓋後，依 asset-set §1 以 `merged-` 封存，檔內以相對連結指向 project-running-maintain 已完成的那筆。
2. 封存後跑 `check-state-items-consistency.ps1 -ProjectPath` 確認 token-saving 無 ORPHANED／DANGLING。
3. 同時檢視 token-saving 的 `todo-auto-project-run-skill-provenance-wording-stale`（Low）是否仍成立。
