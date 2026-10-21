# sgb-spec-gate-regression-guard 暫停收尾：本機 agent-space-rumi clone 分歧且有他人 WIP，space-install 跳過

## 現象
1. `todo-sgb-spec-gate-regression-guard-20261021` 的 project-run 在 Contract 審查第 13 輪被使用者喊停（已記錄於該 item 的 State Tracker／Session Log；卡住原因另立 `asset-maintain/project-running-maintain/items/todo-contract-review-loop-no-stop-rule-20261021.md`）。item 與證據已發布（agent-space-rumi ed232a9、agent-workspace ff6c08d1）。
2. 本機 `~/.claude/agent-space-rumi` 與 origin 分歧（本地獨有 4 個 commit：abff579、aa383b0、7ddb286、f011d58，都是本 session 先前本地 commit、後以 TempWorktree 發布成不同 hash）。工作區另有他人 WIP：`synology-git-backend.ps1`、`tests/read-ref.tests.ps1`、`tests/self/synology-git-backend-read-ref-v2200.ps1`（已 staged）、多個 `synology-agent-script-maintain/items/*` 與未追蹤的 `todo-archive-item-helper-header-mismatch-20261021.md`、`todo-item-created-without-state-row-20261021.md`。
3. NAS 端 agent-space-rumi 有 4 檔、agent-workspace 有 23 檔未提交異動，歸屬為他人，步驟 2 依規則跳過。
4. `/space-verify` 同步層回報 `DIRTY`（因 2、3），部署層檢查未跑；`/space-install` 未執行以免覆蓋他人 WIP。hook 註冊檢查：三個 permission-lifecycle hook 皆 REGISTERED。

## 為什麼 agent 不能直接處理
本地 clone 的未提交內容與 NAS WIP 可能仍有其他 session 在寫，判不準視為可能還在寫，規則禁止 stash／checkout／reset／強制對齊；備份分支＋對齊也需要工作區乾淨。`/space-install` 的前提是同步層可對齊，同樣被擋。

## 建議下一步
等 WIP 的作者 session 結束並 commit 後：確認本地 4 個獨有 commit 的內容已全在 origin（`git diff origin/master` 比對檔案內容），建立 `backup/pre-sync-<時間>` 分支再 `checkout -B master origin/master` 對齊；再跑 `/space-verify` 與 `/space-install`。gate item 要續跑時，從第 14 輪 Contract 審查依該 item 的 State Tracker 繼續（先看 project-running-maintain 的停止規則是否已有裁示）。

```reverify
check: nas git -C /home/jenkins/agent-space-rumi status --short
still-true-if: nonempty
```
