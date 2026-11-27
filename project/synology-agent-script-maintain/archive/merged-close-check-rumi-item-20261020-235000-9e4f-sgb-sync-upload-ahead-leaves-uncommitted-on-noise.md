# synology-git-backend：sync-upload-ahead 遇 publish-noise 拒絕時，已上傳的檔案留在 NAS 工作樹且沒有恢復路徑

## 現象
1. 2026-10-20 在 agent-workspace 以 `sync-upload-ahead` 上傳 79 個檔案：scp 全部成功後，publish 因工作樹有他人檔案（synocam runtime，非本次 -Paths）被 publish-noise-guard 拒絕，回 `FAIL: publish failed`，但上傳的檔案已留在 NAS 工作樹成為未提交／未追蹤狀態。
2. 改用 `-TempWorktree` 重試被拒：那些已上傳的檔案與上傳範圍重疊，視為 dirty overlap，回 `Nothing was uploaded`。等於第一次失敗後，兩種模式都不能直接重試。
3. 實際恢復方式是改用 `publish -IgnoreNoise -Paths <同一份清單>`（檔案已在 NAS 工作樹）才提交成功。
4. 重驗方式：`grep -n "sync-upload-ahead" ~/.claude/skills/synology-git-backend/SKILL.md` 看是否已記載「noise 拒絕後的恢復」，並以 `-DryRun`／干擾檔重現（見 todo-sgb-publish-contract-spec-20261020 的 Plan 項）。

## 為什麼 agent 不能直接處理
改動 backend 的行為契約（上傳前先做 noise 預檢、或失敗時回報殘留清單並提供恢復動作）屬 synology-git-backend 的設計決定，已由 `synology-agent-script-maintain` 的 sgb publish contract spec 承接；本輪不改 backend。

## 建議下一步
- 在 `synology-agent-script-maintain` 的 sgb publish contract spec 加驗收條件：noise 預檢先於 scp；任何階段失敗都輸出「已上傳、未提交」路徑清單與可直接複製的恢復指令；`-TempWorktree` 對自己上傳的殘留不誤判為 overlap。
- 在 SKILL.md 的 `sync-upload-ahead` 條目補記目前的恢復步驟（`publish -IgnoreNoise -Paths <清單>`）。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: human judgement
```

## 2026-10-25 /auto-project-run 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：`~/.claude/commands/close-check-rumi.md`（本專案核心文件）：本專案負責收尾流程、三層同步、本機 clone 與暫存環境；本項要修改的是別的專案所維護的資產；對照 `project/synology-agent-script-maintain/STATE.md`「範疇」：該專案維護 synology-agent-script 與 synology-git-backend 的邊界、本機安裝與設定；本項要改的是 synology-git-backend／其 action 或該專案自己的 STATE
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/close-check-rumi-item-20261020-235000-9e4f-sgb-sync-upload-ahead-leaves-uncommitted-on-noise.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-close-check-rumi-item-20261020-235000-9e | `delegate/ts-cls-sasm-close-check-rumi-item-20261020-235000-9e/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-close-check-rumi-item-20261020-235000-9e executor=mac-mini reason=same failure: [C2][C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-close-check-rumi-item-20261020-235000-9e | `delegate/sp-sasm-close-check-rumi-item-20261020-235000-9e/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-close-check-rumi-item-20261020-235000-9e executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp2-sasm-close-check-rumi-item-20261020-235000-9e | `delegate/sp2-sasm-close-check-rumi-item-20261020-235000-9e/out/split.tsv` | 已回收 |
| close-check-rumi-item-20261020-235000-9e4f-sgb-sync-upload-ahead-leaves-uncommitted-on-noise-split | `delegate/close-check-rumi-item-20261020-235000-9e4f-sgb-sync-upload-ahead-leaves-uncommitted-on-noise-split/out/` | 待回收 |

2026-10-27 第 14 輪：ts-cls-sasm-close-check-rumi-item-20261020-235000-9e BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## State Tracker

- 本地佇列：已回收 1、待回收 1、BLOCKED 2、取消 0；下一步：等佇列回收 close-check-rumi-item-20261020-235000-9e4f-sgb-sync-upload-ahead-leaves-uncommitted-on-noise-split
- 回收前不要自行製作

## Session Log

- 2026-10-27 collect ts-cls-sasm-close-check-rumi-item-20261020-235000-9e BLOCKED secs=174 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-close-check-rumi-item-20261020-235000-9e BLOCKED secs=171 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-close-check-rumi-item-20261020-235000-9e BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-close-check-rumi-item-20261020-235000-9e 重上佇列
- 2026-10-28 collect sp2-sasm-close-check-rumi-item-20261020-235000-9e 已回收 secs=49 model=opencode/big-pickle J=773

- 2026-10-28 /auto-project-run 機制化：本項是機制缺口的症狀，機制 item 為 [todo-upload-ahead-nas-toctou-and-uncommitted-wip-20261007](todo-upload-ahead-nas-toctou-and-uncommitted-wip-20261007.md)。
- 2026-10-28 /auto-project-run 步驟 4：review sp2-sasm-close-check-rumi-item-20261020-235000-9e：1 列接受（Claude），不切

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: items/close-check-rumi-item-20261020-235000-9e4f-sgb-sync-upload-ahead-leaves-uncommitted-on-noise.md:10, :13; SPEC §2.4, §4, §6 | deviation: The per-failure "可直接複製的恢復指令" can be merged into the SPEC §6 `safe_next_action` field. The "-TempWorktree 對自己上傳的殘留不誤判為 overlap" exemption has no source and goes against SPEC §4 / §2.4 (stop by default on out-of-scope dirty files). Line 10 hands the item to the contract-spec item, which is already done.

- 2026-10-28 再現（/auto-project-run synology-agent-script-maintain 移出 c18a 到 agent-workspace token-saving）：`sync-upload-ahead -BaseCommit 4d224c5b` 已 scp 兩檔後才因 synocam runtime 噪音（另一 session 的 `round-20261028*/ci.pid` 等）回 `NOISE_REFUSED`，`side_effects` 列出兩檔已上傳、`requires_user_authorization:true`；照 SKILL 恢復步驟 `publish -IgnoreNoise -Paths <兩檔>` 收尾（b09b6791，verified）。

## 合併（2026-11-27，/auto-project-run review-7）

- merged：併入 [items/todo-upload-ahead-nas-toctou-and-uncommitted-wip-20261007.md](../items/todo-upload-ahead-nas-toctou-and-uncommitted-wip-20261007.md)；理由：同一個機制缺口：上傳失敗或中途出事時，NAS 工作樹被留下一半的變更。
- 使用者 2026-11-27 AskUserQuestion 回答「合併成一項
並且可以參考 /git-fix 做修復方向」。
