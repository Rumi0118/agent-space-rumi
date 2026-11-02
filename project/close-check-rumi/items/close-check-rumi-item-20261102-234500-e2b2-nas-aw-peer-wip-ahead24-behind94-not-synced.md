# NAS 端 agent-workspace 有他人 WIP 且與上游 ahead 24／behind 94，本輪未同步

## 現象

2026-11-02 /close-check-rumi 步驟 3：NAS `/home/jenkins/agent-workspace` 相對上游 ahead 24、behind 94，工作樹有 63 個異動檔，多屬他人 session WIP（`asset-maintain/asset-maintenance/*`、`synocam/synocam-web-ui-autotest/*`，最近修改約 22:43）；無法確認作者 session 已結束。依「他人併發未提交內容一律不碰」，未 commit、未 push、未 pull --rebase、未 stash。

```reverify
check: nas git -C /home/jenkins/agent-workspace status --porcelain
still-true-if: contains asset-maintain
```

## 為什麼 agent 不能直接處理

異動歸屬與完整性無法判定；ahead／behind 的收斂（rebase 或 merge）需要先清空或確認這些 WIP，動它會損及他人的進行中工作。

## 建議下一步

確認作者 session 已結束後，各自 `git commit --only` 自己的路徑；之後在乾淨樹上處理 ahead 24／behind 94 的 rebase，最後本機 fetch 對齊並重跑 /close-check-rumi。
