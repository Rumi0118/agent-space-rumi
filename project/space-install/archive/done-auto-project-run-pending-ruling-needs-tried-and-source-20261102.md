# /auto-project-run run 模式的待裁決沒有要求附「已試」與「出處」（機制）

- 建立：2026-11-02（使用者指示，原文見 `skill/auto-project-run/USER-PROMPT.md` 2026-11-02 段）
- 類型：機制

## 現象

2026-11-01 run 模式在 `agent-workspace/asset-maintain/agent-workspace-maintain` 寫了 4 條待裁決（commit `5c87f31f`、`a1e615ef`、`decd21ab`）：

- 沒先用現成工具（`synology-git-backend` 的 `find`／`grep`／`read`、`sync-upload-ahead -TempWorktree`）就寫待裁決。
- `todo-framework-verify-nas-master-behind-own-upstream-not-reported-20261022.md` 的待裁決與該項 10/29「已裁決」的「每次都查」矛盾。
- 同一段 push 衝突的文字貼在多個 item 上。

結果這些 item 因為有 `- [ ]` 而變成不可跑，下一輪 review 還會拿去問使用者。

## 機制缺口

`commands/auto-project-run.md` 共用「卡在工具或規則限制時」已要求先用現成工具，但「item 內的交接段」的待裁決格式沒有要求寫出試過什麼、卡在哪條出處；review-1「收待裁決」也只檢查問題是否已不存在。

## 方向（2026-11-02 使用者裁示：照最小改法）

只改 `commands/auto-project-run.md` 兩處，不新增腳本、subagent 或跨 item 比對：

1. 「item 內的交接段」待裁決格式加「已試：<用過的現成工具與結果>」「出處：<卡住它的 SPEC 章節或使用者原話>」，不得與該 item「已裁決」矛盾。
2. review-1「收待裁決」：沒寫出已試、沒寫出出處、或與已裁決矛盾的條目不問，改成 `- [x]`，下一行寫 `無效待裁決（<日期>）：<缺什麼或與哪條已裁決矛盾>`。

既有那 4 條交給下一輪 review 依新規則處理（使用者裁示），本項不動 agent-workspace。驗收：改完跑 `/simply-check`，PASS 就收（使用者裁示）。

## State Tracker

- 目前階段：完成。已修改 `commands/auto-project-run.md`（待裁決格式、review-1 收待裁決）。

## 結案（2026-11-02）

- /simply-check（fresh 唯讀 subagent）答案行：`simply-1 | yes | evidence: commands/auto-project-run.md:42、:101；items/todo-auto-project-run-pending-ruling-needs-tried-and-source-20261102.md:20-27；skill/auto-project-run/USER-PROMPT.md:171-187（2026-11-02 段）；project/space-install/README.md「範圍」 | deviation:` → SIMPLY PASS。
- 依使用者裁示「改完跑 /simply-check 就收」，以 SIMPLY PASS 代替 /gate-qa 驗收。
