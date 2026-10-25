# 本地 agent-workspace clone 分歧且過期（本地獨有 13 個 commit、落後 466 個，另有未提交的 SPEC 修改）

## 現象
- 2026-10-22 收尾步驟 2：本地 `~/.claude/agent-workspace` 相對 `origin/master` 為「本地獨有 13 個 commit、落後 466 個」（本地獨有 commit 是 2026-10-16 16:24–17:18 的 Contract v11/v12、Plan v3、Plan QA Gate 3a/3b 紀錄，HEAD `b47c9b64`），`merge --ff-only` 失敗。
- 工作樹有 1 個未提交修改：`asset-maintain/project-running-maintain/CONTRACT-PLAN-EXECUTE-QA-SPEC.md`（mtime 2026-10-17 13:48，+19／−23 行，例如把「Plan QA」改稱「Plan 審查（/gate-plan）」、把逐段 QA 改成 /gate-execute）。
- 備份分支 `backup/pre-sync-20261016-1400` 已存在；NAS 與上游兩層本輪一致，NAS 端工作樹乾淨。
- 與既有項目為同一現象的延續：[[merged-close-check-rumi-item-20261021-020350-ea86-aw-synocam-wip-and-local-aw-clone-diverged]]、[[close-check-rumi-item-20261021-180000-d5a3-local-clones-fw-aw-rumi-modified-not-aligned-r19]]（其 reverify 只檢查 framework 與 space 兩個 clone，故顯示 RESOLVED，但 aw 部分仍成立，因此不封存）。

```reverify
check: git -C C:/Users/User/.claude/agent-workspace status --short
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理
- 工作樹有未提交修改，依規則不強制覆蓋；該 SPEC 修改是否已含在上游（上游 SPEC 之後有多次改版）需要比對內容與判斷取捨。本地獨有的 13 個 commit 只在本機與備份分支，是否需經 NAS 端重做由使用者決定。

## 建議下一步
1. `git diff origin/master -- asset-maintain/project-running-maintain/CONTRACT-PLAN-EXECUTE-QA-SPEC.md` 看本地修改是否已被上游涵蓋；已涵蓋就 `git stash` 保存。
2. 確認 `backup/pre-sync-20261016-1400` 含有那 13 個 commit（`git branch --contains b47c9b64`）後，`git checkout -B master origin/master` 對齊。
3. 本地獨有的 Plan v3／Gate 紀錄若仍有價值，從備份分支取出，經 NAS 端重做。

## 2026-10-25 /auto-project-run 判定：merged（併入別的 item）

併入 [close-check-rumi-item-20261025-090000-d3f1-local-aw-clone-ahead13-behind729-spec-dirty-unalignable.md](../items/close-check-rumi-item-20261025-090000-d3f1-local-aw-clone-ahead13-behind729-spec-dirty-unalignable.md)。本機 aw clone 分歧（13 ahead／466 behind）。
