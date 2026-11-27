# archive_item.py 只認一種 STATE.md 已完成表頭，別的專案封存時直接中斷（機制）

**狀態**：待辦（todo）
**記錄日期**：2026-10-21
**來源**：/auto-project-run 2026-10-21 盤點本專案時實際重現
**Priority**：Medium

## 現象

- `~/.claude/skills/auto-project-run/script/archive_item.py` 的 `DONE_HEADER` 寫死 `| 項目 | 完成日期 | 說明 |`，新列一律加在表尾、格式為 `| [label](target) | date | basis |`。
- 本專案 STATE.md「已完成索引」表頭是 `| 項目 | 摘要 | 檔案 |`，新列放最上方。2026-10-21 封存 3 項時第一項就 `ValueError: header not found` 中斷（未寫入任何檔案），改由一次性包裝腳本重用 `locate_item`／`remove_pending_row`／`move_item`／`rewrite_links_in_tree`，自行依本專案格式插列完成。
- 另：`rewrite_links_in_tree` 只改 `](...)` 連結，不改 `[[todo-...]]` 式引用（本專案大量使用）；封存後這類引用仍指向舊名。

## 讓問題不再出現的方向

- 已完成列的位置與格式取自專案本身（例如找 `## 已完成索引` 下第一個表格，依表頭欄位與既有列的排序放新列），而不是寫死一種表頭；找不到時照舊報錯不寫入。
- 決定 `[[todo-<slug>]]` 引用要不要一併改名（或明定不改、由一致性檢查容許）。
- 補 tests 覆蓋「兩種表頭」與「找不到表頭」。

## Done criteria

- 對本專案、token-saving、asset-maintenance（已完成表 `| 項目 | 檔案 |`）三種 STATE.md 各跑一次 `archive_item.py`（暫存複本），皆封存成功、一致性檢查 exit 0。
- 已發布，`verify-published` 通過。

## State Tracker

- 目前階段：待辦。

## Session Log

- 2026-10-21：/auto-project-run 機制化步驟開項。

## 2026-10-24 再次重現（/auto-project-run 步驟 2）

- 本專案封存 17 項（1 done、3 dropped、13 merged）時同樣因表頭不同無法直接用 `archive_item.py`，改以包裝腳本 import `locate_item`／`retarget`／`remove_pending_row`／`move_item`／`rewrite_links_in_tree`／`sync_heading_counts`，自行依本專案格式插列，再把新列移到表頂。
- 新發現：資料夾形式 item 的 STATE 列連到 `items/todo-<slug>/item.md`，比對 `](items/todo-<slug>)` 找不到列；包裝腳本需同時接受 `](old_rel)` 與 `](old_rel/`。修函式時一併納入 tests。

## 2026-10-25 併入（/auto-project-run 步驟 3）

併入 todo-archive-name-double-prefix-done-todo-backend-stale（`/home/jenkins/agent-workspace/asset-maintain/project-running-maintain/archive/merged-archive-name-double-prefix-done-todo-backend-stale.md`）：該項原文寫明「若同類錯誤再出現，併入本項」，同類錯誤已再出現（2026-10-24 封存的 runner 項也是 `done-todo-` 雙前綴）。`archive/` 內目前的雙前綴實例共 6 個：

- `archive/done-todo-backend-stale-nas-main-tree-blocks-read-and-write`
- `archive/done-todo-contract-review-sticky-stop-bootstrap-deadlock-20261022.md`
- `archive/done-todo-contract-review-sticky-stop-has-no-takeover-path-20261022`
- `archive/done-todo-framework-install-cannot-reach-upstream-gate-v1-4-3-nas-master-behind-20261022.md`
- `archive/done-todo-self-test-runner-reads-outside-repo-false-green`
- `archive/done-todo-verify-contract-review-loop-product-with-r10-criterion-20261022`

要處理的內容：封存改名一律經過封存腳本（`todo-` 換成前綴，不保留在名稱裡），讓雙前綴不再產生；這 6 個既有實例是否改名、改名時同步改寫指向它們的連結，一併決定。

另外觀察到：照全專案字串取代改寫舊路徑時，會連帶改到已封存 item 內逐字貼入的工具輸出（例如 `DANGLING: items/...`、`EQUAL items/...`），等於竄改證據；本次已手動還原。封存腳本的連結改寫只該動 Markdown 連結，不該動證據段的純文字。

## 2026-10-26 再發生（/auto-project-run 步驟 3）

上游 e1f4b122（手動結案 execute-division 基準線項）又產生 2 個雙前綴實例，archive/ 內 `done-todo-` 共 8 個：

- `archive/done-todo-baseline-red-execute-division-selftests-outside-repo-and-content-20261025`（資料夾形式）
- `archive/done-todo-delegation-selftests-targets-not-in-repo-20261025.md`

表示結案仍未經過封存腳本；與 `close-check-rumi-item-...` 的「project-run 結案（§9）未指向 archive_item.py」是同一缺口的兩面，修本項時一併讓 §9 指向腳本。

## 2026-10-27 再發生（/auto-project-run）

gate-qa 鏡像 item 結案（上游 fc5f6d83）又產生 `archive/done-todo-gate-qa-local-mirror-lacks-evidence-folder-20261025`，`done-todo-` 雙前綴共 9 個。archive_item.py 現已有 `--rename` 可把既有實例改成 `done-<slug>`（只改連結路徑、不改標籤，見 `todo-archive-item-rename-does-not-rewrite-link-labels`）；是否對 9 個實例執行，仍屬本項待決。


同日實跑：對本專案執行 `archive_item.py <root> project-run-state-items-consistency-py-has-no-source-20261027 <basis> --prefix dropped`，rc=1、stderr `done index: header not found`，STATE.md 與 item 均未變動。原因：本專案已完成表欄位是「項目／摘要／檔案」，沒有日期欄，`find_done_header` 需要日期＋項目＋依據三欄才認得，退回內建表頭 `| 項目 | 完成日期 | 說明 |` 也找不到。本輪 5 項封存因此改手動處理（刪待辦列、加已完成列、移檔、改連結）。

## 2026-10-27 移出（/auto-project-run 範疇檢查）

- 原專案：`/home/jenkins/agent-workspace/asset-maintain/project-running-maintain`。
- 判定依據：auto-project-run 的 command 與 skill（含 archive_item.py）都在 agent-space-rumi；使用者 2026-10-27 回答：「移到 /home/jenkins/agent-space-rumi/project/space-install」。本專案 STATE.md「範疇」段：「本專案僅追蹤『/project-run 流程本身』的治理維護」。
- 移往：`/home/jenkins/agent-space-rumi/project/space-install`。

## 2026-10-27 相關 item（/auto-project-run 步驟 3）

- project-run §9 結案指向 archive_item.py 的 item：`/home/jenkins/agent-workspace/asset-maintain/project-running-maintain/items/close-check-rumi-item-20261023-131500-7d2e-project-run-closeout-not-using-archive-item-py.md`

## 2026-10-28 再次發生（/auto-project-run asset-maintenance）

- `/home/jenkins/agent-workspace/asset-maintain/asset-maintenance`：已完成表的表頭是 `| 項目 | 檔案 |`，`archive_item.py` 寫死 `| 項目 | 完成日期 | 說明 |`，回 `done index: header not found`。
- 同專案的待辦列多數用反引號寫路徑（不是 markdown 連結），`archive_item.py` 回 `No STATE.md table row links…`。
- 本輪改用一次性腳本封存 13 項；封存前、後的一致性檢查都沒有新增發現。

## 2026-10-28 待辦列改成連結後仍卡已完成表（/auto-project-run asset-maintenance 步驟 3 合併）

- asset-maintenance 的待辦列已全部改成 markdown 連結（`done-state-index-link-format-vs-consistency-check`），`archive_item.py` 找得到待辦列，但更新已完成表時回 `done index: header not found`（表頭 `| 項目 | 檔案 |`）。重現：`python -I <archive_item.py> <只含 STATE.md、items/、archive/ 的複本> mid-orphan-pages test-only --prefix done` → exit=1。
- 驗收已併入上方 Done criteria（第三種版面）。
- 原 item：`/home/jenkins/agent-workspace/asset-maintain/asset-maintenance/archive/merged-archive-item-two-column-done-table.md`。

- 2026-10-28 再現（/auto-project-run synology-agent-script-maintain）：該專案已完成表頭是 `| 日期 | 摘要 | 檔案 |`，`archive_item.py` 對 36 個 item 全部回 `done index: header not found`（exit 1，未改動）；本輪改以其 `remove_pending_row`／`sync_heading_counts`／`move_item`／`rewrite_links_in_tree` 加自寫完成列組合封存。另：`remove_pending_row` 掃整份 STATE.md，已完成表裡若有文字連結指向同一 item 會被一起刪（本輪 `todo-sgb-stale-rebase-merge-autostash-recover-20261021` 撞到，得 2 列），呼叫端需限定在待辦表。

## 2026-10-30 併入（asset-maintenance /auto-project-run review-3）

- 併入 asset-maintenance `archive/merged-archive-item-two-column-done-index-20261030.md`（NAS：`/home/jenkins/agent-workspace/asset-maintain/asset-maintenance/archive/merged-archive-item-two-column-done-index-20261030.md`）：2026-10-30 asset-maintenance review 封存 4 項時，`archive_item.py` 對其 `| 項目 | 檔案 |` 已完成表仍回 `done index: header not found`，改以手動「刪待辦列、在已完成表末加兩欄列、改名、補封存段」完成。
- 該項要處理的內容已在上方 Done criteria（第三種版面）：找得到兩欄表頭、新列沿用該表欄數、三欄表行為不變，tests 補兩欄表案例。

## 2026-11-03 再發生（asset-maintenance /auto-project-run review-2）

- 以 `--prefix dropped` 封存 `nas-main-tree-blocked-by-unpublished-review-wip-20261103` 時同樣 `done index: header not found`，exit 1，未改任何檔案；asset-maintenance 已完成表仍為兩欄 `| 項目 | 檔案 |`。
- 本次照 2026-10-30 先例，以 `archive_item.py` 自己的函式（locate_item、retarget、remove_pending_row、sync_heading_counts、move_item、rewrite_links_in_tree）手動完成，新列沿用兩欄；`check_state_items_consistency.py` rc=0。

## 機制連結（2026-11-27，/auto-project-run review-3）

- 同一機制的 item 已在 project-running-maintain：/home/jenkins/agent-workspace/asset-maintain/project-running-maintain/items/todo-archive-item-py-three-column-done-table-20261116.md（2026-11-27 synology-agent-script-maintain 封存 16 項時全部印 `done index: header not found`）。
