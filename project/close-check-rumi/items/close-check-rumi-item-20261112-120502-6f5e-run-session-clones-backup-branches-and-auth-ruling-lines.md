# 2026-11-12 收尾：--run session 進行中的 clone 未對齊、backup 分支未收、20 個 item 裁決行與 USER-PROMPT 不一致

## 現象

1. agent-framework 本機 clone 比 origin/master 多 2 個 commit（74b490c execute-item new-context／close-context、b14b345 execute-division finalize），agent-workspace 本機 clone 多 9 個 commit 且有 2 個未提交檔；都是 `/auto-project-run /home/jenkins/agent-workspace/asset-maintain/execute-item-tdd-maintain --run` session 正在產生的內容。`/framework-verify` 同步層為 LOCAL_AHEAD（45 個部署項目 check 皆 OK）。
2. backup 分支未收：agent-framework 本機 4 個 `backup/*`、agent-workspace 本機 25 個 `backup/*`，本輪未跑 `branch-absorb.py` 與 `git-delete-branches`。
3. execute-item-tdd-maintain 有 20 個 item 的 `## 待裁決` `[x]` 裁決行寫「已記為通用常駐授權：agent-framework `skills/project-run/USER-PROMPT.md` 2026-11-12 段」，但該 USER-PROMPT 段已於 2026-11-12 更正為「不是常駐授權，只對當次指定的 item 生效」（agent-framework commit 3f2ab78）。例：`items/todo-check-lib-shared-template.md` 第 39 行。

```reverify
check: git -C C:/Users/User/.claude/agent-framework log --oneline origin/master..HEAD
still-true-if: nonempty
check: git -C C:/Users/User/.claude/agent-workspace log --oneline origin/master..HEAD
still-true-if: nonempty
check: git -C C:/Users/User/.claude/agent-workspace branch --list backup/*
still-true-if: nonempty
check: grep -rl 已記為通用常駐授權 C:/Users/User/.claude/agent-workspace/asset-maintain/execute-item-tdd-maintain/items
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

使用者 2026-11-12 指示「--run 已經在跑了／就先不要動他了」：對齊 clone、收 backup 分支或改那 20 個 item 都會碰到 run session 正在寫的工作樹與 item，可能讓它的 commit／publish 失敗或覆蓋它的寫入。

## 建議下一步

1. 等 execute-item-tdd-maintain 的 `--run` session 結束（`list_runnable.py` 印出 `RUNNABLE-COUNT 0`）後，再跑 `/git-fix` Part A，讓兩個 clone 的 local-only commit 發布或備份對齊。
2. 同一輪照 git-fix Part A 步驟 9 對 backup 分支跑 `branch-absorb.py`，100% 的用 `git-delete-branches` 收，未滿的用 `-Bundle` 收。
3. 把 20 個 item 的裁決行的括號註記改成「只對本 item 生效，見 agent-framework `skills/project-run/USER-PROMPT.md` 2026-11-12 段（3f2ab78 更正）」，用 `grep -rl 已記為通用常駐授權` 確認歸零後發布 agent-workspace。
