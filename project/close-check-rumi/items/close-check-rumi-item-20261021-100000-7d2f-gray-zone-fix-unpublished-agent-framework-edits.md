# agent-framework 本機 clone 有已改好但未 publish 的 gate／project-run 修改（灰色地帶三項補法）

## 現象

`~/.claude/agent-framework`（本機 clone，HEAD e910364，與 NAS、上游一致）工作區有 5 個已修改、未 commit 的檔案：`commands/gate-qa.md`、`skills/gate/SKILL.md`、`skills/gate/tests/self/self-test-no-names-unmet-requirement.ps1`、`skills/project-run/SKILL.md`、`skills/project-run/tests/self/self-test-contract-review-and-nonoverlap-stop.ps1`。內容是使用者 2026-10-21 對「灰色地帶三項」的裁示（重派帶 evidence 位置且限一次、Contract 修改後須重審、§16 (d) 排除缺紀錄類的 no 並禁止主 session 自行分類）。兩支 self-test 已 GREEN，`gate-qa.md` 已同步到 `~/.claude/commands`。尚未 commit／publish、尚未重跑 `/gate-maintain`、尚未局外審查。完整 diff 已存：`agent-workspace/asset-maintain/project-running-maintain/evidence/gray-zone-fix-20261021.patch`；裁示與進度記在 `agent-workspace/asset-maintain/project-running-maintain/items/todo-project-run-review-followup-notes-20261021.md`。

```reverify
manual: 在 agent-framework 本機 clone 跑 git status，若沒有上述 5 個 M 檔且 SKILL.md 含 "reopens the review for the amended clauses only"，即已處理
```

## 為什麼 agent 不能直接處理

這批修改屬共享治理檔（agent-framework）。原定流程是改完先跑 `/gate-maintain`、tests/self、由沒參與的 agent 局外審查，通過才 publish；使用者在中途要求「先記錄到 ITEM」後即收尾，這幾步還沒做，不能把未審查的治理檔變更直接推上去。

## 建議下一步

1. 在該 clone 確認 5 個檔案仍是 patch 內容（或用 patch 還原：`git apply gray-zone-fix-20261021.patch`）。
2. 重跑 `/gate-maintain`、兩支 self-test 與 `tests/self` 全套。
3. 由沒參與的 agent 局外審查，通過後經 `git-sync-*`／`sync-upload-ahead` publish，並更新 follow-up item 的 State Tracker。
4. 順帶處理該 item 缺口 1–3、6。
