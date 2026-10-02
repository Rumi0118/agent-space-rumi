# item 25：NAS 端 `/home/jenkins/agent-framework` working tree 本身（非本機 clone）有未提交的 `qa-execution-mode` 相關異動，屬其他 session 併發中的工作

## 現象

2026-10-01，六步版本步驟 2（本輪，本機 `C:\Users\User\...`）對四個 repo 做「主動三層完全同步」時，
批次 ssh 檢查 NAS 端四個 repo 現況，發現 `/home/jenkins/agent-framework` 這份 NAS working tree
本身（不是任何一台機器的本機 Windows clone）處於 `DIRTY`：

- HEAD 與 origin/master 一致（`bb6d16f`，與本機 `C:\Users\User\.claude\agent-framework` clone 的
  HEAD 相同——本機這份 clone 本身是乾淨的，問題只在 NAS 端工作區）。
- 已追蹤檔案的未提交修改：`skills/qa-execution-mode/README.md`、`SKILL.md`、`USER-PROMPT.md`、
  `tests/self/check-asset-set-structural.ps1`、`check-functional-files.ps1`、
  `check-skill-compliance.ps1`、`cov-qa-execution-mode-10.ps1`、`cov-qa-execution-mode-11.ps1`。
- 未追蹤檔案：`commands/qa-execution-mode.md`、`hooks/qa-execution-mode-sessionstart/`、
  `tests/self/check-flagfile-retired.ps1`、`check-knowledge-removed.ps1`、
  `check-stale-checks-retired.ps1`。

內容圍繞一個完整的 `qa-execution-mode` 新 skill（README/SKILL/USER-PROMPT + 對應 command +
sessionstart hook + 一整組自測腳本），看起來是另一條併發工作線，與 [[close-check-rumi-item-5-local-clone-drift-needs-review]]
先前記載的 `deploy-item.ps1`／`Get-HookRegistrationState` 那批內容（2026-10-01 稍早同一天）完全
不是同一組檔案，也與 [[close-check-rumi-item-9-agent-framework-local-dirty-wip]]（這台機器本機
clone 的 `framework-lifecycle`/`project-run` WIP，已於第九次執行收斂乾淨）無關——三者是
`agent-framework` 這個共用治理資產庫同一天內先後出現的三組獨立併發 WIP，物件（本機 clone vs
NAS working tree）、內容都不同，不可合併視為同一項。

## 為什麼 agent 不能直接處理

- 依步驟 2 原始規則，「NAS 端有未提交異動 → 直接在 NAS 端原生 commit 並 push」，但這批內容明顯是
  另一個 session 正在進行中、尚未完成的功能開發（新 skill 的 README/SKILL/USER-PROMPT 三件套 +
  command + hook + 自測腳本，一次到齊的完整結構），依 [[feedback_dont_touch_other_sessions_commit]]
  這條標準作法，不可未經那個 session 或使用者同意就代為 commit/push 別人尚未完成的工作——即使
  內容形式上看起來完整，agent 也沒有管道確認那個 session 是否還要繼續修改。
- `agent-framework` 本身是共用治理資產庫，commit/push 屬治理層決策，與 item 9 記載的理由相同：
  agent 不能自行判定「這批 WIP 已經完整、可以收尾」。

## 建議下一步

使用者可自行到 NAS（`ssh rumi725p.synology.me -p 23231`，`/home/jenkins/agent-framework`）或請
原本正在開發 `qa-execution-mode` 的那個 session 確認：

1. 若該功能已完成，由該 session 自行 commit + push（或使用者指示本 session 代為執行，需當次
   明確指示）。
2. 若尚未完成，維持現狀即可，下次 `/close-check-rumi` 執行到步驟 2 時會再次看到同一批內容
   （除非已被收斂），不需要現在處理。

本項記錄純為追蹤，不預設立場；`agent-framework` 這個 repo 的三層同步在本輪因此判定為**部分完成**
（NAS↔上游 HEAD 已一致，但 NAS 工作區非乾淨，不符合步驟 2「全乾淨」的收斂定義）。

## 已解決（2026-10-03，重新執行 `/close-check-rumi` 核對）

重新 ssh 核對 NAS 端 `/home/jenkins/agent-framework`：`git status --porcelain=v1 --branch` 顯示
工作區完全乾淨（無任何 `M`/`??`），`qa-execution-mode` 這批內容已正式提交並落地，包含
`af3293d`（`framework-lifecycle: register qa-execution-mode's 3 assets in install-items.json;
de-hardcode manifest item-count prose in SKILL.md; add/update compliance self-tests`）等後續
commit，確認這組併發 WIP 已由原本開發的 session 自行完整收尾（README/SKILL/USER-PROMPT/command/
hook/自測腳本全數落地，且已收編進 `install-items.json` manifest），不需要再追蹤。本項結案，移至
`archive/`。
