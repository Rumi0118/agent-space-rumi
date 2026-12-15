# 2026-12-15 收尾對齊時存下的三個 backup/pre-sync-* 分支（他人未發布 WIP）

來源：/close-check-rumi 收尾（2026-12-15，機器 User 帳號）。歸屬：他人未發布 WIP 與 `backup/pre-sync-*` 分支，本專案。

## 現象

```reverify
check: git -C C:/Users/User/.claude/agent-framework branch --list backup/pre-sync-20261215-143530-clone
still-true-if: nonempty
check: git -C C:/Users/User/.claude/agent-workspace branch --list backup/pre-sync-20261215-143555-clone
still-true-if: nonempty
check: git -C C:/Users/User/.claude/agent-space-rumi branch --list backup/pre-sync-20261215-144337-clone
still-true-if: nonempty
```

收尾步驟 2 時，三個本機 clone 帶著別的 session 未發布的內容。依 `[[git-fix]]`，先用 `git-snapshot-backup -Align` 存成備份分支（已推到 NAS 與上游，三層 `SYNCED`），再把 clone 對齊到上游。對齊前的檔案原樣複本在 `C:\ClaudeCode\tmp\.trash\20261215\<repo>-<時間>\`。

1. `agent-framework`：`backup/pre-sync-20261215-143530-clone`（sha `5d60b4ace850775697bfcd65dfea3ca016b3b017`）
   - `M skills/execute-division/SKILL.md`
   - `M skills/execute-division/tests/self/strict-utf8-payload.ps1`
   - `M skills/local-queue/SKILL.md`
   - `M skills/local-queue/tests/run-all.sh`
   - `A skills/local-queue/script/__pycache__/queue.cpython-313.pyc`（編譯快取，不是內容，不必合併）
2. `agent-workspace`：`backup/pre-sync-20261215-143555-clone`（sha `50fdae5adc757dd915ef1aef903b9d9bb367acd6`）
   - `project-running-maintain`：`STATE.md`、`done-check-gate-ready-inv7...` item、`todo-framework-docs-still-cite-project-run-contract-20261215.md`、`todo-project-run-contract-misses-completion-user-prompt-append-spec-rewrite-20261214` 資料夾（`item.md`、`evidence/` 五個檔、`verify-b3v.py`）
   - `token-saving`：`STATE.md`、`close-check-rumi-item-20261204-131600-c7e2-local-queue-run-all-tests-over-100s-on-windows.md`、`todo-baseline-red-local-queue-readme-lint-and-crlf-bullets-20261215.md`
3. `agent-space-rumi`：`backup/pre-sync-20261215-144337-clone`（sha `25a2a4d8b59781af2a304bca932bc261f4850a6f`）
   - `M project/synology-agent-script-maintain/archive/done-sgb-async-publish-outbox-single-drainer-20261215/item.md`（sgb outbox 那個 session 封存時對 item 的最後修改，其後該 session 已自行提交 master `6e577f9c`）

## 為什麼 agent 不能直接處理

這些是別的 session 的工作內容，哪些要保留、合到哪個專案由原 session 或使用者判斷；agent 只負責存下來並對齊，不代為合併。

## 建議下一步

1. 原 session 或使用者用 `git diff master...<備份分支>` 比對，確認內容是否已在 master（第 2 項多半已被後續提交吸收）。
2. 已吸收或不要的，用 `git-fix` 的 branch-absorb 流程刪備份分支；要保留的，合進對應專案。
3. 備份分支處理完，一併清掉 `C:\ClaudeCode\tmp\.trash\20261215\` 的三份對齊前複本。
