# 2026-10-21 17:35 收尾：本機 agent-space-rumi clone DIRTY／分歧導致 /space-install 拒絕、NAS 端他人 WIP 未納入

## 現象
本輪 `/close-check-rumi`（2026-10-21 約 17:28–17:40，起因為 jenkins-maintain 的 synocam report 連結修復，已 push `ea6bb51`／`2f8e9c50`）實測：
- agent-space-rumi 本機 clone（`~/.claude/agent-space-rumi`）：ahead 4／behind 19、23 筆未提交／未追蹤。獨有 commit：`f011d58`、`7ddb286`、`aa383b0`、`abff579`（皆 sgb spec-gate／regression-guard，16:48 前）。未提交內容集中在 `project/synology-agent-script-maintain/`（多個 todo-sgb-* item、新增 `todo-archive-item-helper-header-mismatch-20261021.md`、`todo-item-created-without-state-row-20261021.md`、b2-w*-green.txt 等）以及 `skill/synology-git-backend/`（`synology-git-backend.ps1` 與 tests 已 staged／新增）。`/space-verify` 同步層判 `DIRTY`，部署層檢查依規則未執行；`/space-install`（bootstrap-install.ps1）回 `REFUSED (sync-status=DIRTY)`。hook 三項 REGISTERED。本輪未對本機 clone 做任何寫入。
- agent-space-rumi NAS 端：`project/close-check-rumi/STATE.md` 有未提交修改（mtime 16:51:57，與 commit 35ee10d 同秒、之後仍是 M），另有一個未追蹤的舊 item `close-check-rumi-item-20261021-102000-d5f1-...`（mtime 10:11）與 `project/synology-agent-script-maintain/items/todo-claude-allow-click-add-button-image-script-20261021.md`（mtime 10:11）。因 STATE.md 可能仍被他人 session 寫入，本輪不碰；因此本 item **未跑 `check-state-items-consistency.ps1 -FixOrphan`、STATE.md 沒有本 item 的索引列**（會改到他人未提交的 STATE.md）。
- agent-workspace NAS 端：HEAD `89244888` 落後上游 `bd5eecab` 5 commit，工作樹有 synocam-web-ui-autotest 的他人 WIP（本輪執行當下仍有近 30 分鐘內修改的檔案），未 pull、未 commit。本輪自己的修改（`jenkins-maintain/runtime/RESUME.md`，`2f8e9c50`）已 push 並包含在上游。
- agent-framework：本機 `OUT_OF_DATE`（乾淨、純落後），已 `git pull --ff-only`，同步層轉 `OK`，42 個部署項目 `deploy-item -Op check` 全數 OK。agent-knowledge 三層一致且乾淨。

```reverify
check: nas git -C /home/jenkins/agent-space-rumi status --short
still-true-if: nonempty
manual: local path not portable
```

## 為什麼 agent 不能直接處理
本機 clone 是唯讀鏡像，但實際上有獨有 commit 與大量未提交內容（疑為 sgb spec-gate 作業 session 的進行中成果）；依規則工作區不乾淨時不建備份分支、不強制對齊、不 install。NAS 端 STATE.md／WIP 歸屬無法由 git log 確認，判不準視為可能還在寫。獨有 commit 是否需經 NAS 端重做屬價值裁示。

## 建議下一步
- 相關既有項目：[[merged-close-check-rumi-item-20261020-235000-8c3d-local-space-clone-dirty-blocks-sync]]。
- sgb spec-gate 作業 session 結束後，由其在 NAS 端（原生 git）發布本機獨有內容，再重跑 `/close-check-rumi` 讓本機 clone 對齊並補跑 `/space-install` 與部署層檢查。
- 若確認該內容已由 NAS 端取得（上游已含），建備份分支後以 `checkout -B master origin/master` 對齊。
- 下一輪收尾時補跑 `-FixOrphan` 為本 item 補 STATE.md 索引列（待 NAS 端 STATE.md 乾淨後）。

## 2026-10-25 /auto-project-run 判定：merged（併入別的 item）

併入 [close-check-rumi-item-20261023-150500-b7d4-local-space-clone-diverged-1-ahead-publish-then-realign-backup-branch.md](../items/close-check-rumi-item-20261023-150500-b7d4-local-space-clone-diverged-1-ahead-publish-then-realign-backup-branch.md)。本機 space clone dirty 使 install 被拒；NAS WIP 部分已消失。
