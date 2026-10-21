# local-ai-delegate 兩個 token-saving 項目待結案裁示；project-run 串接項目尚未處理；synocam 他人 WIP 仍在

## 現象
- 2026-10-15～16 session（7507826e）直接處理（使用者指示 project-run 有 loop 風險先不用）了 agent-workspace 的 token-saving 項目，發布 agent-framework local-ai-delegate：
  - `todo-delegate-check-task-and-client-entry` -> v0.3.0（commit `d815d9f`）。
  - `todo-delegate-plan-batch-run` -> v0.4.0（commit `8b98cc7`；項目檔狀態更新為 agent-workspace `0ca4ecf9`）。含 batch.sh、ollama 執行端鎖、遠端目錄帶來源機器名；離線自測 79/79，真實 Mac mini 批次與雙 client 序列化皆通過。
  - 兩個項目檔名仍是 `todo-`，我沒有擅自改 `done-` 並封存，使用者尚未裁示。
- 使用者接著要求處理 `asset-maintain/project-running-maintain/items/todo-project-run-link-local-ai-delegate-skill.md`（同樣不走 project-run），但在開始前中斷並改下 `/close-check-rumi`，所以該項目完全未動。它現在可依 v0.4.0 的分段表欄位（`executor`、`task-dir`）格式接 project-run。
- NAS 端 agent-workspace 的 synocam 他人 WIP（`runtime/batch-20261016/G1.patch`、`G7diag.patch`、`runtime/ci-run-20261016b/`）本輪 16:37 仍有新 mtime，代表該 session 還在寫；本輪 wiki 筆記發布時 `publish` 因這些噪音拒絕，改用 `-IgnoreNoise` 只提交自己的檔案，並因 `pull --rebase` 在髒工作區失敗，改在 NAS 端原生 `git push origin HEAD:master` 推出（`72c09869`），未動那些檔案。既有 [[close-check-rumi-item-20261016-161900-6a3f-scope-creep-v11-interrupted-and-framework-backup-synocam-wip]] 已記該 WIP，這裡只補「仍在寫」的新證據。
- 本輪 verify 發現 4 個 gate command 部署不一致（gate-contract／plan／execute／qa），已由 `/framework-install` 拉齊，framework 37/37 OK；space 的 space-verify／permissions-organize／auto-project-run 三項也已由 bootstrap-install 拉齊，8/8 OK、3 個 hook 已註冊。
- 本機暫存 `tmp-work`、`tmp-work2` 已移到 `C:\ClaudeCode\tmp\.trash\20261016\`（內容已全數發布，無獨有價值）。
- 重驗方式：`ssh -p 23231 root@rumi725p.synology.me "ls /home/jenkins/agent-workspace/asset-maintain/token-saving/items | grep delegate; ls /home/jenkins/agent-workspace/asset-maintain/project-running-maintain/items | grep link-local-ai-delegate"` 仍列出 `todo-delegate-*` 與 `todo-project-run-link-local-ai-delegate-skill.md` 即第 1、2 點成立；`git -C /home/jenkins/agent-workspace status --porcelain` 仍列出 synocam runtime 檔案即第 3 點成立。

## 為什麼 agent 不能直接處理
- 結案（改 `done-` 並封存）是使用者的價值裁示（試跑只用小任務素材、opencode 併發未測、Claude 端 token 未精確量測，是否算達成由使用者定）；本 command 執行完使用者不會回覆。
- 串接 project-run 的項目需要使用者本次指令之外的 Contract／Plan 內容，且使用者已明確在開始前中斷，不能在收尾流程自行接手；它也屬 governed asset 修改，需走 asset-set／execute-division。
- synocam 異動屬其他 session 正在寫的內容，依規不碰。

## 建議下一步
- 新 session：使用者說「結案 delegate 兩項」即可把兩個 `todo-delegate-*` 改名 `done-` 並 `git mv` 到 `archive/`（順便更新 token-saving 的 STATE 索引）。
- 新 session：直接處理 `todo-project-run-link-local-ai-delegate-skill`（沿用使用者「不走 project-run」的指示），先讀 local-ai-delegate v0.4.0 SKILL.md 的「Delegation columns of the segment table」與「Batch run」兩節。
- synocam：該 session 完成並由 NAS 端 commit 後，下次 `/close-check-rumi` 重驗。

## 2026-10-16 補記（同一輪稍後）
- 使用者後來改要求「用 /asset-set 處理」`todo-delegate-busy-agent-takeover`，已完成並發布 local-ai-delegate v0.5.0（agent-framework `6d4473e`，另有 `f8c5803`）：ollama 忙碌 180 秒後改走 opencode 模型、全失敗印 `TAKEOVER`、狀態檔加心跳、預設值內建於 SKILL。該項目現為 `token-saving/archive/done-delegate-busy-agent-takeover.md`，`todo-delegate-defaults-in-skill-no-settings-env` 已併入（`merged-`）。
- 因此上述「兩個 todo-delegate 待結案」現況：`todo-delegate-check-task-and-client-entry`、`todo-delegate-plan-batch-run` 仍是 `todo-`（重驗：items 目錄仍列出）。
- v0.5.0 缺口：真實 Mac mini 實機驗證仍缺（只有離線自測）；opencode 在 ollama 忙碌後接手的風險（task.md 缺 Result file 段時判 FAIL）已寫入 SKILL。
- 先前第 3 點 synocam WIP 已不成立：NAS agent-workspace 工作區乾淨（`git status --porcelain` 空），不需再追。
- 重驗方式補充：`ssh ... "ls /home/jenkins/agent-workspace/asset-maintain/token-saving/items | grep delegate"` 仍列出 `todo-delegate-check-task-and-client-entry.md`、`todo-delegate-plan-batch-run.md` 即結案裁示仍待。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
check: nas ls /home/jenkins/agent-workspace/asset-maintain/token-saving/items
still-true-if: contains delegate
manual: command not allowed
manual: needs ssh
manual: unclear condition
```
