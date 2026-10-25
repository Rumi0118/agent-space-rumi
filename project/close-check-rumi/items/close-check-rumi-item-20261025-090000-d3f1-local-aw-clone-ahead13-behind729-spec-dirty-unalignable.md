# 2026-10-25 收尾：本機 agent-workspace clone 仍領先 13／落後 729 且 SPEC 有未提交修改，無法對齊

## 現象
本輪 `/close-check-rumi`（起因為 `todo-self-test-runner-reads-outside-repo-false-green` 收尾，已發布 agent-workspace `ac8bdc3f`）實測：
- agent-framework（`9cbe46c`）、agent-knowledge（`c59e5f7`）、agent-workspace（`ac8bdc3f`）、agent-space-rumi（`8d40ba2`）：NAS 與上游 HEAD 一致、`status` 乾淨、無未推送 commit。
- 本機 clone：agent-framework、agent-knowledge 已與上游一致；agent-space-rumi 原落後 5 commit，工作樹乾淨，已 `merge --ff-only` 追平。
- 本機 `~/.claude/agent-workspace`：領先 `origin/master` 13 個本地獨有 commit（`b47c9b64` 往前，Contract v12／Plan v3 與 gate 紀錄，2026-10-16），落後 729 commit，`asset-maintain/project-running-maintain/CONTRACT-PLAN-EXECUTE-QA-SPEC.md` 有未提交修改（M，19+/23-，檔案 mtime 2026-10-17 13:48）。工作樹有未提交異動，依規則不強制對齊、不建備份分支覆蓋。
- 與 [[close-check-rumi-item-20261022-155000-3c8e-local-aw-clone-diverged-ahead13-behind502-dirty-and-nas-aw-peer-unpushed]] 同一現象，落後數由 502 增為 729；該 item 的 reverify 路徑寫成 `C:/Users/rumilu/...`，在本機判成 ERROR，本 item 補上本機可執行的檢查。
- 另：`framework-verify` 部署層有 `local-ai-delegate-setup: SETUP_STALE`，已由 `framework-install` 重跑 setup（connection ok、smoke PASS），複查為 OK，不另列待辦。

```reverify
check: git -C C:/Users/User/.claude/agent-workspace status --short
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理
13 個獨有 commit 與未提交的 SPEC 修改是否仍有價值（上游 729 commit 內可能已含 SPEC 新版），需要使用者價值裁示；工作樹有未提交內容，規則禁止強制覆蓋或清除。

## 建議下一步
- 使用者裁示本機 13 個獨有 commit 與 SPEC 未提交修改的去留：要保留者經 NAS 端重做，其餘用 `archive-move`／備份分支封存後把本機對齊到 `origin/master`。
- 裁示完成後，把 3c8e 與本 item 一併封存。
