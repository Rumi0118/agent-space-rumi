# 本地 clone 獨有 15 個 commit（synology-agent-script-maintain consistency-check-wrapper Contract 草稿與 gate FAIL 紀錄）已備份分支並對齊 NAS，需裁示是否經 NAS 端重做

## 現象
- 2026-10-10 的 `/project-run`（synology-agent-script-maintain）在本機 `~/.claude/agent-space-rumi` 直接 commit 了 15 個 commit，從未發布到 NAS（本機最新 `a17b53e`，最舊 `4f5a2e7`）。內容：
  - nas-project-consistency-check-wrapper 的 Contract（Tier 2 → 重寫為 Tier 1）四輪草稿，與第 1～4 次 gate-contract FAIL 紀錄，item 已由單檔轉為資料夾形式（`item.md` 994 行）。
  - archive `readme-goals-drift-check`、`hooks-dir-untracked` 兩項，並修正 STATE 表格列順序。
  - 新增 `todo-process-rules-review-candidates-20261010` 一項。
  - 最後 `a17b53e` 把當前 State Tracker／Session Log 寫進 wrapper item；該 item 當時狀態為「第四次 gate-contract FAIL，暫停」。
- 2026-10-14 的 `/close-check-rumi` 步驟 2 判定為「本地獨有 commit」異常：工作區乾淨，已建立備份分支 `backup/pre-sync-20261014-112600`（位於本機 clone，指向 `a17b53e`），並把本機 `master` 以 `checkout -B` 對齊 NAS／上游現況 `31e4dcb`。NAS 與上游均未動。
- 因此 NAS 上 synology-agent-script-maintain 的 STATE.md 與 items 仍是 2026-10-10 之前的樣子（無 wrapper Contract 的任何版本、無上述 2 項 archive）。
- 重驗方式：`git -C ~/.claude/agent-space-rumi branch --list 'backup/pre-sync-20261014-*'` 仍存在，且 `git -C ~/.claude/agent-space-rumi log --oneline origin/master | grep -c 'consistency-check-wrapper'` 為 0，代表尚未經 NAS 端重做。

## 為什麼 agent 不能直接處理
- `/close-check-rumi` 規定本機 clone 是唯讀鏡像，不得自動把本地獨有內容發布到 NAS；該內容是否採納需使用者裁示——Contract 已連續四次被 gate 判 FAIL、item 處於暫停狀態，不應原封發布。
- 與 [[merged-close-check-rumi-item-20261010-032900-a7d3-local-only-commits-backed-up-ps-lint-encoding]] 是同一類成因：`/project-run` 在本機 clone 直接 commit 而非在 NAS 端做。

## 建議下一步
1. 使用者裁示 wrapper 專案是否續做；續做則從備份分支取 `item.md` 與 Contract 最新版，經 NAS 端（`git show backup/pre-sync-20261014-112600:<path>` 取內容）重新 commit，並處理 gate FAIL。
2. 兩項 archive 與 process-rules-review-candidates 若仍有效，同樣從備份分支取回經 NAS 端發布。
3. 處理完後刪除備份分支；另請檢討 `/project-run` 在 synology-agent-script-maintain 的 commit 路徑為何走本機 clone。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: human judgement
```

## 2026-10-25 /auto-project-run 判定：merged（併入別的 item）

併入 [close-check-rumi-item-20261016-092000-5d1c-framework-local-only-694bbb5-backed-up.md](../items/close-check-rumi-item-20261016-092000-5d1c-framework-local-only-694bbb5-backed-up.md)。本機 clone 獨有 15 個 commit（script-maintain wrapper contract）已建 backup 分支，待判斷去留。
