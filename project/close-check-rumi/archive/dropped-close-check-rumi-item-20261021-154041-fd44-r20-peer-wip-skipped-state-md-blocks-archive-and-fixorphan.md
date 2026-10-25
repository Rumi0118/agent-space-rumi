# 2026-10-21 15:40 收尾（local-queue 缺口 5 session）：兩個 repo 有他人 WIP 被跳過；close-check-rumi/STATE.md 有他人異動，c5f2 無法封存、-FixOrphan 無法落地

## 現象

```reverify
check: nas git -C /home/jenkins/agent-space-rumi status --porcelain
still-true-if: contains project/close-check-rumi/STATE.md
check: nas git -C /home/jenkins/agent-workspace status --porcelain
still-true-if: contains synocam/synocam-web-ui-autotest/runtime/
manual: c5f2 封存與 STATE.md 補列需人工確認 STATE.md 他人異動已提交後才能做
```

步驟 2 三層同步結果（2026-10-21 15:38）：agent-framework `8f50628`、agent-knowledge `1c1f6a6`、agent-workspace `345f42f7`、agent-space-rumi `13ee948`，本機 clone／NAS／上游 HEAD 一致；以下他人未提交內容跳過、未 commit：

- agent-space-rumi（NAS）：
  - `M project/close-check-rumi/STATE.md`：mtime 2026-10-21 15:36:56；14:46 時已有異動，15:36 又被改過，表示仍有 session 在寫。
  - `?? project/close-check-rumi/archive/merged-close-check-rumi-item-20261021-102000-d5f1-aw-wip-local-diverged-framework-dirty-install-refused.md`（10:11）
  - `?? project/synology-agent-script-maintain/items/todo-claude-allow-click-add-button-image-script-20261021.md`（10:11）
  - `?? skill/close-check-rumi-scan/script/__pycache__/`
- agent-workspace（NAS）：synocam-web-ui-autotest 的 4 個修改檔：
  - `runtime/round-20261017c/watchdog.log`
  - `runtime/round-20261018/watchdog.log`
  - `round-20261020b/items/todo-b-class-criteria-review.md`
  - `round-20261021a/items/todo-b-class-criteria-diff-r16-vs-todo.md`

  另有 round-20261018c～20261021d 的大量未追蹤 runtime 檔（ci.pid、synoci_run*.log、watchdog.log、rc/ 等）；`ci.pid` 存在，表示測試可能仍在跑。

步驟 5 的連帶影響：
- reverify.py 判定 `close-check-rumi-item-20261021-150500-c5f2-aw-nas-mid-rebase-wiki-save-unpushed.md` 為 RESOLVED，已人工確認屬事實：NAS agent-workspace `## master...origin/master` 無分岔，`git log origin/master` 含 `5f4d548b`。但 STATE.md 沒有它的索引列，而且 STATE.md 有他人未提交異動，所以依規則 3 保留、不封存。
- `check-state-items-consistency.ps1 -FixOrphan` 會寫 STATE.md，`--only` commit 會把他人異動一起帶走，所以本輪不在 NAS 上執行。本輪新增的 2 個 item 只 commit item 檔本身。

## 為什麼 agent 不能直接處理

STATE.md 的他人異動仍在變動（15:36 剛改過），歸屬的 session 不明。任何對 STATE.md 的 commit、stash 或 checkout 都會帶走或破壞那份 WIP，違反「他人併發未提交內容一律不碰」。

## 建議下一步

下一輪 close-check-rumi 先看 `git -C /home/jenkins/agent-space-rumi status --porcelain`。STATE.md 已乾淨時：
1. 跑 `-FixOrphan`，補上 c5f2、本 item、[[close-check-rumi-item-20261021-154041-9c4f-aw-nas-recovered-autostash-and-stale-rebase-dir-leftover]] 的索引列。
2. 依 rename-then-archive 封存 c5f2，同一個 commit 把它的列改成已解決，並註明依據「`5f4d548b` 已在上游、NAS 無分岔，2026-10-21 驗證」。

synocam WIP 由該測試 round 的負責 session 收尾；同源項目：[[close-check-rumi-item-20261021-163000-a2b4-aw-peer-wip-skipped-at-r18-close]]、[[close-check-rumi-item-20261021-153000-b7d2-peer-wip-aw-synocam-autotest-and-space-state-skipped]]。

## 2026-10-25 /auto-project-run 判定：dropped（前提已不成立）

2026-10-25 實測 NAS `/home/jenkins/agent-workspace`、`/home/jenkins/agent-space-rumi` 的 `git status -sb` 皆為 `## master...origin/master`，無未提交異動、無未推 commit，item 記載的 NAS 他人 WIP／未推 commit／落後現象已不存在；c5f2 已封存在 `archive/close-check-rumi-item-20261021-150500-c5f2-aw-nas-mid-rebase-wiki-save-unpushed.md`；2026-10-25 `check-state-items-consistency.ps1` 對本專案無輸出，-FixOrphan 已不需要。
