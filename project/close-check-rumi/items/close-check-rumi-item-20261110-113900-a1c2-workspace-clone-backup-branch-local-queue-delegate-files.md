# agent-workspace 本機 clone 有 12 個 local-queue 殘留檔，已備份到 backup/pre-sync-20261110-033308-clone，尚未歸屬

## 現象

2026-11-10 /close-check-rumi 步驟 3：agent-workspace 本機 clone 的工作樹有 12 個未追蹤／已修改檔案，是 local-queue 的 `delegate/prm-split-cross-machine-audit-log-aggreg-1109-32..35` 下的 `check.sh`、`input/lines.tsv`、`task.md`、`out/`、`prl-run.log`、`review.tsv`。依 git-fix 規則用 `git-snapshot-backup -Align` 存成分支 `backup/pre-sync-20261110-033308-clone` 後對齊，三層已乾淨。該分支尚未合併到任何地方，內容是否還需要（對應的 task 是否已回收進 item）未判定。

```reverify
check: git -C C:/Users/User/.claude/agent-workspace branch --list backup/pre-sync-20261110-033308-clone
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

這些檔案屬於其他 session 的本地佇列 task，是否已被 `queue.py collect` 回收要看該 item 的「本地佇列」段，歸屬不明時規則要求保留、不得刪。

## 建議下一步

1. 讀 `todo-cross-machine-audit-log-aggregation` item 的本地佇列段，確認 task 1109-32..35 已回收。
2. 已回收：以 `git-delete-branches -Bundle` 封存此分支；未回收：從分支取回檔案重跑 `queue.py collect`。
