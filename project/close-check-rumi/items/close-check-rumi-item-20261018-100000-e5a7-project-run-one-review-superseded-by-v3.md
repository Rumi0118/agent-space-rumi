# project-run「一階段一次審查」9 個本機 commit 被上游 v3.0.0 改寫蓋過、item A 未收尾、item B 未開始

## 現象

- 本 session 對 `agent-workspace/asset-maintain/project-running-maintain/items/todo-one-review-per-stage-merge-overlapping-review-layers.md`（item A）做了 Execute 與一次重做，產出 agent-framework 本機 clone 的 9 個未發布 commit：`bf6fee7`、`039d2ae`、`6bcc5ba`、`87a99d7`、`fc32dc0`、`f24eab5`、`e9eb643`、`afdfbd8`、`beb54ab`（gate v0.16.7、project-run v2.28.3、execute-division 0.6.2）。另有 NAS agent-workspace 的 SPEC commit `98c1e55`、`41047de2`、`d5e7fb9d`。
- 2026-10-18 09:42 另一個 session 把 agent-framework `master` 推到 `0878364`（`sync: upload 80 file(s), delete 48 file(s)`，內含 `d001987 project-run: single flow with one final check (two original goals)`），project-run 變成 v3.0.0、gate 變成 v1.0.0。這 9 個 commit 不在 `master` 內，只留在本機 clone 的備份分支 `backup/pre-sync-20261017-175240`（尖端 `beb54ab`），`grep "Four reviews" skills/gate/SKILL.md` 在 master 為 0 筆。這 9 個 commit 只存在本機，NAS 與上游都沒有。
- item A 的狀態停在「Execute 重做後待 /gate-execute」：`/gate-execute` 第 2 輪已 PASS（答案行 `a256e40befa837b65`），其 M-1、m-1 發現與修正 `beb54ab` 尚未寫進 item A；Product QA、QA 階段 commit、`/gate-qa`、收尾（改名 `done-`、封存、一致性檢查）都沒做。
- item B（`items/todo-contract-stage-redraft-convergence.md`，Contract 階段不再反覆重寫）只讀了 item 與確認 origin 缺這 9 個 commit，沒有任何修改；它引用的 project-run §12/§15/§16、`GATES.md` contract 列、SPEC 章節編號是舊版（v2.x），v3.0.0 改寫後這些章節是否還存在、問題是否仍成立未查。
- 本 session 的 scratch 工作檔已用 `archive-move` 封存到 `\\snoopy.synology.com\homes\rumilu\tmp\ClaudeTmp\scratch.zip`（SHA256 `A22E7DF951EB2C1EA1563868BB9BDF32CD2116FDF76862737D3EBFB1954160C2`），內含 item A/B 的本機副本、reviewer 答案、基準測試結果。17 個 `/tmp/tmp.*` 測試匯出目錄與 `/tmp/probe.md` 被 `rm -rf` 攔截，已改搬到 `C:\ClaudeCode\tmp\.trash\20261018\`。Windows `%TEMP%` 內的 `tmp.1BdLWAM74O`、`qa_gate_exec2`（reviewer 用）未清。
- 重驗方式：`git -C C:\Users\User\.claude\agent-framework merge-base --is-ancestor beb54ab origin/master` 回傳非 0 即仍成立；`grep -m1 '^version' skills/project-run/SKILL.md` 為 v3.0.0；`ssh -p 23231 root@rumi725p.synology.me "ls /home/jenkins/agent-workspace/asset-maintain/project-running-maintain/items/ | grep -E 'one-review-per-stage|contract-stage-redraft'"` 兩個檔名仍是 `todo-` 開頭即 item 未收尾。

## 為什麼 agent 不能直接處理

- 上游 v3.0.0 是另一個 session 對 project-run／gate 的整體改寫，與本 session 的規則文字、題數（contract 6／plan 11／execute 4／qa 10）、版本線不同源；要不要把 9 個 commit 的內容移植到 v3.0.0、還是整批放棄，是對規則方向的取捨，需要使用者裁示。
- 把 `beb54ab` 硬 cherry-pick 或 rebase 到新 master 會與 v3.0.0 大量衝突，且 agent-framework 發布需要使用者的明確關鍵字，這輪沒有授權。
- item A、item B 的前提（「合併重疊審查層」「Contract 反覆重寫」）在 v3.0.0 下可能已被改寫處理或已不適用，需先由使用者決定它們是否還要做。

## 建議下一步

1. 先讀上游 `d001987` 與 v3.0.0 的 `skills/project-run/SKILL.md`、`skills/gate/SKILL.md`，判斷 item A 的目標（一階段一關卡一次審查、題數 31、不減少驗證）是否已被 v3.0.0 涵蓋；若已涵蓋，把 item A 與 item B 依實況改標「已被 v3.0.0 取代」並封存，`backup/pre-sync-20261017-175240` 與 scratch.zip 留作證據。
2. 若 v3.0.0 沒涵蓋，從備份分支逐項取需要的規則改動，在 v3.0.0 上重做並各自 commit，再由使用者給發布關鍵字；item A 剩餘步驟（記錄 `/gate-execute` PASS、Product QA、`/gate-qa`、收尾）接著跑。
3. item B 在步驟 1 判斷完成後，再決定是否在 v3.0.0 上重新評估 Contract 階段反覆重寫的問題。
4. 使用者確認不需要後，手動清除 `C:\ClaudeCode\tmp\.trash\20261018\` 與 `%TEMP%` 內的 `tmp.1BdLWAM74O`、`qa_gate_exec2`。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: local path not portable
manual: command not allowed
manual: needs ssh
```

## 2026-10-25 /auto-project-run 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：`~/.claude/commands/close-check-rumi.md`（本專案核心文件）：本專案負責收尾流程、三層同步、本機 clone 與暫存環境；本項要修改的是別的專案所維護的資產；對照 `asset-maintain/project-running-maintain/STATE.md`「範疇」：該專案追蹤 /project-run 流程本身（含 gate、consistency 腳本、self-tests、相關 item）的治理維護
- 移往：`agent-workspace/asset-maintain/project-running-maintain/items/`（檔名不變）

## 2026-10-25 移出（/auto-project-run）

原專案：project-running-maintain。item A／B 都已封存為 done，剩下的只是本機暫存清理：`C:\ClaudeCode\tmp\.trash\20261018`、`%TEMP%\tmp.1BdLWAM74O`、`%TEMP%\qa_gate_exec2`（2026-10-25 在本機確認三者仍存在）。這屬 close-check-rumi 的「本機 clone 與暫存環境」範疇（依該專案 `README.md`），不是 project-run 的修改，移往 `/home/jenkins/agent-space-rumi/project/close-check-rumi/items/`。
