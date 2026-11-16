# permission-lifecycle test-layout 紅：skill 根目錄殘留 2026-09-30 的 jsonl 資料檔

## 觀察（2026-11-16）

- 這次修改 hook 提醒文字與 `ensure-hooks.ps1`（agent-space-rumi `badd4a2b`）後跑 `skill/permission-lifecycle/tests/self/run-all.ps1`，只有 `test-layout.ps1` 不過：
  - `FAIL: no data file execution-log.jsonl at skill root`
  - `FAIL: no data file deny-log.jsonl at skill root`
- 這兩個檔在本機 clone `agent-space-rumi/skill/permission-lifecycle/` 根目錄，時間都是 2026-09-30 15:05。已被 `.gitignore` 第 5 行忽略，所以 git status 看不到，只有這台電腦有。
- `execution-log.jsonl` 的內容是 `git reset --hard HEAD`、`git clean -f`、`git push --force origin master` 這類測試用的危險指令。推測是當時某個 self-test 或 hook 把 data dir 解析成 skill 目錄，寫錯了位置。執行資料應該寫在 `~/.claude/hooks/permission-lifecycle/`（test-layout 第 1 行的 criterion 2 [single-copy]）。
- 這次的改動之前就是紅的，不是本次造成。

## 待處理

1. 先把兩個檔搬到 data dir 的 archive（有疑慮就搬移，不刪除），讓 test-layout 轉綠。
2. 機制面：查出 9/30 是哪個 self-test 或 hook 把資料寫到 skill 根目錄。修正 data dir 的解析方式，讓測試一定寫到暫存目錄，避免再次發生。另外評估在 `ensure-hooks.ps1 -Check`／`/space-verify` 加上這類殘留檔的檢查，這樣其他電腦也能發現。
3. 其他電腦也可能有同樣的殘留，各自跑 test-layout 確認。

## Contract

目標：skill 根目錄 `skill/permission-lifecycle/`（agent-space-rumi 本機 clone）不再有殘留的 `execution-log.jsonl`、`deny-log.jsonl`，兩檔搬到 data dir 的 archive 不刪除，`test-layout` 轉綠；查明 9/30 寫錯位置的原因並確認現行程式碼已不會再發生；評估新增殘留檔檢查的必要性；其他電腦的確認另開 item 追蹤。

必須存在的成果：data dir archive 內的兩個搬移後檔案、item 內的 `## Root cause` 與 `## Evaluation` 兩段、另開的 todo item 與其 `STATE.md` 列。

驗收標準：

1. 檔案檢查：`skill/permission-lifecycle/execution-log.jsonl` 與 `skill/permission-lifecycle/deny-log.jsonl` 都不存在於 skill 根目錄（Test-Path 皆為 False）。
2. 檔案檢查：`~/.claude/hooks/permission-lifecycle/archive/` 內存在這兩個檔名的檔案（可含時間戳前綴），其 sha256 與 item 的 `## Stray file record` 段在搬移前記下的 sha256 相同，證明是搬移而非刪除或改寫。
3. `skill/permission-lifecycle/tests/self/test-layout.ps1` 結束碼為 0（結果為 GREEN）。
4. `skill/permission-lifecycle/tests/self/run-all.ps1` 結束碼為 0（結果為 GREEN）。
5. 判斷題：item 的 `## Root cause` 段指出是哪一段程式碼（含 commit hash）在 9/30 把資料寫到 skill 根目錄，並附證據；看 `## Root cause` 段，有指名程式碼與 commit 及證據即為是。
6. `skill/permission-lifecycle/tests/self/test-data-dir.ps1` 結束碼為 0（結果為 GREEN），證明現行 data dir 解析只認 `PL_DATA_DIR` 或 `USERPROFILE` 下的固定路徑、且跑完 CLI 後 skill 目錄無新增或變動檔案。
7. 判斷題：item 的 `## Evaluation` 段對「在 `ensure-hooks.ps1 -Check` 或 `/space-verify` 加殘留檔檢查」下了明確結論（加或不加）並寫出理由；看 `## Evaluation` 段，有結論且理由指向具體現有檢查或程式碼即為是。
8. 檔案檢查：同專案 `items/` 下存在另開的 todo item，內容為「其他電腦各自跑 test-layout 確認殘留」，且 `check-state-items-consistency.ps1 -ProjectPath <project-root>` 對它沒有 ORPHANED／DANGLING 輸出。

使用者原話對照表：

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | 先把兩個檔搬到 data dir 的 archive（有疑慮就搬移，不刪除），讓 test-layout 轉綠。 | 1 to 4 |
| 2 | 機制面：查出 9/30 是哪個 self-test 或 hook 把資料寫到 skill 根目錄。 | 5 |
| 3 | 修正 data dir 的解析方式，讓測試一定寫到暫存目錄，避免再次發生。 | 6 |
| 4 | 另外評估在 `ensure-hooks.ps1 -Check`／`/space-verify` 加上這類殘留檔的檢查，這樣其他電腦也能發現。 | 7 |
| 5 | 其他電腦也可能有同樣的殘留，各自跑 test-layout 確認。 | 8 |

## State Tracker

- 目前步驟：Contract 已起草，待 check-contract-ready、commit、審查
- Branch 表：

| branch | 內容 | 狀態 | commit |
|---|---|---|---|
| b1 | 兩檔搬到 data dir archive、test-layout 轉綠 | pending | |
| b2 | 寫 Root cause、Evaluation、另開 todo 3 | pending | |

- 下一步：check-contract-ready → commit → Contract review
- 阻擋：無

## Session Log

- 2026-11-16 起草 Contract（agent）。

## Contract ready output

GREEN: Contract is ready (8 acceptance criteria, 5 correspondence rows)
exit=0

## Contract review log

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: C:\ClaudeCode\work-pr\item.md mapping table maps all user sentences to criteria 1-4, 5, 6, 7 and 8; sentence 3 backed by tests/self/test-data-dir.ps1 | deviation:
contract-review-2 | yes | evidence: item.md criteria 1-4, 6 and 8 are Test-Path, exit code or script result; criterion 2 compares sha256 against the item's Stray file record; criteria 5 and 7 are judgment criteria pointing to a named item section | deviation:
contract-review-3 | yes | evidence: item.md criterion 5 (Root cause section) and criterion 7 (Evaluation section) say where to look and what counts as yes | deviation:
```

Verdict: PASS (round 1, all three questions yes)
Script output (exit 0): PASS: round 1, all three questions yes; the Contract is fixed for the run
Contract hash at PASS: 861d2f5feed35a1a
