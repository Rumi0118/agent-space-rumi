# check-state-items-consistency.ps1 把 items/README.md 回報為 LEFTOVER 並 exit 1，synology-agent-script-maintain 的新待辦因此沒有發布

## 現象

2026-11-27 `/close-check-rumi` 步驟 1 依收尾要求第 1 條，要把 Intent 2 的固定動作寫進 `project/synology-agent-script-maintain`。新 item 與 `STATE.md` 索引列已由 `-FixOrphan` 補上（輸出 `FIXED: items/todo-tmp-clone-published-check-action-20261127.md`、`FIXED-COUNT ... header=88 -> 89`），但腳本同時印出 `LEFTOVER: items/README.md` 並以 exit 1 結束。依規則「exit 非 0 不發布」，該 item 本輪沒有發布。SKILL 文件寫的是腳本會排除 `README.md`，但實際行為把它列為 LEFTOVER。

未發布的 item 內容（原檔名 `items/todo-tmp-clone-published-check-action-20261127.md`）摘要如下，以便日後補發：
- 標題：把「判斷 tmp 暫存 clone 是否已全部發布」寫成 synology-agent-script action
- 現象：判斷 `~/.claude/tmp/apr-ts-20261125` 能否刪時，手動跑 `git fetch origin master`、`git merge-base --is-ancestor <發布 commit> origin/master`、`git diff --ignore-cr-at-eol --stat <發布 commit> -- <路徑>`（濾掉只差 CRLF／mode）、對 untracked 檔比對上游 blob 的 md5（去 `\r`）；一般 `git diff --stat origin/master` 會顯示 2254 files changed，看不出真差異。
- 建議：新增 `tmp-clone-published-check` action，參數 `-ClonePath`、`-Ref`（預設 `origin/<目前分支>`）、`-Paths`；唯讀，輸出 `SAFE-TO-DISCARD` 或 `HAS-UNPUBLISHED` 加逐檔清單。

```reverify
check: grep -c LEFTOVER C:/Users/Synology/.claude/skills/project-run/script/check-state-items-consistency.ps1
still-true-if: exit0
manual: local path not portable
```

## 為什麼 agent 不能直接處理

`check-state-items-consistency.ps1` 屬於 project-run（agent-framework 的 governed asset），修改要走 /asset-set + /execute-division；收尾流程中不能動。繞過 exit 1 直接發布會違反收尾要求第 1 條。

## 建議下一步

1. 查 `check-state-items-consistency.ps1` 的 LEFTOVER 判斷，確認 `README.md` 是否應排除（SKILL §11 寫排除 `README.md` 與 `_` 開頭檔），走治理流程修正並補回歸測試。
2. 修好後，依上面的內容在 `project/synology-agent-script-maintain/items/` 重建 `todo-tmp-clone-published-check-action-20261127.md`（三段式、附 reverify block），跑 `-FixOrphan` 確認 exit 0，再與 `STATE.md` 同一個 commit 發布。

相關既有 item：[[close-check-rumi-item-20261127-101900-f5e5-consistency-script-readme-false-leftover]]（同一個腳本誤判，本 item 另記被擋下的 sasm 待辦內容）。
