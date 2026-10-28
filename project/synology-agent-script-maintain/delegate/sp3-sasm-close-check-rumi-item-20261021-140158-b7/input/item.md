# prl CRLF 修正 session 遺留：舊版 backend 記憶、-Force 被 hook 擋、NAS 殘留暫存目錄

## 現象
處理 token-saving item `todo-prl-verify-crlf-hash-mismatch`（agent-framework `1a0dead`、agent-workspace `965ae24c`）時：
1. 當時本機安裝的 `synology-git-backend.ps1` 只有 11 個 action、無 `verify-published`；memory（reference_synology_git_backend_tool.md）仍記為 v1.6.0，但 agent-space-rumi 的 skill 已是 v2.19.0。
2. permission-lifecycle hook 擋下 `-Force`（連 `New-Item -Force` 也被擋）；memory 中「write 一律 -Force」的做法行不通，需先 `read` 建 baseline 再 `write`。
3. NAS `/home/jenkins/prl-pub`、`/home/jenkins/prl-pub2` 為本次發布暫存目錄，因 hook 擋遞迴強制刪除未能清除。
4. agent-workspace 發布時 `pull --rebase` 被他人 synocam 未提交改動擋住，改在 jenkins host 手動 `git push origin HEAD:master`（上游未前進、只領先自己的 commit）。

## 為什麼 agent 不能直接處理
memory 是否改寫與 hook 規則是否放寬屬使用者策略；遞迴強制刪除受 hook 保護，依規則不能繞過；暫存目錄是否仍被其他程序使用無法百分之百確認。

## 建議下一步
(a) 更新 memory 的 backend 版本與安裝路徑為 space clone 的 v2.19.0，並註明 `-Force` 受 hook 限制；(b) 以 `archive-move` 處理 `~/prl-pub`、`~/prl-pub2`；(c) 在 [[synology-agent-script-maintain]] 評估 publish 遇他人 WIP 時提供只推已 commit 的 fallback。

```reverify
manual: memory 與 NAS 暫存目錄現況需人工判斷是否已處理
```

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/close-check-rumi-item-20261021-140158-b7d2-prl-crlf-session-backend-stale-and-leftover-dirs.md | simply-1 | no | evidence: item:14(c); STATE.md:68, STATE.md:229 | deviation: Next step (c), a new "push only committed changes" fallback when others have WIP, repeats the existing -TempWorktree path and the open todo-publish-paths-dirty-tree-fallback item, so it should be merged into them.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

