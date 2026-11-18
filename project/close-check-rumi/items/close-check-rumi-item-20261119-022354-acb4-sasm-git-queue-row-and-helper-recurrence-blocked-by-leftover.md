# 2026-11-19 步驟 1：synology-agent-script-maintain 的 git 排隊 item 索引列與 helper 再發紀錄，因 LEFTOVER 誤報未發布，全文暫存於此

## 現象

`/close-check-rumi` 步驟 1 依收尾要求 1，要把兩筆內容發布到 `agent-space-rumi/project/synology-agent-script-maintain`：

1. `items/todo-sgb-git-queue-sheet-20261118.md` 已在 clone（commit 01be8204），但 `STATE.md` 待辦索引表缺它的索引列。
2. `items/todo-sgb-publish-sync-sequence-helper-20261029.md` 要補一行 2026-11-19 再發紀錄。

發布前跑 `check-state-items-consistency.ps1 -ProjectPath <synology-agent-script-maintain> -FixOrphan`，固定印 `LEFTOVER: items/README.md` 並 exit 1，原因同 [[close-check-rumi-item-20261116-170800-9d2a-consistency-script-leftover-false-positive-on-readme]]。依規則「exit 非 0 不發布」，兩筆都沒有進 synology-agent-script-maintain，全文放在本 item 下方。前例同 [[close-check-rumi-item-20261117-104511-618f-sasm-todo-remote-consistency-wrapper-blocked-by-leftover]]。

```reverify
check: grep -q todo-sgb-git-queue-sheet-20261118 C:/Users/Synology/.claude/agent-space-rumi/project/synology-agent-script-maintain/STATE.md
still-true-if: exit-nonzero
```

## 為什麼 agent 不能直接處理

發布的前提是一致性腳本 exit 0。誤報來自 agent-framework 的共用腳本 `skills/project-run/script/check-state-items-consistency.ps1`，修它要走 project-run 的 item 流程。收尾中不該為了讓 exit 變 0 而改共用腳本，也不該刪 README.md。

## 建議下一步

1. 先修 LEFTOVER 誤報（見 [[close-check-rumi-item-20261116-170800-9d2a-consistency-script-leftover-false-positive-on-readme]]）。
2. 修好後，對 synology-agent-script-maintain 跑 `-FixOrphan`，或手動把下方索引列加到待辦索引表最後，表頭計數 +1（base cbcc5c2 時為 81 → 82 項）。
3. 把下方 helper 再發紀錄 append 到 `items/todo-sgb-publish-sync-sequence-helper-20261029.md` 的紀錄清單最後。
4. 一致性腳本 exit 0 後，兩筆同一個 commit 發布。STATE.md 有索引列後，本 item 由 reverify 轉 RESOLVED。

應補進 `STATE.md` 待辦索引表的列：

```
| 2026-11-19 | sgb 發布排隊：多台電腦搶 NAS 鎖時，用試算表分頁排隊並看得到誰拿到鎖 | [todo-sgb-git-queue-sheet-20261118](items/todo-sgb-git-queue-sheet-20261118.md) |
```

應 append 到 helper item 的行：

```
- 2026-11-19（/close-check-rumi 步驟 1 Intent 2）：再次發生。sgb v2.32.0 以 `sync-upload-ahead -TempWorktree` 發布 40feca68 後，手動接了 `merge-ff`，但沒對齊本機 clone；本機 sgb 是指向 clone 的 junction，所以部署仍停在 v2.31.0，直到使用者問「已經實際套用了嗎」才補 `git merge --ff-only origin/master`。建議下一步不變，新動詞要包含本機 clone 對齊（有他人未提交修改時只 ff、不動那些檔）。
```
