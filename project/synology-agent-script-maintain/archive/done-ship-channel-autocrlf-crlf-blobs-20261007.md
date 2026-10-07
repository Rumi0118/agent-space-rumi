# todo：上傳通道會把 CRLF 工作副本整檔送上 NAS

來源：2026-10-07 `/project-run`。與既有 `todo-agent-space-rumi-local-clone-autocrlf-noise-20261002` 同源，這次是造成實際整檔改寫的實例。

## 現象

本機 clone `core.autocrlf=true`，編輯後的檔案是 CRLF；原樣 scp 上 NAS 不做換行轉換，commit fbc01ea 因此把 ps1、SKILL.md、USER-PROMPT.md 整檔改成 CRLF（約 4300 行差異），d79f318 才還原。

## 為什麼 agent 不能直接處理

怎麼修（上傳通道加換行檢查、clone 設 `autocrlf=false`、加 `.gitattributes`）影響所有使用者的共用流程，需使用者決定；通道腳本屬治理資產。

## 建議下一步

1. 合併處理或交叉引用 `todo-agent-space-rumi-local-clone-autocrlf-noise-20261002`。
2. 提出三個修法選項請使用者裁示。

## 處理紀錄（2026-10-07，使用者裁示選修法 1；輕量 Tier 2）

Contract：repo 加 `.gitattributes`（`* text=auto eol=lf`、壓縮檔 binary），並把 index 內 CRLF/混合換行檔正規化為 LF；內容不變。
- AC-1 PASS：`.gitattributes` 已提交（commit 73c5d1b）。
- AC-2 PASS：`git add --renormalize .` 恰好動到事前列出的 66 檔（與 `_crlf-renormalize-list-20261007.md` 逐檔比對無差），`git diff --cached -w --stat` 為空（僅換行變更）。
- AC-3 PASS：提交後 `git ls-files --eol` 中 i/crlf、i/mixed 為 0。
- AC-4 PASS：staged 內 9 個 ps1（含 permission-lifecycle 的 hooks/script）以 LF 內容做 PowerShell Parser 檢查，皆無語法錯誤。
- 未採用修法 2（本機 autocrlf false）與修法 3（上傳通道換行檢查）；通道仍可能送出 CRLF 工作副本，但 `.gitattributes` 會在 NAS 端 commit 時正規化為 LF。
