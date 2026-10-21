# agent-workspace 的 synocam-web-ui-autotest 他人 WIP 與 r17 大型 run 產物未提交

## 現象
2026-10-21 r17（round-20261021a）收尾時，NAS `/home/jenkins/agent-workspace` 已與上游同 HEAD `9b29617d`（本 session 的 REPORT、rc 證據、items 已 push），但工作區仍有未提交內容，全在 `synocam/synocam-web-ui-autotest/`：
- 已追蹤檔修改：`agent/AGENT.md`、`agent/DECISION.md`、`agent/LESSONS.md`、`agent/PROJECT.md`（約 +69/-1，mtime 皆為 10-21 02:49，作者 session 不明，非本 session 所寫）、`runtime/round-20261017c/watchdog.log`、`runtime/round-20261018/watchdog.log`。
- 未追蹤：其他輪次的 `watchdog.log`／`ci.pid`／`__pycache__`、`runtime/round-20261019b/rc/`、`runtime/round-20261019c/synoci_run36.log`、`runtime/round-20261020c/`。
- 本 session 刻意不提交的 r17 產物：`runtime/round-20261021a/rc/clone_r17/`、`rc/p8_clone/`（巢狀 git clone）、`synoci_run40.log`（1.7M）、`synoci_run41.log`（1.1M）、`watchdog.log`、`ci.pid`。

## 為什麼 agent 不能直接處理
agent/*.md 是否為完整寫入、作者 session 是否已結束無法判斷，依「他人併發未提交內容一律不碰」不可 commit／checkout／stash。巢狀 clone 與大型 log 是否值得入庫（體積、可由 CI 重新取得）屬使用者價值取捨；巢狀 `.git` 目錄直接 add 會成為 gitlink，不是預期行為。

## 建議下一步
- 作者 session 確認 agent/*.md 後自行 commit；runtime 的 watchdog.log／ci.pid／__pycache__ 判為可丟棄後清除，或加入 `.gitignore`。
- 對 r17 的 clone_r17／p8_clone／run40／run41 log：保留價值低則 `archive-move` 或刪除；若要留證據，只取 summary 類小檔（已提交）。
- 下輪 close-check-rumi 看 `git status` 是否已乾淨，乾淨則封存本 item。

```reverify
check: git -C /home/jenkins/agent-workspace status --short
still-true-if: nonempty
```
