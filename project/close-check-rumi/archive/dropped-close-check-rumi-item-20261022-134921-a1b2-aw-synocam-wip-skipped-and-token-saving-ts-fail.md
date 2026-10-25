# agent-workspace 有 synocam 他人 WIP 未同步；token-saving 第 2 輪 TS FAIL 三項裁示待定

## 現象
- 2026-10-22 收尾時，NAS 端 `/home/jenkins/agent-workspace` 工作區有他人未提交內容，本輪依「他人 WIP 不碰」跳過：`synocam/synocam-web-ui-autotest/agent/DECISION.md`（已修改）與 `synocam/synocam-web-ui-autotest/runtime/round-20261022b/`（未追蹤）。歸屬是 synocam-web-ui-autotest 的其他 session，近期仍在跑第 2 階段，判斷為可能還在寫。本輪只 commit 自己的 token-saving item（ec2f698 更正未完成清單第 7 點），其餘 HEAD 與上游一致（0 ahead／0 behind）。
- token-saving 專案 `/token-saving-check` 第 2 輪結果 TS FAIL（ts-5、ts-7、ts-8），完整記錄在 `agent-workspace/asset-maintain/token-saving/items/todo-token-saving-slides.md` 的 Session Log 與「未完成清單」。待決定：(1) archive 內 10 個檔名誤用 `done-` 前綴的檔案要重新命名還是在索引備註；(2) SPEC 5.1 與簡報第 12 張描述的兩種 Worker 行為，`queue.py` 尚未實作也沒有實跑紀錄，要實作加測試，還是在 SPEC 與簡報標「尚未實作」；(3) 解決後重跑檢查到 TS PASS，再結案封存該 item。

```reverify
check: nas git -C /home/jenkins/agent-workspace status --short
still-true-if: nonempty
manual: token-saving 的 TS FAIL 要重跑 /token-saving-check 才能確認；本檢查只看 NAS 工作區是否仍有未提交項目
```

## 為什麼 agent 不能直接處理
- synocam 的未提交檔案屬於其他 session，無法確認內容是否完整；commit 或清除都可能毀掉對方進行中的工作。
- token-saving 的三項屬於取捨：實作新行為還是調整規格，會改變專案範圍，需要使用者裁示；archive 檔名重新命名牽涉 STATE 索引與其他專案的連結。

## 建議下一步
1. 等 synocam-web-ui-autotest 該輪結束後，在 NAS 端確認該專案的 DECISION.md 與 round-20261022b 已完成，再由原作者 commit；本專案收尾時不處理。
2. 由 token-saving 專案以 /project-run 處理 `todo-token-saving-slides` 的條件 5：先裁示上述 (1)(2)，再重跑 /token-saving-check 到 TS PASS。
3. 相關：[[dropped-close-check-rumi-item-20261021-120000-4b9e-aw-synocam-autotest-wip-agent-docs-skipped]]。

## 2026-10-25 /auto-project-run 判定：dropped（前提已不成立）

2026-10-25 實測 NAS `/home/jenkins/agent-workspace`、`/home/jenkins/agent-space-rumi` 的 `git status -sb` 皆為 `## master...origin/master`，無未提交異動、無未推 commit，item 記載的 NAS 他人 WIP／未推 commit／落後現象已不存在；token-saving 第 2 輪 TS FAIL 所在的 `todo-token-saving-slides.md` 已結案為 `asset-maintain/token-saving/archive/done-token-saving-slides.md`。
