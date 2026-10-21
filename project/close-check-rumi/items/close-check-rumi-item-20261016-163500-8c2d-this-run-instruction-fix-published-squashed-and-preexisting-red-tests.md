# 「USER-PROMPT 指這次 run 的指令」修正已發布（squash 成單一 commit）；最終驗收待啟動；既有 RED 測試未修

## 現象
- 2026-10-16 依 agent-workspace item `todo-user-prompt-means-this-run-instruction-not-whole-user-prompt-file` 修改 gate v0.16.2 與 project-run v2.27.0（contract-3、contract-11 題文與相關規則文字，不新增題目），新增測試 `skills/project-run/tests/self/r10-contract-user-prompt-is-this-run.ps1`（先 RED、改後 GREEN）。agent-framework 在使用者打字「允許發布 agent-framework」後以 `git-sync-upload-ahead` 發布，上游為單一 sync commit `f8c5803`（原本機 commit `c02da34` 的內容，11 個檔案）；該工具會把多個本機 commit 壓成一個，原 commit 歷史不在上游。agent-workspace 側以 `bb14feb`（SPEC §3）與 `272f730`（item 結果＋STATE.md）發布。
- scope-creep 的最終驗收（`/project-run` 接續 `contract-contract-scope-creep-beyond-user-prompt`，`/gate-contract` 需在 5 輪內 PASS）尚未啟動；使用者指定由其另外啟動，本輪未跑、未改該 item。
- 改動前就 RED 的 self-test 未在本輪修：`cov-agent-framework-12`、`cov-asset-set-30`、`cov-asset-set-34`、`cov-project-run-12`..`20`（例如 cov-project-run-19／20：`expected 24 README bullets, found 25`）；在 baseline HEAD worktree 同樣 RED。
- 本輪測試曾因輔助函式命名為 `Rd`（PowerShell 的 Remove-Item 別名）而刪掉 agent-framework 8 個追蹤檔，已用 `git checkout -- <files>` 還原並把函式改名為 `ReadNorm`，無內容遺失。
- 重驗方式：`ssh -p 23231 root@rumi725p.synology.me "git -C /home/jenkins/agent-framework log --oneline | grep -c f8c5803"` 為 1 且 `skills/project-run/tests/self/cov-project-run-19.ps1` 仍輸出 RED 即現象成立；scope-creep 驗收未啟動以 `ls /home/jenkins/agent-workspace/asset-maintain/project-running-maintain/items | grep scope-creep` 仍列出 `contract-contract-scope-creep-beyond-user-prompt`（未改名為 done-）為準。

## 為什麼 agent 不能直接處理
- 最終驗收是使用者明確保留自己啟動的動作，且需要 fresh `/gate-contract` 與可能的 agent-framework 發布授權。
- 既有 RED 測試是改動前就存在的基線問題，使用者指示「記下來就好，不在這次修」；其中 README bullet 數與 SKILL 清單的取捨涉及價值裁示。
- 上游歷史已被 sync commit 壓縮，若要還原細緻歷史需 force-push 上游，屬難以回復動作。

## 建議下一步
1. 開新 session 跑 `/project-run` 指向 scope-creep item，沿用第 11 版 Contract 跑 fresh `/gate-contract`（見 [[close-check-rumi-item-20261016-161900-6a3f-scope-creep-v11-interrupted-and-framework-backup-synocam-wip]]）。
2. 另開 item 處理 cov-project-run-12..20 等 baseline RED（先確認 README 應為 24 或 25 條 bullet）。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: command not allowed
manual: needs ssh
```
