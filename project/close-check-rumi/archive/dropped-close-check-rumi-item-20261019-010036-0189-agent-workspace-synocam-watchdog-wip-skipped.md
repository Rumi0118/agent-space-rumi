# agent-workspace：2026-10-19 收尾時 NAS 端仍有 synocam watchdog 持續寫入的未提交檔，本輪未動

## 現象

- 2026-10-19 `/close-check-rumi` 步驟 2 同步 agent-workspace 時，NAS working tree 有 3 筆未提交異動，本輪全數跳過，不 commit、不 stash、不 checkout：
  - ` M synocam/synocam-web-ui-autotest/runtime/round-20261017c/watchdog.log`（mtime 2026-10-19 00:59:56，持續更新中）
  - ` M synocam/synocam-web-ui-autotest/runtime/round-20261018/watchdog.log`（mtime 2026-10-19 00:59:56，持續更新中）
  - `?? synocam/synocam-web-ui-autotest/runtime/round-20261018c/__pycache__/`（mtime 2026-10-18 17:52:43）
- 兩支 `watchdog.sh` 仍在執行：pid 7224（2026-10-17 18:42:37 啟動，cwd round-20261017c）、pid 12597（2026-10-18 01:04:05 啟動）。兩份 watchdog.log 每分鐘都在被寫入。
- 除此之外，agent-workspace 三層一致：NAS HEAD 與 `origin/master` 的 left-right 計數為 `0 0`。另一個 session 在 2026-10-19 00:59:46 剛提交 `19a0f255`，代表該 repo 仍有他人活動。本機沒有 agent-workspace clone。
- 已有的相關 item 描述過同一批殘留程序或 WIP：[[close-check-rumi-item-20261018-043000-c7e2-synocam-round-20261017c-decisions-watchdog-and-peer-wip]]、[[close-check-rumi-item-20261018-095500-c8e3-synocam-r8-leftover-watchdogs-and-decisions]]、[[dropped-close-check-rumi-item-20261018-112500-a5d2-agent-workspace-synocam-round-20261018c-wip-skipped]]、[[close-check-rumi-item-20261018-181000-d4a8-synocam-r10-interrupted-report-unfinished-commits-unpushed]]。本 item 只記錄本輪的跳過與當下狀態。
- 重驗方式：`ssh -p 23231 root@rumi725p.synology.me "cd /home/jenkins/agent-workspace && git status --short; ps -eo pid,lstart,cmd | grep '[w]atchdog.sh'"`。輸出為空，表示現象不成立。

## 為什麼 agent 不能直接處理

- `/close-check-rumi` 步驟 2 規定「他人併發未提交內容一律不碰」：檔案近期仍被寫入，相關程序也還在執行，所以視為他人可能還在寫。
- 停掉 watchdog 程序會影響其他 session 的測試流程（它們屬於 synocam round 的 watchdog），能否終止需要擁有該 round 的人判斷；本 session 不 kill 程序。
- watchdog.log 是否應該進 git、`__pycache__/` 是否應加入 `.gitignore`，屬於 synocam-web-ui-autotest 專案的慣例決定。

## 建議下一步

- 由負責 synocam round 的 session 或使用者確認 pid 7224／12597 的 watchdog 已無用途後終止，然後決定兩份 watchdog.log 的最終內容要 commit 還是 `git checkout` 還原。
- 在 agent-workspace 的 synocam runtime 目錄加上 `__pycache__/` 與 `watchdog.log` 的 ignore 規則（或讓 watchdog 改寫到不受版控的位置）。這樣之後每輪收尾就不會再因同一類檔案被判定為「有他人 WIP，未完全同步」。
- watchdog 結束、工作區乾淨後，本 item 與上列相關 item 可以一起重驗封存。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: needs ssh
manual: command not allowed
```

## 2026-10-25 /auto-project-run 判定：dropped（前提已不成立）

2026-10-25 實測 NAS `/home/jenkins/agent-workspace`、`/home/jenkins/agent-space-rumi` 的 `git status -sb` 皆為 `## master...origin/master`，無未提交異動、無未推 commit，item 記載的 NAS 他人 WIP／未推 commit／落後現象已不存在。
