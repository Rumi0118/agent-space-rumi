# item 87：`skill/permission-lifecycle/watermark.json` 以未追蹤檔案存在 agent-space-rumi 本機 clone，造成 `/space-verify` 長期判 DIRTY

來源：`/close-check-rumi` 2026-10-08 步驟 1/4。

## 現象

- 本機 clone `C:\Users\Synology\.claude\agent-space-rumi` 的 HEAD 與 origin 一致（`df17a96`），唯一的 `git status` 異動是 `?? skill/permission-lifecycle/watermark.json`（內容 `{"count":53,"date":"2026-10-07"}`，非本 session 所寫，早於本次任務就存在）。
- `/space-verify` 步驟 1 以 `-IgnorePatterns`（只含 `*.basehash` 等三項）跑 `sync-status.ps1`，回 `DIRTY`，步驟 2 部署層檢查因此被短路（只能另外手動跑，7 項部署項目逐項 `OK`）。
- 同一個檔名在 `C:\Users\Synology\.claude\hooks\permission-lifecycle\watermark.json` 是 permission-lifecycle 的資料檔；repo 內的這份看起來是有人把資料檔複製進 skill 目錄，或某個腳本把 `$DATA_DIR` 解析錯到 repo 內。
- 另外 `git add -A skill` 會把它掃進 commit（本 session 的 `/project-run` 已踩過一次，已 reset 重做）。

## 為什麼 agent 不能直接處理

- 這是別的 session／工具留下的檔案，來源未確認；不確定它是否仍被某個腳本讀取，不能直接刪除（刪除前依規定要有零價值把握）。
- 修法有兩條且屬治理檔動作：(a) 在 `.gitignore` 加 `skill/permission-lifecycle/watermark.json`；(b) 在 `/space-verify` 的 `-IgnorePatterns` 補一項。兩者都動共用設定，需使用者裁示。

## 建議下一步

1. 先查是誰寫入（`permission-lifecycle-clean.ps1` 的 `update-watermark` 是否曾以 repo 路徑執行；本輪步驟 6 已改用 `hooks\permission-lifecycle\` 那份，該份更新為 2026-10-08）。
2. 確認無讀取者後，用 `archive-move` 或 `.trash` 清掉 repo 內那份，並在 `.gitignore` 加規則防再發；或改在 `space-verify` 的忽略清單補一項。

## 2026-10-08 復發補充

- 本輪步驟 4：`/space-verify` 同步層 `DIRTY`（僅此一檔），`/space-install`（bootstrap-install.ps1）因此 `RESULT: REFUSED (sync-status=DIRTY)`；七個部署項目逐項 check 皆 `OK`，實際部署沒有問題。
- 本輪步驟 6 從 `~/.claude/skills/permission-lifecycle`（junction 指向 repo 內的 `skill/permission-lifecycle`）執行 `update-watermark`，把 `{"count":53,"date":"2026-10-08"}` 又寫回 repo 內這份——即上面「建議下一步 1」要避免的路徑；同一份下 `list-stale` 報 `rule-log is empty`、`analyze` 報 `analyze-execution-log.ps1 not found next to this script`（腳本在上一層目錄，不在 `script/`），所以本輪稽核實際上只能做到 update-watermark。
- 為什麼 agent 不能直接處理：同上（治理檔／共用設定需使用者裁示）。
- 建議下一步：同上；另外 `/permissions-organize` 應改從 `hooks\permission-lifecycle\` 實際資料目錄執行，才有 rule-log 可稽核，也不會再污染 repo。

## 2026-10-08 再復發補充（第三次，/project-run 後的 /close-check-rumi）

- 現象：步驟 4 `/space-verify` 同步層 `DIRTY`（僅 `?? skill/permission-lifecycle/watermark.json`），`bootstrap-install.ps1` 回 `RESULT: REFUSED (sync-status=DIRTY)`，七個部署項目未動。步驟 2 的 `git-sync-upload-ahead` 也因同一檔 `dirty-worktree` 跳過本機對齊（上傳 NAS 已成功，e199d53）。
- 處置：因本機與上游兩側 tree 逐檔相同（`git diff HEAD origin/master` 無輸出），已手動建備份分支 `backup/pre-sync-*` 並 `checkout -B master origin/master`，三層 HEAD 一致為 e199d53；唯一未達標處是這個未追蹤檔。
- 步驟 6 這次改從 `~/.claude/hooks/permission-lifecycle/` 執行，`list-stale` 與 `analyze` 都有資料（rule-log 20 筆），watermark 寫在該處而非 repo。repo 內這份是舊值，沒人再寫入。
- 為什麼 agent 不能直接處理：刪除或 gitignore 它屬於治理檔／共用設定變更，需使用者裁示是否有其他讀取者。
- 建議下一步：沿用上文；最小做法是在 `space-verify` 的 `-IgnorePatterns` 加 `skill/permission-lifecycle/watermark.json`，或把該檔 `archive-move` 後在 `.gitignore` 加規則。
