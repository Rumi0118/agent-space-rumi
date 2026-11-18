# agent-workspace 本機 clone：另一個 live session（state-row item）的 2 個本機 commit 與 1 個未提交檔案未對齊

- 建立：2026-11-18（/close-check-rumi 步驟 8 最終機械核對，10401-DT-010）

## 現象

- 步驟 3 完成時 agent-workspace 三層 HEAD 皆為 `f7c22063`。步驟 8 最終核對時，NAS 與上游已前進到 `9ede7751`（另一個 session 的 sync 發布），本機 clone 則在其上多了兩個本機 commit：`40b0806b`（state-row item: local-queue handoff）、`4781fcb5`（state-row item: Contract (GREEN)），commit 時間 09:55–09:58，另有 `asset-maintain/asset-maintenance/items/todo-state-row-dropped-crosscheck-not-moved-20261116.md` 未提交（+4 行，最後寫入 09:58，距核對約 5 分鐘）。
- 內容是另一個正在跑 `/project-run` 的 session（state-row item，Contract 剛 commit）的進行中工作，不是本 session 產生。
- 其餘三個 repo（agent-framework `477d202f`、agent-knowledge `9ab0b2b3`、agent-space-rumi `c53c9f70`）本機、NAS、上游 HEAD 相等、工作樹乾淨、`ahead=0 behind=0`。

```reverify
check: git -C C:/Users/User/.claude/agent-workspace status --porcelain
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

- git-fix 的做法是備份再對齊，但這個 clone 的 commit 與未提交檔案屬於仍在執行中的 session：對齊（reset 到 origin/master）會把它的工作樹與 branch 從腳下抽走，下一次它 commit／publish 時會失敗或重做，而且 `feedback_dont_touch_other_sessions_commit` 明訂不可碰其他 session 進行中的 commit。
- 該 session 結束前這些內容算「未完成」，歸屬與完整性無法由本 session 判定。

## 建議下一步

1. 該 session 跑完後會自行 publish（`git-sync-upload-ahead`）；下次 `/close-check-rumi` 步驟 3 時 clone 應已乾淨，此 item 的 reverify 轉為 `RESOLVED` 後自行封存。
2. 若該 session 已結束仍殘留：對 clone 依 git-fix Part A 第 4、5 點處理——有完整內容的 commit 用 `git-sync-upload-ahead` 發布，其餘 `git-snapshot-backup -Align` 後 `git-sync-ff`。
