---
description: 把四個 repo（agent-framework／agent-knowledge／agent-workspace／agent-space-rumi）的本地 clone／NAS／上游三層拉到完全同步（他人未發布內容先存 backup 分支再對齊，不遺失），再依 /framework-install 流程拉齊部署層。
argument-hint: "[只處理的 repo 名稱，預設四個全做]"
---

# /git-fix

載入 SKILL `git-fix`，對四個 repo（或 `$ARGUMENTS` 指定的）執行 Part A 三層同步，再對 agent-framework、agent-space-rumi 執行 Part B 部署層修復並重跑 verify。

## 0. Read gate

Read these files with the Read tool: this command file, the `[[git-fix]]` skill's `SKILL.md` and its `README.md`. Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.

- 目標是三層 HEAD 一致、`git status` 乾淨，目標優先於各條作法；他人未發布內容先存 `backup/pre-sync-*` 分支並記 item，再對齊，不 stash、不 rebase。
- NAS 端原生 commit + push；本地 clone 只 fetch 並對齊 NAS，不從本地 push。
- 不強制覆蓋；`REFUSED:` 原樣回報後繼續下一項。
- 修不好的事項寫成待辦 item。
- 結束前逐 repo 跑 `git status --porcelain`、`git rev-parse HEAD`（本地、NAS）與 `git ls-remote`（上游）並引用輸出；有任一層不乾淨或 HEAD 不同就回 Part A，不回報完成。「他人 WIP 沒碰、記成待辦」不算完成。
- 完成後簡短回報：每個 repo 三層是否一致、建立了哪些 `backup/pre-sync-*` 分支、記在哪裡。
