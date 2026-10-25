# 2026-10-24 收尾：本機 agent-workspace clone 仍分歧（ahead 13／behind 697）且有未提交 SPEC 修改；local-ai-delegate-setup 安裝 smoke 失敗

## 現象
1. 本輪 /close-check-rumi 步驟 2（機器 User）：NAS 端四個 repo 都乾淨、沒有未推送的 commit。本機 agent-framework、agent-knowledge、agent-space-rumi 三個 clone 已和 NAS 一致；agent-space-rumi 原本落後 5 個 commit，已用 `merge --ff-only` 快轉。
2. 本機 `C:/Users/User/.claude/agent-workspace` clone 的狀態：
   - `ahead 13, behind 697`。
   - 工作區有未提交修改 ` M asset-maintain/project-running-maintain/CONTRACT-PLAN-EXECUTE-QA-SPEC.md`（19 行新增、23 行刪除，檔案 mtime 為 2026-10-17 13:48）。
   - 本地獨有的 13 個 commit 最新一個是 `b47c9b64 Plan QA Gate 3b round 5 FAIL: stop at cap, four records`（2026-10-16 17:18），其他的有 `084579f5`、`4c3883cd`、`ccc4e1fa` … `28ed9f08`，都是 Contract v12／Plan v3 的閘門紀錄。
   - 因為工作區不乾淨，依步驟 2「不強制覆蓋」，這次沒有建立備份分支，也沒有對齊。
3. 這和 [[merged-close-check-rumi-item-20261022-155000-3c8e-local-aw-clone-diverged-ahead13-behind502-dirty-and-nas-aw-peer-unpushed]]、[[merged-close-check-rumi-item-20261021-020350-ea86-aw-synocam-wip-and-local-aw-clone-diverged]] 是同一個現象：本地那 13 個 commit 與 SPEC 修改都沒變，只是落後數從約 300、502 增加到 697。3c8e 的 reverify block 寫的是另一台機器的路徑（`C:/Users/rumilu`），所以在這台機器上跑會是 ERROR。
4. 步驟 3 /framework-verify：sync 為 `OK`，部署層只有 `local-ai-delegate-setup` 回報 `SETUP_STALE`。接著跑 `-Op create`，smoke 測試失敗：`RESULT FAIL task=setup-smoke model=opencode/cat-jam-free secs=4 reason=executor exit code 1`，結果為 `REFUSED: UNREACHABLE: setup not complete, other items unaffected`。其他項目都是 OK。相關既有待辦：[[close-check-rumi-item-20261016-183000-5e2a-delegate-three-pcs-keys-authorized-and-synocam-wip-skipped]]。

```reverify
check: git -C C:/Users/User/.claude/agent-workspace status --short
still-true-if: nonempty
manual: local-ai-delegate-setup state needs deploy-item.ps1 -Op check (powershell is not an allowed reverify command)
```

## 為什麼 agent 不能直接處理
1. 本機 agent-workspace clone 有未提交的 SPEC 修改，歸屬不明。步驟 2 明定這種情況不強制覆蓋。要不要保留那 13 個本地 commit 和 SPEC 修改、是否需要在 NAS 端重做，需要使用者裁示。
2. local-ai-delegate-setup 的 smoke 測試失敗，是本地 AI 執行端（opencode 免費模型）回傳 exit 1，問題在本機 AI 執行環境或模型服務。這和本 session 的變更無關，agent 無法從部署腳本端修好。

## 建議下一步
- 本機 agent-workspace clone：先看 `git -C C:/Users/User/.claude/agent-workspace diff`，判斷 SPEC 修改是否已被 NAS 新版取代（NAS 上的 SPEC 已多次改版，很可能已過時）。如果確認不要，可以把該修改存成 patch 檔，再依步驟 2 的備份分支流程（`backup/pre-sync-<ts>` 後 `checkout -B master origin/master`）對齊；處理完後可一併封存 3c8e、ea86。
- local-ai-delegate-setup：看 framework-lifecycle 產生的 `run.3.log`，確認 opencode 執行端或 `cat-jam-free` 模型是否還能用；修好後重跑 `/framework-install`。

## 2026-10-25 /auto-project-run 判定：merged（併入別的 item）

併入 [close-check-rumi-item-20261025-090000-d3f1-local-aw-clone-ahead13-behind729-spec-dirty-unalignable.md](../items/close-check-rumi-item-20261025-090000-d3f1-local-aw-clone-ahead13-behind729-spec-dirty-unalignable.md)。本機 aw clone 分歧 behind697；delegate setup 部分已於 2026-10-25 check OK。
