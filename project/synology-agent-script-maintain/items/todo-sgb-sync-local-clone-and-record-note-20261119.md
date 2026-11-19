# sgb 新增 sync-local-clone 與 record-note 兩個 action

- 建立：2026-11-19（延續 [todo-sgb-git-queue-fail-detail-20261119](todo-sgb-git-queue-fail-detail-20261119.md) 的操作失誤檢討）
- 類型：功能增強（synology-git-backend）
- Priority：中

## 使用者原話

> 為什麼這些都沒記錄?這個表一個大功用就是記錄這些方便日後改善，機制上我們還要改什麼才會記

> 這個要開（A：sync-local-clone）／這個要開（B：record-note）

> A+B 合成一個 item

> 這個 git 排隊表跟 SGB 都是我個人用的
> 不要把個人用跟公用的混雜
> 這一條重新規劃

> 這個擺放的位置有點奇怪
> 我原本預期他要修改在 /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain
> 可是處理方向跟我想要處理的好像不一樣
> 幫我重新統整一下

> 幫我看是不是可以併進
> todo-sgb-sync-local-clone-and-record-note-20261119.md
> /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain
> 然後都在SGB做

## 背景

2026-11-19 發布後對本機 clone 做 `git reset --hard origin/master`，NAS main tree 尚未追上 upstream，clone 一度退回舊 commit（已用 backup branch 還原，無資料遺失）。失誤是本機直接下的 git 指令，不經 sgb，表看不到；手寫表格列也沒有正式入口。

## 設計

- A `sync-local-clone`：一個指令做 `realign-main-tree` → 驗證發布的 sha 已在 origin/master → 自動建 backup branch → 才 reset 本機 clone。任一步失敗就停下，並把原因寫進「git 排隊」表。
- B `record-note`：用 `-Summary`、`-Detail` 寫一列 NOTE 到「git 排隊」表，沿用 I..M 欄與 `SGB_QUEUE_NOTE`，寫入前遮掉密碼類字串。
- 版本 bump、SPEC、SKILL.md、README.md 同步；TDD。
- 失誤記錄全部在 sgb 內完成（併入原 close-check-rumi item，見下方「併入紀錄」）：
  - 經 sgb 的動作失敗：照現有機制自動寫進「git 排隊」表（I..M 欄，見 [todo-sgb-git-queue-fail-detail-20261119](todo-sgb-git-queue-fail-detail-20261119.md)）。
  - 不經 sgb 的本機 git 失誤：改用 A `sync-local-clone` 走正規流程（失敗自動寫表）；已經發生的，用 B `record-note` 補一列。
  - 不在收尾時檢查，不改共用或個人版的收尾 SKILL；claude-fail-count 與 item State Tracker 不在這條範圍內。

## 併入紀錄

- 2026-11-19：原 `agent-space-rumi/project/close-check-rumi/items/todo-close-check-rumi-record-mistakes-three-places-20261119.md`（收尾時檢查三處有沒有記到失誤）併入本 item，原檔以 `merged-` 封存。使用者裁示：放到 synology-agent-script-maintain，併進本 item，都在 sgb 做，只管「git 排隊」表。

## 使用者裁示（2026-11-19）

1. A、B 都要做，合成一個 item。
2. 另提的 D（直接打 reset 的 PreToolUse 護欄）不做：/simply-check 判無出處，且與 2026-09-30 使用者要求移除 reset 硬擋的裁示衝突。

## Contract

### 目標與必須存在的成果

在 synology-git-backend（sgb，個人用，只動「git 排隊」表）新增兩個 action：

- `sync-local-clone`：一個指令依序做 `realign-main-tree`、驗證發布的 sha 已在 origin/master、自動建 backup branch、才 reset 本機 clone；任一步失敗就停下，不動本機 clone，並把原因寫進「git 排隊」表。
- `record-note`：以 `-Summary`、`-Detail` 寫一列 NOTE 到「git 排隊」表，沿用 I..M 欄與 `SGB_QUEUE_NOTE`，寫入前先遮掉密碼類字串。

成果：兩個 action 的程式、對應離線測試、版本升為 v2.34.0、SPEC / SKILL.md / README.md 同步、已發布。範圍外：共用或個人版收尾 SKILL、claude-fail-count、item State Tracker、PreToolUse reset 護欄（D）。

### 驗收標準

1. `synology-git-backend.ps1` 的 `-Action` ValidateSet 與 `capabilities`（describe 輸出的清單）都含 `sync-local-clone` 與 `record-note`；evidence：`tests\sync-local-clone-record-note.tests.ps1` 的 describe/ValidateSet 斷言 GREEN。
2. `record-note -Summary <s> -Detail <d>` 在隊列開啟時寫入恰好一列 NOTE 到「git 排隊」表：摘要與細節依既有 I..M 欄規則（沿用 `Write-SgbQOwnRow` 的欄位規則）寫入、L 欄為 `SGB_QUEUE_NOTE`（若有設）、M 欄為 sgb 版本；evidence：`tests\sync-local-clone-record-note.tests.ps1`（使用 `SGB_QUEUE_FAKE_FILE`）的 record-note 寫列斷言 GREEN。
3. `record-note` 寫入前以 `Hide-SgbQSecret` 遮掉密碼類字串：`-Summary` 或 `-Detail` 含 `password=hunter2`、`token: abc123` 這類字串時，寫進表的內容不含 `hunter2`、`abc123`；evidence：同一測試檔的遮罩斷言 GREEN。
4. `record-note` 缺 `-Summary` 或 `-Detail` 時拒絕並以非 0 結束碼結束、不寫列；隊列關閉或表不可用時不丟例外中斷呼叫端，行為與既有隊列 action 一致（沿用 backlog / SHEET_DOWN 機制）；evidence：同一測試檔的拒絕與 SHEET_DOWN 斷言 GREEN。
5. `sync-local-clone` 成功路徑：依序 `realign-main-tree` → 確認指定的發布 sha 已在 origin/master → 在 reset 之前建好 backup branch（名稱含時間戳、指向 reset 前的本機 HEAD）→ 才把本機 clone reset 到 origin/master；輸出含 backup branch 名稱與 reset 前後 sha；evidence：`tests\sync-local-clone-record-note.tests.ps1` 以免遠端的本機 bare repo 情境驗證順序、backup 指向、reset 結果，GREEN。
6. `sync-local-clone` 任一步失敗都停下且不 reset 本機 clone：realign 失敗、發布 sha 不在 origin/master、backup branch 建立失敗各是一個情境，每個情境都驗證本機 HEAD 與工作樹不變，並在「git 排隊」表寫一列說明失敗步驟與原因（`SGB_QUEUE_FAKE_FILE` 可驗）；evidence：同一測試檔這三個失敗情境斷言 GREEN。
7. `sync-local-clone` 遇本機 clone 有未提交變更時拒絕 reset，不動任何檔案（使用者的工作不被丟掉），並寫表；evidence：同一測試檔的 dirty-tree 情境斷言 GREEN。
8. `sync-local-clone` 結果走既有 `Write-SgbResult`（status／code／side_effects／safe_next_action），成功列出 reset 與 backup 為 side_effects，失敗給出 BLOCKED 或 FAILED 與 safe_next_action；evidence：同一測試檔的結果欄位斷言 GREEN。
9. 版本升為 v2.34.0：`synology-git-backend.ps1` 標頭版本註解與 `git-queue-sheet.ps1` 的 `$script:SgbQVersion` 都是 `2.34.0`；evidence：`tests\sync-local-clone-record-note.tests.ps1` 的版本斷言 GREEN。
10. 既有離線測試不退化：`tests\run-offline.ps1` 結束碼為 0（最後一行 `OFFLINE-TESTS-EXIT: 0`），且其輸出中沒有 `RED` 行；evidence：`script/record-command.ps1` 記進 item `## Session Log` 的輸出。
11. SPEC 同步：`Synology-git-backend-SPEC.md` 描述兩個新 action；`tests\spec-gate\check-sgb-spec.ps1` 的結果 `SUMMARY mismatches=0`（結束碼 0）；evidence：記進 item `## Session Log` 的輸出。
12. 文件同步：`SKILL.md` 與 `README.md` 描述兩個新 action 與版本 v2.34.0（SKILL.md 的 contract actions 數量與 describe 實際清單一致，由 spec-gate 判定）；`synology-agent-script-maintain` 的 `README.md` 與 STATE 列提到本 item；evidence：`check-sgb-spec.ps1` 結束碼 0 加 `grep` 於上述檔含 `sync-local-clone` 與 `record-note` 的輸出，記進 item `## Session Log`。
13. 範圍限制：本次改動只動 `skill/synology-git-backend/**` 與 `project/synology-agent-script-maintain/**`；共用／個人版收尾 SKILL、claude-fail-count 未被改動，且沒有新增任何 PreToolUse reset 護欄；evidence：`git diff --name-only <起點 sha>..<本 run 的 commit>`（起點 sha 與 commit 記在 item `## State Tracker` 分支表）列出的路徑全在上述兩個目錄內，記進 item `## Session Log`。
14. 發布與安裝後成立（總檢查在發布與安裝之後才跑）：變更已經 synology-git-backend 發布，`verify-published` 對本 run 的 commit 通過、upstream 含該 commit；`~/.claude/skills/synology-git-backend` junction 指向的 ps1 `describe` 清單含兩個新 action；evidence：`verify-published` 輸出與 describe 輸出，記進 item `## Session Log`。
15. 用法於實機通過：以真實本機 clone 執行一次 `record-note -Summary ... -Detail ...`（內容不含密碼）後，「git 排隊」表多出一列 NOTE（或在表不可用時進 backlog）；evidence：該指令輸出與表列／backlog 位置記進 item `## Session Log`。

### 使用者原話對照表

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | 為什麼這些都沒記錄?這個表一個大功用就是記錄這些方便日後改善，機制上我們還要改什麼才會記 | 2 to 8, 15 |
| 2 | 這個要開（A：sync-local-clone）／這個要開（B：record-note） | 1 to 8 |
| 3 | A+B 合成一個 item | 1 to 15 |
| 4 | 這個 git 排隊表跟 SGB 都是我個人用的 | 13 |
| 5 | 不要把個人用跟公用的混雜 | 13 |
| 6 | 這一條重新規劃 | out of scope: 指示重新規劃本 item，規劃結果即本 Contract 與設計段，不是成品需求 |
| 7 | 這個擺放的位置有點奇怪 | out of scope: 對 item 位置的觀察，處置結果見第 8、13 句對應的標準 |
| 8 | 我原本預期他要修改在 /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain | 12, 13 |
| 9 | 可是處理方向跟我想要處理的好像不一樣 | out of scope: 對先前方向的意見，不是成品需求；新方向由第 13、14 句與裁示 2 對應的標準涵蓋 |
| 10 | 幫我重新統整一下 | out of scope: 指示重新統整 item，已由本 Contract 與設計段完成，不是成品需求 |
| 11 | 幫我看是不是可以併進 | out of scope: 併入動作已完成並記在「併入紀錄」，不是本 run 成品需求 |
| 12 | todo-sgb-sync-local-clone-and-record-note-20261119.md | 12 |
| 13 | /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain | 12, 13 |
| 14 | 然後都在SGB做 | 13 |
| 15 | A、B 都要做，合成一個 item。 | 1 to 8 |
| 16 | 另提的 D（直接打 reset 的 PreToolUse 護欄）不做：/simply-check 判無出處，且與 2026-09-30 使用者要求移除 reset 硬擋的裁示衝突。 | 13 |

### 收尾後驗證（DONE 之後才做，不列入驗收標準）

- 改 `done-` 前綴、STATE.md 移到已完成、`archive_item.py` 封存：由主 session 於收尾後執行並把結果記進 item。

### Contract check output

```
GREEN: Contract is ready (15 acceptance criteria, 16 correspondence rows)
```

## State Tracker

| 日期 | 狀態 | 說明 |
|---|---|---|
| 2026-11-19 | TODO | 開 item，尚未動手 |
| 2026-11-19 | TODO | 併入 close-check-rumi 的「三處記錄」item：失誤記錄改由 sgb 完成，只管排隊表；尚未動手 |
| 2026-11-19 | CONTRACT | Contract 已 commit（baad79e）並通過 fresh 審查 round 1（全是，hash 693344429e8131a9）；下一步：基準線 → 轉資料夾 → start 標記 |

## Contract review log

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: items\todo-sgb-sync-local-clone-and-record-note-20261119.md, 使用者原話 lines 7-27 against the correspondence table. Every verbatim sentence maps to a criterion; rows 6, 7, 9, 10 and 11 are out of scope with reasons. | deviation:
contract-review-2 | yes | evidence: items\todo-sgb-sync-local-clone-and-record-note-20261119.md, Contract criteria 1-15. Criteria 1-9 decided by GREEN of tests\sync-local-clone-record-note.tests.ps1; 10 by exit code of run-offline.ps1; 11 by exit code of check-sgb-spec.ps1; 14 by verify-published and describe; 12, 13 and 15 point to output stored in the Session Log. | deviation:
contract-review-3 | yes | evidence: items\todo-sgb-sync-local-clone-and-record-note-20261119.md, criteria 12, 13, 14 and 15 each name where to look and what counts as yes. | deviation:
```

Verdict: PASS (round 1, all three questions yes)
Script output (exit 0): PASS: round 1, all three questions yes; the Contract is fixed for the run
Contract hash at PASS: 693344429e8131a9
