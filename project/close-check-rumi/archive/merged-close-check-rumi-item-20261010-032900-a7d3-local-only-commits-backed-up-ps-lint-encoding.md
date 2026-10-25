# 本地 clone 獨有 4 個 commit（ps-lint-encoding 專案 Contract gate FAIL 中途狀態）已備份分支並對齊 NAS，需裁示是否經 NAS 端重做

## 現象
- 2026-10-10 的 `/project-run`（synology-agent-script-maintain）在本機 `~/.claude/agent-space-rumi` 直接 commit 了 4 個 commit，從未發布到 NAS：
  - `190a6b3` ps-lint-encoding Contract (Tier 3)
  - `d511533` archive 6 resolved todos（6 個 todo-*.md 移到 archive/，STATE.md 6 列改為已完成，標題 128/27 項）
  - `2906ec9` contract gate FAIL 紀錄
  - `62d1f66` Session Log
- `/close-check-rumi` 步驟 2 判定為「本地獨有 commit」異常：已建立備份分支 `backup/pre-sync-20261010-032504`（位於本機 clone，含上列 4 commit），並把本機 `master` 以 `checkout -B` 對齊 NAS 現況 `d56bf7d`。NAS 與上游均未動。
- 因此 NAS 上 synology-agent-script-maintain 的 STATE.md 仍把那 6 項列為待辦、item `todo-ps-script-ascii-bom-lint-and-version-pin-bump-20261007.md` 仍沒有 Contract／gate 紀錄；使用者已裁示的範圍（只做 ps-lint-encoding，落點 work-script，Tier 3）只存在備份分支。
- 重驗方式：`git -C ~/.claude/agent-space-rumi branch --list 'backup/pre-sync-20261010-*'` 仍存在，且 `git -C ~/.claude/agent-space-rumi log --oneline origin/master | grep -c 'ps-lint-encoding Contract'` 為 0，代表尚未經 NAS 端重做。

## 為什麼 agent 不能直接處理
- `/close-check-rumi` 規定本機 clone 是唯讀鏡像、不得自動把本地獨有內容發布到 NAS；該內容是否採納需使用者裁示（其中 Contract 文字已被 gate 判 FAIL，不應原封發布）。
- 使用者關閉視窗、無法即時回覆。

## 建議下一步
1. 6 項歸檔（`d511533`）有明確證據、使用者當時已批准，建議在 NAS 端重做：從備份分支取該 commit 的檔案，經 NAS 端原生 `git commit --only` 發布。
2. Contract（`190a6b3`）需先依 gate 否項（contract-2/3/6/8）重新起草：只給位置（含 SPEC）、逐條證據檔路徑、逐字貼入，再重跑 `/gate-contract`；`2906ec9`／`62d1f66` 的 gate 紀錄與 Session Log 可一併帶過去作為歷史。
3. 完成後刪除備份分支，並用 archive-move 處理暫存目錄 `C:\ClaudeCode\tmp-gate`（一般刪除指令會被 hook 擋）。
4. 以後在本機 clone 做 project 流程時，改在 NAS 端或經 backend publish 發布，避免再產生本地獨有 commit。

相關：[[close-check-rumi-item-20261008-211500-c2d9-agent-workspace-nas-wip-skipped-and-local-clone-realign]]

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: human judgement
```

## 2026-10-25 /auto-project-run 判定：merged（併入別的 item）

併入 [close-check-rumi-item-20261016-092000-5d1c-framework-local-only-694bbb5-backed-up.md](../items/close-check-rumi-item-20261016-092000-5d1c-framework-local-only-694bbb5-backed-up.md)。本機 clone 獨有 4 個 commit（ps-lint-encoding）已建 backup 分支，待判斷去留。
