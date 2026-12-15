# git queue sheet：SHEET_DOWN 後原列不關閉，LOCK_TIMEOUT 的持有者不是實際的 NAS 鎖持有者

來源：2026-12-15，Domotz 7.2.2 fork session 用 `sync-upload-ahead` 發布 agent-workspace（commit 9844d1a），連續 6 次 `LOCK_TIMEOUT`。使用者看 queue sheet 第 4088 列寫「持有」、機器是本機 `10202-DT-005`，但錯誤訊息的持有者是 `10206-DT-016:11820`。使用者原話：

> 為什麼持有鎖的跟表格寫的不一樣
> 誰沒有照規矩做?有沒有辦法避免?

> 把 queue 的改善記成 synology-git-backend 的 item

## 證據（queue sheet `16hxfbz5j4kWqgimnzrCbcQAGCzTOnHu`，tab `git 排隊`，2026-12-15 讀取）

| 列 | token | repo | 狀態 | 結果 |
|---|---|---|---|---|
| 4083 | 10206-DT-016:11820:e4cb5b10 | agent-workspace | 逾時 | STALE_TAKEOVER（心跳停在 09:23:55） |
| 4087 | 10202-DT-005:4740:b24587c8 | agent-workspace | 逾時 | 心跳只有進場那一次 |
| 4088 | 10202-DT-005:12608:762458d9 | agent-space-rumi | **持有**（停住） | 空白 |
| 4089 | 10206-DT-016:15660:ea78cd95 | agent-workspace | 逾時 | 心跳只有進場那一次 |
| 4091 | 10202-DT-005:12608:762458d9 | agent-space-rumi | 完成 | `OK 34b6e01; SHEET_DOWN` |
| 4092 | 10202-DT-005:4740:b24587c8 | agent-workspace | 完成 | `LOCK_TIMEOUT:...; SHEET_DOWN; CUT_IN:10206-DT-016:11820:...` |
| 4097 | 10206-DT-016:15660:ea78cd95 | agent-workspace | 完成 | `OK 8bbacaa; SHEET_DOWN; CUT_IN:10206-DT-016:11820:...` |
| 4095 | 10206-DT-016:4324:de569e61 | agent-workspace | 逾時 | 心跳到 09:41:55，held 空白 |
| 4101 | 10202-DT-005:8788:c7267b32 | agent-workspace | 完成 | `OK 9844d1a; CUT_IN:10206-DT-016:4324:...` |

## 問題

1. **SHEET_DOWN 後原列不關閉**：sheet 讀寫失敗時，呼叫改成只用 NAS 鎖，結束後由 `Invoke-SgbQBacklogFlush`（`git-queue-sheet.ps1`）把結果「另外 append 一列完成」，原本那列沒有更新。所以 4087／4088／4089 停在「等待／持有」，結果另外寫在 4091／4092／4097。同 repo 後面有人排隊時，原列會在 600 秒後被標成逾時；沒有人排隊的 repo（例如 4088 的 agent-space-rumi）會一直顯示「持有」，看的人會誤以為那台機器還拿著鎖。
2. **LOCK_TIMEOUT 的持有者不是 NAS 鎖持有者**：`Enter-SgbQueue` 逾時時，`Owner` 是 sheet 上排在前面那一列的 token（`$blocker.Token`），不是 NAS 鎖的持有者。實際拿著 NAS 鎖的是 `10206-DT-016` 的 pid 11820（後來是 4324），sheet 心跳已停、NAS 鎖還在（見 4092／4097／4101 的 `CUT_IN`）。錯誤訊息沒有分開這兩者，使用者對照 sheet 看不出是誰擋住的。

拿著 NAS 鎖卻停了心跳的 process 本身屬於 [todo-sgb-lock-left-by-killed-call-blocks-publish-10min-20261029](todo-sgb-lock-left-by-killed-call-blocks-publish-10min-20261029.md)（已補 2026-12-15 證據）；呼叫卡住、被呼叫端關掉的原因屬於 [todo-sgb-queue-sheet-write-hangs-no-timeout-20261215](todo-sgb-queue-sheet-write-hangs-no-timeout-20261215.md)。本 item 不重複這兩件。

## 要做

1. backlog flush 時，依 token 找到原本那一列，更新成「完成」並寫入結果；找不到原列才 append。
2. LOCK_TIMEOUT 的訊息與結果欄分開寫「sheet 上排在前面的列」和「實際的 NAS 鎖持有者」（含 age）。

## 驗收

- 用 `SGB_QUEUE_FAKE_FILE` 模擬：進場寫入一列後讓 sheet 失敗（`SGB_QUEUE_FAKE_FAIL=1`），呼叫完成，再以正常 sheet 跑下一次呼叫；fake sheet 裡原列變成「完成」且結果正確，沒有同 token 的第二列。
- 模擬 sheet 前列與 NAS 鎖持有者不同的情況，LOCK_TIMEOUT 輸出同時列出兩者的 token。

## State Tracker

- 2026-12-15：建立，未開始。
