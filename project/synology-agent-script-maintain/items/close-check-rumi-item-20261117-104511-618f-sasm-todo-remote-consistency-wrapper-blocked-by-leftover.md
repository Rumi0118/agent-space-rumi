# 2026-11-17 步驟 1：synology-agent-script-maintain 的新待辦（遠端一致性檢查包裝腳本）因 LEFTOVER 誤報未發布，全文暫存於此

## 現象

`/close-check-rumi` 步驟 1 的 Intent 2 找到一個不需 LLM 的固定動作（對只在 NAS 上的專案跑 STATE／items 一致性檢查，每次都要手動建空殼樹），依收尾要求 1 應寫成待辦並發布到 `agent-space-rumi/project/synology-agent-script-maintain`。item 已寫好、`-FixOrphan` 也補上索引列，但腳本固定印 `LEFTOVER: items/README.md` 並 exit 1（同 [[close-check-rumi-item-20261116-170800-9d2a-consistency-script-leftover-false-positive-on-readme]] 的誤報，該專案的 items/ 與 archive/ 也各有 README.md），依規則「exit 非 0 不發布」，所以沒有進 synology-agent-script-maintain。為了不讓內容只留在本機暫存，全文與索引列放在本 item 下方。

```reverify
check: test -f C:/Users/rumilu/.claude/agent-space-rumi/project/synology-agent-script-maintain/items/todo-remote-project-consistency-check-wrapper-20261117.md
still-true-if: exit-nonzero
```

## 為什麼 agent 不能直接處理

發布的前提是一致性腳本 exit 0；誤報來自 agent-framework 的共用腳本 `skills/project-run/script/check-state-items-consistency.ps1`，修它要走 project-run 的 item 流程，收尾中不該為了讓 exit 變 0 而改共用腳本或刪 README.md。

## 建議下一步

1. 先修 LEFTOVER 誤報（見 [[close-check-rumi-item-20261116-170800-9d2a-consistency-script-leftover-false-positive-on-readme]]）。
2. 修好後，把下方「待辦全文」存成 `project/synology-agent-script-maintain/items/todo-remote-project-consistency-check-wrapper-20261117.md`，對該專案跑 `-FixOrphan`（或手動加下方索引列，表頭計數 +1），exit 0 後同一個 commit 發布；本 item 即由 reverify 轉 RESOLVED。

應補進 synology-agent-script-maintain `STATE.md` 待辦索引表的列（base 8e085234 時表頭改為「待辦索引表（81 項）」）：

```
| 2026-11-17 | 對 NAS 上的專案跑 STATE／items 一致性檢查，缺一支免手動的包裝腳本 | [todo-remote-project-consistency-check-wrapper-20261117](items/todo-remote-project-consistency-check-wrapper-20261117.md) |
```

### 待辦全文

````markdown
# 對 NAS 上的專案跑 STATE／items 一致性檢查，缺一支免手動的包裝腳本

建立：2026-11-17（/close-check-rumi 步驟 1，Intent 2 固定動作）

## 現象

- 對只存在於 NAS（`agent-workspace`、`agent-space-rumi`）、本機沒有完整 clone 的專案改 `STATE.md` 後，要跑 `check_state_items_consistency.py`／`check-state-items-consistency.ps1`，每次都手動做同一串動作：
  1. `synology-git-backend -Action find -RemotePath <專案>/items|archive|slides -Pattern '*'` 列出遠端檔名；
  2. 在本機依檔名建空殼檔（只為了讓檢查器判斷檔案存在）；
  3. 疊上改過的 `STATE.md` 與新 item，再跑檢查器。
- 2026-11-16 為 agent-workspace-maintain 新增 item 時又做一次；第一次因為 `cp` 目標被當成檔案、python 路徑被 MSYS 轉錯而重跑。
- 空殼樹不含其他專案的檔案，跨專案連結（`../project-running-maintain/...`）一律報 DANGLING，要人工判斷是否誤報。

```reverify
manual: 檢查 synology-agent-script 或 synology-git-backend 是否已有「對遠端專案跑一致性檢查」的 action（例如 `-Action check-consistency -RemotePath <專案>`）；有則現象不成立。
```

## 為什麼是固定動作

列檔名、建空殼、跑檢查器、回報 exit code 全部可機械完成，不需要 LLM 判斷；只有跨專案 DANGLING 是否誤報需要判斷，可由腳本對 `../` 開頭的連結另查遠端是否存在來消除。

## 建議做法（交本專案 /project-run 決定）

- 在 NAS 端直接對 working tree 跑檢查器（檔案本來就在），或由 synology-agent-script 新增一個 action：給專案遠端路徑與本機改過的檔案清單，回傳檢查結果與 exit code。
- `../` 跨專案連結改到遠端核對存在與否，不再一律報 DANGLING。

只記錄動作存在；是否實作、做在哪支腳本，由使用者另外裁示。
````

## 2026-12-01 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：暫存了一筆應發布到 synology-agent-script-maintain 的 todo（遠端一致性檢查 wrapper），因 LEFTOVER 誤報未發布；前置條件是 project-running-maintain 修好 9d2a
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）
