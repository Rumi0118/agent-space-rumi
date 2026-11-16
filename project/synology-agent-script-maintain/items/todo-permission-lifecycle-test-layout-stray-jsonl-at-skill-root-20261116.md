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
