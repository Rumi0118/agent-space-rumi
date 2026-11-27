# 一致性檢查殘留 findings 與 NAS clone 分歧（wiki-deploy-gap 收尾後遺留）

## 背景

2026-10-07 `wiki-deploy-gap-and-missing-manifest-entries` 收尾後，`check-state-items-consistency.ps1` 仍 exit 1（6 條，皆非該 item 造成）；另有一項 NAS 端分歧待決定。

## 待辦／待決定

1. 另一 session 的 slides 相關未提交檔案造成 4 條：`ORPHANED items/todo-slides-snq-wiki.md`、`DANGLING items/todo-slides-snq-wiki-read-side.md`、`DANGLING items/todo-slides-topology-of-projects-and-decks.md`、`DANGLING archive/done-slides-snq-wiki.md`。等該 session 提交後重跑檢查，若仍在再處理。
2. 另 2 條已有各自待辦，不在此重做：`DANGLING archive/done-framework-install-missing-05-agents/STATE.md`（checker 對 `done-<slug>/STATE.md` 形狀誤判）、`DANGLING items/todo-install-direction-item5-project-skeleton.md`（STATE.md 殘留舊連結）。
3. 決定：NAS 上 `/home/jenkins/agent-workspace` 本地 master 因發布時改用暫時 worktree cherry-pick 推送，比 upstream 多 2 個內容相同的 commit（92eef31、0a1378c，upstream 為 a66d8fd、9f201b3）。預期該 clone 下次 pull --rebase 會當重複跳過；需確認沒有異常，或決定是否 reset。
4. 決定：一般發布流程（`publish` 的 pull --rebase）在 NAS working tree 有他人未提交檔案時會失敗，是否要請 synology-git-backend 支援這種情況。

## 備註

整個收尾脈絡見 `archive/done-wiki-deploy-gap-and-missing-manifest-entries/item.md`。

## 追記（2026-10-19）

重驗：第 1-2 點已不成立（`check-state-items-consistency.ps1` 對本專案 exit 0）；第 3 點已不成立（NAS agent-workspace 與 upstream left-right `0 0`，close-check-rumi a3f7 已封存）；第 4 點（NAS 有他人未提交檔案時 publish 的 pull --rebase 失敗）仍待確認——synology-git-backend v2.13.0 註記 post-commit leftover check 會略過 pull --rebase 並給 WARNING，需實測後決定是否結案。

第 4 點實測（同日，commit `67dcf96c`）：NAS 有 synocam 他人未提交檔案時，`synology-git-backend publish` 預設被 noise-guard 拒絕（設計行為）；加 `-IgnoreNoise` 後可成功 commit＋push，但過程仍執行 `pull --rebase` 並以 autostash（`cdce65d9`）暫時收起再還原他人 WIP——本次 upstream 無新 commit、還原成功，他人檔案完好；若他人程序（watchdog）在 stash 期間寫入，仍可能衝突。故「發布會失敗」已不成立，但「發布過程會短暫動到他人 WIP」仍在，與 close-check-rumi「不 pull --rebase」原則不一致；後續追記的發布改用 `-IgnoreNoise -SkipRebase` 驗證可否完全不動他人 WIP。另：NAS `stash@{0}`（2026-10-07 autostash，含 synocam items 10 檔）為既存殘留，非本次產生，未處理。

## 移出紀錄（2026-10-29 /auto-project-run review-1 負責範圍檢查）

- 原專案：`agent-workspace/asset-maintain/agent-workspace-maintain`
- 判定依據：第 1-3 點已於 2026-10-19 重驗不成立，只剩第 4 點：synology-git-backend `publish` 的 pull --rebase 會短暫 autostash 他人 WIP（以及 NAS `stash@{0}` 殘留），屬 synology-git-backend 行為，由 synology-agent-script-maintain 負責。
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`
- 關聯：與該專案 [todo-upload-ahead-nas-toctou-and-uncommitted-wip-20261007](todo-upload-ahead-nas-toctou-and-uncommitted-wip-20261007.md)（upload-ahead 看不到 NAS 未提交工作樹變更）同一範圍，下一輪該專案 review 決定是否合併。

## 封存判定（2026-11-27，/auto-project-run review-2）

- dropped：第 1–3 點已於 2026-10-19 解決；剩下的 autostash 做法已被 Synology-git-backend-SPEC §2.4「pull 不 stash」取代，前提不再成立。
