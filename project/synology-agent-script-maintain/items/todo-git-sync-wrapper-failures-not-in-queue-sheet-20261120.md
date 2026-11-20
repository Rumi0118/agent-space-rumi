# git-sync-upload-ahead 在 wrapper 層失敗時，git 排隊表沒有任何紀錄

- 建立：2026-11-20
- 類型：缺口（synology-agent-script `git-sync-*` × synology-git-backend 排隊表）

## 使用者原話（2026-11-20）

> 你下面說的這些問題都沒有記錄到表格上
> 你這樣之後想要改進就查不到資料找不到原因
>
> 先跟我說為什麼沒有記錄
> 怎麼改善可以讓下一次會有記錄
> 提案要先通過 simply-check 再給我

（「下面說的這些問題」＝同一 session 回報的：agent-workspace `df7f9c18` 發布不出去，因 merge origin/master 被另一 session 未提交的 `agent-workspace-maintain/items/todo-deployed-commands-drift-install-blocked-by-dirty-clone/item.md` 擋住。）

## 案例（2026-11-20，10401-DT-010，agent-workspace）

| 次 | wrapper 結果 | 排隊表 |
|---|---|---|
| 1 | backend 上傳成功 `5f73987`，之後本機對齊時 `ok:false reason:dirty-worktree` | 只有 backend 那列 `sync-upload-ahead 完成 OK 5f73987`；dirty-worktree 沒記 |
| 2 | 上傳前預檢：本機與 origin 分岔且工作樹 dirty，不能 rebase，`Nothing was uploaded` | 沒有任何列 |
| 3 | 手動 `git merge origin/master` 被別人 dirty 檔擋（`would be overwritten by merge`），再跑 wrapper 同第 2 次 | 沒有任何列 |

同 session 另有 agent-space-rumi：wrapper 預檢 rebase 衝突（`STATE.md`）自動 abort → agent 手動 `git merge origin/master`、手解 STATE.md 衝突後發布 `aa626d3`；表上同樣沒有任何列。

使用者追加原話（2026-11-20）：

> 這些 git 操作問題也都沒有在表格上面

回補：2026-11-20 02:33Z 用 backend `record-note` 補了 5 列 NOTE（agent-workspace 3、agent-space-rumi 2，L 欄 `session 8f2085b9 / 2026-11-20`）。

## 為什麼沒有記錄

- 排隊表只由 backend 寫：`git-queue-sheet.ps1` 的 `Enter-SgbQueue`／`Complete-SgbQueue` 只在 backend「會取 NAS 鎖的動作」裡跑（`Synology-git-backend-SPEC.md:46`）。
- `git-sync-upload-ahead` 的預檢（分岔、dirty、rebase 衝突）在 synology-agent-script 裡、呼叫 backend 之前就 throw，backend 沒被呼叫 → 沒有列。
- 上傳後的本機對齊（`Complete-UploadAlignment`）在 backend 那列已關成 `OK` 之後才跑 → 對齊失敗寫不進去。
- synology-agent-script 沒有任何呼叫 `queue-hold`／`queue-release` 的地方。
- agent 手動做的 git 操作（merge、解衝突、被別人 dirty 檔擋住而停手）完全不經過 backend。backend v2.34.0 已有 `record-note`（`Synology-git-backend-SPEC.md:74`，來源 `archive/done-sgb-sync-local-clone-and-record-note-20261119` 使用者原話「這個表一個大功用就是記錄這些方便日後改善」），但 synology-agent-script、git-fix 與 agent-framework 的 skills／commands 都沒有任何規則要 agent 在這些時候呼叫它，所以本 session 也沒呼叫。

## 相關

- [todo-sgb-git-queue-fail-detail-20261119](todo-sgb-git-queue-fail-detail-20261119.md)（DONE，sgb v2.33.0）：backend 列加 I～M 欄（摘要／細節／持有時間／工作識別／版本）。仍只有 backend 寫表，不涵蓋本 item 的 wrapper 層失敗；P1 寫入時沿用 I 摘要、J 細節欄放原因與擋住的檔案／commit。

## 提案（第 3 輪修訂：P1、P2 撤回併成 P3；P3(a) 限縮到 backend 不留列的兩種失敗）

| # | 提案 |
|---|---|
| P3 | 用 backend 既有 `record-note -Summary -Detail` 記錄 git 失敗，不新增 backend 參數、不延長佔隊：(a) `git-sync-*` wrapper 只在 backend 不會留列的兩種失敗呼叫 `record-note`：呼叫 backend 前的預檢失敗（分岔、dirty、rebase 衝突），以及 backend 列已關成 OK 之後的本機對齊失敗（backend 自己的 FAIL 已有列，不重複記）（Summary＝`FAIL:<reason>`，Detail＝branch、commit、擋住或衝突的檔案）；(b) synology-agent-script SKILL 的 `git-sync-*` 段加一條：wrapper 失敗後 agent 自己做的 git 處理（手動 merge／rebase、解衝突、因別人的檔案停手）也用 `record-note` 記一列。出處：`Synology-git-backend-SPEC.md:74`、本 item 與 `archive/done-sgb-sync-local-clone-and-record-note-20261119` 的使用者原話 |

## simply-check

第 1 輪（P1、P2）2026-11-20，局外唯讀 agent 答（原文）：

simply-1 | yes | evidence: Synology-git-backend-SPEC.md:46；todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120.md:8,12；todo-sgb-git-queue-sheet-20261118.md:35,40；git-queue-sheet.ps1:462-520 | deviation:

判定：SIMPLY PASS。附帶影響（agent 提出）：整段 hold 會讓同 repo 其他機器多等本機預檢與對齊的時間。

第 2 輪（P1、P2、P3）2026-11-20，局外唯讀 agent 答（原文）：

simply-1 | no | evidence: todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120.md:49-51 (提案 table); Synology-git-backend-SPEC.md:46,74; git-queue-sheet.ps1:579-618 (queue-hold/queue-release/Invoke-SgbRecordNote); archive/done-sgb-sync-local-clone-and-record-note-20261119/item.md:9,40 | deviation: P1 (holding the queue for the whole `git-sync-upload-ahead` span with queue-hold, `-QueueToken` and queue-release) and P2 (a new `-QueueResult` parameter on queue-release) add mechanisms that merging with P3 could replace: the wrapper can write its own result (`OK <sha7>` or `FAIL:<reason>` plus the blocking file or commit) with the existing `record-note -Summary -Detail` (SPEC:74, the user's words 「這個表一個大功用就是記錄這些方便日後改善」). That needs no new backend parameter. The longer queue hold, which makes other machines wait through local pre-checks and alignment, has no source; the user ruling cited for queue-hold is about batch uploads not being cut in on, not about recording results.

判定：SIMPLY FAIL。處理：P1、P2 刪除，wrapper 自身結果併入 P3(a)（見上方提案表）。

第 3 輪（P3）2026-11-20，局外唯讀 agent 答（原文）：

simply-1 | no | evidence: todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120.md:49 (P3), :36-37; project/synology-agent-script-maintain/Synology-git-backend-SPEC.md:46,74; archive/done-sgb-sync-local-clone-and-record-note-20261119/item.md:9,40 | deviation: P3(a) makes the wrapper call `record-note` "在任何失敗結束前" (before any failed exit). That includes failures the backend already writes as a FAIL queue row (SPEC:46 「每筆排隊列都記下結果」). For those, P3(a) adds a duplicate NOTE row that nothing calls for. The item's own sources only find gaps in the wrapper's pre-checks before the backend is called and in local alignment after the backend row is closed (item:36-37). So (a) should be limited to those two cases. The rest of P3(a) and all of P3(b) point to SPEC:74 and the user's words.

判定：SIMPLY FAIL。處理：P3(a) 限縮到預檢失敗與對齊失敗兩種（見上方提案表）。

第 4 輪（P3 限縮後）2026-11-20，局外唯讀 agent 答（原文）：

simply-1 | yes | evidence: todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120.md:49 (P3), :8-13, :29, :35-39; project/synology-agent-script-maintain/Synology-git-backend-SPEC.md:46-47,74; archive/done-sgb-sync-local-clone-and-record-note-20261119/item.md:9,36,40; skill/synology-agent-script/SKILL.md:237-259; skill/synology-git-backend/git-queue-sheet.ps1:597-602 | deviation:

判定：SIMPLY PASS。

## 裁決

2026-11-20 使用者以 AskUserQuestion 回答「要照 /project-run 實作嗎？」：

> 都上傳
> 我在另外一台電腦做

→ 採 P3，實作在另一台電腦進行。
